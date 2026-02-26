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

    private static String ftprntStageCache;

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
        for (String cand : START_CANDIDATES) {
            if (fieldMap.containsKey(cand)) {
                Schema.DescribeFieldResult dfr = fieldMap.get(cand).getDescribe();
                if (dfr.getType() == Schema.DisplayType.Date) {
                    result.put('start', cand);
                    break;
                }
            }
        }
        if (result.get('start') == null) {
            for (String key : fieldMap.keySet()) {
                if (key.toLowerCase().contains('strt') || key.toLowerCase().contains('start')) {
                    Schema.DescribeFieldResult dfr = fieldMap.get(key).getDescribe();
                    if (dfr.getType() == Schema.DisplayType.Date) {
                        result.put('start', key);
                        break;
                    }
                }
            }
        }
        for (String cand : END_CANDIDATES) {
            if (fieldMap.containsKey(cand)) {
                Schema.DescribeFieldResult dfr = fieldMap.get(cand).getDescribe();
                if (dfr.getType() == Schema.DisplayType.Date) {
                    result.put('end', cand);
                    break;
                }
            }
        }
        if (result.get('end') == null) {
            for (String key : fieldMap.keySet()) {
                if (key.toLowerCase().contains('end')) {
                    Schema.DescribeFieldResult dfr = fieldMap.get(key).getDescribe();
                    if (dfr.getType() == Schema.DisplayType.Date) {
                        result.put('end', key);
                        break;
                    }
                }
            }
        }
        return result;
    }
}
