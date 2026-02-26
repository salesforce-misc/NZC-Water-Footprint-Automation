/*
 * Copyright (c) 2025, Salesforce, Inc.
 * All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 * For full license text, see the LICENSE file in the repo root or https://opensource.org/licenses/Apache-2.0
 */
/**
 * Service for StnryAssetWaterActvty footprint linking.
 * On insert, finds or creates a matching StnryAssetWaterFtprnt and populates StnryAssetWaterFtprntId.
 * Uses StnryAssetWaterSchema for date field discovery (handles StartDate/StrtDt variations).
 */
public with sharing class StnryAssetWaterActvtyService {
    private static final String FLD_ENVR_SRC_ID = 'StnryAssetEnvrSrcId';
    private static final String FLD_FTPRNT_ID = 'StnryAssetWaterFtprntId';

    private static Boolean isExecuting = false;

    private final fflib_ISObjectUnitOfWork unitOfWork;
    private final StnryAssetWaterFtprntSelector footprintSelector;

    public StnryAssetWaterActvtyService(
        fflib_ISObjectUnitOfWork uow,
        StnryAssetWaterFtprntSelector selector
    ) {
        this.unitOfWork = uow;
        this.footprintSelector = selector;
    }

    public static StnryAssetWaterActvtyService newInstance() {
        return new StnryAssetWaterActvtyService(
            Application.UnitOfWork.newInstance(),
            (StnryAssetWaterFtprntSelector) Application.Selector.newInstance(
                Application.getSObjectType('StnryAssetWaterFtprnt')
            )
        );
    }

    /**
     * Links each activity to an existing footprint or creates a new one.
     * Activity dates must fit within footprint dates.
     */
    public void linkOrCreateFootprints(List<SObject> newRecords) {
        if (newRecords == null || newRecords.isEmpty()) {
            return;
        }
        if (isExecuting) {
            return;
        }
        isExecuting = true;
        try {
            doLinkOrCreateFootprints(newRecords);
        } finally {
            isExecuting = false;
        }
    }

    private void doLinkOrCreateFootprints(List<SObject> activities) {
        String actvtyStrt = StnryAssetWaterSchema.getActvtyStartDateField();
        String actvtyEnd = StnryAssetWaterSchema.getActvtyEndDateField();
        String ftprntStrt = StnryAssetWaterSchema.getFtprntStartDateField();
        String ftprntEnd = StnryAssetWaterSchema.getFtprntEndDateField();
        if (actvtyStrt == null || actvtyEnd == null || ftprntStrt == null || ftprntEnd == null) {
            return;
        }
        Set<Id> envrSrcIds = new Set<Id>();
        Date minStrtDt = null;
        Date maxEndDt = null;
        for (SObject a : activities) {
            Id envrId = (Id) a.get(FLD_ENVR_SRC_ID);
            if (envrId == null) {
                continue;
            }
            envrSrcIds.add(envrId);
            Date st = (Date) a.get(actvtyStrt);
            Date ed = (Date) a.get(actvtyEnd);
            if (st != null) {
                minStrtDt = minStrtDt == null ? st : (st < minStrtDt ? st : minStrtDt);
            }
            if (ed != null) {
                maxEndDt = maxEndDt == null ? ed : (ed > maxEndDt ? ed : maxEndDt);
            }
        }
        if (envrSrcIds.isEmpty()) {
            return;
        }

        List<SObject> footprints = footprintSelector.selectByEnvrSrcIdsAndDateRange(
            envrSrcIds,
            minStrtDt,
            maxEndDt
        );
        Map<String, List<SObject>> envrIdToFootprints = indexFootprintsByEnvrSrcId(footprints);

        Map<Id, Id> activityIdToFootprintId = new Map<Id, Id>();
        List<SObject> toCreateFootprint = new List<SObject>();

        for (SObject a : activities) {
            Id envrId = (Id) a.get(FLD_ENVR_SRC_ID);
            if (envrId == null) {
                continue;
            }
            Date actStrt = (Date) a.get(actvtyStrt);
            Date actEnd = (Date) a.get(actvtyEnd);
            SObject match = findMatchingFootprint(
                envrIdToFootprints.get(envrId),
                envrId,
                actStrt,
                actEnd,
                ftprntStrt,
                ftprntEnd
            );
            if (match != null) {
                activityIdToFootprintId.put(a.Id, match.Id);
            } else {
                toCreateFootprint.add(a);
            }
        }

        Schema.SObjectType actvtyType = Application.getSObjectType('StnryAssetWaterActvty');
        Schema.SObjectType ftprntType = Application.getSObjectType('StnryAssetWaterFtprnt');

        if (!activityIdToFootprintId.isEmpty()) {
            fflib_ISObjectUnitOfWork uow1 = Application.UnitOfWork.newInstance();
            for (Id actId : activityIdToFootprintId.keySet()) {
                SObject toUpdate = actvtyType.newSObject();
                toUpdate.put('Id', actId);
                toUpdate.put(FLD_FTPRNT_ID, activityIdToFootprintId.get(actId));
                uow1.registerDirty(toUpdate);
            }
            uow1.commitWork();
        }

        if (toCreateFootprint.isEmpty()) {
            return;
        }

        String footprintStage = StnryAssetWaterSchema.getFtprntDefaultFootprintStage();
        if (footprintStage == null) {
            return;
        }

        Map<String, SObject> envrYearToFootprint = new Map<String, SObject>();
        Map<Id, String> activityIdToEnvrYearKey = new Map<Id, String>();
        for (SObject a : toCreateFootprint) {
            Id envrId = (Id) a.get(FLD_ENVR_SRC_ID);
            Date actStrt = (Date) a.get(actvtyStrt);
            Date actEnd = (Date) a.get(actvtyEnd);
            Integer year = actStrt != null
                ? actStrt.year()
                : (actEnd != null ? actEnd.year() : Date.today().year());
            String key = String.valueOf(envrId) + '_' + year;
            if (!envrYearToFootprint.containsKey(key)) {
                SObject fp = ftprntType.newSObject();
                fp.put('Name', 'Water Footprint ' + year);
                fp.put('FootprintStage', footprintStage);
                fp.put(FLD_ENVR_SRC_ID, envrId);
                fp.put(ftprntStrt, Date.newInstance(year, 1, 1));
                fp.put(ftprntEnd, Date.newInstance(year, 12, 31));
                envrYearToFootprint.put(key, fp);
            }
            activityIdToEnvrYearKey.put(a.Id, key);
        }

        fflib_ISObjectUnitOfWork uow2 = Application.UnitOfWork.newInstance();
        for (SObject fp : envrYearToFootprint.values()) {
            uow2.registerNew(fp);
        }
        uow2.commitWork();

        fflib_ISObjectUnitOfWork uow3 = Application.UnitOfWork.newInstance();
        for (SObject a : toCreateFootprint) {
            String key = activityIdToEnvrYearKey.get(a.Id);
            SObject fp = envrYearToFootprint.get(key);
            if (fp != null && fp.Id != null) {
                SObject toUpdate = actvtyType.newSObject();
                toUpdate.put('Id', a.Id);
                toUpdate.put(FLD_FTPRNT_ID, fp.Id);
                uow3.registerDirty(toUpdate);
            }
        }
        uow3.commitWork();
    }

    private Map<String, List<SObject>> indexFootprintsByEnvrSrcId(List<SObject> footprints) {
        Map<String, List<SObject>> result = new Map<String, List<SObject>>();
        for (SObject fp : footprints) {
            Id envrId = (Id) fp.get(FLD_ENVR_SRC_ID);
            if (envrId != null) {
                String key = String.valueOf(envrId);
                if (!result.containsKey(key)) {
                    result.put(key, new List<SObject>());
                }
                result.get(key).add(fp);
            }
        }
        return result;
    }

    private SObject findMatchingFootprint(
        List<SObject> candidates,
        Id envrSrcId,
        Date actStrtDt,
        Date actEndDt,
        String ftprntStrtField,
        String ftprntEndField
    ) {
        if (candidates == null || actStrtDt == null || actEndDt == null) {
            return null;
        }
        for (SObject fp : candidates) {
            Date fpStrt = (Date) fp.get(ftprntStrtField);
            Date fpEnd = (Date) fp.get(ftprntEndField);
            if (fpStrt != null && fpEnd != null &&
                actStrtDt >= fpStrt && actEndDt <= fpEnd) {
                return fp;
            }
        }
        return null;
    }
}
