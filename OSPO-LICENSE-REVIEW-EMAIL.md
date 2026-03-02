# OSPO License Review – Email Draft

**To:** Denise Lo (OSS Legal)  
**Subject:** OSPO License Review – Water Footprint Automation (npm dependencies)

---

## Email Body

Hi Denise,

I am submitting the license status of npm dependencies for the following project for OSPO review.

### Project summary

Water Footprint Automation is an open-source Salesforce Net Zero Cloud accelerator that automatically links water activity records (StnryAssetWaterActvty) to water footprint records (StnryAssetWaterFtprnt). It is used by customers who deploy the Apex and metadata to their Salesforce orgs via GitHub Deploy, Salesforce CLI, or CI/CD tools (e.g., Gearset, Copado, Flosum). The project is licensed under Apache-2.0.

### npm dependencies

The project uses npm only for development tooling (Prettier, husky, lint-staged). All 81 packages (5 direct, 76 transitive) are devDependencies. They are used at build-time for code formatting and pre-commit hooks. No npm packages are redistributed with the project's build artifacts (Salesforce metadata).

### License types found

| SPDX Identifier | Count |
| --------------- | ----- |
| MIT             | ~65   |
| BSD-3-Clause    | 7     |
| Apache-2.0      | 3     |
| ISC             | 2     |
| 0BSD            | 1     |

### Redistribution

No. The project does not redistribute any npm dependencies. Deployment artifacts consist only of Salesforce metadata (Apex classes, triggers, XML). npm packages remain in `node_modules` and are not included in the deployment package.

### Spreadsheet

[Link to your Google spreadsheet – upload `licenses-report.csv` to Google Sheets and paste the link here]

---

Best regards,  
[Your name]

---

## Before sending

1. Run `npx license-checker --json > licenses.json` and `node tools/generate-license-report.js` to regenerate the report.
2. Create a Google spreadsheet and import `licenses-report.csv` (File → Import → Upload → Select the CSV).
3. Replace the placeholder with the actual spreadsheet link.
4. Ensure VP Approval and OSPO Approval via [OSS Request Portal](https://oss-request2.sfdc.sh/) per OSPO Compliance rules.
