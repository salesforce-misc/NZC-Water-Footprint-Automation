/*
 * Copyright (c) 2025, Salesforce, Inc.
 * All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 * For full license text, see the LICENSE file in the repo root or https://opensource.org/licenses/Apache-2.0
 */
/**
 * Trigger on StnryAssetWaterActvty.
 * After insert: links each activity to an existing footprint or creates a new one.
 */
trigger StnryAssetWaterActvtyTrigger on StnryAssetWaterActvty (after insert) {
    if (Trigger.isAfter && Trigger.isInsert) {
        StnryAssetWaterActvtyService.newInstance().linkOrCreateFootprints(Trigger.new);
    }
}
