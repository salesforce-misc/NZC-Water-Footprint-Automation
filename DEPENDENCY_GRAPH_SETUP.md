# 📊 Dependency Graph Setup Guide

> **Complete dependency tracking for the Water Footprint Automation Salesforce project**

Based on [GitHub's supported package ecosystems](https://docs.github.com/en/code-security/supply-chain-security/understanding-your-software-supply-chain/dependency-graph-supported-package-ecosystems#supported-package-ecosystems), this project has dependency graph support.

## 🎯 **Supported Ecosystems**

| **Ecosystem** | **Files**                           | **Dependencies Tracked**     | **Auto-Updates** |
| ------------- | ----------------------------------- | ---------------------------- | ---------------- |
| **📦 npm**    | `package.json`, `package-lock.json` | Prettier, Husky, lint-staged | ✅ Dependabot    |

---

## 📁 **Files**

### **📦 Node.js/JavaScript Ecosystem**

```
├── package.json       # Main npm package configuration
├── package-lock.json  # Lock file for exact versions
└── .prettierrc        # Code formatting configuration
```

**Key Dependencies:**

- `prettier` - Code formatting
- `prettier-plugin-apex` - Apex formatting
- `@prettier/plugin-xml` - XML formatting for metadata
- `husky` - Git hooks
- `lint-staged` - Pre-commit staged file formatting

---

## 🤖 **Dependabot Configuration**

Dependabot is configured to automatically:

### **📦 npm Updates (Weekly)**

- Updates JavaScript dependencies every Monday at 9 AM UTC
- Maximum 10 open PRs for npm dependencies
- Assigns PRs to repository maintainers

---

## 🚀 **Getting Started**

### **🔧 Local Development Setup**

1. **Install Node.js dependencies:**

   ```bash
   npm install
   ```

2. **Run quality checks:**
   ```bash
   npm run prettier   # Format code
   ```

### **📊 Viewing Dependency Graph**

1. Go to your GitHub repository
2. Click the **"Insights"** tab
3. Select **"Dependency graph"** from the sidebar
4. View npm dependencies

### **🔔 Security Alerts**

GitHub will automatically:

- ✅ **Scan dependencies** for known vulnerabilities
- ✅ **Create security alerts** for vulnerable packages
- ✅ **Suggest Dependabot PRs** to fix vulnerabilities

---

## 📋 **Maintenance Tasks**

### **Weekly (Automated)**

- ✅ Dependabot creates PRs for outdated dependencies

### **Monthly (Manual)**

- 📝 Review and merge Dependabot PRs
- 📝 Update major version dependencies manually

### **Quarterly (Manual)**

- 📝 Review npm dependencies with `npm audit`

---

## 🔗 **Additional Resources**

- **📚 [GitHub Dependency Graph Documentation](https://docs.github.com/en/code-security/supply-chain-security/understanding-your-software-supply-chain/dependency-graph-supported-package-ecosystems)**
- **🤖 [Dependabot Documentation](https://docs.github.com/en/code-security/dependabot)**
- **📄 [DEPENDENCIES.md](DEPENDENCIES.md)** - Project-specific dependency details
