# My Rails App

A modern, multi-tenant SaaS application boilerplate built with **Ruby 4.0.10** and **Ruby on Rails 8.1.4.1**.

The platform is designed around a multi-tenant workspace model (similar to GitHub, Linear, or Vercel), featuring individual personal workspaces, multi-user team organizations, role-based access control (RBAC), and Markdown-powered posts with live Hotwire Turbo previews.

---

## Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Development Workflow](#development-workflow)
- [Testing & Quality](#testing--quality)
- [Environment Configuration](#environment-configuration)
- [Architecture & Design](#architecture--design)
- [Deployment](#deployment)

---

## Features

- **Multi-Tenancy Workspace Model:** Automatic personal workspace creation on signup, support for multi-user team organizations, and rapid tenant switching.
- **Role-Based Access Control (RBAC):** Granular permissions (`owner`, `admin`, `member`) with built-in safety invariants (preventing orphaned organizations and personal workspace deletion).
- **Team Invitations:** Token-based email invitation flow with configurable roles and expiration.
- **Rails 8 Native Authentication:** Password hashing via `bcrypt`, session tracking (`Current.session`), and tokenized password reset mailers without external dependencies like Devise.
- **Hotwire & Turbo Live Preview:** Real-time Markdown preview via `Commonmarker` and Turbo Streams.
- **Rails 8 Solid Stack:** Database-backed Solid Queue (background jobs), Solid Cache (caching), and Solid Cable (WebSocket subscriptions).
- **Tailwind CSS & Import Maps:** Asset pipeline powered by Propshaft, Tailwind CSS CLI watcher, and ESM import maps without Node/npm build bloat.
- **Kamal Ready:** Dockerfile and Kamal configuration for zero-downtime containerized production deployments.

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Language** | Ruby 4.0.10 (`.ruby-version`) |
| **Framework** | Ruby on Rails 8.1.4.1 |
| **Database** | PostgreSQL 16+ |
| **Styling** | Tailwind CSS (`tailwindcss-rails`) |
| **Frontend** | Hotwire (Turbo 8 & Stimulus 3), Import Maps |
| **Markdown** | `commonmarker` (~> 2.6) |
| **Async Services** | Solid Queue, Solid Cache, Solid Cable |
| **Server** | Puma (`thruster` for asset acceleration) |
| **Deployment** | Docker, Kamal |

---

## Prerequisites

- **Ruby:** 4.0.10 (managed via `rbenv`, `asdf`, or `chruby`)
- **PostgreSQL:** 16+
- **Docker / Dev Containers (Optional):** Pre-configured Dev Container environment (`.devcontainer/`) including PostgreSQL and Selenium for automated browser testing.

---

## Quick Start

### 1. Clone & Install Dependencies

```bash
git clone <repository-url>
cd my-rails-app

# Install Ruby gems
bin/bundle install
```

### 2. Database Setup

Ensure PostgreSQL is running locally (or via Docker Compose), then run:

```bash
bin/rails db:prepare
```

This creates the database, loads the schema, and executes pending migrations.

### 3. Start the Development Environment

Run the Procfile to launch Puma and the Tailwind CSS compiler concurrently:

```bash
bin/dev
```

Alternatively, you can run the Puma server standalone:

```bash
bin/rails server
```

The application will be accessible at [http://localhost:3000](http://localhost:3000).

---

## Development Workflow

Adhere strictly to project conventions defined in [`agent.md`](file:///workspaces/my-rails-app/agent.md):

- **Always use app binstubs:** Execute `bin/rails`, `bin/bundle`, and `bin/rubocop` rather than global system commands.
- **Database Migrations:** When adding models or migrations, run `bin/rails db:migrate` immediately to keep `db/schema.rb` in sync.
- **Documentation:**
  - High-level system design and data flow belongs in [`ARCHITECTURE.md`](file:///workspaces/my-rails-app/ARCHITECTURE.md).
  - Environment setup and execution instructions belong in [`README.md`](file:///workspaces/my-rails-app/README.md).
  - Code files (models, controllers, services) must feature structured top-level comment blocks documenting **WHY**, **HOW IT WORKS**, and **CRITICAL GOTCHAS**, along with standard inline YARD tags.

---

## Testing & Quality

### Running Tests

Execute the automated test suite with Minitest:

```bash
# Run all unit and controller tests
bin/rails test

# Run system/integration tests (Capybara + Selenium)
bin/rails test:system
```

### Code Style & Security

```bash
# Lint code with RuboCop (Rails omakase rules)
bin/rubocop

# Run static security analysis
bin/brakeman
```

---

## Environment Configuration

Key environment variables supported in development and production:

| Variable | Description | Default (Dev) |
| :--- | :--- | :--- |
| `DB_HOST` | PostgreSQL host | `localhost` (or `postgres` in Dev Container) |
| `POSTGRES_USER` | PostgreSQL username | `postgres` |
| `POSTGRES_PASSWORD` | PostgreSQL password | `postgres` |
| `POSTGRES_DB` | PostgreSQL primary database name | `blog_development` |
| `RAILS_MAX_THREADS` | Puma connection pool size | `5` |
| `SELENIUM_HOST` | Host address for headless browser testing | `selenium` |

---

## Architecture & Design

For deep architectural patterns, tenant resolution logic, RBAC details, and database entity relationships, refer to:

👉 [**ARCHITECTURE.md**](file:///workspaces/my-rails-app/ARCHITECTURE.md)

---

## Deployment

The application is configured for deployment using **Kamal**:

```bash
# Push Docker image and deploy containers
bin/kamal setup
bin/kamal deploy
```

Refer to `.kamal/` and `config/deploy.yml` for production server configurations and Docker registry secrets.
