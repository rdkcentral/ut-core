---
marp: true
theme: default
paginate: true
size: 16:9
style: |
  section { font-size: 24px; }
  h1 { font-size: 38px; }
  table { font-size: 19px; }
  pre { font-size: 18px; }
---

<!--
  Copyright 2026 RDK Management

  Licensed under the Apache License, Version 2.0 (the "License");
  you may not use this file except in compliance with the License.
  You may obtain a copy of the License at

  http://www.apache.org/licenses/LICENSE-2.0

  Unless required by applicable law or agreed to in writing, software
  distributed under the License is distributed on an "AS IS" BASIS,
  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
  See the License for the specific language governing permissions and
  limitations under the License.

  SPDX-License-Identifier: Apache-2.0
-->

# Testing from the bottom up

ut-core, ut-control, ut-raft and python_raft: how a brick's tests run, and what is planned

<!--
Twenty minutes. Bottom up: the ladder, the suite binary on the target, the host tools that drive it, how results come out today, then the planned work with its tickets. Anything planned is marked and dashed in the diagrams.
-->

---

# What is it?

- **ut-core**: the C/C++ test framework built into every suite binary (CUnit or GTest)
- **ut-control**: on the same target, lets a test be driven and checked from outside
- **ut-raft and python_raft**: on the test host, drive the suite and the device's consoles
- Together they run a brick's tests, from L1 on the build host to L5 at the wall gate

<!--
Four repos, one job: prove a brick works, at every rung of the ladder. ut-core is the part inside the suite binary; the rest drive it.
-->

---

# The big picture of testing

![w:1150](../diagrams/big_picture.svg)

- Highlighted: the suite binary, built from ut-core and ut-control, testing one brick
- Dashed: planned, with its ticket

<!--
Testing ends at the highlighted box: the suite binary on the device. This talk works up from there to the host tools and xts.
-->

---

# The test ladder

![w:1150](../diagrams/test_ladder.svg)

- L1 to L4: engineering suites, the developer's, before any commit
- L5: end to end, run by the Layer Release Manager at the wall gate

<!--
From the Brick Model test strategy and section 5 of the developer guide; read them for the rules. Rungs 1 and 2 are the same L1 to L3 suite, first in the jig on the build host, then on the target with the brick isolated. Rungs 3 and 4 add the group, then the whole layer. A failure on any rung goes back to the jig as a new brick test.
-->

---

# Two roles

![w:1150](../diagrams/roles.svg)

<!--
Target test code: the suite binary, linked with ut-core and ut-control and the brick under test. Host control: python_raft provides sessions and devices; ut-raft drives the binary's menu over a python_raft console. The RAFT test script lives in the suite's own repo.
-->

---

# The suite binary

![w:1050](../diagrams/suite_binary.svg)

<!--
UT_init parses the options and opens the profile. Suites are registered with a group ID, so -e and -d switch groups on and off. Console mode is the default and is what ut-raft drives. Basic writes to stdout. Automated, -a, writes JUnit XML. -l moves the log directory from /tmp.
-->

---

# Running it on the target

```sh
./run.sh -p profiles/sink/Sink_AudioSettings.yaml          # console menu
./run.sh -p profiles/sink/Sink_AudioSettings.yaml -b       # all suites, stdout
./run.sh -p profiles/sink/Sink_AudioSettings.yaml -a       # all suites, JUnit XML
./run.sh -p profiles/sink/Sink_AudioSettings.yaml -a -d 2 -l /tmp/run1/
```

| Build | Backend | Registers with |
| --- | --- | --- |
| `make` | CUnit 2.1-3 | `UT_add_suite_withGroupID`, `UT_add_test` |
| `make VARIANT=CPP` | GoogleTest + GoogleMock 1.15.2 | `UT_ADD_TEST_TO_GROUP`, `UT_ADD_TEST` |

<!--
run.sh sets LD_LIBRARY_PATH and makes the profile path absolute, then starts hal_test. The same UT_ASSERT macros work on both backends, with the differences listed in ut-core's AGENTS.md.
-->

---

# Test groups and profiles

| `-e`/`-d` | Group | | `-e`/`-d` | Group |
| --- | --- | --- | --- | --- |
| 1 | `UT_TESTS_L1` | | 5-7 | `UT_TESTS_HUMAN_L2`-`L4` |
| 2 | `UT_TESTS_L2` | | 8 | `UT_TESTS_VDEVICE` |
| 3 | `UT_TESTS_L3` | | 9 | `UT_TESTS_UNKNOWN` |
| 4 | `UT_TESTS_L4`: module control, not a suite | | | |

- `UT_TESTS_L4` vs the Brick Model's L4: open, [ut-core #279](https://github.com/rdkcentral/ut-core/issues/279)
- Profile: YAML or JSON per platform, `-p`; read with `UT_KVP_PROFILE_GET_*`
- Assert against it: `UT_ASSERT_KVP_EQUAL_PROFILE_*("dsAudio/ports/0/name")`

<!--
The group IDs are the enum in include/ut.h. Group 4 today is module control, start and stop, and is not run as a suite; the Brick Model's L4 is interoperation, performance, memory and worst case. Issue 279 picks one meaning for the results file. Profiles carry what each platform supports, so one suite serves every platform.
-->

---

# ut-control: the control plane

![h:480](../diagrams/control_plane.svg)

<!--
For L3 tests that need an outside event. The test starts a control plane from ut-control inside the binary: an HTTP and WebSocket server on a port it picks. The host's utPlaneController writes a curl POST of YAML to localhost on the target's console. The callback hands the message to the test.
-->

---

# ut-raft drives the menu

![h:520](../diagrams/menu_drive.svg)

<!--
ut-raft reads a suite YAML: the execute command, the type, UT-C or UT-G, and suites by name. It finds suites and tests by name in the numbered menu, runs them, and parses the Run Summary. The answer is True, False, SKIPPED or None. Open bugs: ut-raft 112, a prompt answer never sent, and 113, read_until with no timeout. PR 116 fixes run() not passing the execute command.
-->

---

# python_raft: racks, slots, devices

![w:950](../diagrams/targets.svg)

- `./example_test.py --config rack_config.yml --rack rack1 --slot 1`
- Per device: `consoles`, `powerSwitch`, `remoteController`, `hdmiCECController`, `avSyncController`; global `capture`
- vDevice is one more device in a slot: same suite, same test

<!--
A test is a Python script with a rack config. python_raft turns each device entry into a session or a controller. Logs land under logs, date and time, rack, slot. vDevice runs on x86-64 and is reached over ssh, so nothing in the test changes. Planned: the allocator holds vDevice slots beside real ones, xts_allocator_server 42. The example rack config lists two types the code doesn't accept: python_raft 251.
-->

---

# Results today

![w:1150](../diagrams/results_today.svg)

<!--
CUnit -a writes root-Results.xml and root-Listing.xml with time zero for every test; GoogleTest writes root-report.xml with real times. The host never reads either. ut-raft parses the console and needs a gtest flag to do it. python_raft logs STEP_RESULT lines and dump_stepResults makes a CSV per test.
-->

---

# Planned: the common results file

![w:1150](../diagrams/results_planned.svg)

- [ut-core #273](https://github.com/rdkcentral/ut-core/issues/273) schema, [#274](https://github.com/rdkcentral/ut-core/issues/274) `-r` · [ut-raft #111](https://github.com/rdkcentral/ut-raft/issues/111) · [python_raft #246](https://github.com/rdkcentral/python_raft/issues/246), [#247](https://github.com/rdkcentral/python_raft/issues/247)

<!--
One YAML file, test-results/1, defined once in ut-core and pinned by the others as a small package. Both backends write it with -r, with real durations. ut-raft copies it back instead of parsing text, and drops the gtest flag. python_raft merges a run and adds the device. xts ut-core results show, diff and flaky read it.
-->

---

# Planned: coverage, test record, PR check

![h:500](../diagrams/test_record.svg)

[ut-core #272](https://github.com/rdkcentral/ut-core/issues/272) coverage build · [#275](https://github.com/rdkcentral/ut-core/issues/275) coverage, affected · [#276](https://github.com/rdkcentral/ut-core/issues/276) record · [#277](https://github.com/rdkcentral/ut-core/issues/277) PR check

<!--
The rules are the test strategy's pull request check. The runner writes a record tied to the tree hash and package hashes, with coverage from a second, coverage-enabled build of the same tree. CI checks the record in seconds rather than rerunning the tests, and reruns a random share in full.
-->

---

# Planned: a suite on a target

![w:1150](../diagrams/suite_life.svg)

- Gate: passes on known good, new tests fail on known bad: [ut-core #278](https://github.com/rdkcentral/ut-core/issues/278)
- Install by exact file name, `Depends` checked, never replace a brick; remove after: [python_raft #248](https://github.com/rdkcentral/python_raft/issues/248)

<!--
A test suite is a brick. Before a version is stamped it must pass on a known-good build and its new tests must fail on the known-bad one. On a rig it is installed by exact file name after its Depends are checked, and removed afterwards.
-->

---

# Planned: the developer's loop on a target

![h:500](../diagrams/dev_target.svg)

<!--
python_raft 249 adds deploy and reset: copy the changed brick by push, pull or file copy, do the smallest restart, and later put the released bricks back. 248 adds suite install and remove. The same commands on a real device and a vDevice.
-->

---

# How xts runs it all

![h:480](../diagrams/xts_runs.svg)

<!--
xts is a generic runner; each repo ships its commands. Today: the allocator's commands. ut-raft's test.xts is in PR 116; a reusable CI workflow to run any repo's test.xts is xts_core 95 and ut-raft 115. xts ut-core and xts raft come with 273, 275, 277, 278 and 246, 248, 249. How xts works is a separate talk: xts_core 97.
-->

---

# Where to read more

- [Testing from the bottom up](https://github.com/rdkcentral/ut-core/blob/develop/docs/testing_bottom_up.md): the full document, every ticket
- [Whitepaper: Test strategy in the Brick Model](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Whitepaper:-Test-strategy-in-the-Brick-Model-%E2%80%94-a-failure-becomes-a-brick-test)
- [Developer guide: working with bricks](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Developer-guide:-working-with-bricks)
- [Whitepaper: vDevice in the Brick Model](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Whitepaper:-vDevice-in-the-Brick-Model-%E2%80%94-a-vendor-wall-on-virtual-hardware)
- [ut-raft: utCFramework manual](https://github.com/rdkcentral/ut-raft/wiki/utCFramework-Manual-(utSuiteNavigator.py)) · [python_raft wiki](https://github.com/rdkcentral/python_raft/wiki)
- [xts_core #97: Presentation: how xts works](https://github.com/rdkcentral/xts_core/issues/97)

<!--
The papers set the rules; the document maps the tools to them, with a ticket for every gap.
-->
