# AI Developer Assistant Guardrails & Conventions

## 1. Environment & Execution Guardrails
- **Framework:** We are building an application with Ruby 4.0.10 and Ruby on Rails 8.1.4.1.
- **Commands:** Always use the local app binstubs (e.g., `bin/rails db:migrate`, `bin/bundle`) instead of global system commands.
- **Database Lifecycle:** When generating models or scaffolds, always execute matching migrations via `bin/rails db:migrate` immediately.
- **Safety & Destructive Actions:** Do NOT execute destructive terminal commands (such as `rm -rf`) outside of the `tmp/` or `log/` directories. Prompt for human confirmation if a destructive filesystem action is required.

## 2. Documentation Architecture
- **No Standalone Module Markdown:** Do not create individual `.md` documentation files for specific application components, classes, or modules.
- **High-Level Documentation Allowed:** Maintain system context exclusively via root-level `README.md` (setup and environment) and `ARCHITECTURE.md` (high-level system design patterns, data flows, and architectural constraints).
- **Top-Level Design Rationale:** For any complex module, service object, domain model, or controller, include a structured comment block at the very top of the file explaining:
  - **WHY:** The business problem this code solves or why this architectural path was chosen.
  - **HOW IT WORKS:** A brief 2-3 sentence overview of the technical flow.
  - **CRITICAL GOTCHAS:** High-level edge cases, idempotency risks, or environment dependencies (e.g., background job reliance, external API keys).
- **Intent-Based Comments:** Do not write comments explaining *what* a line of syntax does (e.g., avoid `# saves the user`). Write comments explaining *why* a specific business rule or engineering constraint forced that choice.
- **YARD Formatting:** Document methods, classes, and parameters inline using standard YARD format (using `@param`, `@return`, and `@example`).

## 3. Testing & Validation
- **Living Documentation:** Write descriptive Minitest (or RSpec) tests for all newly generated logic, service objects, or edge cases. 
- **Descriptive Naming:** Ensure test definitions read like complete documentation sentences outlining explicit behavioral rules (e.g., `test_should_reject_invalid_emails`).
