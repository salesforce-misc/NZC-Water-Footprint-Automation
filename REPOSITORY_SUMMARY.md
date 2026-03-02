# Repository Summary

LLM-optimized overview of the Water Footprint Automation project structure, architecture, and components.

## Technology Stack

- **Platform**: Salesforce (Net Zero Cloud / Sustainability Cloud)
- **Patterns**: Apex Enterprise Patterns (fflib) — Selector, Service, Unit of Work
- **Objects**: Net Zero Cloud objects (StnryAssetWaterActvty, StnryAssetWaterFtprnt, StnryAssetEnvrSrc)

## Architecture

### StnryAssetWater (Stationary Asset Water) Flow

1. **Trigger**: `StnryAssetWaterActvtyTrigger` (after insert)
   - Delegates to `StnryAssetWaterActvtyService.linkOrCreateFootprints()`

2. **Service**: `StnryAssetWaterActvtyService`
   - On insert of StnryAssetWaterActvty records, finds or creates matching StnryAssetWaterFtprnt records
   - Populates `StnryAssetWaterFtprntId` on activities
   - Uses `StnryAssetWaterFtprntSelector` for footprint queries
   - Uses `fflib_SObjectUnitOfWork` for DML

3. **Selector**: `StnryAssetWaterFtprntSelector`
   - Encapsulates SOQL for StnryAssetWaterFtprnt
   - Key method: `selectByEnvrSrcIdsAndDateRange()` for footprint lookups

4. **Schema**: `StnryAssetWaterSchema`
   - Discovers date field API names (handles StartDate/StrtDt variations across orgs)

5. **Application**: `Application.cls`
   - DI factory: `Application.UnitOfWork`, `Application.Selector`
   - Registers `StnryAssetWaterFtprntSelector` for StnryAssetWaterFtprnt
   - Registers UnitOfWork for StnryAssetWaterActvty and StnryAssetWaterFtprnt

### fflib Classes Included

This project uses a **trimmed** fflib subset — only classes required for the StnryAssetWater use case:

| Category       | Classes                                                                                                                                                                                                                                         |
| -------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Core**       | fflib_Application, fflib_SObjectUnitOfWork, fflib_SObjectSelector, fflib_QueryFactory                                                                                                                                                           |
| **Interfaces** | fflib_ISObjectUnitOfWork, fflib_ISelectorFactory, fflib_IUnitOfWorkFactory, fflib_IServiceFactory, fflib_ISObjectSelector, fflib_IDomain, fflib_IDomainFactory, fflib_IDomainConstructor, fflib_ISObjectDomain, fflib_IObjects, fflib_ISObjects |
| **Supporting** | fflib_SObjectDescribe, fflib_SecurityUtils, fflib_StringBuilder, fflib_SObjectDomain, fflib_SObjects, fflib_Objects                                                                                                                             |

**Not included**: fflib_ApexMocks and related mock classes (fflib_Match, fflib_System, fflib_Answer, etc.) — removed as unused for this use case.

## Directory Structure

```
force-app/main/default/
├── classes/
│   ├── Application.cls              # DI factory
│   ├── StnryAssetWaterActvtyService.cls
│   ├── StnryAssetWaterActvtyServiceTest.cls
│   ├── StnryAssetWaterActvtyTriggerTest.cls
│   ├── StnryAssetWaterFtprntSelector.cls
│   ├── StnryAssetWaterFtprntSelectorTest.cls
│   ├── StnryAssetWaterSchema.cls
│   ├── StnryAssetWaterSchemaTest.cls
│   └── fflib_*.cls                  # Trimmed fflib framework
├── triggers/
│   └── StnryAssetWaterActvtyTrigger.trigger
└── labels/
    └── fflib-Apex-Common-CustomLabels.labels-meta.xml
```

## Key Objects

- **StnryAssetWaterActvty**: Water activity records (Net Zero Cloud)
- **StnryAssetWaterFtprnt**: Water footprint records (Net Zero Cloud)
- **StnryAssetEnvrSrc**: Environment source / facility (Net Zero Cloud)

**Bulk data scripts:** CSV transform scripts for waste and water are in `scripts/`. See [scripts/README.md](scripts/README.md) for usage and examples. The unified `transform-csv.py` supports both types via `--type waste|water`; `transform-waste-csv.py` and `transform-water-csv.py` are backward-compatible wrappers.

## Development

- Follow Apex Rules in `.cursor/rules/Apex Rules.mdc` for Selector/Service layering, UnitOfWork, and testing.
- No fflib_ApexMocks in this project; tests use integration-style or direct instantiation.
