/*
 * Copyright (c) 2025, Salesforce, Inc.
 * All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 * For full license text, see the LICENSE file in the repo root or https://opensource.org/licenses/Apache-2.0
 */
/**
 * Schema discovery for StnryAssetWaterActvty and StnryAssetWaterFtprnt.
 * Resolves actual date field API names at runtime (handles StartDate/StrtDt variations).
 */
public inherited sharing class StnryAssetWaterSchema {
    private static final List<String> START_CANDIDATES = new List<String>{
        'StartDate', 'StrtDt', 'Start_Date__c', 'StartDt'
    };
    private static final List<String> END_CANDIDATES = new List<String>{
        'EndDate', 'EndDt', 'End_Date__c'
    };

    private static Map<String, String> actvtyFieldCache;
    private static Map<String, String> ftprntFieldCache;
    private static String ftprntStageCache;

    /**
     * Returns the start date field API name for StnryAssetWaterActvty.
     */
    public static String getActvtyStartDateField() {
        if (actvtyFieldCache == null) {
            actvtyFieldCache = discoverDateFields('StnryAssetWaterActvty');
        }
        return actvtyFieldCache.get('start');
    }

    /**
     * Returns the end date field API name for StnryAssetWaterActvty.
     */
    public static String getActvtyEndDateField() {
        if (actvtyFieldCache == null) {
            actvtyFieldCache = discoverDateFields('StnryAssetWaterActvty');
        }
        return actvtyFieldCache.get('end');
    }

    /**
     * Returns the start date field API name for StnryAssetWaterFtprnt.
     */
    public static String getFtprntStartDateField() {
        if (ftprntFieldCache == null) {
            ftprntFieldCache = discoverDateFields('StnryAssetWaterFtprnt');
        }
        return ftprntFieldCache.get('start');
    }

    /**
     * Returns the end date field API name for StnryAssetWaterFtprnt.
     */
    public static String getFtprntEndDateField() {
        if (ftprntFieldCache == null) {
            ftprntFieldCache = discoverDateFields('StnryAssetWaterFtprnt');
        }
        return ftprntFieldCache.get('end');
    }

    /**
     * Returns a valid default value for FootprintStage on StnryAssetWaterFtprnt.
     * Uses the first active picklist value (e.g. Draft).
     */
    public static String getFtprntDefaultFootprintStage() {
        if (ftprntStageCache != null) {
            return ftprntStageCache;
        }
        Schema.SObjectType t = Schema.getGlobalDescribe().get('StnryAssetWaterFtprnt');
        if (t == null) {
            return null;
        }
        Map<String, Schema.SObjectField> m = t.getDescribe().fields.getMap();
        Schema.SObjectField stageField = m.get('footprintstage');
        if (stageField == null) {
            stageField = m.get('FootprintStage');
        }
        if (stageField == null) {
            return null;
        }
        List<Schema.PicklistEntry> entries = stageField.getDescribe().getPicklistValues();
        for (Schema.PicklistEntry pe : entries) {
            if (pe.isActive()) {
                ftprntStageCache = pe.getValue();
                return ftprntStageCache;
            }
        }
        return null;
    }

    /**
     * Discovers start/end date fields for the given object.
     * Returns map with keys 'start' and 'end'.
     */
    private static Map<String, String> discoverDateFields(String objectApiName) {
        Map<String, String> result = new Map<String, String>{ 'start' => null, 'end' => null };
        Schema.SObjectType t = Schema.getGlobalDescribe().get(objectApiName);
        if (t == null) {
            return result;
        }
        Map<String, Schema.SObjectField> fieldMap = t.getDescribe().fields.getMap();
        result.put('start', findStartDateField(fieldMap));
        result.put('end', findEndDateField(fieldMap));
        return result;
    }

    private static String findStartDateField(Map<String, Schema.SObjectField> fieldMap) {
        String found = findDateFieldFromCandidates(fieldMap, START_CANDIDATES);
        if (found != null) {
            return found;
        }
        return findDateFieldByKeyword(fieldMap, new List<String>{ 'strt', 'start' });
    }

    private static String findEndDateField(Map<String, Schema.SObjectField> fieldMap) {
        String found = findDateFieldFromCandidates(fieldMap, END_CANDIDATES);
        if (found != null) {
            return found;
        }
        return findDateFieldByKeyword(fieldMap, new List<String>{ 'end' });
    }

    private static String findDateFieldFromCandidates(
        Map<String, Schema.SObjectField> fieldMap,
        List<String> candidates
    ) {
        for (String cand : candidates) {
            if (fieldMap.containsKey(cand) && isDateField(fieldMap.get(cand))) {
                return cand;
            }
        }
        return null;
    }

    private static String findDateFieldByKeyword(
        Map<String, Schema.SObjectField> fieldMap,
        List<String> keywords
    ) {
        for (String key : fieldMap.keySet()) {
            String keyLower = key.toLowerCase();
            for (String kw : keywords) {
                if (keyLower.contains(kw) && isDateField(fieldMap.get(key))) {
                    return key;
                }
            }
        }
        return null;
    }

    private static Boolean isDateField(Schema.SObjectField field) {
        return field != null && field.getDescribe().getType() == Schema.DisplayType.Date;
    }
}
