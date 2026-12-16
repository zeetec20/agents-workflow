# Code Quality, Linting & Code Smells

## Linter-First Discipline
Before finishing any code change, detect and run the project's configured linter and formatter:
- **TypeScript / JavaScript**: Prefer **Biome** (`biome check`) or **Oxlint** (`oxlint`) when configured (or ESLint/Prettier if already present in the repo).
- **Python**: `ruff check` and `ruff format --check`
- **Rust**: `cargo clippy` and `cargo fmt --check`
- **Go**: `golangci-lint run` and `gofmt`
- **Nix**: `statix` and `nixfmt`

## Code-Smell Guardrails
When no linter is configured (and in all code reviews):
- Keep functions small, single-purpose, and shallowly nested; use early returns.
- Never duplicate logic; extract shared helpers or parameterize differences.
- Prefer idiomatic declarations consistent with the repository (`const` arrow functions in TS/JS repos that enforce it).
- Avoid dead code, unused imports, and speculative abstractions.
