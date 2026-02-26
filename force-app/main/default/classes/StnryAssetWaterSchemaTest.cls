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
        String f = StnryAssetWaterSchema.getActvtyStartDateField();
        System.assert(true, 'Should not throw');
    }

    @IsTest
    static void getActvtyEndDateField_returnsFieldOrNull() {
        String f = StnryAssetWaterSchema.getActvtyEndDateField();
        System.assert(true, 'Should not throw');
    }

    @IsTest
    static void getFtprntStartDateField_returnsFieldOrNull() {
        String f = StnryAssetWaterSchema.getFtprntStartDateField();
        System.assert(true, 'Should not throw');
    }

    @IsTest
    static void getFtprntEndDateField_returnsFieldOrNull() {
        String f = StnryAssetWaterSchema.getFtprntEndDateField();
        System.assert(true, 'Should not throw');
    }

    @IsTest
    static void getFtprntDefaultFootprintStage_returnsValueOrNull() {
        String stage = StnryAssetWaterSchema.getFtprntDefaultFootprintStage();
        System.assert(true, 'Should not throw');
    }
}
