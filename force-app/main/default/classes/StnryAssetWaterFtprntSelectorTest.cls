/*
 * Copyright (c) 2025, Salesforce, Inc.
 * All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 * For full license text, see the LICENSE file in the repo root or https://opensource.org/licenses/Apache-2.0
 */
/**
 * Unit tests for StnryAssetWaterFtprntSelector.
 */
@IsTest
private class StnryAssetWaterFtprntSelectorTest {
    @IsTest
    static void selectByEnvrSrcIdsAndDateRange_emptySet_returnsEmpty() {
        User runAsUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        System.runAs(runAsUser) {
            StnryAssetWaterFtprntSelector sel = new StnryAssetWaterFtprntSelector();
            List<SObject> result = sel.selectByEnvrSrcIdsAndDateRange(
                new Set<Id>(),
                Date.newInstance(2024, 1, 1),
                Date.newInstance(2024, 12, 31)
            );
            System.assertEquals(0, result.size(), 'Should return empty list for empty envrSrcIds');
        }
    }

    @IsTest
    static void selectByEnvrSrcIdsAndDateRange_nullIds_returnsEmpty() {
        StnryAssetWaterFtprntSelector sel = new StnryAssetWaterFtprntSelector();
        List<SObject> result = sel.selectByEnvrSrcIdsAndDateRange(null, Date.today(), Date.today());
        System.assertEquals(0, result.size(), 'Should return empty list for null envrSrcIds');
    }

    @IsTest
    static void getSObjectType_returnsStnryAssetWaterFtprnt() {
        StnryAssetWaterFtprntSelector sel = new StnryAssetWaterFtprntSelector();
        Schema.SObjectType t = sel.sObjectType();
        System.assertNotEquals(null, t, 'SObjectType should not be null');
        System.assert(
            t.getDescribe().getName().contains('StnryAssetWaterFtprnt'),
            'Should be StnryAssetWaterFtprnt type'
        );
    }
}
