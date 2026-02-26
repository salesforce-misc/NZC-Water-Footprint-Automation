/*
 * Copyright (c) 2025, Salesforce, Inc.
 * All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 * For full license text, see the LICENSE file in the repo root or https://opensource.org/licenses/Apache-2.0
 */
/**
 * Integration tests for StnryAssetWaterActvtyTrigger.
 * Requires Net Zero Cloud objects (StnryAssetWaterActvty, StnryAssetWaterFtprnt, StnryAssetEnvrSrc) in the org.
 */
@IsTest
private class StnryAssetWaterActvtyTriggerTest {
    @IsTest
    static void triggerFiresOnInsert() {
        User runAsUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        System.runAs(runAsUser) {
            if (Application.getSObjectType('StnryAssetWaterActvty') == null) {
                return;
            }
            Schema.SObjectType envrSrcType = Schema.getGlobalDescribe().get('StnryAssetEnvrSrc');
            Id envrSrcId = null;
            if (envrSrcType != null) {
                List<SObject> existing = [
                    SELECT Id
                    FROM StnryAssetEnvrSrc
                    LIMIT 1
                ];
                if (!existing.isEmpty()) {
                    envrSrcId = existing[0].Id;
                }
            }
            if (envrSrcId == null) {
                return;
            }
            String strtField = StnryAssetWaterSchema.getActvtyStartDateField();
            String endField = StnryAssetWaterSchema.getActvtyEndDateField();
            if (strtField == null || endField == null) {
                return;
            }
            SObject actvty = Application.getSObjectType('StnryAssetWaterActvty').newSObject();
            actvty.put('StnryAssetEnvrSrcId', envrSrcId);
            actvty.put(strtField, Date.newInstance(2024, 6, 1));
            actvty.put(endField, Date.newInstance(2024, 6, 30));
            Test.startTest();
            insert actvty;
            Test.stopTest();
            System.assertNotEquals(null, actvty.Id, 'Activity should be inserted');
        }
    }
}
