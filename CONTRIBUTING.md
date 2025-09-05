# Contributing to Haramee

Thank you for your interest in contributing to Haramee! This document provides guidelines and information for contributors.

## 📋 Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Process](#development-process)
- [Coding Standards](#coding-standards)
- [Testing Guidelines](#testing-guidelines)
- [Submitting Changes](#submitting-changes)
- [Review Process](#review-process)

## 🤝 Code of Conduct

This project adheres to a code of conduct. By participating, you are expected to uphold this code:

- **Be respectful** and inclusive
- **Be collaborative** and constructive
- **Be patient** with newcomers
- **Focus on what's best** for the community

## 🚀 Getting Started

### Prerequisites

- Node.js (v18.0.0+)
- npm (v8.0.0+)
- Clarinet (v3.2.0+)
- Git

### Setup Development Environment

1. **Fork the repository**
   ```bash
   # Click "Fork" on GitHub, then clone your fork
   git clone https://github.com/your-username/haramee.git
   cd haramee
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Verify setup**
   ```bash
   npm run check
   npm test
   ```

4. **Create a branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

## 🔄 Development Process

### Workflow

1. **Create an issue** (for bugs/features)
2. **Fork and clone** the repository
3. **Create a branch** from `main`
4. **Make your changes**
5. **Add tests** for new functionality
6. **Ensure all tests pass**
7. **Submit a pull request**

### Branch Naming

Use descriptive branch names:
- `feature/add-new-contract`
- `fix/counter-overflow-bug`
- `docs/update-readme`
- `test/improve-coverage`

### Commit Messages

Follow [Conventional Commits](https://conventionalcommits.org/):

```
type(scope): description

feat(counter): add multiplication function
fix(tests): resolve timing issue in async tests
docs(readme): update installation instructions
test(counter): add edge case tests
refactor(contracts): improve error handling
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation
- `test`: Tests
- `refactor`: Code refactoring
- `style`: Code style changes
- `chore`: Maintenance tasks

## 📝 Coding Standards

### Clarity Contracts

- **Use descriptive names** for functions and variables
- **Add comprehensive comments** explaining complex logic
- **Follow error handling patterns** with proper error codes
- **Implement input validation** for all public functions
- **Use constants** for error codes and magic numbers

```clarity
;; Good
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_AMOUNT (err u101))

(define-public (add-amount (amount uint))
  (begin
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    ;; ... rest of function
  )
)

;; Bad
(define-public (add-amount (amount uint))
  (begin
    (asserts! (> amount u0) (err u101))
    ;; ... rest of function
  )
)
```

### TypeScript Tests

- **Use descriptive test names**
- **Group related tests** with `describe` blocks
- **Test both success and failure cases**
- **Use proper assertions** with Clarinet SDK matchers

```typescript
// Good
describe("Counter Contract - Add Function", () => {
  it("should add specified amount to counter", () => {
    const result = simnet.callPublicFn("counter", "add", [Cl.uint(5)], deployer);
    expect(result.result).toBeOk(Cl.uint(5));
  });

  it("should fail when adding zero", () => {
    const result = simnet.callPublicFn("counter", "add", [Cl.uint(0)], deployer);
    expect(result.result).toBeErr(Cl.uint(101));
  });
});
```

### Code Formatting

- **Use Prettier** for automatic formatting
- **Use ESLint** for code quality
- **Follow TypeScript best practices**

```bash
# Format code
npm run format

# Lint code
npm run lint
```

## 🧪 Testing Guidelines

### Test Requirements

- **All new features** must include tests
- **Bug fixes** should include regression tests
- **Tests must pass** before submitting PR
- **Aim for high coverage** of new code

### Test Structure

```typescript
describe("Contract Name - Function Group", () => {
  describe("Specific Function", () => {
    it("should handle normal case", () => {
      // Test implementation
    });

    it("should handle edge case", () => {
      // Test implementation
    });

    it("should fail with invalid input", () => {
      // Test implementation
    });
  });
});
```

### Running Tests

```bash
# Run all tests
npm test

# Run specific test file
npx vitest run tests/counter.test.ts

# Run tests in watch mode
npm run test:watch

# Generate coverage report
npm run test:report
```

## 📤 Submitting Changes

### Pull Request Process

1. **Ensure your branch is up to date**
   ```bash
   git checkout main
   git pull upstream main
   git checkout your-branch
   git rebase main
   ```

2. **Run all checks**
   ```bash
   npm run check
   npm test
   npm run lint
   ```

3. **Create pull request**
   - Use descriptive title
   - Reference related issues
   - Provide clear description
   - Include testing information

### Pull Request Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Test improvement

## Testing
- [ ] Tests pass locally
- [ ] New tests added for new functionality
- [ ] Manual testing completed

## Checklist
- [ ] Code follows project style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] No breaking changes (or clearly documented)
```

## 🔍 Review Process

### What We Look For

- **Code quality** and readability
- **Test coverage** and quality
- **Documentation** updates
- **Security** considerations
- **Performance** implications

### Review Timeline

- **Initial review**: Within 2-3 days
- **Follow-up reviews**: Within 1-2 days
- **Merge**: After approval and CI passes

### Addressing Feedback

- **Be responsive** to review comments
- **Ask questions** if feedback is unclear
- **Make requested changes** promptly
- **Update tests** as needed

## 🎯 Contribution Ideas

### Good First Issues

- Documentation improvements
- Test coverage improvements
- Code formatting fixes
- Simple bug fixes

### Advanced Contributions

- New contract features
- Performance optimizations
- Security enhancements
- Integration improvements

## 📞 Getting Help

- **GitHub Issues**: For bugs and feature requests
- **GitHub Discussions**: For questions and ideas
- **Discord**: [Stacks Community](https://discord.gg/stacks)
- **Documentation**: [Clarity Docs](https://docs.stacks.co/clarity/)

## 🙏 Recognition

Contributors will be:
- **Listed** in the README
- **Credited** in release notes
- **Invited** to join the maintainer team (for significant contributions)

Thank you for contributing to Haramee! 🚀
