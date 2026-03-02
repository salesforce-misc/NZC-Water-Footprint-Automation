# Dependency Graph

This document describes the project's dependency graph setup for [GitHub supply chain security](https://docs.github.com/en/code-security/concepts/supply-chain-security/about-the-dependency-graph).

## Supported Ecosystems

This repository uses the following package ecosystems supported by GitHub's dependency graph:

| Ecosystem | Manifest       | Lock File           | Purpose               |
| --------- | -------------- | ------------------- | --------------------- |
| **npm**   | `package.json` | `package-lock.json` | Formatting, git hooks |

## Direct Dependencies (npm)

All npm dependencies are **devDependencies** (development tooling only). The project contains only Apex, triggers, and metadata—no LWC or Aura—so ESLint and Jest tooling have been removed.

| Package                | Purpose                              |
| ---------------------- | ------------------------------------ |
| `@prettier/plugin-xml` | Prettier XML formatting for metadata |
| `husky`                | Git hooks                            |
| `lint-staged`          | Pre-commit staged file formatting    |
| `prettier`             | Code formatting                      |
| `prettier-plugin-apex` | Apex formatting                      |

## Enabling the Dependency Graph on GitHub

1. Go to **Settings** → **Code security and analysis**
2. Enable **Dependency graph**
3. (Optional) Enable **Dependabot alerts** and **Dependabot security updates**

Once enabled, GitHub will automatically parse `package.json` and `package-lock.json` on each push to the default branch. The lock file ensures transitive dependencies are included for accurate vulnerability detection.

## Viewing the Dependency Graph

- **Dependencies**: **Insights** → **Dependency graph** → **Dependencies**
- **Dependabot alerts**: **Security** → **Dependabot alerts** (if enabled)

## OSPO License Review

For OSPO submission, generate a license report for all transitive dependencies:

```bash
npx license-checker --json > licenses.json
node tools/generate-license-report.js
```

This produces `licenses-report.csv` for Google Sheets import. See [OSPO-LICENSE-REVIEW-EMAIL.md](OSPO-LICENSE-REVIEW-EMAIL.md) for the email draft to OSS Legal.

## References

- [About the dependency graph](https://docs.github.com/en/code-security/concepts/supply-chain-security/about-the-dependency-graph)
- [Supported package ecosystems](https://docs.github.com/en/code-security/supply-chain-security/understanding-your-software-supply-chain/dependency-graph-supported-package-ecosystems)
