# /*
#  * If not stated otherwise in this file or this component's LICENSE file the
#  * following copyright and licenses apply:
#  *
#  * Copyright 2026 RDK Management
#  *
#  * Licensed under the Apache License, Version 2.0 (the "License");
#  * you may not use this file except in compliance with the License.
#  * You may obtain a copy of the License at
#  *
#  * http://www.apache.org/licenses/LICENSE-2.0
#  *
#  * Unless required by applicable law or agreed to in writing, software
#  * distributed under the License is distributed on an "AS IS" BASIS,
#  * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#  * See the License for the specific language governing permissions and
#  * limitations under the License.
#  */
"""Write the example results history in examples/history/.

Five nights of ut-core runs: five HAL modules, built with CUnit or
GoogleTest, on two devices and one vDevice. The output is fixed (no
random numbers, no clock), so running this again changes nothing:

    python3 make_history.py            # from tools/results/examples
    ut-results html history -o overview.html
    ut-results markdown history -o overview.md

One test fails every other night on one device (flaky), one suite's
setup fails on the vDevice (errors), and a few tests are skipped where
the platform does not support them.
"""

import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / "src"))
from ut_results import dump, validate

NIGHTS = ["2026-12-07", "2026-12-08", "2026-12-09", "2026-12-10", "2026-12-11"]
COMMITS = ["4f1c2a9", "4f1c2a9", "9b07de3", "9b07de3", "c2e81f0"]
TARGETS = [
    {"platform": "llama", "device": "llama-01", "software": "rdk-e-2.3", "arch": "armv7at2hf-neon", "kind": "device"},
    {"platform": "zebu", "device": "zebu-04", "software": "rdk-e-2.3", "arch": "aarch64", "kind": "device"},
    {"platform": "vdevice", "device": "vdev-x86-1", "software": "rdk-e-2.3", "arch": "x86_64", "kind": "vdevice"},
]

# module: (backend, interface functions, untested functions, suites)
# a suite is (name, level, [tests]); a test is (name, seconds)
MODULES = {
    "dsAudio": ("cunit", 64, ["dsAudioGetMS12Caps", "dsAudioSetMS12Profile", "dsGetAudioDelay"], [
        ("L1 dsAudio", "L1", [("Initialise and terminate", 0.004), ("Get audio port returns a valid handle", 0.006),
                              ("Get audio port rejects a bad index", 0.002), ("Set volume rejects out-of-range value", 0.003),
                              ("Get and set mute", 0.005), ("Get encoding", 0.004), ("Get stereo mode", 0.004)]),
        ("L2 dsAudio", "L2", [("Mute and unmute every port", 1.25), ("Volume ramp on every port", 2.8),
                              ("Stereo modes round trip", 0.9), ("MS12 profiles", 0.0)]),
        ("L3 dsAudio", "L3", [("Play a stream at each sample rate", 14.2), ("ATMOS pass-through", 9.6)]),
    ]),
    "dsHdmiIn": ("cunit", 38, ["dsHdmiInSetVRRSupport"], [
        ("L1 dsHdmiIn", "L1", [("Initialise and terminate", 0.003), ("Get number of inputs", 0.002),
                               ("Select port rejects a bad port", 0.002), ("Get supported game features", 0.004)]),
        ("L2 dsHdmiIn", "L2", [("Hot plug is reported on each port", 3.1), ("Signal status after select", 1.7),
                               ("EDID version round trip", 0.8)]),
    ]),
    "deepSleep": ("cunit", 12, [], [
        ("L1 deepSleep", "L1", [("Initialise and terminate", 0.002), ("Set wake-up time rejects zero", 0.001),
                                ("Get last wake-up reason", 0.002)]),
        ("L2 deepSleep", "L2", [("Sleep and wake on timer", 31.5), ("Sleep and wake on IR key", 0.0)]),
    ]),
    "hdmiCec": ("gtest", 21, ["HdmiCecSetRxCallback"], [
        ("L1 hdmiCec", "L1", [("Open and close", 0.004), ("Get logical address", 0.003),
                              ("Add logical address rejects a bad address", 0.002), ("Transmit rejects a null buffer", 0.002)]),
        ("L2 hdmiCec", "L2", [("Ping every logical address", 4.4), ("Image View On wakes the TV", 2.2),
                              ("Standby is broadcast", 1.1)]),
    ]),
    "playerHal": ("gtest", 47, ["setPlaybackRate", "setVideoMute"], [
        ("L1 player", "L1", [("Create and destroy", 0.01), ("Open rejects an empty URL", 0.003),
                             ("Set volume rejects out-of-range value", 0.002)]),
        ("L2 player", "L2", [("Play, pause and resume", 6.3), ("Seek forward and back", 7.9),
                             ("Switch audio track", 3.4), ("Underflow is reported", 5.0)]),
    ]),
}

SKIPPED = {("dsAudio", "MS12 profiles"): "platform profile: MS12 not supported",
           ("deepSleep", "Sleep and wake on IR key"): "needs a person to press a key (HUMAN_L2)"}
NOT_ON_VDEVICE = {"L3 dsAudio", "L2 deepSleep"}


def outcome(module, suite, test, night, target):
    """Return (status, message, location) for one test on one night and target."""
    if (module, test) in SKIPPED:
        return "skipped", SKIPPED[(module, test)], None
    if target["kind"] == "vdevice" and suite in NOT_ON_VDEVICE:
        return "skipped", "not supported on a vDevice", None
    if module == "dsHdmiIn" and target["kind"] == "vdevice" and suite == "L2 dsHdmiIn":
        return "error", "suite setup failed: no HDMI input on the vDevice", "test_l2_dsHdmiIn.c:88"
    if module == "dsAudio" and test == "Set volume rejects out-of-range value" and night < 2:
        return "failed", "UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0", "test_l1_dsAudio.c:412"
    if module == "hdmiCec" and test == "Ping every logical address" and target["device"] == "zebu-04" and night % 2:
        return "failed", "Expected: ack from address 4\n  Actual: no ack after 3 retries", "test_l2_hdmiCec.cpp:131"
    if module == "playerHal" and test == "Underflow is reported" and target["platform"] == "llama":
        return "failed", "Expected underflow event within 2000 ms\n  Actual: none received", "test_l2_player.cpp:244"
    return "passed", None, None


def run_file(module, night, target):
    backend, functions, untested, suites = MODULES[module]
    totals = {"passed": 0, "failed": 0, "skipped": 0, "errors": 0}
    out_suites, elapsed = [], 0.0
    for suite, level, tests in suites:
        out_tests = []
        for test, seconds in tests:
            status, message, location = outcome(module, suite, test, night, target)
            seconds = 0.0 if status in ("skipped", "error") else round(seconds * (1 + 0.03 * night), 3)
            entry = {"name": test, "status": status, "duration_s": seconds}
            if message:
                entry["message"] = message
            if location:
                entry["location"] = location
            out_tests.append(entry)
            totals["errors" if status == "error" else status] += 1
            elapsed += seconds
        out_suites.append({"name": suite, "level": level, "tests": out_tests})
    hour = 1 + list(MODULES).index(module)
    started = f"{NIGHTS[night]}T0{hour}:{10 + 7 * TARGETS.index(target):02d}:00Z"
    binary = f"hal_{module}"
    return {
        "schema": "test-results/1",
        "run": {
            "id": f"{started}-{binary}-{target['device']}",
            "started": started,
            "duration_s": round(elapsed + 1.5, 3),
            "producer": {"name": "ut-core", "version": "5.2.0", "backend": backend},
            "target": {**target, "hostname": target["device"]},
            "profile": [f"profiles/{target['platform']}/{module}.yaml"],
            "commit": COMMITS[night],
        },
        "totals": totals,
        "interface_coverage": {"functions": functions, "tested": functions - len(untested), "untested": untested},
        "suites": out_suites,
    }


def main():
    out = pathlib.Path(__file__).resolve().parent / "history"
    count = 0
    for night, day in enumerate(NIGHTS):
        for target in TARGETS:
            for module in MODULES:
                document = validate(run_file(module, night, target))
                path = out / day / target["device"] / f"{module}.yaml"
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text("# Example only: written by make_history.py.\n" + dump(document), encoding="utf-8")
                count += 1
    print(f"wrote {count} results files under {out}")


if __name__ == "__main__":
    main()
