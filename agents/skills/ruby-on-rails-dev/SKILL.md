---
name: ruby-on-rails-dev
description: >-
  Rails overlay: controllers, routes, services, policies, serializers, workers,
  migrations, tenancy, authz, and API contracts.
disable-model-invocation: true
---

# Ruby on Rails Dev

**Stop:** apply `$dev` Shared prep first; skip if already read. Loaded with `ruby-dev`; design cases → `$dev` → `architecture`.

Scope: Rails layers, migrations, config loaders, cache keys, encryption cutovers. Require the `security` lens on Assure when authn/authz, tenancy, PII/PHI, secrets, exports, webhooks, raw SQL, or privileged ops are in scope.

## Implementation deltas

- Name invisible lifecycle contracts (config variants, reload dependencies, cache identity) instead of silent skip.
- Replacement seam before removal.
- Closed-set access, audience-split payloads.
- Validation, execution, and the API contract see the same normalized input and closed set.
- Logging changes → verify redaction.
- Migrations: `bin/rails g migration`; on a clash `git mv` to a fresh timestamp and set the `schema.rb` version to the newest.

## Rails testing

Service → service specs. Endpoint → request specs (+ policy coverage when authz changes). Serializer → serializer specs. Worker → worker specs asserting idempotency and retry.

## API docs (`rswag`)

rswag keys `response` by status; a second same-code `response` overwrites (only `document: false` allowed). Put every variant in one block: uniquely named examples (duplicates overwrite), each with context, `let`s, `run_test!`. Declare the schema once, widened (`additionalProperties`/`oneOf`) so every example validates. Regenerate OpenAPI from request specs; never hand-edit. Enums: document format/defaults/examples at schema level.

Modern baseline: `params.expect` (Rails 8.0+), `enum :status, {…}` syntax, `normalizes`, `Rails.event`/Solid* defaults per `config.load_defaults`.

## Handoff deltas

Rails-layer impact, authz/tenancy impact, API contract impact, security-skill invocation status, validation gaps.
