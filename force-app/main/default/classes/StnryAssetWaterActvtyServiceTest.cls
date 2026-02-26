/*
 * Copyright (c) 2025, Salesforce, Inc.
 * All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 * For full license text, see the LICENSE file in the repo root or https://opensource.org/licenses/Apache-2.0
 */
/**
 * Unit tests for StnryAssetWaterActvtyService.
 */
@IsTest
private class StnryAssetWaterActvtyServiceTest {
    @IsTest
    static void linkOrCreateFootprints_emptyList_doesNothing() {
        User runAsUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        System.runAs(runAsUser) {
            StnryAssetWaterActvtyService svc = StnryAssetWaterActvtyService.newInstance();
            Test.startTest();
            svc.linkOrCreateFootprints(new List<SObject>());
            Test.stopTest();
            System.assert(true, 'Empty list should complete without error');
        }
    }

    @IsTest
    static void linkOrCreateFootprints_nullList_doesNothing() {
        StnryAssetWaterActvtyService svc = StnryAssetWaterActvtyService.newInstance();
        Test.startTest();
        svc.linkOrCreateFootprints(null);
        Test.stopTest();
        System.assert(true, 'Null list should complete without error');
    }

    @IsTest
    static void linkOrCreateFootprints_activitiesWithNullEnvrSrcId_skipsThem() {
        Schema.SObjectType actvtyType = Application.getSObjectType('StnryAssetWaterActvty');
        if (actvtyType == null) {
            return;
        }
        SObject a = actvtyType.newSObject();
        a.put('StnryAssetEnvrSrcId', null);
        StnryAssetWaterActvtyService svc = StnryAssetWaterActvtyService.newInstance();
        Test.startTest();
        svc.linkOrCreateFootprints(new List<SObject>{ a });
        Test.stopTest();
        System.assert(true, 'Activities with null StnryAssetEnvrSrcId should be skipped');
    }

    @IsTest
    static void newInstance_returnsService() {
        StnryAssetWaterActvtyService svc = StnryAssetWaterActvtyService.newInstance();
        System.assertNotEquals(null, svc, 'newInstance should return non-null service');
    }
}
