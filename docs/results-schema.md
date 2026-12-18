# Common test results: schema test-results/1

<!--
 * Copyright 2026 RDK Management
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
-->

A ut-core test binary writes one results file in the same format whichever backend it was built with, CUnit or GoogleTest. `ut-results` reads, validates and merges these files, so the results of several runs can be combined and compared.

```mermaid
flowchart LR
    C["ut-core binary, CUnit"] -- "-r file" --> F[("test-results/1 YAML")]
    G["ut-core binary, GoogleTest"] -- "-r file" --> F
    F -- "merge several runs" --> F
    F --> T["ut-results: validate, show, diff, flaky, export"]
```

The schema is published as JSON Schema in [test-results-1.json](../tools/results/src/ut_results/schema/test-results-1.json). The `ut-results` Python package in [tools/results](../tools/results) reads, validates and merges files; anything that reads or writes the format depends on a pinned version of it rather than copying the schema.

## Versioning

- Every file carries `schema: test-results/<major>`.
- Adding an optional field keeps the same major version.
- Renaming or removing a field, or changing what one means, needs a new major version.
- Readers accept fields they don't know.
- Readers refuse a major version they don't know, with a message naming the versions they support.

## Format

The stored format is YAML, loaded with a safe loader. Writers quote strings, so values such as `no` or `1.0` stay strings. JSON is accepted on input and produced on request (`ut-results export --json`). JUnit XML is an export for CI dashboards (`ut-results export --junit`).

## Fields

Required fields are marked **R**. Every other field is optional.

| Field | Type | Meaning |
|---|---|---|
| `schema` **R** | string | `test-results/1` |
| `kind` | `test-record` or `result-sheet` | A developer's test record, or a gate's result sheet. Absent for a plain run. |
| `run.id` **R** | string | Producer-chosen, unique |
| `run.started` **R** | string | ISO 8601 UTC start time |
| `run.duration_s` | number, s | Wall time of the run |
| `run.producer` | `{name` **R**`, version, backend}` | What wrote the file. `backend` (`cunit`, `gtest`) is informational only. |
| `run.target` | `{platform, device, software, arch, hostname, lead_platform, kind}` | Where it ran. `kind` is `device` or `vdevice`. |
| `run.profile` | list of strings | The KVP profile files loaded (`-p`), in order |
| `run.commit` | string | Commit the tested code was built from |
| `totals` **R** | `{passed, failed, skipped, errors}` **R** | Integer counts. They must equal the counts of `suites[].tests[].status`. |
| `suites[].name` **R** | string | Suite title |
| `suites[].level` | enum | From `UT_groupID_t`: `L1`, `L2`, `L3`, `L4`, `HUMAN_L2`, `HUMAN_L3`, `HUMAN_L4`, `VDEVICE`, `UNKNOWN` |
| `suites[].version` | string | Version of the package under test |
| `suites[].framework` | `{name` **R**`, version}` | Test framework that ran the suite |
| `suites[].tests` **R** | list | The suite's tests |
| `suites[].tests[].name` **R** | string | Test title |
| `suites[].tests[].status` **R** | enum | `passed`, `failed`, `skipped` or `error` |
| `suites[].tests[].duration_s` | number, s | Time the test took |
| `suites[].tests[].message` | string | Failure text; one line per failed assertion |
| `suites[].tests[].location` | string | `file:line` of the first failed assertion |
| `interface_coverage` | `{functions` **R**`, tested` **R**`, untested}` | Interface functions with and without a test |
| `source` | `{tree_hash, commit, commit_time, clean}` | Source tree the binaries were built from |
| `packages[]` | `{name` **R**`, version, arch, sha256}` | Packages tested |
| `coverage.files[]` | `{path` **R**`, lines, functions, branches}` | gcov coverage; each count is `[hit, total]` |
| `measurements[]` | `{test, name` **R**`, value` **R**`, unit, limit, pass}` | L4 performance, memory and worst-case figures |

A test is `skipped` when it was registered but not run: its suite was disabled (`-d`), or the test called `UT_IGNORE_TEST()`. It is `error` when it could not run: its suite's initialisation failed. A suite whose cleanup failed (a CUnit suite cleanup function that returned nonzero, or a GoogleTest `TearDownTestSuite()` with a failed assertion) gets one more entry after its tests, `Suite cleanup`, with status `error`, so a run whose tests all passed but whose cleanup failed is not reported as a pass. Likewise a failed assertion in a GoogleTest global `Environment::SetUp()` (before every suite; a fatal one leaves every test `skipped`) or `Environment::TearDown()` (after every suite) adds a last suite `Global` (level `UNKNOWN`) holding an `error` entry, `Global setup` or `Global teardown`. CUnit has no global set-up or tear-down, so this entry comes only from GoogleTest builds.

## Writing results from ut-core

A ut-core test binary always writes the file, in any mode: by default to `$XTS_RUN_DIR` when xts runs it, otherwise beside the log (`/tmp/`, or the folder `-l` sets), as `<program>-results.yaml`. `-r <file>` (or `--results <file>`) chooses the file, and `--no-results` turns it off. It is written from the CUnit and the GoogleTest build alike. The same tests built for each backend give files that differ only in `run.producer.backend`, durations and the failure text each framework writes. `tests/results/run_results_tests.sh` checks this.

| Field | Filled from |
|---|---|
| `run.id` | Start time and the binary's name |
| `run.producer` | `ut-core`, the `git describe` version it was built from, and `cunit` or `gtest` |
| `run.target` | `arch` and `hostname` from `uname` on the box that ran the tests |
| `run.profile` | Every `-p` file, in order |
| `suites[].level` | The suite's `UT_groupID_t` |
| `suites[].tests[].duration_s` | Measured per test, on both backends |

In console mode the file holds each test's last run, written when the console exits.

The binary's exit code (from `UT_run_tests()`, which `main()` returns) says whether the framework did its job, not whether the tests passed. A run that completes exits 0 in every mode, whatever the file records, so a runner goes on to the next suite; read the outcomes from this file or the log. It is nonzero only when the framework failed: a suite or test failed to register, the registry reported an error, an outcome couldn't be recorded, or a `-r` file couldn't be written. `-a` still writes JUnit XML under the same file names, and the CUnit XML now carries each test's measured time.

## Examples

- [single-binary.yaml](../tools/results/examples/single-binary.yaml): one test binary.
- [test-record.yaml](../tools/results/examples/test-record.yaml): a test record with the Brick Model blocks.
- [history/](../tools/results/examples/history): five nights of runs of five HAL test binaries on two devices and a vDevice, with failures, a flaky test, a suite whose setup failed, and skipped tests. Written by [make_history.py](../tools/results/examples/make_history.py).
- [overview.md](../tools/results/examples/overview.md): the overview `ut-results markdown history` writes from it, rendered by GitHub.
- [overview.html](../tools/results/examples/overview.html): the same as `ut-results html history` writes it. Download it and open it in a browser; GitHub shows only its source.

## Merging

`ut-results merge` combines files into one run-level file. Suites are kept in order and totals are recounted. `run.started` is the earliest start and `run.duration_s` the sum. `run.id` is `--id`, or else the earliest start, `-merged-` and a digest of the inputs' `run.id`s, so merges of different runs never share an id. `run.target`, `run.profile`, `run.commit` and `source` are kept when every input agrees. Packages, measurements and coverage files are concatenated.

## Commands

Install with `pip install ./tools/results` (Python 3.9 or later, PyYAML). Every command reads YAML or JSON results files.

| Command | Does | Exit code |
|---|---|---|
| `ut-results validate FILE...` | Checks each file against its schema | 1 if any file is invalid |
| `ut-results show FILE [--slowest N] [--quarantine Q]` | Markdown summary: totals, failures, slowest tests, interface coverage, quarantined tests | 0 |
| `ut-results summary FILE...` | One line of totals per file | 0 |
| `ut-results merge FILE... [-o OUT] [--id ID]` | Combines files into one run-level file | 0 |
| `ut-results diff PREVIOUS CURRENT [--json]` | New failures, fixes, new tests, removed tests | 1 if there are new failures |
| `ut-results export FILE --json\|--junit [-o OUT]` | Converts to JSON, or to JUnit XML for CI dashboards | 0 |
| `ut-results flaky PATH... [--since YYYY-MM-DD] [--quarantine Q] [--json]` | Tests whose status changed between runs on the same commit and target, with each one's pass rate. A directory is searched for `*.yaml`, `*.yml` and `*.json`; files that aren't results are skipped with a warning. | 1 if any test is flaky |
| `ut-results html [PATH] [-o PAGE] [--title T]` | One self-contained HTML page: totals, every run, every failure with where it failed, and any file that could not be used and why. PATH is a folder searched recursively (default: the current folder) or one file; PAGE defaults to `results-overview.html`. A missing folder, or one with no results files, is an error that says so. | 0, or 2 if nothing could be read |
| `ut-results markdown [PATH] [-o PAGE] [--title T]` | The same overview as GitHub-flavoured Markdown, which renders on GitHub, in a wiki or a PR comment. PAGE defaults to `results-overview.md`. | 0, or 2 if nothing could be read |

Every command exits 2 when a file can't be read or isn't a supported results file.

`flaky` groups runs by commit (`run.commit`, else `source.commit`) and target (`run.target.device`, else `run.target.platform`). Runs that record neither are grouped together.

The quarantine file lists tests a person has agreed to set aside. An entry counts only once `approved_by` is filled in; `test` is `<suite>/<test>`, or `<suite>/*` for a whole suite. A `/` or `\` inside a suite or test name is written `\/` or `\\`, as `ut-results diff` and `flaky` print it, so suite `a/b` is `a\/b/*`.

```yaml
quarantine:
  - test: "L1 dsAudio/Set volume rejects out-of-range value"
    reason: "Fails one run in five on llama"
    approved_by: "A. Person"
```

## From xts

`ut.xts`, in the root of ut-core, puts the same commands under `xts ut results`. Register it once from the ut-core folder:

```sh
xts alias add ut .
```

Nothing is installed: xts tells each command which folder its `.xts` file came from (`XTS_FILE_DIR`), and the command runs `tools/results/ut-results` from this checkout. That needs xts 2.1 or later and `python3` with PyYAML. To use `ut-results` on its own, run `tools/results/ut-results` directly.

Then, for example, `xts ut results markdown` or `xts ut results html` writes an overview of every results file under the current folder, and `xts ut results html out/nightly -o nightly.html` one of a given folder. The page has no scripts and loads nothing from the network, so it can be attached to a CI run or sent as a file.
