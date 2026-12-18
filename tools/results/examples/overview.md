# Example: five nights of ut-core results

Generated 2026-12-11 18:14 UTC from `history`: 75 results file(s).

> **❌ 13 failed and 15 errored test(s) in 18 of 75 run(s).**

| Runs | Tests | ✅ Passed | ❌ Failed | ⏭️ Skipped | ⚠️ Errors | Pass rate |
|---:|---:|---:|---:|---:|---:|---:|
| 75 | 585 | 512 | 13 | 45 | 15 | 94.8% |

## By target

| Target | Runs | Passed | Failed | Skipped | Errors |
|---|---:|---:|---:|---:|---:|
| llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | 25 | 178 | 7 | 10 |  |
| vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | 25 | 153 | 2 | 25 | 15 |
| zebu-04 (zebu) · rdk-e-2.3 · aarch64 | 25 | 181 | 4 | 10 |  |

## Failures and errors (28)

| | Run | Suite | Test | Message | Where |
|---|---|---|---|---|---|
| ❌ | 2026-12-11T05:10:00Z-hal_playerHal-llama-01 | L2 player | Underflow is reported | Expected underflow event within 2000 ms<br>  Actual: none received | `test_l2_player.cpp:244` |
| ⚠️ | 2026-12-11T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | Hot plug is reported on each port | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ⚠️ | 2026-12-11T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | Signal status after select | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ⚠️ | 2026-12-11T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | EDID version round trip | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ❌ | 2026-12-10T05:10:00Z-hal_playerHal-llama-01 | L2 player | Underflow is reported | Expected underflow event within 2000 ms<br>  Actual: none received | `test_l2_player.cpp:244` |
| ❌ | 2026-12-10T04:17:00Z-hal_hdmiCec-zebu-04 | L2 hdmiCec | Ping every logical address | Expected: ack from address 4<br>  Actual: no ack after 3 retries | `test_l2_hdmiCec.cpp:131` |
| ⚠️ | 2026-12-10T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | Hot plug is reported on each port | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ⚠️ | 2026-12-10T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | Signal status after select | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ⚠️ | 2026-12-10T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | EDID version round trip | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ❌ | 2026-12-09T05:10:00Z-hal_playerHal-llama-01 | L2 player | Underflow is reported | Expected underflow event within 2000 ms<br>  Actual: none received | `test_l2_player.cpp:244` |
| ⚠️ | 2026-12-09T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | Hot plug is reported on each port | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ⚠️ | 2026-12-09T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | Signal status after select | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ⚠️ | 2026-12-09T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | EDID version round trip | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ❌ | 2026-12-08T05:10:00Z-hal_playerHal-llama-01 | L2 player | Underflow is reported | Expected underflow event within 2000 ms<br>  Actual: none received | `test_l2_player.cpp:244` |
| ❌ | 2026-12-08T04:17:00Z-hal_hdmiCec-zebu-04 | L2 hdmiCec | Ping every logical address | Expected: ack from address 4<br>  Actual: no ack after 3 retries | `test_l2_hdmiCec.cpp:131` |
| ⚠️ | 2026-12-08T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | Hot plug is reported on each port | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ⚠️ | 2026-12-08T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | Signal status after select | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ⚠️ | 2026-12-08T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | EDID version round trip | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ❌ | 2026-12-08T01:24:00Z-hal_dsAudio-vdev-x86-1 | L1 dsAudio | Set volume rejects out-of-range value | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 | `test_l1_dsAudio.c:412` |
| ❌ | 2026-12-08T01:17:00Z-hal_dsAudio-zebu-04 | L1 dsAudio | Set volume rejects out-of-range value | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 | `test_l1_dsAudio.c:412` |
| ❌ | 2026-12-08T01:10:00Z-hal_dsAudio-llama-01 | L1 dsAudio | Set volume rejects out-of-range value | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 | `test_l1_dsAudio.c:412` |
| ❌ | 2026-12-07T05:10:00Z-hal_playerHal-llama-01 | L2 player | Underflow is reported | Expected underflow event within 2000 ms<br>  Actual: none received | `test_l2_player.cpp:244` |
| ⚠️ | 2026-12-07T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | Hot plug is reported on each port | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ⚠️ | 2026-12-07T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | Signal status after select | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ⚠️ | 2026-12-07T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | L2 dsHdmiIn | EDID version round trip | suite setup failed: no HDMI input on the vDevice | `test_l2_dsHdmiIn.c:88` |
| ❌ | 2026-12-07T01:24:00Z-hal_dsAudio-vdev-x86-1 | L1 dsAudio | Set volume rejects out-of-range value | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 | `test_l1_dsAudio.c:412` |
| ❌ | 2026-12-07T01:17:00Z-hal_dsAudio-zebu-04 | L1 dsAudio | Set volume rejects out-of-range value | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 | `test_l1_dsAudio.c:412` |
| ❌ | 2026-12-07T01:10:00Z-hal_dsAudio-llama-01 | L1 dsAudio | Set volume rejects out-of-range value | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 | `test_l1_dsAudio.c:412` |

## Runs

| | Started | Run | Target | Written by | Duration | Pass | Fail | Skip | Err | File |
|---|---|---|---|---|---:|---:|---:|---:|---:|---|
| ✅ | 2026-12-11 05:24:00Z | 2026-12-11T05:24:00Z-hal_playerHal-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (gtest) | 26.8 s | 7 |  |  |  | `2026-12-11/vdev-x86-1/playerHal.yaml` |
| ✅ | 2026-12-11 05:17:00Z | 2026-12-11T05:17:00Z-hal_playerHal-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (gtest) | 26.8 s | 7 |  |  |  | `2026-12-11/zebu-04/playerHal.yaml` |
| ❌ | 2026-12-11 05:10:00Z | 2026-12-11T05:10:00Z-hal_playerHal-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (gtest) | 26.8 s | 6 | 1 |  |  | `2026-12-11/llama-01/playerHal.yaml` |
| ✅ | 2026-12-11 04:24:00Z | 2026-12-11T04:24:00Z-hal_hdmiCec-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (gtest) | 10.1 s | 7 |  |  |  | `2026-12-11/vdev-x86-1/hdmiCec.yaml` |
| ✅ | 2026-12-11 04:17:00Z | 2026-12-11T04:17:00Z-hal_hdmiCec-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (gtest) | 10.1 s | 7 |  |  |  | `2026-12-11/zebu-04/hdmiCec.yaml` |
| ✅ | 2026-12-11 04:10:00Z | 2026-12-11T04:10:00Z-hal_hdmiCec-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (gtest) | 10.1 s | 7 |  |  |  | `2026-12-11/llama-01/hdmiCec.yaml` |
| ✅ | 2026-12-11 03:24:00Z | 2026-12-11T03:24:00Z-hal_deepSleep-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 1.50 s | 3 |  | 2 |  | `2026-12-11/vdev-x86-1/deepSleep.yaml` |
| ✅ | 2026-12-11 03:17:00Z | 2026-12-11T03:17:00Z-hal_deepSleep-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 36.8 s | 4 |  | 1 |  | `2026-12-11/zebu-04/deepSleep.yaml` |
| ✅ | 2026-12-11 03:10:00Z | 2026-12-11T03:10:00Z-hal_deepSleep-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 36.8 s | 4 |  | 1 |  | `2026-12-11/llama-01/deepSleep.yaml` |
| ⚠️ | 2026-12-11 02:24:00Z | 2026-12-11T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 1.51 s | 4 |  |  | 3 | `2026-12-11/vdev-x86-1/dsHdmiIn.yaml` |
| ✅ | 2026-12-11 02:17:00Z | 2026-12-11T02:17:00Z-hal_dsHdmiIn-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 7.78 s | 7 |  |  |  | `2026-12-11/zebu-04/dsHdmiIn.yaml` |
| ✅ | 2026-12-11 02:10:00Z | 2026-12-11T02:10:00Z-hal_dsHdmiIn-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 7.78 s | 7 |  |  |  | `2026-12-11/llama-01/dsHdmiIn.yaml` |
| ✅ | 2026-12-11 01:24:00Z | 2026-12-11T01:24:00Z-hal_dsAudio-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 7.07 s | 10 |  | 3 |  | `2026-12-11/vdev-x86-1/dsAudio.yaml` |
| ✅ | 2026-12-11 01:17:00Z | 2026-12-11T01:17:00Z-hal_dsAudio-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 33.7 s | 12 |  | 1 |  | `2026-12-11/zebu-04/dsAudio.yaml` |
| ✅ | 2026-12-11 01:10:00Z | 2026-12-11T01:10:00Z-hal_dsAudio-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 33.7 s | 12 |  | 1 |  | `2026-12-11/llama-01/dsAudio.yaml` |
| ✅ | 2026-12-10 05:24:00Z | 2026-12-10T05:24:00Z-hal_playerHal-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (gtest) | 26.1 s | 7 |  |  |  | `2026-12-10/vdev-x86-1/playerHal.yaml` |
| ✅ | 2026-12-10 05:17:00Z | 2026-12-10T05:17:00Z-hal_playerHal-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (gtest) | 26.1 s | 7 |  |  |  | `2026-12-10/zebu-04/playerHal.yaml` |
| ❌ | 2026-12-10 05:10:00Z | 2026-12-10T05:10:00Z-hal_playerHal-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (gtest) | 26.1 s | 6 | 1 |  |  | `2026-12-10/llama-01/playerHal.yaml` |
| ✅ | 2026-12-10 04:24:00Z | 2026-12-10T04:24:00Z-hal_hdmiCec-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (gtest) | 9.90 s | 7 |  |  |  | `2026-12-10/vdev-x86-1/hdmiCec.yaml` |
| ❌ | 2026-12-10 04:17:00Z | 2026-12-10T04:17:00Z-hal_hdmiCec-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (gtest) | 9.90 s | 6 | 1 |  |  | `2026-12-10/zebu-04/hdmiCec.yaml` |
| ✅ | 2026-12-10 04:10:00Z | 2026-12-10T04:10:00Z-hal_hdmiCec-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (gtest) | 9.90 s | 7 |  |  |  | `2026-12-10/llama-01/hdmiCec.yaml` |
| ✅ | 2026-12-10 03:24:00Z | 2026-12-10T03:24:00Z-hal_deepSleep-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 1.50 s | 3 |  | 2 |  | `2026-12-10/vdev-x86-1/deepSleep.yaml` |
| ✅ | 2026-12-10 03:17:00Z | 2026-12-10T03:17:00Z-hal_deepSleep-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 35.8 s | 4 |  | 1 |  | `2026-12-10/zebu-04/deepSleep.yaml` |
| ✅ | 2026-12-10 03:10:00Z | 2026-12-10T03:10:00Z-hal_deepSleep-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 35.8 s | 4 |  | 1 |  | `2026-12-10/llama-01/deepSleep.yaml` |
| ⚠️ | 2026-12-10 02:24:00Z | 2026-12-10T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 1.51 s | 4 |  |  | 3 | `2026-12-10/vdev-x86-1/dsHdmiIn.yaml` |
| ✅ | 2026-12-10 02:17:00Z | 2026-12-10T02:17:00Z-hal_dsHdmiIn-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 7.62 s | 7 |  |  |  | `2026-12-10/zebu-04/dsHdmiIn.yaml` |
| ✅ | 2026-12-10 02:10:00Z | 2026-12-10T02:10:00Z-hal_dsHdmiIn-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 7.62 s | 7 |  |  |  | `2026-12-10/llama-01/dsHdmiIn.yaml` |
| ✅ | 2026-12-10 01:24:00Z | 2026-12-10T01:24:00Z-hal_dsAudio-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 6.92 s | 10 |  | 3 |  | `2026-12-10/vdev-x86-1/dsAudio.yaml` |
| ✅ | 2026-12-10 01:17:00Z | 2026-12-10T01:17:00Z-hal_dsAudio-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 32.9 s | 12 |  | 1 |  | `2026-12-10/zebu-04/dsAudio.yaml` |
| ✅ | 2026-12-10 01:10:00Z | 2026-12-10T01:10:00Z-hal_dsAudio-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 32.9 s | 12 |  | 1 |  | `2026-12-10/llama-01/dsAudio.yaml` |
| ✅ | 2026-12-09 05:24:00Z | 2026-12-09T05:24:00Z-hal_playerHal-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (gtest) | 25.5 s | 7 |  |  |  | `2026-12-09/vdev-x86-1/playerHal.yaml` |
| ✅ | 2026-12-09 05:17:00Z | 2026-12-09T05:17:00Z-hal_playerHal-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (gtest) | 25.5 s | 7 |  |  |  | `2026-12-09/zebu-04/playerHal.yaml` |
| ❌ | 2026-12-09 05:10:00Z | 2026-12-09T05:10:00Z-hal_playerHal-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (gtest) | 25.5 s | 6 | 1 |  |  | `2026-12-09/llama-01/playerHal.yaml` |
| ✅ | 2026-12-09 04:24:00Z | 2026-12-09T04:24:00Z-hal_hdmiCec-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (gtest) | 9.67 s | 7 |  |  |  | `2026-12-09/vdev-x86-1/hdmiCec.yaml` |
| ✅ | 2026-12-09 04:17:00Z | 2026-12-09T04:17:00Z-hal_hdmiCec-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (gtest) | 9.67 s | 7 |  |  |  | `2026-12-09/zebu-04/hdmiCec.yaml` |
| ✅ | 2026-12-09 04:10:00Z | 2026-12-09T04:10:00Z-hal_hdmiCec-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (gtest) | 9.67 s | 7 |  |  |  | `2026-12-09/llama-01/hdmiCec.yaml` |
| ✅ | 2026-12-09 03:24:00Z | 2026-12-09T03:24:00Z-hal_deepSleep-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 1.50 s | 3 |  | 2 |  | `2026-12-09/vdev-x86-1/deepSleep.yaml` |
| ✅ | 2026-12-09 03:17:00Z | 2026-12-09T03:17:00Z-hal_deepSleep-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 34.9 s | 4 |  | 1 |  | `2026-12-09/zebu-04/deepSleep.yaml` |
| ✅ | 2026-12-09 03:10:00Z | 2026-12-09T03:10:00Z-hal_deepSleep-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 34.9 s | 4 |  | 1 |  | `2026-12-09/llama-01/deepSleep.yaml` |
| ⚠️ | 2026-12-09 02:24:00Z | 2026-12-09T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 1.51 s | 4 |  |  | 3 | `2026-12-09/vdev-x86-1/dsHdmiIn.yaml` |
| ✅ | 2026-12-09 02:17:00Z | 2026-12-09T02:17:00Z-hal_dsHdmiIn-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 7.45 s | 7 |  |  |  | `2026-12-09/zebu-04/dsHdmiIn.yaml` |
| ✅ | 2026-12-09 02:10:00Z | 2026-12-09T02:10:00Z-hal_dsHdmiIn-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 7.45 s | 7 |  |  |  | `2026-12-09/llama-01/dsHdmiIn.yaml` |
| ✅ | 2026-12-09 01:24:00Z | 2026-12-09T01:24:00Z-hal_dsAudio-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 6.78 s | 10 |  | 3 |  | `2026-12-09/vdev-x86-1/dsAudio.yaml` |
| ✅ | 2026-12-09 01:17:00Z | 2026-12-09T01:17:00Z-hal_dsAudio-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 32.0 s | 12 |  | 1 |  | `2026-12-09/zebu-04/dsAudio.yaml` |
| ✅ | 2026-12-09 01:10:00Z | 2026-12-09T01:10:00Z-hal_dsAudio-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 32.0 s | 12 |  | 1 |  | `2026-12-09/llama-01/dsAudio.yaml` |
| ✅ | 2026-12-08 05:24:00Z | 2026-12-08T05:24:00Z-hal_playerHal-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (gtest) | 24.8 s | 7 |  |  |  | `2026-12-08/vdev-x86-1/playerHal.yaml` |
| ✅ | 2026-12-08 05:17:00Z | 2026-12-08T05:17:00Z-hal_playerHal-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (gtest) | 24.8 s | 7 |  |  |  | `2026-12-08/zebu-04/playerHal.yaml` |
| ❌ | 2026-12-08 05:10:00Z | 2026-12-08T05:10:00Z-hal_playerHal-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (gtest) | 24.8 s | 6 | 1 |  |  | `2026-12-08/llama-01/playerHal.yaml` |
| ✅ | 2026-12-08 04:24:00Z | 2026-12-08T04:24:00Z-hal_hdmiCec-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (gtest) | 9.44 s | 7 |  |  |  | `2026-12-08/vdev-x86-1/hdmiCec.yaml` |
| ❌ | 2026-12-08 04:17:00Z | 2026-12-08T04:17:00Z-hal_hdmiCec-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (gtest) | 9.44 s | 6 | 1 |  |  | `2026-12-08/zebu-04/hdmiCec.yaml` |
| ✅ | 2026-12-08 04:10:00Z | 2026-12-08T04:10:00Z-hal_hdmiCec-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (gtest) | 9.44 s | 7 |  |  |  | `2026-12-08/llama-01/hdmiCec.yaml` |
| ✅ | 2026-12-08 03:24:00Z | 2026-12-08T03:24:00Z-hal_deepSleep-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 1.50 s | 3 |  | 2 |  | `2026-12-08/vdev-x86-1/deepSleep.yaml` |
| ✅ | 2026-12-08 03:17:00Z | 2026-12-08T03:17:00Z-hal_deepSleep-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 34.0 s | 4 |  | 1 |  | `2026-12-08/zebu-04/deepSleep.yaml` |
| ✅ | 2026-12-08 03:10:00Z | 2026-12-08T03:10:00Z-hal_deepSleep-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 34.0 s | 4 |  | 1 |  | `2026-12-08/llama-01/deepSleep.yaml` |
| ⚠️ | 2026-12-08 02:24:00Z | 2026-12-08T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 1.51 s | 4 |  |  | 3 | `2026-12-08/vdev-x86-1/dsHdmiIn.yaml` |
| ✅ | 2026-12-08 02:17:00Z | 2026-12-08T02:17:00Z-hal_dsHdmiIn-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 7.28 s | 7 |  |  |  | `2026-12-08/zebu-04/dsHdmiIn.yaml` |
| ✅ | 2026-12-08 02:10:00Z | 2026-12-08T02:10:00Z-hal_dsHdmiIn-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 7.28 s | 7 |  |  |  | `2026-12-08/llama-01/dsHdmiIn.yaml` |
| ❌ | 2026-12-08 01:24:00Z | 2026-12-08T01:24:00Z-hal_dsAudio-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 6.63 s | 9 | 1 | 3 |  | `2026-12-08/vdev-x86-1/dsAudio.yaml` |
| ❌ | 2026-12-08 01:17:00Z | 2026-12-08T01:17:00Z-hal_dsAudio-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 31.1 s | 11 | 1 | 1 |  | `2026-12-08/zebu-04/dsAudio.yaml` |
| ❌ | 2026-12-08 01:10:00Z | 2026-12-08T01:10:00Z-hal_dsAudio-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 31.1 s | 11 | 1 | 1 |  | `2026-12-08/llama-01/dsAudio.yaml` |
| ✅ | 2026-12-07 05:24:00Z | 2026-12-07T05:24:00Z-hal_playerHal-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (gtest) | 24.1 s | 7 |  |  |  | `2026-12-07/vdev-x86-1/playerHal.yaml` |
| ✅ | 2026-12-07 05:17:00Z | 2026-12-07T05:17:00Z-hal_playerHal-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (gtest) | 24.1 s | 7 |  |  |  | `2026-12-07/zebu-04/playerHal.yaml` |
| ❌ | 2026-12-07 05:10:00Z | 2026-12-07T05:10:00Z-hal_playerHal-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (gtest) | 24.1 s | 6 | 1 |  |  | `2026-12-07/llama-01/playerHal.yaml` |
| ✅ | 2026-12-07 04:24:00Z | 2026-12-07T04:24:00Z-hal_hdmiCec-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (gtest) | 9.21 s | 7 |  |  |  | `2026-12-07/vdev-x86-1/hdmiCec.yaml` |
| ✅ | 2026-12-07 04:17:00Z | 2026-12-07T04:17:00Z-hal_hdmiCec-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (gtest) | 9.21 s | 7 |  |  |  | `2026-12-07/zebu-04/hdmiCec.yaml` |
| ✅ | 2026-12-07 04:10:00Z | 2026-12-07T04:10:00Z-hal_hdmiCec-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (gtest) | 9.21 s | 7 |  |  |  | `2026-12-07/llama-01/hdmiCec.yaml` |
| ✅ | 2026-12-07 03:24:00Z | 2026-12-07T03:24:00Z-hal_deepSleep-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 1.50 s | 3 |  | 2 |  | `2026-12-07/vdev-x86-1/deepSleep.yaml` |
| ✅ | 2026-12-07 03:17:00Z | 2026-12-07T03:17:00Z-hal_deepSleep-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 33.0 s | 4 |  | 1 |  | `2026-12-07/zebu-04/deepSleep.yaml` |
| ✅ | 2026-12-07 03:10:00Z | 2026-12-07T03:10:00Z-hal_deepSleep-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 33.0 s | 4 |  | 1 |  | `2026-12-07/llama-01/deepSleep.yaml` |
| ⚠️ | 2026-12-07 02:24:00Z | 2026-12-07T02:24:00Z-hal_dsHdmiIn-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 1.51 s | 4 |  |  | 3 | `2026-12-07/vdev-x86-1/dsHdmiIn.yaml` |
| ✅ | 2026-12-07 02:17:00Z | 2026-12-07T02:17:00Z-hal_dsHdmiIn-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 7.11 s | 7 |  |  |  | `2026-12-07/zebu-04/dsHdmiIn.yaml` |
| ✅ | 2026-12-07 02:10:00Z | 2026-12-07T02:10:00Z-hal_dsHdmiIn-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 7.11 s | 7 |  |  |  | `2026-12-07/llama-01/dsHdmiIn.yaml` |
| ❌ | 2026-12-07 01:24:00Z | 2026-12-07T01:24:00Z-hal_dsAudio-vdev-x86-1 | vdev-x86-1 (vdevice) · rdk-e-2.3 · x86_64 | ut-core 5.2.0 (cunit) | 6.48 s | 9 | 1 | 3 |  | `2026-12-07/vdev-x86-1/dsAudio.yaml` |
| ❌ | 2026-12-07 01:17:00Z | 2026-12-07T01:17:00Z-hal_dsAudio-zebu-04 | zebu-04 (zebu) · rdk-e-2.3 · aarch64 | ut-core 5.2.0 (cunit) | 30.3 s | 11 | 1 | 1 |  | `2026-12-07/zebu-04/dsAudio.yaml` |
| ❌ | 2026-12-07 01:10:00Z | 2026-12-07T01:10:00Z-hal_dsAudio-llama-01 | llama-01 (llama) · rdk-e-2.3 · armv7at2hf-neon | ut-core 5.2.0 (cunit) | 30.3 s | 11 | 1 | 1 |  | `2026-12-07/llama-01/dsAudio.yaml` |

## Every run

<details><summary>✅ <b>2026-12-11T05:24:00Z-hal_playerHal-vdev-x86-1</b>: 7 passed</summary>

File `2026-12-11/vdev-x86-1/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/vdevice/playerHal.yaml · commit c2e81f0

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 7.06 s |  |
| ✅ | Seek forward and back | 8.85 s |  |
| ✅ | Switch audio track | 3.81 s |  |
| ✅ | Underflow is reported | 5.60 s |  |

</details>

<details><summary>✅ <b>2026-12-11T05:17:00Z-hal_playerHal-zebu-04</b>: 7 passed</summary>

File `2026-12-11/zebu-04/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/zebu/playerHal.yaml · commit c2e81f0

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 7.06 s |  |
| ✅ | Seek forward and back | 8.85 s |  |
| ✅ | Switch audio track | 3.81 s |  |
| ✅ | Underflow is reported | 5.60 s |  |

</details>

<details open><summary>❌ <b>2026-12-11T05:10:00Z-hal_playerHal-llama-01</b>: 6 passed, 1 failed</summary>

File `2026-12-11/llama-01/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/llama/playerHal.yaml · commit c2e81f0

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 7.06 s |  |
| ✅ | Seek forward and back | 8.85 s |  |
| ✅ | Switch audio track | 3.81 s |  |
| ❌ | Underflow is reported | 5.60 s | Expected underflow event within 2000 ms<br>  Actual: none received |

</details>

<details><summary>✅ <b>2026-12-11T04:24:00Z-hal_hdmiCec-vdev-x86-1</b>: 7 passed</summary>

File `2026-12-11/vdev-x86-1/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/vdevice/hdmiCec.yaml · commit c2e81f0

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.93 s |  |
| ✅ | Image View On wakes the TV | 2.46 s |  |
| ✅ | Standby is broadcast | 1.23 s |  |

</details>

<details><summary>✅ <b>2026-12-11T04:17:00Z-hal_hdmiCec-zebu-04</b>: 7 passed</summary>

File `2026-12-11/zebu-04/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/zebu/hdmiCec.yaml · commit c2e81f0

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.93 s |  |
| ✅ | Image View On wakes the TV | 2.46 s |  |
| ✅ | Standby is broadcast | 1.23 s |  |

</details>

<details><summary>✅ <b>2026-12-11T04:10:00Z-hal_hdmiCec-llama-01</b>: 7 passed</summary>

File `2026-12-11/llama-01/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/llama/hdmiCec.yaml · commit c2e81f0

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.93 s |  |
| ✅ | Image View On wakes the TV | 2.46 s |  |
| ✅ | Standby is broadcast | 1.23 s |  |

</details>

<details><summary>✅ <b>2026-12-11T03:24:00Z-hal_deepSleep-vdev-x86-1</b>: 3 passed, 2 skipped</summary>

File `2026-12-11/vdev-x86-1/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/deepSleep.yaml · commit c2e81f0

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ⏭️ | Sleep and wake on timer | 0.00 s | not supported on a vDevice |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details><summary>✅ <b>2026-12-11T03:17:00Z-hal_deepSleep-zebu-04</b>: 4 passed, 1 skipped</summary>

File `2026-12-11/zebu-04/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/deepSleep.yaml · commit c2e81f0

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Sleep and wake on timer | 35.3 s |  |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details><summary>✅ <b>2026-12-11T03:10:00Z-hal_deepSleep-llama-01</b>: 4 passed, 1 skipped</summary>

File `2026-12-11/llama-01/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/deepSleep.yaml · commit c2e81f0

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Sleep and wake on timer | 35.3 s |  |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details open><summary>⚠️ <b>2026-12-11T02:24:00Z-hal_dsHdmiIn-vdev-x86-1</b>: 4 passed, 3 errors</summary>

File `2026-12-11/vdev-x86-1/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/dsHdmiIn.yaml · commit c2e81f0

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ⚠️ | Hot plug is reported on each port | 0.00 s | suite setup failed: no HDMI input on the vDevice |
| ⚠️ | Signal status after select | 0.00 s | suite setup failed: no HDMI input on the vDevice |
| ⚠️ | EDID version round trip | 0.00 s | suite setup failed: no HDMI input on the vDevice |

</details>

<details><summary>✅ <b>2026-12-11T02:17:00Z-hal_dsHdmiIn-zebu-04</b>: 7 passed</summary>

File `2026-12-11/zebu-04/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/dsHdmiIn.yaml · commit c2e81f0

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Hot plug is reported on each port | 3.47 s |  |
| ✅ | Signal status after select | 1.90 s |  |
| ✅ | EDID version round trip | 0.90 s |  |

</details>

<details><summary>✅ <b>2026-12-11T02:10:00Z-hal_dsHdmiIn-llama-01</b>: 7 passed</summary>

File `2026-12-11/llama-01/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/dsHdmiIn.yaml · commit c2e81f0

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Hot plug is reported on each port | 3.47 s |  |
| ✅ | Signal status after select | 1.90 s |  |
| ✅ | EDID version round trip | 0.90 s |  |

</details>

<details><summary>✅ <b>2026-12-11T01:24:00Z-hal_dsAudio-vdev-x86-1</b>: 10 passed, 3 skipped</summary>

File `2026-12-11/vdev-x86-1/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/dsAudio.yaml · commit c2e81f0

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.40 s |  |
| ✅ | Volume ramp on every port | 3.14 s |  |
| ✅ | Stereo modes round trip | 1.01 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ⏭️ | Play a stream at each sample rate | 0.00 s | not supported on a vDevice |
| ⏭️ | ATMOS pass-through | 0.00 s | not supported on a vDevice |

</details>

<details><summary>✅ <b>2026-12-11T01:17:00Z-hal_dsAudio-zebu-04</b>: 12 passed, 1 skipped</summary>

File `2026-12-11/zebu-04/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/dsAudio.yaml · commit c2e81f0

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.40 s |  |
| ✅ | Volume ramp on every port | 3.14 s |  |
| ✅ | Stereo modes round trip | 1.01 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play a stream at each sample rate | 15.9 s |  |
| ✅ | ATMOS pass-through | 10.8 s |  |

</details>

<details><summary>✅ <b>2026-12-11T01:10:00Z-hal_dsAudio-llama-01</b>: 12 passed, 1 skipped</summary>

File `2026-12-11/llama-01/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/dsAudio.yaml · commit c2e81f0

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.40 s |  |
| ✅ | Volume ramp on every port | 3.14 s |  |
| ✅ | Stereo modes round trip | 1.01 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play a stream at each sample rate | 15.9 s |  |
| ✅ | ATMOS pass-through | 10.8 s |  |

</details>

<details><summary>✅ <b>2026-12-10T05:24:00Z-hal_playerHal-vdev-x86-1</b>: 7 passed</summary>

File `2026-12-10/vdev-x86-1/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/vdevice/playerHal.yaml · commit 9b07de3

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.87 s |  |
| ✅ | Seek forward and back | 8.61 s |  |
| ✅ | Switch audio track | 3.71 s |  |
| ✅ | Underflow is reported | 5.45 s |  |

</details>

<details><summary>✅ <b>2026-12-10T05:17:00Z-hal_playerHal-zebu-04</b>: 7 passed</summary>

File `2026-12-10/zebu-04/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/zebu/playerHal.yaml · commit 9b07de3

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.87 s |  |
| ✅ | Seek forward and back | 8.61 s |  |
| ✅ | Switch audio track | 3.71 s |  |
| ✅ | Underflow is reported | 5.45 s |  |

</details>

<details open><summary>❌ <b>2026-12-10T05:10:00Z-hal_playerHal-llama-01</b>: 6 passed, 1 failed</summary>

File `2026-12-10/llama-01/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/llama/playerHal.yaml · commit 9b07de3

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.87 s |  |
| ✅ | Seek forward and back | 8.61 s |  |
| ✅ | Switch audio track | 3.71 s |  |
| ❌ | Underflow is reported | 5.45 s | Expected underflow event within 2000 ms<br>  Actual: none received |

</details>

<details><summary>✅ <b>2026-12-10T04:24:00Z-hal_hdmiCec-vdev-x86-1</b>: 7 passed</summary>

File `2026-12-10/vdev-x86-1/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/vdevice/hdmiCec.yaml · commit 9b07de3

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.80 s |  |
| ✅ | Image View On wakes the TV | 2.40 s |  |
| ✅ | Standby is broadcast | 1.20 s |  |

</details>

<details open><summary>❌ <b>2026-12-10T04:17:00Z-hal_hdmiCec-zebu-04</b>: 6 passed, 1 failed</summary>

File `2026-12-10/zebu-04/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/zebu/hdmiCec.yaml · commit 9b07de3

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ❌ | Ping every logical address | 4.80 s | Expected: ack from address 4<br>  Actual: no ack after 3 retries |
| ✅ | Image View On wakes the TV | 2.40 s |  |
| ✅ | Standby is broadcast | 1.20 s |  |

</details>

<details><summary>✅ <b>2026-12-10T04:10:00Z-hal_hdmiCec-llama-01</b>: 7 passed</summary>

File `2026-12-10/llama-01/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/llama/hdmiCec.yaml · commit 9b07de3

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.80 s |  |
| ✅ | Image View On wakes the TV | 2.40 s |  |
| ✅ | Standby is broadcast | 1.20 s |  |

</details>

<details><summary>✅ <b>2026-12-10T03:24:00Z-hal_deepSleep-vdev-x86-1</b>: 3 passed, 2 skipped</summary>

File `2026-12-10/vdev-x86-1/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/deepSleep.yaml · commit 9b07de3

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ⏭️ | Sleep and wake on timer | 0.00 s | not supported on a vDevice |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details><summary>✅ <b>2026-12-10T03:17:00Z-hal_deepSleep-zebu-04</b>: 4 passed, 1 skipped</summary>

File `2026-12-10/zebu-04/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/deepSleep.yaml · commit 9b07de3

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Sleep and wake on timer | 34.3 s |  |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details><summary>✅ <b>2026-12-10T03:10:00Z-hal_deepSleep-llama-01</b>: 4 passed, 1 skipped</summary>

File `2026-12-10/llama-01/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/deepSleep.yaml · commit 9b07de3

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Sleep and wake on timer | 34.3 s |  |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details open><summary>⚠️ <b>2026-12-10T02:24:00Z-hal_dsHdmiIn-vdev-x86-1</b>: 4 passed, 3 errors</summary>

File `2026-12-10/vdev-x86-1/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/dsHdmiIn.yaml · commit 9b07de3

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ⚠️ | Hot plug is reported on each port | 0.00 s | suite setup failed: no HDMI input on the vDevice |
| ⚠️ | Signal status after select | 0.00 s | suite setup failed: no HDMI input on the vDevice |
| ⚠️ | EDID version round trip | 0.00 s | suite setup failed: no HDMI input on the vDevice |

</details>

<details><summary>✅ <b>2026-12-10T02:17:00Z-hal_dsHdmiIn-zebu-04</b>: 7 passed</summary>

File `2026-12-10/zebu-04/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/dsHdmiIn.yaml · commit 9b07de3

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Hot plug is reported on each port | 3.38 s |  |
| ✅ | Signal status after select | 1.85 s |  |
| ✅ | EDID version round trip | 0.87 s |  |

</details>

<details><summary>✅ <b>2026-12-10T02:10:00Z-hal_dsHdmiIn-llama-01</b>: 7 passed</summary>

File `2026-12-10/llama-01/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/dsHdmiIn.yaml · commit 9b07de3

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Hot plug is reported on each port | 3.38 s |  |
| ✅ | Signal status after select | 1.85 s |  |
| ✅ | EDID version round trip | 0.87 s |  |

</details>

<details><summary>✅ <b>2026-12-10T01:24:00Z-hal_dsAudio-vdev-x86-1</b>: 10 passed, 3 skipped</summary>

File `2026-12-10/vdev-x86-1/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/dsAudio.yaml · commit 9b07de3

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.36 s |  |
| ✅ | Volume ramp on every port | 3.05 s |  |
| ✅ | Stereo modes round trip | 0.98 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ⏭️ | Play a stream at each sample rate | 0.00 s | not supported on a vDevice |
| ⏭️ | ATMOS pass-through | 0.00 s | not supported on a vDevice |

</details>

<details><summary>✅ <b>2026-12-10T01:17:00Z-hal_dsAudio-zebu-04</b>: 12 passed, 1 skipped</summary>

File `2026-12-10/zebu-04/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/dsAudio.yaml · commit 9b07de3

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.36 s |  |
| ✅ | Volume ramp on every port | 3.05 s |  |
| ✅ | Stereo modes round trip | 0.98 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play a stream at each sample rate | 15.5 s |  |
| ✅ | ATMOS pass-through | 10.5 s |  |

</details>

<details><summary>✅ <b>2026-12-10T01:10:00Z-hal_dsAudio-llama-01</b>: 12 passed, 1 skipped</summary>

File `2026-12-10/llama-01/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/dsAudio.yaml · commit 9b07de3

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.36 s |  |
| ✅ | Volume ramp on every port | 3.05 s |  |
| ✅ | Stereo modes round trip | 0.98 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play a stream at each sample rate | 15.5 s |  |
| ✅ | ATMOS pass-through | 10.5 s |  |

</details>

<details><summary>✅ <b>2026-12-09T05:24:00Z-hal_playerHal-vdev-x86-1</b>: 7 passed</summary>

File `2026-12-09/vdev-x86-1/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/vdevice/playerHal.yaml · commit 9b07de3

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.68 s |  |
| ✅ | Seek forward and back | 8.37 s |  |
| ✅ | Switch audio track | 3.60 s |  |
| ✅ | Underflow is reported | 5.30 s |  |

</details>

<details><summary>✅ <b>2026-12-09T05:17:00Z-hal_playerHal-zebu-04</b>: 7 passed</summary>

File `2026-12-09/zebu-04/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/zebu/playerHal.yaml · commit 9b07de3

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.68 s |  |
| ✅ | Seek forward and back | 8.37 s |  |
| ✅ | Switch audio track | 3.60 s |  |
| ✅ | Underflow is reported | 5.30 s |  |

</details>

<details open><summary>❌ <b>2026-12-09T05:10:00Z-hal_playerHal-llama-01</b>: 6 passed, 1 failed</summary>

File `2026-12-09/llama-01/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/llama/playerHal.yaml · commit 9b07de3

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.68 s |  |
| ✅ | Seek forward and back | 8.37 s |  |
| ✅ | Switch audio track | 3.60 s |  |
| ❌ | Underflow is reported | 5.30 s | Expected underflow event within 2000 ms<br>  Actual: none received |

</details>

<details><summary>✅ <b>2026-12-09T04:24:00Z-hal_hdmiCec-vdev-x86-1</b>: 7 passed</summary>

File `2026-12-09/vdev-x86-1/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/vdevice/hdmiCec.yaml · commit 9b07de3

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.66 s |  |
| ✅ | Image View On wakes the TV | 2.33 s |  |
| ✅ | Standby is broadcast | 1.17 s |  |

</details>

<details><summary>✅ <b>2026-12-09T04:17:00Z-hal_hdmiCec-zebu-04</b>: 7 passed</summary>

File `2026-12-09/zebu-04/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/zebu/hdmiCec.yaml · commit 9b07de3

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.66 s |  |
| ✅ | Image View On wakes the TV | 2.33 s |  |
| ✅ | Standby is broadcast | 1.17 s |  |

</details>

<details><summary>✅ <b>2026-12-09T04:10:00Z-hal_hdmiCec-llama-01</b>: 7 passed</summary>

File `2026-12-09/llama-01/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/llama/hdmiCec.yaml · commit 9b07de3

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.66 s |  |
| ✅ | Image View On wakes the TV | 2.33 s |  |
| ✅ | Standby is broadcast | 1.17 s |  |

</details>

<details><summary>✅ <b>2026-12-09T03:24:00Z-hal_deepSleep-vdev-x86-1</b>: 3 passed, 2 skipped</summary>

File `2026-12-09/vdev-x86-1/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/deepSleep.yaml · commit 9b07de3

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ⏭️ | Sleep and wake on timer | 0.00 s | not supported on a vDevice |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details><summary>✅ <b>2026-12-09T03:17:00Z-hal_deepSleep-zebu-04</b>: 4 passed, 1 skipped</summary>

File `2026-12-09/zebu-04/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/deepSleep.yaml · commit 9b07de3

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Sleep and wake on timer | 33.4 s |  |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details><summary>✅ <b>2026-12-09T03:10:00Z-hal_deepSleep-llama-01</b>: 4 passed, 1 skipped</summary>

File `2026-12-09/llama-01/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/deepSleep.yaml · commit 9b07de3

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Sleep and wake on timer | 33.4 s |  |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details open><summary>⚠️ <b>2026-12-09T02:24:00Z-hal_dsHdmiIn-vdev-x86-1</b>: 4 passed, 3 errors</summary>

File `2026-12-09/vdev-x86-1/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/dsHdmiIn.yaml · commit 9b07de3

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ⚠️ | Hot plug is reported on each port | 0.00 s | suite setup failed: no HDMI input on the vDevice |
| ⚠️ | Signal status after select | 0.00 s | suite setup failed: no HDMI input on the vDevice |
| ⚠️ | EDID version round trip | 0.00 s | suite setup failed: no HDMI input on the vDevice |

</details>

<details><summary>✅ <b>2026-12-09T02:17:00Z-hal_dsHdmiIn-zebu-04</b>: 7 passed</summary>

File `2026-12-09/zebu-04/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/dsHdmiIn.yaml · commit 9b07de3

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Hot plug is reported on each port | 3.29 s |  |
| ✅ | Signal status after select | 1.80 s |  |
| ✅ | EDID version round trip | 0.85 s |  |

</details>

<details><summary>✅ <b>2026-12-09T02:10:00Z-hal_dsHdmiIn-llama-01</b>: 7 passed</summary>

File `2026-12-09/llama-01/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/dsHdmiIn.yaml · commit 9b07de3

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Hot plug is reported on each port | 3.29 s |  |
| ✅ | Signal status after select | 1.80 s |  |
| ✅ | EDID version round trip | 0.85 s |  |

</details>

<details><summary>✅ <b>2026-12-09T01:24:00Z-hal_dsAudio-vdev-x86-1</b>: 10 passed, 3 skipped</summary>

File `2026-12-09/vdev-x86-1/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/dsAudio.yaml · commit 9b07de3

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.32 s |  |
| ✅ | Volume ramp on every port | 2.97 s |  |
| ✅ | Stereo modes round trip | 0.95 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ⏭️ | Play a stream at each sample rate | 0.00 s | not supported on a vDevice |
| ⏭️ | ATMOS pass-through | 0.00 s | not supported on a vDevice |

</details>

<details><summary>✅ <b>2026-12-09T01:17:00Z-hal_dsAudio-zebu-04</b>: 12 passed, 1 skipped</summary>

File `2026-12-09/zebu-04/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/dsAudio.yaml · commit 9b07de3

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.32 s |  |
| ✅ | Volume ramp on every port | 2.97 s |  |
| ✅ | Stereo modes round trip | 0.95 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play a stream at each sample rate | 15.1 s |  |
| ✅ | ATMOS pass-through | 10.2 s |  |

</details>

<details><summary>✅ <b>2026-12-09T01:10:00Z-hal_dsAudio-llama-01</b>: 12 passed, 1 skipped</summary>

File `2026-12-09/llama-01/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/dsAudio.yaml · commit 9b07de3

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.32 s |  |
| ✅ | Volume ramp on every port | 2.97 s |  |
| ✅ | Stereo modes round trip | 0.95 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play a stream at each sample rate | 15.1 s |  |
| ✅ | ATMOS pass-through | 10.2 s |  |

</details>

<details><summary>✅ <b>2026-12-08T05:24:00Z-hal_playerHal-vdev-x86-1</b>: 7 passed</summary>

File `2026-12-08/vdev-x86-1/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/vdevice/playerHal.yaml · commit 4f1c2a9

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.49 s |  |
| ✅ | Seek forward and back | 8.14 s |  |
| ✅ | Switch audio track | 3.50 s |  |
| ✅ | Underflow is reported | 5.15 s |  |

</details>

<details><summary>✅ <b>2026-12-08T05:17:00Z-hal_playerHal-zebu-04</b>: 7 passed</summary>

File `2026-12-08/zebu-04/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/zebu/playerHal.yaml · commit 4f1c2a9

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.49 s |  |
| ✅ | Seek forward and back | 8.14 s |  |
| ✅ | Switch audio track | 3.50 s |  |
| ✅ | Underflow is reported | 5.15 s |  |

</details>

<details open><summary>❌ <b>2026-12-08T05:10:00Z-hal_playerHal-llama-01</b>: 6 passed, 1 failed</summary>

File `2026-12-08/llama-01/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/llama/playerHal.yaml · commit 4f1c2a9

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.49 s |  |
| ✅ | Seek forward and back | 8.14 s |  |
| ✅ | Switch audio track | 3.50 s |  |
| ❌ | Underflow is reported | 5.15 s | Expected underflow event within 2000 ms<br>  Actual: none received |

</details>

<details><summary>✅ <b>2026-12-08T04:24:00Z-hal_hdmiCec-vdev-x86-1</b>: 7 passed</summary>

File `2026-12-08/vdev-x86-1/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/vdevice/hdmiCec.yaml · commit 4f1c2a9

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.53 s |  |
| ✅ | Image View On wakes the TV | 2.27 s |  |
| ✅ | Standby is broadcast | 1.13 s |  |

</details>

<details open><summary>❌ <b>2026-12-08T04:17:00Z-hal_hdmiCec-zebu-04</b>: 6 passed, 1 failed</summary>

File `2026-12-08/zebu-04/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/zebu/hdmiCec.yaml · commit 4f1c2a9

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ❌ | Ping every logical address | 4.53 s | Expected: ack from address 4<br>  Actual: no ack after 3 retries |
| ✅ | Image View On wakes the TV | 2.27 s |  |
| ✅ | Standby is broadcast | 1.13 s |  |

</details>

<details><summary>✅ <b>2026-12-08T04:10:00Z-hal_hdmiCec-llama-01</b>: 7 passed</summary>

File `2026-12-08/llama-01/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/llama/hdmiCec.yaml · commit 4f1c2a9

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.53 s |  |
| ✅ | Image View On wakes the TV | 2.27 s |  |
| ✅ | Standby is broadcast | 1.13 s |  |

</details>

<details><summary>✅ <b>2026-12-08T03:24:00Z-hal_deepSleep-vdev-x86-1</b>: 3 passed, 2 skipped</summary>

File `2026-12-08/vdev-x86-1/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/deepSleep.yaml · commit 4f1c2a9

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ⏭️ | Sleep and wake on timer | 0.00 s | not supported on a vDevice |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details><summary>✅ <b>2026-12-08T03:17:00Z-hal_deepSleep-zebu-04</b>: 4 passed, 1 skipped</summary>

File `2026-12-08/zebu-04/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/deepSleep.yaml · commit 4f1c2a9

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Sleep and wake on timer | 32.4 s |  |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details><summary>✅ <b>2026-12-08T03:10:00Z-hal_deepSleep-llama-01</b>: 4 passed, 1 skipped</summary>

File `2026-12-08/llama-01/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/deepSleep.yaml · commit 4f1c2a9

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Sleep and wake on timer | 32.4 s |  |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details open><summary>⚠️ <b>2026-12-08T02:24:00Z-hal_dsHdmiIn-vdev-x86-1</b>: 4 passed, 3 errors</summary>

File `2026-12-08/vdev-x86-1/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/dsHdmiIn.yaml · commit 4f1c2a9

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ⚠️ | Hot plug is reported on each port | 0.00 s | suite setup failed: no HDMI input on the vDevice |
| ⚠️ | Signal status after select | 0.00 s | suite setup failed: no HDMI input on the vDevice |
| ⚠️ | EDID version round trip | 0.00 s | suite setup failed: no HDMI input on the vDevice |

</details>

<details><summary>✅ <b>2026-12-08T02:17:00Z-hal_dsHdmiIn-zebu-04</b>: 7 passed</summary>

File `2026-12-08/zebu-04/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/dsHdmiIn.yaml · commit 4f1c2a9

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Hot plug is reported on each port | 3.19 s |  |
| ✅ | Signal status after select | 1.75 s |  |
| ✅ | EDID version round trip | 0.82 s |  |

</details>

<details><summary>✅ <b>2026-12-08T02:10:00Z-hal_dsHdmiIn-llama-01</b>: 7 passed</summary>

File `2026-12-08/llama-01/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/dsHdmiIn.yaml · commit 4f1c2a9

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Hot plug is reported on each port | 3.19 s |  |
| ✅ | Signal status after select | 1.75 s |  |
| ✅ | EDID version round trip | 0.82 s |  |

</details>

<details open><summary>❌ <b>2026-12-08T01:24:00Z-hal_dsAudio-vdev-x86-1</b>: 9 passed, 1 failed, 3 skipped</summary>

File `2026-12-08/vdev-x86-1/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/dsAudio.yaml · commit 4f1c2a9

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ❌ | Set volume rejects out-of-range value | 0.00 s | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.29 s |  |
| ✅ | Volume ramp on every port | 2.88 s |  |
| ✅ | Stereo modes round trip | 0.93 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ⏭️ | Play a stream at each sample rate | 0.00 s | not supported on a vDevice |
| ⏭️ | ATMOS pass-through | 0.00 s | not supported on a vDevice |

</details>

<details open><summary>❌ <b>2026-12-08T01:17:00Z-hal_dsAudio-zebu-04</b>: 11 passed, 1 failed, 1 skipped</summary>

File `2026-12-08/zebu-04/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/dsAudio.yaml · commit 4f1c2a9

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ❌ | Set volume rejects out-of-range value | 0.00 s | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.29 s |  |
| ✅ | Volume ramp on every port | 2.88 s |  |
| ✅ | Stereo modes round trip | 0.93 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play a stream at each sample rate | 14.6 s |  |
| ✅ | ATMOS pass-through | 9.89 s |  |

</details>

<details open><summary>❌ <b>2026-12-08T01:10:00Z-hal_dsAudio-llama-01</b>: 11 passed, 1 failed, 1 skipped</summary>

File `2026-12-08/llama-01/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/dsAudio.yaml · commit 4f1c2a9

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ❌ | Set volume rejects out-of-range value | 0.00 s | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.29 s |  |
| ✅ | Volume ramp on every port | 2.88 s |  |
| ✅ | Stereo modes round trip | 0.93 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play a stream at each sample rate | 14.6 s |  |
| ✅ | ATMOS pass-through | 9.89 s |  |

</details>

<details><summary>✅ <b>2026-12-07T05:24:00Z-hal_playerHal-vdev-x86-1</b>: 7 passed</summary>

File `2026-12-07/vdev-x86-1/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/vdevice/playerHal.yaml · commit 4f1c2a9

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.30 s |  |
| ✅ | Seek forward and back | 7.90 s |  |
| ✅ | Switch audio track | 3.40 s |  |
| ✅ | Underflow is reported | 5.00 s |  |

</details>

<details><summary>✅ <b>2026-12-07T05:17:00Z-hal_playerHal-zebu-04</b>: 7 passed</summary>

File `2026-12-07/zebu-04/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/zebu/playerHal.yaml · commit 4f1c2a9

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.30 s |  |
| ✅ | Seek forward and back | 7.90 s |  |
| ✅ | Switch audio track | 3.40 s |  |
| ✅ | Underflow is reported | 5.00 s |  |

</details>

<details open><summary>❌ <b>2026-12-07T05:10:00Z-hal_playerHal-llama-01</b>: 6 passed, 1 failed</summary>

File `2026-12-07/llama-01/playerHal.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/llama/playerHal.yaml · commit 4f1c2a9

Interface coverage: **45 of 47** functions tested: not tested `setPlaybackRate`, `setVideoMute`.

**L1 player** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Create and destroy | 0.01 s |  |
| ✅ | Open rejects an empty URL | 0.00 s |  |
| ✅ | Set volume rejects out-of-range value | 0.00 s |  |

**L2 player** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play, pause and resume | 6.30 s |  |
| ✅ | Seek forward and back | 7.90 s |  |
| ✅ | Switch audio track | 3.40 s |  |
| ❌ | Underflow is reported | 5.00 s | Expected underflow event within 2000 ms<br>  Actual: none received |

</details>

<details><summary>✅ <b>2026-12-07T04:24:00Z-hal_hdmiCec-vdev-x86-1</b>: 7 passed</summary>

File `2026-12-07/vdev-x86-1/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/vdevice/hdmiCec.yaml · commit 4f1c2a9

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.40 s |  |
| ✅ | Image View On wakes the TV | 2.20 s |  |
| ✅ | Standby is broadcast | 1.10 s |  |

</details>

<details><summary>✅ <b>2026-12-07T04:17:00Z-hal_hdmiCec-zebu-04</b>: 7 passed</summary>

File `2026-12-07/zebu-04/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/zebu/hdmiCec.yaml · commit 4f1c2a9

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.40 s |  |
| ✅ | Image View On wakes the TV | 2.20 s |  |
| ✅ | Standby is broadcast | 1.10 s |  |

</details>

<details><summary>✅ <b>2026-12-07T04:10:00Z-hal_hdmiCec-llama-01</b>: 7 passed</summary>

File `2026-12-07/llama-01/hdmiCec.yaml` · written by ut-core 5.2.0 (gtest) · profile profiles/llama/hdmiCec.yaml · commit 4f1c2a9

Interface coverage: **20 of 21** functions tested: not tested `HdmiCecSetRxCallback`.

**L1 hdmiCec** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Open and close | 0.00 s |  |
| ✅ | Get logical address | 0.00 s |  |
| ✅ | Add logical address rejects a bad address | 0.00 s |  |
| ✅ | Transmit rejects a null buffer | 0.00 s |  |

**L2 hdmiCec** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Ping every logical address | 4.40 s |  |
| ✅ | Image View On wakes the TV | 2.20 s |  |
| ✅ | Standby is broadcast | 1.10 s |  |

</details>

<details><summary>✅ <b>2026-12-07T03:24:00Z-hal_deepSleep-vdev-x86-1</b>: 3 passed, 2 skipped</summary>

File `2026-12-07/vdev-x86-1/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/deepSleep.yaml · commit 4f1c2a9

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ⏭️ | Sleep and wake on timer | 0.00 s | not supported on a vDevice |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details><summary>✅ <b>2026-12-07T03:17:00Z-hal_deepSleep-zebu-04</b>: 4 passed, 1 skipped</summary>

File `2026-12-07/zebu-04/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/deepSleep.yaml · commit 4f1c2a9

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Sleep and wake on timer | 31.5 s |  |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details><summary>✅ <b>2026-12-07T03:10:00Z-hal_deepSleep-llama-01</b>: 4 passed, 1 skipped</summary>

File `2026-12-07/llama-01/deepSleep.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/deepSleep.yaml · commit 4f1c2a9

Interface coverage: **12 of 12** functions tested.

**L1 deepSleep** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Set wake-up time rejects zero | 0.00 s |  |
| ✅ | Get last wake-up reason | 0.00 s |  |

**L2 deepSleep** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Sleep and wake on timer | 31.5 s |  |
| ⏭️ | Sleep and wake on IR key | 0.00 s | needs a person to press a key (HUMAN_L2) |

</details>

<details open><summary>⚠️ <b>2026-12-07T02:24:00Z-hal_dsHdmiIn-vdev-x86-1</b>: 4 passed, 3 errors</summary>

File `2026-12-07/vdev-x86-1/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/dsHdmiIn.yaml · commit 4f1c2a9

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ⚠️ | Hot plug is reported on each port | 0.00 s | suite setup failed: no HDMI input on the vDevice |
| ⚠️ | Signal status after select | 0.00 s | suite setup failed: no HDMI input on the vDevice |
| ⚠️ | EDID version round trip | 0.00 s | suite setup failed: no HDMI input on the vDevice |

</details>

<details><summary>✅ <b>2026-12-07T02:17:00Z-hal_dsHdmiIn-zebu-04</b>: 7 passed</summary>

File `2026-12-07/zebu-04/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/dsHdmiIn.yaml · commit 4f1c2a9

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Hot plug is reported on each port | 3.10 s |  |
| ✅ | Signal status after select | 1.70 s |  |
| ✅ | EDID version round trip | 0.80 s |  |

</details>

<details><summary>✅ <b>2026-12-07T02:10:00Z-hal_dsHdmiIn-llama-01</b>: 7 passed</summary>

File `2026-12-07/llama-01/dsHdmiIn.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/dsHdmiIn.yaml · commit 4f1c2a9

Interface coverage: **37 of 38** functions tested: not tested `dsHdmiInSetVRRSupport`.

**L1 dsHdmiIn** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get number of inputs | 0.00 s |  |
| ✅ | Select port rejects a bad port | 0.00 s |  |
| ✅ | Get supported game features | 0.00 s |  |

**L2 dsHdmiIn** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Hot plug is reported on each port | 3.10 s |  |
| ✅ | Signal status after select | 1.70 s |  |
| ✅ | EDID version round trip | 0.80 s |  |

</details>

<details open><summary>❌ <b>2026-12-07T01:24:00Z-hal_dsAudio-vdev-x86-1</b>: 9 passed, 1 failed, 3 skipped</summary>

File `2026-12-07/vdev-x86-1/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/vdevice/dsAudio.yaml · commit 4f1c2a9

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ❌ | Set volume rejects out-of-range value | 0.00 s | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.25 s |  |
| ✅ | Volume ramp on every port | 2.80 s |  |
| ✅ | Stereo modes round trip | 0.90 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ⏭️ | Play a stream at each sample rate | 0.00 s | not supported on a vDevice |
| ⏭️ | ATMOS pass-through | 0.00 s | not supported on a vDevice |

</details>

<details open><summary>❌ <b>2026-12-07T01:17:00Z-hal_dsAudio-zebu-04</b>: 11 passed, 1 failed, 1 skipped</summary>

File `2026-12-07/zebu-04/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/zebu/dsAudio.yaml · commit 4f1c2a9

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ❌ | Set volume rejects out-of-range value | 0.00 s | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.25 s |  |
| ✅ | Volume ramp on every port | 2.80 s |  |
| ✅ | Stereo modes round trip | 0.90 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play a stream at each sample rate | 14.2 s |  |
| ✅ | ATMOS pass-through | 9.60 s |  |

</details>

<details open><summary>❌ <b>2026-12-07T01:10:00Z-hal_dsAudio-llama-01</b>: 11 passed, 1 failed, 1 skipped</summary>

File `2026-12-07/llama-01/dsAudio.yaml` · written by ut-core 5.2.0 (cunit) · profile profiles/llama/dsAudio.yaml · commit 4f1c2a9

Interface coverage: **61 of 64** functions tested: not tested `dsAudioGetMS12Caps`, `dsAudioSetMS12Profile`, `dsGetAudioDelay`.

**L1 dsAudio** (L1)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Initialise and terminate | 0.00 s |  |
| ✅ | Get audio port returns a valid handle | 0.01 s |  |
| ✅ | Get audio port rejects a bad index | 0.00 s |  |
| ❌ | Set volume rejects out-of-range value | 0.00 s | UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0 |
| ✅ | Get and set mute | 0.01 s |  |
| ✅ | Get encoding | 0.00 s |  |
| ✅ | Get stereo mode | 0.00 s |  |

**L2 dsAudio** (L2)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Mute and unmute every port | 1.25 s |  |
| ✅ | Volume ramp on every port | 2.80 s |  |
| ✅ | Stereo modes round trip | 0.90 s |  |
| ⏭️ | MS12 profiles | 0.00 s | platform profile: MS12 not supported |

**L3 dsAudio** (L3)

| | Test | Duration | Message |
|---|---|---:|---|
| ✅ | Play a stream at each sample rate | 14.2 s |  |
| ✅ | ATMOS pass-through | 9.60 s |  |

</details>
