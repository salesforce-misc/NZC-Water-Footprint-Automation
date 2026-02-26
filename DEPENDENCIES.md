# Dependency Graph

This document describes the project's dependency graph setup for [GitHub supply chain security](https://docs.github.com/en/code-security/concepts/supply-chain-security/about-the-dependency-graph).

## Supported Ecosystems

This repository uses the following package ecosystems supported by GitHub's dependency graph:

| Ecosystem | Manifest       | Lock File           | Purpose                                   |
| --------- | -------------- | ------------------- | ----------------------------------------- |
| **npm**   | `package.json` | `package-lock.json` | LWC tooling, linting, testing, formatting |

## Direct Dependencies (npm)

All npm dependencies are **devDependencies** (development tooling only):

| Package                               | Purpose                        |
| ------------------------------------- | ------------------------------ |
| `@lwc/eslint-plugin-lwc`              | LWC-specific ESLint rules      |
| `@prettier/plugin-xml`                | Prettier XML formatting        |
| `@salesforce/eslint-config-lwc`       | Salesforce LWC ESLint config   |
| `@salesforce/eslint-plugin-aura`      | Aura ESLint rules              |
| `@salesforce/eslint-plugin-lightning` | Lightning ESLint rules         |
| `@salesforce/sfdx-lwc-jest`           | LWC unit testing               |
| `eslint`                              | JavaScript/TypeScript linting  |
| `eslint-plugin-import`                | Import/export lint rules       |
| `eslint-plugin-jest`                  | Jest lint rules                |
| `husky`                               | Git hooks                      |
| `lint-staged`                         | Pre-commit staged file linting |
| `prettier`                            | Code formatting                |
| `prettier-plugin-apex`                | Apex formatting                |

## Enabling the Dependency Graph on GitHub

1. Go to **Settings** → **Code security and analysis**
2. Enable **Dependency graph**
3. (Optional) Enable **Dependabot alerts** and **Dependabot security updates**

Once enabled, GitHub will automatically parse `package.json` and `package-lock.json` on each push to the default branch. The lock file ensures transitive dependencies are included for accurate vulnerability detection.

## Viewing the Dependency Graph

- **Dependencies**: **Insights** → **Dependency graph** → **Dependencies**
- **Dependabot alerts**: **Security** → **Dependabot alerts** (if enabled)

## References

- [About the dependency graph](https://docs.github.com/en/code-security/concepts/supply-chain-security/about-the-dependency-graph)
- [Supported package ecosystems](https://docs.github.com/en/code-security/supply-chain-security/understanding-your-software-supply-chain/dependency-graph-supported-package-ecosystems)
