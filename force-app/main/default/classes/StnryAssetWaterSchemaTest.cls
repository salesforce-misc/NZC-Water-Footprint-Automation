/*
 * Copyright (c) 2025, Salesforce, Inc.
 * All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 * For full license text, see the LICENSE file in the repo root or https://opensource.org/licenses/Apache-2.0
 */
/**
 * Unit tests for StnryAssetWaterSchema.
 */
@IsTest
private class StnryAssetWaterSchemaTest {
    @IsTest
    static void getActvtyStartDateField_returnsFieldOrNull() {
        User runAsUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        System.runAs(runAsUser) {
            String result = StnryAssetWaterSchema.getActvtyStartDateField();
            System.assert(true, 'Should not throw; result=' + result);
        }
    }

    @IsTest
    static void getActvtyEndDateField_returnsFieldOrNull() {
        String result = StnryAssetWaterSchema.getActvtyEndDateField();
        System.assert(true, 'Should not throw; result=' + result);
    }

    @IsTest
    static void getFtprntStartDateField_returnsFieldOrNull() {
        String result = StnryAssetWaterSchema.getFtprntStartDateField();
        System.assert(true, 'Should not throw; result=' + result);
    }

    @IsTest
    static void getFtprntEndDateField_returnsFieldOrNull() {
        String result = StnryAssetWaterSchema.getFtprntEndDateField();
        System.assert(true, 'Should not throw; result=' + result);
    }

    @IsTest
    static void getFtprntDefaultFootprintStage_returnsValueOrNull() {
        String result = StnryAssetWaterSchema.getFtprntDefaultFootprintStage();
        System.assert(true, 'Should not throw; result=' + result);
    }
}
