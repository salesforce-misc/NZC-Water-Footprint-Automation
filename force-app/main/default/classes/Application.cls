/*
 * Copyright (c) 2025, Salesforce, Inc.
 * All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 * For full license text, see the LICENSE file in the repo root or https://opensource.org/licenses/Apache-2.0
 */
/**
 * Application factory for Apex Enterprise Patterns.
 * Provides UnitOfWork and Selector factories for StnryAssetWaterActvty and StnryAssetWaterFtprnt.
 */
public with sharing class Application extends fflib_Application {
    private static final Map<String, Schema.SObjectType> SOBJECT_TYPE_CACHE = new Map<String, Schema.SObjectType>();
    public static final fflib_Application.UnitOfWorkFactory UnitOfWork =
        new fflib_Application.UnitOfWorkFactory(
            new List<Schema.SObjectType>{
                getSObjectType('StnryAssetWaterActvty'),
                getSObjectType('StnryAssetWaterFtprnt')
            });
    public static final fflib_Application.SelectorFactory Selector =
        new fflib_Application.SelectorFactory(
            new Map<Schema.SObjectType, Type>{
                getSObjectType('StnryAssetWaterFtprnt') => StnryAssetWaterFtprntSelector.class
            });

    /**
     * Returns the SObjectType for the given object API name.
     * @param apiName The API name of the SObject (e.g. 'Account', 'StnryAssetWaterActvty').
     * @return The Schema.SObjectType, or null if not found.
     */
    public static Schema.SObjectType getSObjectType(String apiName) {
        if (!SOBJECT_TYPE_CACHE.containsKey(apiName)) {
            SOBJECT_TYPE_CACHE.put(apiName, Schema.getGlobalDescribe().get(apiName));
        }
        return SOBJECT_TYPE_CACHE.get(apiName);
    }
}
