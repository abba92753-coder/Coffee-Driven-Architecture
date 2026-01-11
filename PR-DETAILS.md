# Coffee-Driven Architecture contracts

## Summary

This change introduces two Clarity smart contracts that model a playful, coffee-inspired microservice environment:

- `espresso-scale-manager` for managing service registrations and simple replica targets.
- `latte-art-observability` for capturing latte art patterns as lightweight health signals.

## Contracts

### espresso-scale-manager

- Registers services with a base replica count and an owner.
- Records espresso "shot" events with optional free-form notes.
- Exposes read-only views for:
  - Fetching individual service metadata.
  - Inspecting the total number of registered services.
  - Computing a simple scale target derived from the base replica count.

Design notes:

- No traits or cross-contract calls.
- Uses explicit maps and data-vars for clarity.
- Keeps the scaling logic easy to reason about while still being configurable per service.

### latte-art-observability

- Registers named latte art patterns with descriptions and severity scores.
- Records individual latte events that reference a pattern and attach a note.
- Exposes read-only views for:
  - Inspecting a pattern by id.
  - Getting aggregate counts of patterns and events.
  - Returning a coarse-grained health score.
  - Summarizing a pattern alongside a static usage-count field.

Design notes:

- No traits or cross-contract calls.
- Uses simple numeric severities and ascii strings for human-readable descriptions.
- Keeps aggregation logic intentionally lightweight to stay focused on the core data model.

## Testing and validation

- `clarinet check` passes for all contracts.
- Type signatures use explicit Clarity primitives (uint, principal, string-ascii) throughout.

## Migration and rollout

- Merge this branch into `main` to make the contracts available.
- Deploy contracts to the desired network using Clarinet or your existing deployment tooling.
