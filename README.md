# 💧 Water Footprint Automation

> **A Salesforce Net Zero Cloud accelerator for water footprint automation and waste data loading, built with Apex Enterprise Patterns (fflib)**

[![Salesforce](https://img.shields.io/badge/Salesforce-00A1E0?style=for-the-badge&logo=salesforce&logoColor=white)](https://salesforce.com)
[![Net Zero Cloud](https://img.shields.io/badge/Net_Zero_Cloud-FFB000?style=for-the-badge&logo=salesforce&logoColor=white)](https://help.salesforce.com/s/articleView?id=sf.net_zero_cloud_intro.htm)
[![Apex](https://img.shields.io/badge/Apex-1798C1?style=for-the-badge&logo=salesforce&logoColor=white)](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode)

## 🚀 Quick Deploy

<div align="center">

[![Deploy to Salesforce](https://img.shields.io/badge/Deploy%20to%20Salesforce-00A1E0?style=for-the-badge&logo=salesforce&logoColor=white)](https://githubsfdeploy.herokuapp.com?owner=YOUR_GITHUB_ORG&repo=water-footprint-automation&ref=main)

**One-click deployment to your Salesforce org**

> **Note:** Replace `YOUR_GITHUB_ORG` with your GitHub username or organization. Alternatively, use the [Salesforce CLI deployment method](#-option-3-salesforce-cli-deployment) below.

</div>

---

## ✨ Features

### 💧 **Water Footprint Automation**

- **Automatic Footprint Linking**: On insert of StnryAssetWaterActvty records, finds or creates matching StnryAssetWaterFtprnt records
- **Schema-Aware**: Handles StartDate/StrtDt field variations across Net Zero Cloud orgs
- **Unit of Work**: All DML via fflib_SObjectUnitOfWork for bulkified, transactional operations

### 📊 **Bulk Data Loading**

- **GeneratedWaste Upsert**: Transform CSV and bulk upsert via Salesforce CLI with External ID
- **StnryAssetWaterActvty Load**: Transform water activity CSVs, resolve Facility → StnryAssetEnvrSrcId, fetch picklist values from org
- **Batch Processing**: Scripts support test runs (500 records) and full batch processing (10k per batch)

### 🏗️ **Enterprise Patterns**

- **Selector/Service Layering**: Encapsulated SOQL in Selectors, business logic in Services
- **fflib Integration**: Trimmed fflib subset (UnitOfWork, Selector, Application) — no mocks
- **Dependency Injection**: Application.cls factory for UnitOfWork and Selector resolution

---

## 🚀 Getting Started

### 📋 Prerequisites

Before you begin, ensure you have the following:

- ✅ **Salesforce Net Zero Cloud** licensed and configured
- ✅ **Git** installed on your local machine
- ✅ **Salesforce CLI** (latest version recommended)
- ✅ **Salesforce user** with deployment permissions
- ✅ **Active Salesforce org** (Sandbox or Developer Edition)
- ✅ **Python 3** (for data load transform scripts, if using bulk data load)

---

### 🔧 Installation

Choose your preferred deployment method:

#### 🎯 Option 1: One-Click GitHub Deploy _(Recommended)_

Click the **"Deploy to Salesforce"** button above for instant deployment to your org. Ensure you replace `YOUR_GITHUB_ORG` in the deploy URL with your GitHub username or organization.

#### 📦 Option 2: Workbench Deployment

For environments where GitHub access is restricted:

1. **Download** the pre-built deployment package:
   - Direct download: [Water-Footprint-Automation-Deploy.zip](./Water-Footprint-Automation-Deploy.zip)
   - Or download from the [GitHub Releases](https://github.com/YOUR_GITHUB_ORG/water-footprint-automation/releases) tab
2. **Navigate** to [Salesforce Workbench](https://workbench.developerforce.com/login.php)
3. **Login** to your target org
4. **Go to** Migration → Deploy
5. **Upload** the zip file and deploy

**Alternative Tools:** You can also deploy using [Salesforce Inspector](https://chrome.google.com/webstore/detail/salesforce-inspector/aodjmnfhjibkcdimpodiifdjnnncaafh) or the [Ant Migration Tool](https://developer.salesforce.com/docs/atlas.en-us.daas.meta/daas/forcemigrationtool_install.htm).

#### 🛠️ Option 3: Salesforce CLI Deployment

For developers who prefer command-line tools:

##### 3.1 Clone the Repository

```bash
git clone https://github.com/YOUR_GITHUB_ORG/water-footprint-automation.git
cd water-footprint-automation
```

##### 3.2 Authorize Your Org

```bash
# For sandbox/production orgs
sf org login web --alias MyOrg --instance-url https://test.salesforce.com

# For developer orgs
sf org login web --alias MyOrg
```

##### 3.3 Deploy the Metadata

```bash
# Deploy all components (Salesforce CLI v2)
sf project deploy start --source-dir force-app --target-org MyOrg

# Or using legacy sfdx command
sfdx project deploy start --source-dir force-app --target-org MyOrg
```

**Note:** This accelerator is compatible with CI/CD tools like Gearset, Copado, and Flosum.

---

#### ⚡ Post-Deployment Configuration

After deploying with any method above, complete these manual steps:

1. **Verify Net Zero Cloud Objects**
   - Ensure StnryAssetWaterActvty, StnryAssetWaterFtprnt, and StnryAssetEnvrSrc exist in your org
   - The trigger and service expect standard Net Zero Cloud schema

2. **External ID Fields (for Data Load)**
   - If using GeneratedWaste bulk load: Mark `External_Id__c` as External ID on GeneratedWaste (Setup → Object Manager → GeneratedWaste → Fields)
   - If using StnryAssetWaterActvty bulk load: Mark `External_Id__c` as External ID on StnryAssetWaterActvty

3. **Assign Permissions**
   - Grant users access to the custom classes and trigger as needed
   - Ensure profiles/permission sets include access to StnryAssetWaterActvty and StnryAssetWaterFtprnt

4. **Data Load (Optional)**
   - Follow the [Usage instructions](#-usage) below to run bulk data loads for GeneratedWaste or StnryAssetWaterActvty

---

## 🎯 Usage

### 💧 **Water Footprint Flow (Automatic)**

The StnryAssetWaterActvty trigger runs automatically on insert:

1. **Create** StnryAssetWaterActvty records (via UI, API, or bulk load)
2. **Trigger fires** after insert and delegates to `StnryAssetWaterActvtyService.linkOrCreateFootprints()`
3. **Service** finds or creates matching StnryAssetWaterFtprnt records and populates `StnryAssetWaterFtprntId` on activities
4. **No manual steps** required — footprint linking is fully automated

### 📊 **GeneratedWaste Bulk Data Load**

1. **Prepare** your CSV with waste data (see [scripts/README-data-load.md](scripts/README-data-load.md))
2. **Transform** the CSV: `python3 scripts/transform-waste-csv.py --csv "your-file.csv" --org MyOrg --output-dir scripts/results`
3. **Test run** (500 records): `sf data upsert bulk --sobject GeneratedWaste --file scripts/results/generated-waste-test.csv --external-id External_Id__c --target-org MyOrg --wait 5`
4. **Full run**: `./scripts/run-upsert.sh MyOrg full`

### 💧 **StnryAssetWaterActvty Bulk Data Load**

1. **Prepare** your water activity CSV
2. **Transform**: `python3 scripts/transform-water-csv.py --csv "your-water.csv" --org MyOrg --output-dir scripts/results`
3. **Test run** (500 records): `sf data upsert bulk --sobject StnryAssetWaterActvty --file scripts/results/water-activity-test.csv --external-id External_Id__c --target-org MyOrg --wait 5`
4. **Full run**: `./scripts/run-upsert-water.sh MyOrg full`

---

## 🏗️ Technical Architecture

This accelerator contains the following metadata:

- **1 Trigger** (`StnryAssetWaterActvtyTrigger`)
- **4 Custom Apex Classes** (`StnryAssetWaterActvtyService`, `StnryAssetWaterFtprntSelector`, `StnryAssetWaterSchema`, `Application`)
- **4 Test Classes** (`StnryAssetWaterActvtyServiceTest`, `StnryAssetWaterActvtyTriggerTest`, `StnryAssetWaterFtprntSelectorTest`, `StnryAssetWaterSchemaTest`)
- **fflib Framework** (trimmed subset: UnitOfWork, Selector, Application, QueryFactory, SObjects, etc.)
- **2 Python Scripts** (`transform-waste-csv.py`, `transform-water-csv.py`)
- **2 Shell Scripts** (`run-upsert.sh`, `run-upsert-water.sh`)

### Architecture Diagram

```mermaid
graph TB
    A[StnryAssetWaterActvtyTrigger] --> B[StnryAssetWaterActvtyService]
    B --> C[StnryAssetWaterFtprntSelector]
    B --> D[fflib_SObjectUnitOfWork]
    C --> E[StnryAssetWaterFtprnt]
    B --> F[StnryAssetWaterSchema]
    D --> G[StnryAssetWaterActvty]
    D --> E
```

### 🧩 **Key Components**

| Component                       | Description                                                                 |
| ------------------------------- | --------------------------------------------------------------------------- |
| `StnryAssetWaterActvtyTrigger`  | After-insert trigger; delegates to Service for footprint linking            |
| `StnryAssetWaterActvtyService`   | Orchestrates find-or-create footprint logic; uses Selector and UnitOfWork    |
| `StnryAssetWaterFtprntSelector`  | Encapsulates SOQL for StnryAssetWaterFtprnt; `selectByEnvrSrcIdsAndDateRange()` |
| `StnryAssetWaterSchema`         | Discovers date field API names (handles org schema variations)              |
| `Application`                   | DI factory for UnitOfWork and Selector resolution                            |

---

## 🤝 Contributing

We welcome contributions to improve Water Footprint Automation! See [CONTRIBUTING.md](CONTRIBUTING.md) for detailed guidelines. In short:

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/amazing-feature`)
3. **Commit** your changes (`git commit -m 'Add amazing feature'`)
4. **Push** to the branch (`git push origin feature/amazing-feature`)
5. **Open** a Pull Request

### 📝 **Development Guidelines**

- Follow [Salesforce coding standards](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/apex_classes_best_practices.htm)
- Adhere to Apex Enterprise Patterns in `.cursor/rules/Apex Rules.mdc` (Selector/Service layering, UnitOfWork)
- Include comprehensive test coverage (>75%)
- Update documentation for new features
- Test thoroughly in multiple org types

---

## 📄 License

This project is licensed under the **Apache License 2.0** - see the [LICENSE](LICENSE) file for details.

---

## 🐛 How to Report Bugs

Found a bug or have a feature request? Please report it via [GitHub Issues](https://github.com/YOUR_GITHUB_ORG/water-footprint-automation/issues).

When reporting bugs, please include:

- Steps to reproduce the issue
- Expected vs. actual behavior
- Salesforce org version and edition
- Screenshots or error messages (if applicable)

---

## 🆘 Support

- 📚 **Documentation**: See [REPOSITORY_SUMMARY.md](REPOSITORY_SUMMARY.md) for architecture details and [scripts/README-data-load.md](scripts/README-data-load.md) for data load instructions
- 🐛 **Issues**: Report bugs via [GitHub Issues](https://github.com/YOUR_GITHUB_ORG/water-footprint-automation/issues)
- 💬 **Discussions**: Join the conversation in [GitHub Discussions](https://github.com/YOUR_GITHUB_ORG/water-footprint-automation/discussions)
- 📧 **Contact**: Reach out to the maintainers for enterprise support

---

## ⚠️ Disclaimer

**This accelerator is open-source, not an official Salesforce product, and is community-supported.** Salesforce does not provide official support for this accelerator. Use at your own risk and test thoroughly in a sandbox environment before deploying to production.

---

<div align="center">

**Made with ❤️ for the Salesforce Community**

⭐ **Star this repo** if you find it helpful!

</div>
