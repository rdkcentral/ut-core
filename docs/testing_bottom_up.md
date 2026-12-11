<!-- Source of the wiki page "Testing from the bottom up". Edit it here; the wiki copy is overwritten. -->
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

How a brick's tests are written, run and reported, from the test code on the target up to the commands that drive it from the host. The rules come from the Brick Model papers, which this page links and does not restate: [Whitepaper: Test strategy in the Brick Model](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Whitepaper:-Test-strategy-in-the-Brick-Model-%E2%80%94-a-failure-becomes-a-brick-test) and [Developer guide: working with bricks](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Developer-guide:-working-with-bricks).

Anything not built yet is marked **Planned** and links its GitHub issue. In the diagrams, planned parts have a dashed outline.

## The big picture of testing

Where this fits among everything that runs a test. The highlighted box is the suite binary, built from ut-core and ut-control, testing one brick; dashed parts are planned.

```mermaid
flowchart LR
  subgraph who["Who runs tests"]
    direction TB
    dev(["Developer<br/>L1 to L4, before commit"])
    lrm(["Layer Release Manager<br/>L5, at the wall gate"])
    ci(["CI job"])
    agent(["AI agent<br/>over MCP, xts_core #84"])
  end
  xts["xts<br/>one command runner<br/>for every framework"]
  subgraph host["Test host"]
    raft["ut-raft + python_raft<br/>drive the suite menu,<br/>rack config, consoles"]
  end
  alloc["XTS allocator<br/>books a device,<br/>gives it back"]
  subgraph box["Device: real in a rack, or vDevice (xts_allocator_server #42)"]
    direction TB
    suite["Suite binary<br/>ut-core + ut-control"]
    brick["Brick under test"]
    suite --> brick
  end
  results[("Results<br/>one file, ut-core #273")]
  dev --> xts
  lrm --> xts
  ci --> xts
  agent -.-> xts
  xts -->|"book, release"| alloc
  alloc -->|"slot"| box
  xts -->|"run suites"| raft
  raft -->|"console"| suite
  suite -.-> results
  classDef planned stroke-dasharray: 6 4,stroke:#888,color:#555
  classDef here fill:#fff3b0,stroke:#b8860b,stroke-width:3px
  class agent,results planned
  class suite here
```

## The test ladder

```mermaid
flowchart LR
    subgraph DEV["Developer · many times, before any commit"]
        direction LR
        R1["Rung 1 · L1 to L3<br/>jig on the build host"]
        R2["Rung 2 · L1 to L3<br/>jig on the target,<br/>brick isolated"]
        R3["Rung 3 · L4 group<br/>target, with the bricks<br/>it works with"]
        R4["Rung 4 · L4 layer<br/>target, with the<br/>whole layer"]
    end
    subgraph LRM["Layer Release Manager"]
        R5["Rung 5 · L5<br/>assembled image,<br/>wall gate integration test"]
    end
    R1 --> R2 --> R3 --> R4 --> R5
```

| Rung | Level | Runs on | Owned and run by | Tools |
| --- | --- | --- | --- | --- |
| 1 | L1 to L3 | The jig, on the build host | The brick's developer | ut-core suite binary |
| 2 | L1 to L3 | The jig, on the target, brick isolated | The brick's developer | ut-core suite binary, driven by ut-raft and python_raft |
| 3 | L4, group | The target, with the bricks it works with | The developer; the group's team owns the suite | Group suites, python_raft |
| 4 | L4, layer | The target, with the whole layer | The developer; the layer's test engineers own the suite (VTS, MTS, TTS, FTS) | Wall suites, python_raft |
| 5 | L5 | An assembled image, at the wall gate's integration test | The Layer Release Manager | The wall suites on the assembled stack |

L1 to L4 are engineering testing suites: code testing code, run by the developer many times before any commit. L5 belongs to image assembly and is not part of the developer path. Section 5 of the [developer guide](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Developer-guide:-working-with-bricks#5-test-it-on-the-target) sets out when each rung is run; section 1 of the [test strategy](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Whitepaper:-Test-strategy-in-the-Brick-Model-%E2%80%94-a-failure-becomes-a-brick-test#1-test-suites-are-bricks) sets out who writes each suite.

ut-core's `UT_TESTS_L4` group does not mean the Brick Model's L4: in `include/ut.h` it is "module control functions (e.g. start module / stop module), will not be ran as a testing suite". Which meaning the results file carries is open: [ut-core #279](https://github.com/rdkcentral/ut-core/issues/279).

## Two roles: target test code and host control

```mermaid
flowchart LR
    subgraph HOST["Host control · Python, on the test host"]
        T["RAFT test script<br/>in the suite's repo"]
        UR["ut-raft<br/>drives the suite menu"]
        PR["python_raft<br/>racks, slots, consoles,<br/>power, remote, capture"]
    end
    subgraph TGT["Target test code · C / C++, on the target"]
        BIN["Suite binary<br/>e.g. hal_test"]
        UC["ut-core<br/>CUnit or GTest backend"]
        CTL["ut-control<br/>KVP, log, control plane"]
        BRICK["Brick under test"]
    end
    T --> UR
    T --> PR
    UR -- "menu, over a<br/>python_raft console" --> BIN
    BIN --> UC --> CTL
    BIN --> BRICK
```

| Part | Role | Runs on | Language |
| --- | --- | --- | --- |
| [ut-core](https://github.com/rdkcentral/ut-core) | Test framework the suite binary is built with: API, test groups, KVP profiles, run modes | Target (or the build host, for the jig) | C on CUnit, C++ on GoogleTest and GoogleMock |
| [ut-control](https://github.com/rdkcentral/ut-control) | Library under ut-core: KVP engine, logging, control plane | Target | C |
| [ut-raft](https://github.com/rdkcentral/ut-raft) | Drives a ut-core binary's console menu and reads its result; helpers for files, prompts and players | Test host | Python, on python_raft |
| [python_raft](https://github.com/rdkcentral/python_raft) | Host control: racks, slots, consoles, power, remote, capture, logs | Test host | Python |

ut-core and python_raft are optional: a suite may be written without them. A suite that uses them gets the same framework on a real device and a vDevice.

## ut-core: the suite binary

```mermaid
flowchart LR
    RUN["run.sh → hal_test<br/>sets LD_LIBRARY_PATH"]
    INIT["UT_init<br/>parse options"]
    PROF["KVP profile<br/>YAML or JSON, -p"]
    GRP["Suites by group<br/>-e n / -d n"]
    MODE{"Mode"}
    CON["Console menu<br/>default, -c"]
    BAS["Basic<br/>stdout, -b"]
    AUTO["Automated<br/>JUnit XML, -a"]
    LOG["Log file<br/>-l, default /tmp/"]
    RUN --> INIT --> GRP --> MODE
    PROF -.-> INIT
    MODE --> CON
    MODE --> BAS
    MODE --> AUTO
    INIT -.-> LOG
```

A suite is a binary (`hal_test` by default) linked with ut-core and the brick under test. On the target it is started through `run.sh`, which sets `LD_LIBRARY_PATH` and turns the `-p` profile path into an absolute path.

```sh
./run.sh -p profiles/sink/Sink_AudioSettings.yaml        # console menu
./run.sh -p profiles/sink/Sink_AudioSettings.yaml -b     # run everything, results on stdout
./run.sh -p profiles/sink/Sink_AudioSettings.yaml -a     # run everything, JUnit XML
./run.sh -p profiles/sink/Sink_AudioSettings.yaml -a -d 2 -l /tmp/run1/   # skip L2, logs under /tmp/run1/
```

| Option | Effect |
| --- | --- |
| none, or `-c` | Console mode: an interactive menu, the mode ut-raft drives |
| `-b` | Basic mode: runs every active suite, summary on stdout |
| `-a` | Automated mode: runs every active suite and writes JUnit XML |
| `-p <file>` | Opens a KVP profile, YAML or JSON |
| `-e <n>`, `-d <n>` | Enables or disables test group `n` |
| `-l <path>` | Log and results directory; `/tmp/` by default |

### Backends

| Build | Backend | Suites and tests registered with |
| --- | --- | --- |
| `make` (`VARIANT=C`, `-DUT_CUNIT`) | CUnit 2.1-3 | `UT_add_suite_withGroupID`, `UT_add_test` |
| `make VARIANT=CPP` | GoogleTest and GoogleMock 1.15.2 | `UT_ADD_TEST_TO_GROUP`, `UT_ADD_TEST` on a `UTCore` fixture |

The test code uses the same `UT_ASSERT_*` macros on both backends; the differences are listed in ut-core's `AGENTS.md`.

### Test groups

| `-e` / `-d` value | Group | Meaning in ut-core |
| --- | --- | --- |
| 1 | `UT_TESTS_L1` | L1: each function of the interface |
| 2 | `UT_TESTS_L2` | L2: the component's behaviour as a module |
| 3 | `UT_TESTS_L3` | L3: with an external stimulus |
| 4 | `UT_TESTS_L4` | Module control, not run as a suite ([ut-core #279](https://github.com/rdkcentral/ut-core/issues/279)) |
| 5, 6, 7 | `UT_TESTS_HUMAN_L2`, `_L3`, `_L4` | Needs a person to act or answer |
| 8 | `UT_TESTS_VDEVICE` | Set-up specific; cannot run on a real device |
| 9 | `UT_TESTS_UNKNOWN` | Suites registered without a group |

[UTCore: Test Group Support](https://github.com/rdkcentral/ut-core/wiki/UTCore:-Test-Group-Support) gives the registration calls.

### KVP profiles

A profile is a YAML or JSON file of what the platform supports (ports, formats, limits). The same suite runs on every platform; only the profile changes. Tests read it with `UT_KVP_PROFILE_GET_*` and assert against it with `UT_ASSERT_KVP_EQUAL_PROFILE_*`. Keys are paths such as `dsAudio/ports/0/name`. The macros are in [ut_kvp_profile: Key-Value Pair Assertions for Unit Testing](https://github.com/rdkcentral/ut-core/wiki/ut_kvp_profile:-Key%E2%80%90Value-Pair-Assertions-for-Unit-Testing).

## ut-control: the control plane

```mermaid
%%{init: {"sequence": {"messageFontSize": 20, "actorFontSize": 19, "noteFontSize": 19}}}%%
sequenceDiagram
    participant T as RAFT test script
    participant P as python_raft<br/>utPlaneController
    participant SH as Target shell
    participant CP as ut-control<br/>control plane
    participant L3 as L3 test<br/>in the suite binary
    L3->>CP: UT_ControlPlane_Init(port)<br/>RegisterCallbackOnMessage, Start
    L3->>L3: wait for the stimulus
    T->>P: sendMessage(yaml)
    P->>SH: curl POST localhost:8080/api/postKVP
    SH->>CP: YAML message
    CP->>L3: callback with the KVP message
    L3->>L3: act on it, assert
```

An L3 test that needs an external stimulus starts a control plane from ut-control inside the suite binary: a small HTTP and WebSocket server (libwebsockets) on a port the test chooses. The test registers a callback for a key and waits. From the host, python_raft's `utPlaneController.sendMessage()` writes a `curl` POST to `http://localhost:<port>/api/postKVP` on the target's console (port 8080 by default), carrying a YAML message. The message format is in ut-raft's [Control Plane Message Format](https://github.com/rdkcentral/ut-raft/wiki/Control-Plane-Message-Format).

## ut-raft: driving the menu from the host

```mermaid
%%{init: {"sequence": {"messageFontSize": 20, "actorFontSize": 19, "noteFontSize": 19}}}%%
sequenceDiagram
    participant T as RAFT test script
    participant UR as ut-raft<br/>utSuiteNavigator
    participant S as python_raft<br/>console session
    participant B as Suite binary<br/>console mode
    T->>UR: start()
    UR->>S: write execute command<br/>e.g. ./run.sh -p profile.yaml
    S->>B: start on the target
    B-->>UR: menu, "command: " prompt
    T->>UR: select(suite, test)
    UR->>B: x (CUnit) or m (GTest), u, s
    B-->>UR: numbered suite list
    UR->>B: suite index, then r or s + test index
    B-->>UR: test output, Run Summary
    T->>UR: collect_results(output, gtest)
    UR-->>T: True, False, "SKIPPED" or None
    T->>S: log.stepResult → STEP_RESULT line
```

ut-raft's `utSuiteNavigatorClass` reads a suite description and drives the binary's console menu over a python_raft console session:

```yaml
dsAudio:
  description: "dsAudio Device Settings testing profile for UT"
  test:
    execute: "cd bin;./run.sh -p ../profiles/sink/Sink_AudioSettings.yaml"
    type: UT-C            # UT-C: CUnit backend. UT-G: GoogleTest backend
    suites:
      0:
        name: "L1 dsAudio - Sink"
        tests:
          - None          # None runs the whole suite
```

It finds the suite and test by name in the numbered menu, runs it, waits for the `command: ` prompt and parses the `Run Summary`. The result is `True`, `False`, `"SKIPPED"` or `None` when the output is not recognised. The full API is in the [utCFramework manual](https://github.com/rdkcentral/ut-raft/wiki/utCFramework-Manual-(utSuiteNavigator.py)).

Open bugs in this path: [ut-raft #112](https://github.com/rdkcentral/ut-raft/issues/112) (a `user_prompt` answer is never sent) and [ut-raft #113](https://github.com/rdkcentral/ut-raft/issues/113) (`read_until` has no timeout). [ut-raft PR #116](https://github.com/rdkcentral/ut-raft/pull/116) fixes `run()`, which does not pass the configured `execute` command, with others from the same review.

## python_raft: host control

```mermaid
flowchart LR
    T["RAFT test<br/>--config --rack --slot"]
    RC["Rack config<br/>rack → slot → devices"]
    DEV["Real device<br/>serial or ssh console,<br/>power switch, remote, capture"]
    VD["vDevice<br/>x86-64 vendor wall,<br/>ssh console"]
    ALV["Allocator holds vDevice slots<br/>beside real ones<br/>xts_allocator_server #42"]
    T --> RC
    RC --> DEV
    RC --> VD
    ALV -.-> VD
    classDef planned stroke-dasharray: 6 4,fill:#f6f6f6
    class ALV planned
```

A python_raft test is a Python script run on the test host with a rack configuration: `./example_test.py --config rack_config.yml --rack rack1 --slot 1`. The rack configuration names racks, their slots and the devices in each slot; each device lists what python_raft can reach it with.

| Device entry | What python_raft does with it | Types supported today |
| --- | --- | --- |
| `consoles` | Sessions the test writes to and reads from | serial, ssh, telnet |
| `powerSwitch` | Power on, power off, reboot | hs100, apc, apcAos, olimex, kasa, tapo, SLP, none |
| `remoteController` | Sends remote-control keys | olimex, sky_proc, arduino, keySimulator, redrat, none |
| `hdmiCECController` | Sends and checks HDMI-CEC messages | cec-client, remote-cec-client, virtual-cec-client |
| `avSyncController` | Measures audio-video sync | SyncOne2 |
| `capture` (global) | Captures video and reads screen regions with OCR | One capture input, Tesseract |

Each run writes its logs under `logs/<date and time>/<rack>/<slot>/`: a log per test and a `test_summary.log`. A step result is a log line at the `STEP_RESULT` level. The python_raft [wiki](https://github.com/rdkcentral/python_raft/wiki) documents each module. The types above are the ones the code accepts; the example rack config differs from them: [python_raft #251](https://github.com/rdkcentral/python_raft/issues/251).

### vDevice is one more target

vDevice is a vendor wall on virtual hardware, running on x86-64. To python_raft it is a device in a slot with an ssh console, so the same suite and the same test run against it unchanged; `UT_TESTS_VDEVICE` holds the tests that can only run there. What vDevice is for is in [Whitepaper: vDevice in the Brick Model](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Whitepaper:-vDevice-in-the-Brick-Model-%E2%80%94-a-vendor-wall-on-virtual-hardware).

**Planned:** the xts allocator holds vDevice slots beside real ones, so a test books either the same way: [xts_allocator_server #42](https://github.com/rdkcentral/xts_allocator_server/issues/42).

## How a run produces results today

```mermaid
flowchart LR
    C["C suite<br/>CUnit backend"]
    G["C++ suite<br/>GTest backend"]
    CX["-a: root-Results.xml<br/>+ root-Listing.xml<br/>time=0 for every test"]
    GX["-a: root-report.xml<br/>real times"]
    TXT["Console text<br/>Run Summary"]
    UR["ut-raft collect_results<br/>needs gtest flag"]
    LOGS["python_raft log<br/>STEP_RESULT lines"]
    CSV["utHelper dump_stepResults<br/>CSV per test"]
    C --> CX
    G --> GX
    C --> TXT
    G --> TXT
    TXT --> UR --> LOGS --> CSV
```

| Where | What is written | Limit |
| --- | --- | --- |
| ut-core `-a`, CUnit | `<root>-Results.xml` and `<root>-Listing.xml` | Every test case has `time="0"` (`ut_automated.c`) |
| ut-core `-a`, GoogleTest | `<root>-report.xml` | A different file name and XML dialect from CUnit |
| ut-raft | Nothing: `collect_results` parses the console's `Run Summary` | Needs `gtest=True` for GoogleTest, so the backend leaks up to the host |
| python_raft | `STEP_RESULT` log lines | No run-level summary across tests |
| ut-raft `utHelper.dump_stepResults` | A CSV of step number, suite, case and result | One file per test |

Nothing reads the XML on the host, and nothing combines the results of a run.

## The common results file

**Planned.** One results file, `test-results/1`, stored as YAML, written the same way whatever the backend and whatever level, and merged across a run.

```mermaid
flowchart LR
    BIN["Suite binary<br/>any backend"]
    RF["-r file: test-results/1 YAML<br/>ut-core #274"]
    SCH["Schema + ut-results package<br/>ut-core #273"]
    UR["ut-raft reads the file<br/>ut-raft #111"]
    MRG["Run-level merge + summary<br/>python_raft #246"]
    DEV["Device on every result<br/>python_raft #247"]
    CMD["xts ut-core results<br/>show, diff, flaky · #273"]
    BIN --> RF --> UR --> MRG
    DEV --> MRG
    SCH -.-> RF
    MRG --> CMD
    classDef planned stroke-dasharray: 6 4,fill:#f6f6f6
    class RF,SCH,UR,MRG,DEV,CMD planned
```

| Part | Issue |
| --- | --- |
| The schema, the `ut-results` package other repos pin, and `xts ut-core results show, merge, diff, validate, export, flaky` | [ut-core #273](https://github.com/rdkcentral/ut-core/issues/273) |
| `-r <file>` writes the results file from either backend, with real CUnit durations | [ut-core #274](https://github.com/rdkcentral/ut-core/issues/274) |
| ut-raft copies the file back and reads it; the `gtest` flag goes | [ut-raft #111](https://github.com/rdkcentral/ut-raft/issues/111) |
| python_raft merges every test of a run into one file and a Markdown summary | [python_raft #246](https://github.com/rdkcentral/python_raft/issues/246) |
| Each result records the device it ran on | [python_raft #247](https://github.com/rdkcentral/python_raft/issues/247) |

The schema itself is defined in [ut-core #273](https://github.com/rdkcentral/ut-core/issues/273).

## Coverage

**Planned.** The test strategy requires gcov coverage (lines, functions and branches per source file) in every test report for brick tests. ut-core has no coverage build today. `compare-functions-in-headers-testsuite.sh` checks only which interface functions have a test.

| Part | Issue |
| --- | --- |
| `COVERAGE=1` build of the same tag for both variants; gcov data from cross-compiled targets; interface coverage into the results file | [ut-core #272](https://github.com/rdkcentral/ut-core/issues/272) |
| `xts ut-core coverage` (source files no suite covers) and `xts ut-core affected` (suites a change touches) | [ut-core #275](https://github.com/rdkcentral/ut-core/issues/275) |

## The test record and the PR check

**Planned.** The developer's run writes a test record; the PR carries it; CI checks it instead of running the tests again. The rules are in the test strategy's [pull request check](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Whitepaper:-Test-strategy-in-the-Brick-Model-%E2%80%94-a-failure-becomes-a-brick-test#pull-request-check).

```mermaid
%%{init: {"sequence": {"messageFontSize": 20, "actorFontSize": 19, "noteFontSize": 19}}}%%
sequenceDiagram
    actor D as Developer
    participant R as ut-core runner<br/>(planned #35;276)
    participant C as Coverage build<br/>(planned #35;272)
    participant PR as Pull request
    participant CI as PR check<br/>(planned #35;277)
    D->>R: run L1 to L4, lead platform
    R->>R: refuse a dirty tree
    R->>C: same tree, with gcov
    C-->>R: coverage per file
    R-->>D: test record
    D->>PR: push the record
    PR->>CI: required check
    CI->>CI: same tree? lead platform?<br/>all passed? changed lines reached?
    CI-->>PR: pass or block
    Note over CI: a random share is<br/>run again in full
```

| Part | Issue |
| --- | --- |
| The runner writes the record (`kind: test-record`) and refuses a dirty tree | [ut-core #276](https://github.com/rdkcentral/ut-core/issues/276) |
| A reusable workflow and `xts ut-core record check` | [ut-core #277](https://github.com/rdkcentral/ut-core/issues/277) |

## A suite on a target

**Planned.** A test suite is a brick: gated before it is stored, clipped on to a target and taken off again.

```mermaid
stateDiagram-v2
    direction LR
    state "Gated · #278<br/>known good, known bad" as Gated
    state "Installed · #248<br/>Depends checked" as Installed
    state "Removed · #248" as Removed
    state "Stored<br/>test feed" as Stored
    [*] --> Tagged
    Tagged --> Built
    Built --> Gated
    Gated --> Stored
    Stored --> Installed
    Installed --> Run
    Run --> Removed
    Removed --> [*]
    classDef planned stroke-dasharray: 6 4,fill:#f6f6f6
    class Gated,Installed,Removed planned
```

| Step | Issue |
| --- | --- |
| Gate a new suite version: it passes on known good and each new test fails on known bad (`xts ut-core suite-gate`) | [ut-core #278](https://github.com/rdkcentral/ut-core/issues/278) |
| Install a suite by exact file name after checking its `Depends`, and remove it after (`xts raft suite install`, `remove`) | [python_raft #248](https://github.com/rdkcentral/python_raft/issues/248) |
| Deploy a changed brick to a target, and reset the target (`xts raft deploy`, `reset`), the same on a device and a vDevice | [python_raft #249](https://github.com/rdkcentral/python_raft/issues/249) |

The developer's loop on a target, once those exist:

```mermaid
%%{init: {"sequence": {"messageFontSize": 20, "actorFontSize": 19, "noteFontSize": 19}}}%%
sequenceDiagram
    actor D as Developer
    participant X as xts raft<br/>(planned)
    participant P as python_raft
    participant T as Target<br/>device or vDevice
    D->>X: deploy (#35;249)
    X->>P: push, pull or copy the brick
    P->>T: install, smallest restart
    D->>X: suite install (#35;248)
    X->>P: check Depends, install by name
    P->>T: suite added, no brick replaced
    D->>T: run L1 to L4
    D->>X: suite remove, reset
    X->>P: remove suite, restore released bricks
```

## How xts runs it all

```mermaid
flowchart LR
    X["xts<br/>generic command runner"]
    TX["test.xts per module<br/>ut-raft PR #116"]
    CIW["Reusable CI workflow<br/>xts_core #95, ut-raft #115"]
    UC["xts ut-core<br/>results, coverage, affected,<br/>record check, suite-gate"]
    RF["xts raft<br/>run merge, suite install,<br/>deploy, reset"]
    AL["xts allocator<br/>lease a device"]
    X --> TX
    X --> UC
    X --> RF
    X --> AL
    CIW -.-> TX
    classDef planned stroke-dasharray: 6 4,fill:#f6f6f6
    class TX,CIW,UC,RF planned
```

xts is a generic command runner: each repo ships `.xts` files of commands and xts runs them by alias. How xts works is in [xts_core #97: Presentation: how xts works](https://github.com/rdkcentral/xts_core/issues/97).

| Commands | State | Issue |
| --- | --- | --- |
| `xts allocator`: lease a device from the allocator | Exists, served by each allocator server | |
| `test.xts` in each repo, running its own host-side tests | Planned; ut-raft's is in an open PR | [ut-raft PR #116](https://github.com/rdkcentral/ut-raft/pull/116) |
| A reusable CI workflow that runs a repo's `test.xts` | Planned | [xts_core #95](https://github.com/rdkcentral/xts_core/issues/95), [ut-raft #115](https://github.com/rdkcentral/ut-raft/issues/115) |
| `xts ut-core`: results, coverage, affected, record check, suite-gate | Planned | [ut-core #273](https://github.com/rdkcentral/ut-core/issues/273), [#275](https://github.com/rdkcentral/ut-core/issues/275), [#277](https://github.com/rdkcentral/ut-core/issues/277), [#278](https://github.com/rdkcentral/ut-core/issues/278) |
| `xts raft`: run merge and summary, suite install and remove, deploy and reset | Planned | [python_raft #246](https://github.com/rdkcentral/python_raft/issues/246), [#248](https://github.com/rdkcentral/python_raft/issues/248), [#249](https://github.com/rdkcentral/python_raft/issues/249) |

Installing ut-core or python_raft registers its alias when xts is present (part of [ut-core #273](https://github.com/rdkcentral/ut-core/issues/273) and [python_raft #246](https://github.com/rdkcentral/python_raft/issues/246)).

This page and its slide decks are built with `xts ut-core-docs docs build` from `docs/docs.xts`, after `xts alias add docs/docs.xts --name ut-core-docs`.
