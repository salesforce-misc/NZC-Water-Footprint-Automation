#!/usr/bin/env node
/**
 * OSPO License Report Generator
 *
 * Merges license-checker output with package-lock.json to produce a CSV
 * suitable for Google Sheets import and OSS Legal review.
 *
 * Usage:
 *   1. npx license-checker --json > licenses.json
 *   2. node tools/generate-license-report.js
 *
 * Output: licenses-report.csv
 */

const fs = require("fs");
const path = require("path");

const ROOT = path.resolve(__dirname, "..");
const LICENSES_JSON = path.join(ROOT, "licenses.json");
const PACKAGE_LOCK = path.join(ROOT, "package-lock.json");
const PACKAGE_JSON = path.join(ROOT, "package.json");
const OUTPUT_CSV = path.join(ROOT, "licenses-report.csv");

function escapeCsv(val) {
  if (val == null || val === "") return "";
  const s = String(val);
  if (s.includes(",") || s.includes('"') || s.includes("\n")) {
    return '"' + s.replace(/"/g, '""') + '"';
  }
  return s;
}

function buildLockMap(lock) {
  const map = {};
  const packages = lock.packages || {};
  const directDeps = new Set(
    Object.keys(
      Object.assign(
        {},
        lock.packages?.[""]?.dependencies || {},
        lock.packages?.[""]?.devDependencies || {}
      )
    )
  );

  for (const [pkgPath, pkg] of Object.entries(packages)) {
    if (pkgPath === "" || !pkg.version) continue;
    const parts = pkgPath.split(/\/node_modules\//);
    const name = parts[parts.length - 1];
    const packageId = `${name}@${pkg.version}`;
    map[packageId] = {
      resolved: pkg.resolved || "",
      optional: !!pkg.optional,
      direct:
        directDeps.has(name) ||
        directDeps.has(pkgPath.replace(/^node_modules\//, "").split("/")[0])
    };
  }

  // Handle duplicate package@version (e.g. string-width in different trees)
  return map;
}

function main() {
  if (!fs.existsSync(LICENSES_JSON)) {
    console.error("Run first: npx license-checker --json > licenses.json");
    process.exit(1);
  }

  const licenses = JSON.parse(fs.readFileSync(LICENSES_JSON, "utf8"));
  const lock = JSON.parse(fs.readFileSync(PACKAGE_LOCK, "utf8"));
  const pkg = JSON.parse(fs.readFileSync(PACKAGE_JSON, "utf8"));
  const directNames = new Set(
    Object.keys(
      Object.assign({}, pkg.devDependencies || {}, pkg.dependencies || {})
    )
  );

  const lockMap = buildLockMap(lock);

  const headers = [
    "Package name",
    "Version",
    "License (SPDX)",
    "Download URL",
    "License evidence",
    "Repository",
    "Dependency depth",
    "Build/Test/Runtime",
    "Required vs optional",
    "Redistribution"
  ];

  const rows = [];

  for (const [key, data] of Object.entries(licenses)) {
    if (key.startsWith("water-footprint-automation@")) continue;

    const lastAt = key.lastIndexOf("@");
    const name = lastAt >= 0 ? key.slice(0, lastAt) : key;
    const version = lastAt >= 0 ? key.slice(lastAt + 1) : "";

    const lockInfo = lockMap[key] || {};
    const isDirect =
      directNames.has(name) || directNames.has(key.split("@")[0]);
    const licenseFile = data.licenseFile
      ? path.relative(ROOT, data.licenseFile).replace(/\\/g, "/")
      : "";

    const isOptional =
      lockInfo.optional || /^@prettier-apex\/apex-ast-serializer-/.test(name);

    rows.push([
      name,
      version,
      data.licenses || "UNKNOWN",
      lockInfo.resolved ||
        `https://registry.npmjs.org/${name}/-/${name.split("/").pop()}-${version}.tgz`,
      licenseFile,
      data.repository || "",
      isDirect ? "Direct" : "Transitive",
      "Build-time",
      isOptional ? "Optional" : "Required",
      "No"
    ]);
  }

  rows.sort((a, b) => a[0].localeCompare(b[0]) || a[1].localeCompare(b[1]));

  const csvLines = [
    headers.map(escapeCsv).join(","),
    ...rows.map((r) => r.map(escapeCsv).join(","))
  ];

  fs.writeFileSync(OUTPUT_CSV, csvLines.join("\n"), "utf8");
  console.log(`Wrote ${OUTPUT_CSV} (${rows.length} packages)`);
}

main();
