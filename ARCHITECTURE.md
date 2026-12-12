# System Architecture & Design

This document provides a high-level technical overview of the system architecture, data flow, multi-tenancy model, authorization rules, and engineering constraints for this Rails application.

---

## 1. Architectural Overview & Philosophy

The application is structured as a modern **B2C / Developer SaaS platform** (similar to GitHub, Vercel, and Linear). It utilizes **Row-Level Multi-Tenancy** within a shared PostgreSQL database. 

### Core Design Principles
1. **Tenant-Centric Isolation:** Every tenant-scoped business record belongs to an [`Organization`](file:///workspaces/my-rails-app/app/models/organization.rb). Queries and mutations must always be scoped through the active organization to prevent cross-tenant data leaks.
2. **First-Class Personal Workspaces:** Every newly registered user receives an isolated personal organization (`personal: true`) out-of-the-box, allowing immediate utility without requiring team onboarding.
3. **Frictionless Team Collaboration:** Users can create shared team workspaces, invite teammates with designated roles, and quickly switch contexts without re-authenticating.
4. **Rails 8 Native Foundations:** Built around Rails 8 conventions including native authentication (`has_secure_password`, `Current.session`), Propshaft, import maps, Hotwire (Turbo & Stimulus), and database-backed services (Solid Queue, Solid Cache, Solid Cable).

---

## 2. Domain Entities & Database Schema

The core domain consists of users, organizations, memberships, invitations, sessions, and tenant-scoped content (posts).

### Entity-Relationship Diagram

```mermaid
erDiagram
    USER ||--o{ SESSION : "has many"
    USER ||--o{ MEMBERSHIP : "has many"
    USER ||--o{ INVITATION : "sends"
    ORGANIZATION ||--o{ MEMBERSHIP : "has many"
    ORGANIZATION ||--o{ INVITATION : "has many"
    ORGANIZATION ||--o{ POST : "owns"

    USER {
        bigint id PK
        string email_address UK
        string password_digest
        datetime created_at
        datetime updated_at
    }

    SESSION {
        bigint id PK
        bigint user_id FK
        string ip_address
        string user_agent
        datetime created_at
        datetime updated_at
    }

    ORGANIZATION {
        bigint id PK
        string name
        string slug UK
        boolean personal "default: false"
        datetime created_at
        datetime updated_at
    }

    MEMBERSHIP {
        bigint id PK
        bigint user_id FK
        bigint organization_id FK
        string role "owner | admin | member"
        datetime created_at
        datetime updated_at
    }

    INVITATION {
        bigint id PK
        bigint organization_id FK
        bigint invited_by_id FK
        string email
        string token UK
        string role "default: member"
        datetime expires_at
        datetime accepted_at
        datetime created_at
        datetime updated_at
    }

    POST {
        bigint id PK
        bigint organization_id FK
        string title
        text content
        datetime created_at
        datetime updated_at
    }
```

### Key Models & Responsibilities

| Model | Purpose | Key Associations & Rules |
| :--- | :--- | :--- |
| [`User`](file:///workspaces/my-rails-app/app/models/user.rb) | User identity & authentication | Has many sessions, memberships, and organizations. Creates a personal workspace via `after_create :create_personal_organization`. |
| [`Organization`](file:///workspaces/my-rails-app/app/models/organization.rb) | The tenant boundary | Generates a unique URL slug (`generate_slug`) on create. Contains memberships, invitations, and posts. |
| [`Membership`](file:///workspaces/my-rails-app/app/models/membership.rb) | Associates a user with an organization | Holds role: `owner`, `admin`, or `member`. Enforces business rules: cannot demote/destroy the last owner of an organization. |
| [`Invitation`](file:///workspaces/my-rails-app/app/models/invitation.rb) | Pending organization invitations | Tokenized invite links with expiration dates (`expires_at`) sent via email. |
| [`Post`](file:///workspaces/my-rails-app/app/models/post.rb) | Tenant content | Markdown-backed posts belonging directly to an organization. |
| [`Session`](file:///workspaces/my-rails-app/app/models/session.rb) | Client session tracking | Tracks user sessions with client IP and User-Agent headers. |

---

## 3. Multi-Tenancy & Tenant Resolution Flow

Multi-tenancy context is resolved per request and stored in [`Current`](file:///workspaces/my-rails-app/app/models/current.rb) (an `ActiveSupport::CurrentAttributes` singleton).

### Tenant Resolution Hierarchy

Tenant resolution is executed in the controller lifecycle via [`SetCurrentOrganization`](file:///workspaces/my-rails-app/app/controllers/concerns/set_current_organization.rb):

```mermaid
flowchart TD
    Req[Incoming HTTP Request] --> Auth[Resume Session & Authenticate Current.user]
    Auth --> CheckUser{Current.user present?}
    CheckUser -- No --> Continue[Proceed as Unauthenticated]
    CheckUser -- Yes --> CheckHeader{Has X-Organization-Slug Header?}
    
    CheckHeader -- Yes --> MatchHeader[Find user organization by slug]
    MatchHeader -- Found --> SetTenant[Set Current.organization & session[:organization_id]]
    MatchHeader -- Not Found --> CheckSession
    
    CheckHeader -- No --> CheckSession{Has session[:organization_id]?}
    CheckSession -- Yes --> MatchSession[Find user organization by session ID]
    MatchSession -- Found --> SetTenant
    MatchSession -- Not Found --> Fallback
    
    CheckSession -- No --> Fallback[Fallback: personal_organization || first accessible org]
    Fallback --> SetTenant
    SetTenant --> SetMembership[Set Current.membership for active tenant]
```

### Tenant Switching
- Users switch organizations via `POST /organizations/:id/switch` ([`OrganizationsController#switch`](file:///workspaces/my-rails-app/app/controllers/organizations_controller.rb)).
- The controller updates `session[:organization_id]` and redirects back to the referring page.

---

## 4. Role-Based Access Control (RBAC)

Organization permissions operate under a strict role hierarchy:

```
[ Owner ] ──> Full organization control, deletion, billing, transfer, member management
   │
[ Admin ] ──> Team management (invite/remove members), modify org settings, manage content
   │
[ Member ] ──> Standard application usage, view and create posts
```

### Role Invariants & Safety Constraints
- **Personal Workspace Protection:** A user's personal organization cannot be deleted (`OrganizationsController#destroy` blocks deletion if `personal?` is true).
- **Last Owner Guard:** An organization must never be orphaned.
  - `Membership#ensure_at_least_one_owner`: Prevents changing an owner's role to admin or member if no other owner exists.
  - `Membership#ensure_not_last_owner`: Prevents deleting a membership if it represents the last remaining owner.
- **Admin Authorization:** Sensitive actions (updating organization settings, inviting users) verify `Current.organization.admin?(Current.user)`.

---

## 5. Markdown Live Preview Pipeline

The application features a real-time Markdown authoring experience using Hotwire Turbo Streams and `Commonmarker`:

```mermaid
sequenceDiagram
    participant User as Browser Client
    participant Stimulus as Stimulus Controller
    participant Controller as PostsController#preview
    participant Turbo as Turbo Streams
    
    User->>Stimulus: Types in textarea
    Stimulus->>Controller: POST /posts/preview (content payload)
    Controller->>Controller: Parse via Commonmarker.to_html
    Controller-->>Turbo: Render turbo_stream.update("preview", html)
    Turbo-->>User: Morph preview DOM element in real-time
```

---

## 6. Rails 8 Solid Infrastructure

The platform leverages the Rails 8 native database-backed adapters:

- **Solid Queue:** Database-backed Active Job queuing and execution, eliminating Redis dependencies.
- **Solid Cache:** High-performance database-backed caching engine.
- **Solid Cable:** PostgreSQL-backed Action Cable websockets.

In production environments ([`config/database.yml`](file:///workspaces/my-rails-app/config/database.yml)), dedicated database connections are defined for `primary`, `cache`, `queue`, and `cable` with separate migration paths (`db/cache_migrate`, `db/queue_migrate`, `db/cable_migrate`) to isolate write loads.

---

## 7. Architectural Constraints & Code Conventions

All contributors and AI assistants must follow the constraints laid out in [`agent.md`](file:///workspaces/my-rails-app/agent.md):

1. **Strict Data Scoping:** Never query models directly with unscoped queries (e.g. `Post.all`) when handling tenant data. Always scope through `Current.organization.posts` or enforce tenancy constraints.
2. **Top-Level Design Rationale:** Complex classes, controllers, and service objects must include a structured header comment:
   - **WHY:** Business requirement or design rationale.
   - **HOW IT WORKS:** Brief technical walkthrough.
   - **CRITICAL GOTCHAS:** Concurrency, idempotency, or security risks.
3. **Intent-Based Comments & YARD:** Code comments must document *why* business rules exist, accompanied by inline YARD tags (`@param`, `@return`, `@example`).
4. **Test Coverage:** All new services, models, and controllers require descriptive Minitest tests adhering to documentation naming standards (e.g. `test_should_prevent_deleting_last_owner`).

