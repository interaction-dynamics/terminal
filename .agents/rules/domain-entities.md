# Domain Entities

Apply this rule when introducing a new domain model or changing the
shape of an existing one.

## Rule

The entity is the source of truth. Adapters map vendor data to it; they
do not drive its shape.

When a new domain model is created:

1. Add the entity to `domain/entities/src` (`@ship-it/entities`). Keep it
   free of vendor and storage concerns — plain types validated with Zod.
2. Export it from `domain/entities/src/index.ts`.
3. Map vendor data to it inside the adapter that reads it, never in
   feature code.

The website has no database (ADR 0053). If a feature ever needs to store
data, record that choice in a new decision record before adding any
persistence code, and make the stored shape mirror the entity.

## Red flags

- An entity that imports from the app, an adapter or a vendor SDK (the
  dependency must flow the other way).
- A vendor type leaking through a port instead of the entity.
- Persistence code added without a decision record.

## Why

Features depend on the entity, not on a vendor's shape. Keeping the
entity pure means a vendor can be swapped without touching feature code.
