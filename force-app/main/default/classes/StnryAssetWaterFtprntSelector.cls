/*
 * Copyright (c) 2025, Salesforce, Inc.
 * All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 * For full license text, see the LICENSE file in the repo root or https://opensource.org/licenses/Apache-2.0
 */
/**
 * Selector for StnryAssetWaterFtprnt (Stationary Asset Water Footprint).
 * Encapsulates all SOQL for the StnryAssetWaterFtprnt object.
 */
public inherited sharing class StnryAssetWaterFtprntSelector extends fflib_SObjectSelector {
    public Schema.SObjectType getSObjectType() {
        return Application.getSObjectType('StnryAssetWaterFtprnt');
    }

    public List<Schema.SObjectField> getSObjectFieldList() {
        Schema.SObjectType t = getSObjectType();
        Map<String, Schema.SObjectField> m = t.getDescribe().fields.getMap();
        String strtField = StnryAssetWaterSchema.getFtprntStartDateField();
        String endField = StnryAssetWaterSchema.getFtprntEndDateField();
        List<Schema.SObjectField> fields = new List<Schema.SObjectField>{
            m.get('Id'),
            m.get('StnryAssetEnvrSrcId')
        };
        if (strtField != null && m.containsKey(strtField)) {
            fields.add(m.get(strtField));
        }
        if (endField != null && m.containsKey(endField)) {
            fields.add(m.get(endField));
        }
        return fields;
    }

    /**
     * Selects footprints by environment source Ids where the footprint date range
     * overlaps with the given min/max dates.
     */
    public List<SObject> selectByEnvrSrcIdsAndDateRange(
        Set<Id> envrSrcIds,
        Date minStrtDt,
        Date maxEndDt
    ) {
        if (envrSrcIds == null || envrSrcIds.isEmpty()) {
            return new List<SObject>();
        }
        String strtField = StnryAssetWaterSchema.getFtprntStartDateField();
        String endField = StnryAssetWaterSchema.getFtprntEndDateField();
        if (strtField == null || endField == null) {
            return new List<SObject>();
        }
        String condition =
            'StnryAssetEnvrSrcId IN :envrSrcIds' +
            (minStrtDt != null ? ' AND ' + endField + ' >= :minStrtDt' : '') +
            (maxEndDt != null ? ' AND ' + strtField + ' <= :maxEndDt' : '');
        return Database.query(
            newQueryFactory().setCondition(condition).toSOQL()
        );
    }
}
