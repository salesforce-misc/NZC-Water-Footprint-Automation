# Contributing to Water Footprint Automation

Thank you for your interest in contributing! This document explains how to contribute, report bugs, and the rules of engagement.

## How to Contribute

### Reporting Bugs

If you find a bug, please report it via [GitHub Issues](https://github.com/YOUR_GITHUB_ORG/water-footprint-automation/issues).

When reporting bugs, include:

- **Steps to reproduce** the issue
- **Expected vs. actual behavior**
- **Salesforce org version and edition**
- **Screenshots or error messages** (if applicable)

### Suggesting Features

Feature requests are welcome! Open an issue with the `enhancement` label and describe:

- The problem or use case you're trying to solve
- Your proposed solution
- Any alternatives you've considered

### Submitting Code Changes

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/your-feature-name`)
3. **Make** your changes following our [Development Guidelines](#development-guidelines)
4. **Commit** with clear messages (`git commit -m 'Add feature: description'`)
5. **Push** to your fork (`git push origin feature/your-feature-name`)
6. **Open** a Pull Request against the `main` branch

### Pull Request Process

- Ensure all tests pass
- Update documentation for new features
- Follow the [Development Guidelines](#development-guidelines)
- Maintainers will review and may request changes

## Development Guidelines

### Code Standards

- Follow [Salesforce Apex coding standards](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/apex_classes_best_practices.htm)
- Adhere to Apex Enterprise Patterns in `.cursor/rules/Apex Rules.mdc`:
  - Selector/Service layering
  - Unit of Work for all DML
  - No SOQL/DML in loops
- Include comprehensive test coverage (>75% preferred, 75% minimum)
- Add copyright headers to new source files (see existing files for format)

### Testing

- Run tests before submitting: `sf apex run test --code-coverage --result-format human --wait 10`
- Test in a sandbox before production deployment
- Include unit tests for new Apex classes

### Documentation

- Update README.md for user-facing changes
- Update REPOSITORY_SUMMARY.md for architecture changes
- Add inline comments for non-obvious logic

## Rules of Engagement

- Be respectful and constructive in all communications
- Focus on the code and ideas, not the person
- Maintainers reserve the right to close issues or PRs that don't align with project goals
- By contributing, you agree that your contributions will be licensed under the Apache License 2.0

## Questions?

- Open a [GitHub Discussion](https://github.com/YOUR_GITHUB_ORG/water-footprint-automation/discussions) for questions
- Check existing issues and discussions before creating new ones

Thank you for contributing!
