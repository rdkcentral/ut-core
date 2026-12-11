---
marp: true
theme: default
paginate: true
size: 16:9
style: |
  section { font-size: 26px; }
  h1 { font-size: 40px; }
  table { font-size: 20px; }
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

From one brick's test on the target to the tools that run every rung

<!--
Ten minutes. Where testing stands today, from the test code on the box up to the host tools, and what is planned next. Everything planned has a ticket; the last slide has the links.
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

# The problem

- Each layer reports results its own way: two XML dialects, console text, CSV
- Nothing combines the results of a run, or compares one run with the last
- No coverage figure on any test report
- A pull request carries no proof the tests were run
- Suites are not yet installed and removed by a fixed, checked process

<!--
The Brick Model test strategy says every test report carries coverage, a PR carries a test record, and a suite is a versioned brick. Today the tools run the tests well but cannot prove any of that. This talk is the path from here to there.
-->

---

# The test ladder: who owns each rung

![w:1150](../diagrams/test_ladder.svg)

- Rungs 1 to 4 (L1 to L4): the developer, before any commit
- Rung 5 (L5): the Layer Release Manager, at the wall gate

<!--
This comes straight from the Brick Model test strategy and the developer guide. L1 to L4 are engineering suites: code testing code, run many times by the engineer before a commit. L5 is end to end and belongs to image assembly, so it is not on the developer's path. One open point: ut-core's own UT_TESTS_L4 group means something different from the Brick Model's L4; ut-core issue 279 settles it.
-->

---

# Two roles

![w:1150](../diagrams/roles.svg)

- **Target test code**: ut-core and ut-control, built into the suite binary
- **Host control**: ut-raft and python_raft, on the test host

<!--
Split by role, not by repo. On the box: the suite binary, built with ut-core, on CUnit for C or GoogleTest for C++, with ut-control underneath. On the host: python_raft owns racks, slots, consoles, power, the remote and capture; ut-raft drives the suite binary's menu over a python_raft console. Both are optional, but a suite that uses them runs the same on a real device and a vDevice.
-->

---

# What it gives people

- **Developers**: one framework on the build host, a device or a vDevice
- **Suite owners**: one suite for every platform; a profile carries the differences
- **Test rigs**: power, remote, capture and consoles from one rack config
- **Everyone**: a failure becomes a brick test, checked for ever

<!--
The same binary runs in the jig on the build host, on a real target and on vDevice. Platform differences live in a KVP profile, a YAML file, not in the code. python_raft turns a rack config into sessions and controls. And the rule from the test strategy: a failure found high up is reproduced as a brick test first.
-->

---

# Results today

![w:1150](../diagrams/results_today.svg)

<!--
This is the gap. CUnit writes its own XML with every time zero; GoogleTest writes a different file with a different dialect. The host ignores both and parses console text, which is why ut-raft needs a gtest flag. python_raft logs step results as text and turns them into CSV per test. Nothing joins it up.
-->

---

# Planned: one results file

![w:1150](../diagrams/results_planned.svg)

- One YAML file, `test-results/1`, whatever the backend or level
- Merged across a run, with the device each result came from

<!--
Planned, every box dashed. ut-core defines the schema and ships a small package the others pin: ut-core 273. Both backends write it with a -r switch: 274. ut-raft reads the file instead of the console: ut-raft 111. python_raft merges a whole run and adds the device: python_raft 246 and 247.
-->

---

# Planned: proof, coverage and clean targets

| What | Issue |
| --- | --- |
| Coverage build; coverage in every report | [ut-core #272](https://github.com/rdkcentral/ut-core/issues/272), [#275](https://github.com/rdkcentral/ut-core/issues/275) |
| Test record written by the runner | [ut-core #276](https://github.com/rdkcentral/ut-core/issues/276) |
| PR check that reads the record | [ut-core #277](https://github.com/rdkcentral/ut-core/issues/277) |
| Suite gate: known good, known bad | [ut-core #278](https://github.com/rdkcentral/ut-core/issues/278) |
| Install and remove a suite on a target | [python_raft #248](https://github.com/rdkcentral/python_raft/issues/248) |
| Deploy a changed brick; reset the target | [python_raft #249](https://github.com/rdkcentral/python_raft/issues/249) |
| `xts ut-core`, `xts raft` commands | [ut-core #273](https://github.com/rdkcentral/ut-core/issues/273), [python_raft #246](https://github.com/rdkcentral/python_raft/issues/246) |

<!--
None of this exists yet. Order of value: the results file first, because the record, the PR check and coverage all write into it. Then the record and PR check, which stop CI repeating runs the developer already did. Then suite install and deploy, so a target is always put back as it was. All of it is run through xts commands, so people and CI use the same entry point.
-->

---

# Where to read more

- [Testing from the bottom up](https://github.com/rdkcentral/ut-core/blob/develop/docs/testing_bottom_up.md): the full document
- [Whitepaper: Test strategy in the Brick Model](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Whitepaper:-Test-strategy-in-the-Brick-Model-%E2%80%94-a-failure-becomes-a-brick-test)
- [Developer guide: working with bricks](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Developer-guide:-working-with-bricks)
- [Whitepaper: vDevice in the Brick Model](https://github.com/rdkcentral/rdk-halif-aidl/wiki/Whitepaper:-vDevice-in-the-Brick-Model-%E2%80%94-a-vendor-wall-on-virtual-hardware)
- [xts_core #97: Presentation: how xts works](https://github.com/rdkcentral/xts_core/issues/97)

<!--
The document has every planned item with its ticket. The two Brick Model papers set the rules; this talk only shows where the tools stand against them.
-->
