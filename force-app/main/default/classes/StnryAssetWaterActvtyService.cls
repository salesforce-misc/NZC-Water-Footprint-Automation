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

    /**
     * Constructs the service with UnitOfWork and Selector.
     * @param uow Unit of Work for DML.
     * @param selector Selector for StnryAssetWaterFtprnt queries.
     */
    public StnryAssetWaterActvtyService(
        fflib_ISObjectUnitOfWork uow,
        StnryAssetWaterFtprntSelector selector
    ) {
        this.unitOfWork = uow;
        this.footprintSelector = selector;
    }

    /**
     * Returns a new service instance with default UnitOfWork and Selector.
     * @return StnryAssetWaterActvtyService instance.
     */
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
     * @param newRecords List of StnryAssetWaterActvty records (after insert).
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
        EnvrDateRange range = collectEnvrSrcIdsAndDateRange(activities, actvtyStrt, actvtyEnd);
        if (range == null || range.envrSrcIds.isEmpty()) {
            return;
        }

        List<SObject> footprints = footprintSelector.selectByEnvrSrcIdsAndDateRange(
            range.envrSrcIds,
            range.minStrtDt,
            range.maxEndDt
        );
        Map<String, List<SObject>> envrIdToFootprints = indexFootprintsByEnvrSrcId(footprints);

        Map<Id, Id> activityIdToFootprintId = new Map<Id, Id>();
        List<SObject> toCreateFootprint = new List<SObject>();
        FootprintMatchContext matchCtx = new FootprintMatchContext(ftprntStrt, ftprntEnd);

        for (SObject a : activities) {
            Id envrId = (Id) a.get(FLD_ENVR_SRC_ID);
            if (envrId == null) {
                continue;
            }
            Date actStrt = (Date) a.get(actvtyStrt);
            Date actEnd = (Date) a.get(actvtyEnd);
            SObject match = findMatchingFootprint(
                envrIdToFootprints.get(envrId),
                matchCtx.withDates(actStrt, actEnd)
            );
            if (match != null) {
                activityIdToFootprintId.put(a.Id, match.Id);
            } else {
                toCreateFootprint.add(a);
            }
        }

        updateActivitiesWithFootprintIds(activityIdToFootprintId);
        if (!toCreateFootprint.isEmpty()) {
            DateFieldNames fieldNames = new DateFieldNames(actvtyStrt, actvtyEnd, ftprntStrt, ftprntEnd);
            createFootprintsAndLinkActivities(toCreateFootprint, fieldNames);
        }
    }

    private EnvrDateRange collectEnvrSrcIdsAndDateRange(
        List<SObject> activities,
        String actvtyStrt,
        String actvtyEnd
    ) {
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
        EnvrDateRange r = new EnvrDateRange();
        r.envrSrcIds = envrSrcIds;
        r.minStrtDt = minStrtDt;
        r.maxEndDt = maxEndDt;
        return r;
    }

    private void updateActivitiesWithFootprintIds(Map<Id, Id> activityIdToFootprintId) {
        if (activityIdToFootprintId.isEmpty()) {
            return;
        }
        Schema.SObjectType actvtyType = Application.getSObjectType('StnryAssetWaterActvty');
        fflib_ISObjectUnitOfWork uow = Application.UnitOfWork.newInstance();
        for (Id actId : activityIdToFootprintId.keySet()) {
            SObject toUpdate = actvtyType.newSObject();
            toUpdate.put('Id', actId);
            toUpdate.put(FLD_FTPRNT_ID, activityIdToFootprintId.get(actId));
            uow.registerDirty(toUpdate);
        }
        uow.commitWork();
    }

    private void createFootprintsAndLinkActivities(
        List<SObject> toCreateFootprint,
        DateFieldNames fieldNames
    ) {
        String footprintStage = StnryAssetWaterSchema.getFtprntDefaultFootprintStage();
        if (footprintStage == null) {
            return;
        }
        Schema.SObjectType actvtyType = Application.getSObjectType('StnryAssetWaterActvty');
        Schema.SObjectType ftprntType = Application.getSObjectType('StnryAssetWaterFtprnt');

        Map<String, SObject> envrYearToFootprint = new Map<String, SObject>();
        Map<Id, String> activityIdToEnvrYearKey = new Map<Id, String>();
        for (SObject a : toCreateFootprint) {
            Id envrId = (Id) a.get(FLD_ENVR_SRC_ID);
            Date actStrt = (Date) a.get(fieldNames.actvtyStrt);
            Date actEnd = (Date) a.get(fieldNames.actvtyEnd);
            Integer year = actStrt != null
                ? actStrt.year()
                : (actEnd != null ? actEnd.year() : Date.today().year());
            String key = String.valueOf(envrId) + '_' + year;
            if (!envrYearToFootprint.containsKey(key)) {
                SObject fp = ftprntType.newSObject();
                fp.put('Name', 'Water Footprint ' + year);
                fp.put('FootprintStage', footprintStage);
                fp.put(FLD_ENVR_SRC_ID, envrId);
                fp.put(fieldNames.ftprntStrt, Date.newInstance(year, 1, 1));
                fp.put(fieldNames.ftprntEnd, Date.newInstance(year, 12, 31));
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
        FootprintMatchContext ctx
    ) {
        if (candidates == null || ctx == null || ctx.actStrt == null || ctx.actEnd == null) {
            return null;
        }
        for (SObject fp : candidates) {
            Date fpStrt = (Date) fp.get(ctx.strtField);
            Date fpEnd = (Date) fp.get(ctx.endField);
            if (fpStrt != null && fpEnd != null &&
                ctx.actStrt >= fpStrt && ctx.actEnd <= fpEnd) {
                return fp;
            }
        }
        return null;
    }

    private class EnvrDateRange {
        Set<Id> envrSrcIds;
        Date minStrtDt;
        Date maxEndDt;
    }

    private class DateFieldNames {
        String actvtyStrt;
        String actvtyEnd;
        String ftprntStrt;
        String ftprntEnd;
        DateFieldNames(String actvtyStrt, String actvtyEnd, String ftprntStrt, String ftprntEnd) {
            this.actvtyStrt = actvtyStrt;
            this.actvtyEnd = actvtyEnd;
            this.ftprntStrt = ftprntStrt;
            this.ftprntEnd = ftprntEnd;
        }
    }

    private class FootprintMatchContext {
        Date actStrt;
        Date actEnd;
        String strtField;
        String endField;
        FootprintMatchContext(String strtField, String endField) {
            this.strtField = strtField;
            this.endField = endField;
        }
        FootprintMatchContext withDates(Date actStrt, Date actEnd) {
            FootprintMatchContext c = new FootprintMatchContext(strtField, endField);
            c.actStrt = actStrt;
            c.actEnd = actEnd;
            return c;
        }
    }
}
