# Coffee-Driven Architecture

Coffee-Driven Architecture is a playful Clarity-based smart contract system that models how caffeine fuels microservice scaling decisions and observability signals.

This project contains two independent smart contracts:

- `espresso-scale-manager` – manages virtual microservice "deployments" and their horizontal scale targets based on the number of espresso shots consumed.
- `latte-art-observability` – records and aggregates latte-art "patterns" as a metaphor for system health, exposing read-only views for inspection.

Both contracts are intentionally self-contained:

- No cross-contract calls
- No traits or trait implementation
- Clean, explicit data structures

## Espresso Scale Manager

The `espresso-scale-manager` contract focuses on mapping caffeine input to scale expectations. It models a simple scenario:

- Operators can register a logical service name with a base replica count.
- Espresso shot events can be recorded against a service.
- The contract derives a target replica count based on recent shot intensity.
- Anyone can query service metadata and the current target scale.

Conceptually, you can think of espresso shots as driving demand and therefore scaling decisions.

## Latte Art Observability

The `latte-art-observability` contract treats latte art patterns as observable health signals:

- Patterns (for example, "heart", "rosetta", "swan") can be registered with a human-readable description and a severity score.
- Individual latte events reference a pattern and a free-form note.
- Read-only functions summarize events per pattern and compute a simple health score.

This mimics an observability pipeline where human-friendly signals are turned into lightweight metrics and summaries.

## Project Layout

This project was generated with Clarinet and uses the standard layout:

- `Clarinet.toml` – Clarinet configuration and network settings
- `contracts/` – Clarity contract sources (`*.clar`)
- `tests/` – JavaScript/TypeScript tests for contracts
- `settings/` – per-network configuration files
- `package.json` – NPM configuration for the test harness

## Development Workflow

1. **Compile and type-check contracts**

   ```bash
   clarinet check
   ```

2. **Run tests**

   ```bash
   clarinet test
   ```

3. **Iterate on contracts**

   - Modify the `.clar` files in `contracts/`.
   - Re-run `clarinet check` until all contracts pass.

## Branching Model

- `main` contains the project initialization files and this README.
- `development` is used to evolve the Clarity contracts and PR metadata before opening a pull request back into `main`.

## License

This project is for demonstration and educational purposes and does not represent production-ready infrastructure code.