# Haramee 🚀

A comprehensive Clarity smart contract project demonstrating best practices for Stacks blockchain development.

[![Clarinet](https://img.shields.io/badge/Clarinet-3.2.0-blue)](https://github.com/hirosystems/clarinet)
[![Clarity](https://img.shields.io/badge/Clarity-2.0-orange)](https://clarity-lang.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Tests](https://img.shields.io/badge/Tests-Passing-brightgreen)](tests/)

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Usage](#usage)
- [Smart Contracts](#smart-contracts)
- [Testing](#testing)
- [Deployment](#deployment)
- [Development](#development)
- [Contributing](#contributing)
- [License](#license)

## 🎯 Overview

Haramee is a well-structured Clarity smart contract project that serves as a reference implementation for Stacks blockchain development. It includes a comprehensive counter contract with advanced features, extensive testing, and proper development tooling.

### Key Highlights

- ✅ **Modern Clarinet Setup** - Uses Clarinet 3.2.0 with latest best practices
- ✅ **Comprehensive Testing** - Full test coverage with Vitest and Clarinet SDK
- ✅ **Security First** - Implements check-checker validation and security best practices
- ✅ **Developer Experience** - Complete tooling setup with linting, formatting, and automation
- ✅ **Documentation** - Extensive documentation and examples

## ✨ Features

### Smart Contract Features
- **Counter Operations**: Increment, decrement, add custom amounts
- **Access Control**: Owner-only functions with proper authorization
- **Input Validation**: Comprehensive input validation and error handling
- **Ownership Transfer**: Secure ownership transfer mechanism
- **Security Checks**: Passes all Clarinet check-checker validations

### Development Features
- **Modern Testing**: Vitest with Clarinet SDK integration
- **Code Quality**: ESLint and Prettier configuration
- **Automation**: NPM scripts for common development tasks
- **CI/CD Ready**: GitHub Actions compatible structure
- **Documentation**: Comprehensive API documentation

## 📁 Project Structure

```
haramee/
├── contracts/              # Smart contracts
│   └── counter.clar        # Main counter contract
├── tests/                  # Test files
│   └── counter.test.ts     # Counter contract tests
├── settings/               # Network configurations
│   ├── Devnet.toml        # Development network settings
│   ├── Mainnet.toml       # Mainnet settings (gitignored)
│   └── Testnet.toml       # Testnet settings (gitignored)
├── deployments/           # Deployment configurations
│   └── devnet.devnet-plan.yaml
├── docs/                  # Documentation
├── scripts/               # Utility scripts
├── examples/              # Usage examples
├── .vscode/               # VS Code configuration
├── Clarinet.toml          # Clarinet project configuration
├── package.json           # Node.js dependencies and scripts
├── tsconfig.json          # TypeScript configuration
├── vitest.config.js       # Vitest test configuration
├── .eslintrc.json         # ESLint configuration
├── .prettierrc            # Prettier configuration
├── .gitignore             # Git ignore rules
├── .gitattributes         # Git attributes
└── README.md              # This file
```

## 🔧 Prerequisites

Before you begin, ensure you have the following installed:

- **Node.js** (v18.0.0 or higher)
- **npm** (v8.0.0 or higher)
- **Clarinet** (v3.2.0 or higher)
- **Git**

### Installing Clarinet

```bash
# macOS (using Homebrew)
brew install clarinet

# Linux/macOS (using curl)
curl -L https://github.com/hirosystems/clarinet/releases/latest/download/clarinet-linux-x64.tar.gz | tar xz
sudo mv clarinet /usr/local/bin

# Windows (using Chocolatey)
choco install clarinet

# Verify installation
clarinet --version
```

## 🚀 Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/Mooh487/haramee.git
   cd haramee
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Verify setup**
   ```bash
   npm run check
   ```

## 💻 Usage

### Quick Start

1. **Check contracts**
   ```bash
   npm run check
   ```

2. **Run tests**
   ```bash
   npm test
   ```

3. **Start development environment**
   ```bash
   npm run devnet
   ```

4. **Open Clarinet console**
   ```bash
   npm run console
   ```

### Available Scripts

| Script | Description |
|--------|-------------|
| `npm test` | Run all tests |
| `npm run test:report` | Run tests with coverage and cost reports |
| `npm run test:watch` | Run tests in watch mode |
| `npm run check` | Validate contracts with Clarinet |
| `npm run console` | Open Clarinet console |
| `npm run devnet` | Start local devnet |
| `npm run deploy:devnet` | Deploy to devnet |
| `npm run lint` | Lint TypeScript files |
| `npm run format` | Format code with Prettier |
| `npm run clean` | Clean build artifacts |

## 📜 Smart Contracts

### Counter Contract

The main contract (`contracts/counter.clar`) implements a feature-rich counter with the following functionality:

#### Public Functions

- `increment()` - Increment counter by 1
- `decrement()` - Decrement counter by 1 (if > 0)
- `add(amount)` - Add specific amount to counter
- `reset()` - Reset counter to 0 (owner only)
- `set-counter(value)` - Set counter to specific value (owner only)
- `transfer-ownership(new-owner)` - Transfer contract ownership (owner only)

#### Read-Only Functions

- `get-counter()` - Get current counter value
- `get-owner()` - Get contract owner

#### Error Codes

- `u100` - ERR_UNAUTHORIZED: Caller is not authorized
- `u101` - ERR_INVALID_AMOUNT: Invalid amount provided
- `u102` - ERR_COUNTER_AT_ZERO: Cannot decrement when counter is zero

### Usage Examples

```clarity
;; Increment the counter
(contract-call? .counter increment)

;; Add 5 to the counter
(contract-call? .counter add u5)

;; Get current value
(contract-call? .counter get-counter)

;; Reset counter (owner only)
(contract-call? .counter reset)
```

## 🧪 Testing

The project includes comprehensive tests using Vitest and the Clarinet SDK.

### Test Structure

- **Unit Tests**: Individual function testing
- **Integration Tests**: Contract interaction testing
- **Security Tests**: Access control and validation testing
- **Edge Cases**: Boundary condition testing

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Run tests in watch mode (auto-rerun on changes)
npm run test:watch

# Run specific test file
npx vitest run tests/counter.test.ts
```

### Test Coverage

The test suite covers:
- ✅ Initial contract state
- ✅ All public functions
- ✅ Access control mechanisms
- ✅ Error conditions
- ✅ Edge cases and boundary conditions
- ✅ Ownership transfer scenarios

### Example Test

```typescript
import { describe, it, expect } from "vitest";
import { Cl } from "@stacks/transactions";

describe("Counter Contract", () => {
  it("should increment counter", () => {
    const result = simnet.callPublicFn("counter", "increment", [], deployer);
    expect(result.result).toBeOk(Cl.uint(1));
  });
});
```

## 🚀 Deployment

### Local Development (Devnet)

1. **Start devnet**
   ```bash
   npm run devnet
   ```

2. **Deploy contracts**
   ```bash
   npm run deploy:devnet
   ```

3. **Interact with contracts**
   ```bash
   npm run console
   ```

### Testnet Deployment

1. **Configure testnet settings**
   ```bash
   # Edit settings/Testnet.toml with your testnet configuration
   ```

2. **Deploy to testnet**
   ```bash
   clarinet deployments apply -p deployments/testnet.testnet-plan.yaml
   ```

### Mainnet Deployment

1. **Configure mainnet settings**
   ```bash
   # Edit settings/Mainnet.toml with your mainnet configuration
   ```

2. **Deploy to mainnet**
   ```bash
   clarinet deployments apply -p deployments/mainnet.mainnet-plan.yaml
   ```

⚠️ **Warning**: Always test thoroughly on testnet before mainnet deployment!

## 🛠️ Development

### Development Workflow

1. **Make changes** to contracts or tests
2. **Run checks** with `npm run check`
3. **Run tests** with `npm test`
4. **Format code** with `npm run format`
5. **Lint code** with `npm run lint`
6. **Commit changes** following conventional commits

### Code Quality

The project enforces code quality through:

- **ESLint**: TypeScript linting
- **Prettier**: Code formatting
- **Clarinet Check**: Contract validation
- **Vitest**: Comprehensive testing
- **Git Hooks**: Pre-commit validation (optional)

### Adding New Contracts

1. **Create contract file** in `contracts/`
2. **Add to Clarinet.toml**
   ```toml
   [contracts.your-contract]
   path = "contracts/your-contract.clar"
   ```
3. **Write tests** in `tests/`
4. **Update deployment plans** in `deployments/`
5. **Document** in `docs/`

### VS Code Integration

The project includes VS Code configuration for:
- **Tasks**: Quick access to common commands
- **Settings**: Consistent formatting and line endings
- **Extensions**: Recommended extensions for Clarity development

## 🤝 Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for details.

### Quick Contribution Guide

1. **Fork** the repository
2. **Create** a feature branch
3. **Make** your changes
4. **Add** tests for new functionality
5. **Ensure** all tests pass
6. **Submit** a pull request

### Development Setup

```bash
# Fork and clone the repo
git clone https://github.com/Mooh487/haramee.git
cd haramee

# Install dependencies
npm install

# Create a feature branch
git checkout -b feature/your-feature-name

# Make your changes and test
npm test
npm run check

# Commit and push
git commit -m "feat: add your feature"
git push origin feature/your-feature-name
```

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Hiro Systems** for Clarinet and the Stacks ecosystem
- **Stacks Foundation** for the Stacks blockchain
- **Clarity Language** team for the smart contract language
- **Community Contributors** for feedback and improvements

## 📞 Support

- **Documentation**: [Clarity Documentation](https://docs.stacks.co/clarity/)
- **Community**: [Stacks Discord](https://discord.gg/stacks)
- **Issues**: [GitHub Issues](https://github.com/Mooh487/haramee/issues)
- **Discussions**: [GitHub Discussions](https://github.com/Mooh487/haramee/discussions)

---

**Built with ❤️ for the Stacks ecosystem**
