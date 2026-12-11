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
"""The ut-results commands: validate, show, summary, merge, diff, export, flaky."""

import json
import xml.etree.ElementTree as ET

import pytest
import yaml

from ut_results import dump, load_file, validate
from ut_results.cli import main
from ut_results.report import diff, flaky, load_quarantine, show, to_junit


@pytest.fixture
def write(tmp_path):
    def _write(name, document):
        path = tmp_path / name
        path.write_text(dump(document) if not isinstance(document, str) else document)
        return str(path)
    return _write


def run(capsys, *argv):
    code = main(list(argv))
    out = capsys.readouterr()
    return code, out.out, out.err


# --- validate ------------------------------------------------------------

def test_validate_accepts_the_examples(capsys, examples):
    code, out, _ = run(capsys, "validate", *map(str, examples))
    assert code == 0
    assert out.count(": valid") == len(examples)


def test_validate_reports_each_bad_file(capsys, write, make):
    good = write("good.yaml", make(s=[("t", "passed")]))
    newer = make(s=[("t", "passed")])
    newer["schema"] = "test-results/2"
    bad = write("newer.yaml", newer)
    code, out, _ = run(capsys, "validate", good, bad)
    assert code == 1
    assert "good.yaml: valid" in out
    assert "test-results/2 is not supported" in out


def test_unreadable_file_is_a_usage_error(capsys, tmp_path):
    code, _, err = run(capsys, "show", str(tmp_path / "missing.yaml"))
    assert code == 2
    assert "missing.yaml" in err


# --- show and summary ----------------------------------------------------

def test_show_on_the_example(capsys, examples):
    path = next(p for p in examples if p.name == "single-binary.yaml")
    code, out, _ = run(capsys, "show", str(path))
    assert code == 0
    assert "| 2 | 1 | 1 | 0 |" in out
    assert "## Failures (1)" in out
    assert "Set volume rejects out-of-range value: failed at `test_l1_dsAudio.c:412`" in out
    assert "UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0" in out
    assert out.index("Mute and unmute every port") < out.index("Get audio port returns valid handle")
    assert "61 of 64 interface functions have a test." in out
    assert "`dsAudioGetMS12Caps`" in out


def test_show_marks_quarantined_tests(capsys, write, make):
    results = write("r.yaml", make(s=[("a", "failed"), ("b", "passed")]))
    quarantine = write("q.yaml", {"quarantine": [
        {"test": "s/a", "reason": "fails one run in five", "approved_by": "A. Person"},
        {"test": "s/b", "reason": "not yet approved"},
    ]})
    code, out, _ = run(capsys, "show", results, "--quarantine", quarantine)
    assert code == 0
    assert "s** / a: failed (quarantined)" in out
    assert "## Quarantined tests (1 in this run)" in out
    assert "s/a: fails one run in five (approved by A. Person)" in out
    assert "not yet approved" not in out


def test_quarantine_needs_a_person_to_approve(write):
    path = write("q.yaml", {"quarantine": [{"test": "s/a", "approved_by": "  "}, {"test": "s/*", "approved_by": "B"}]})
    approved, unapproved = load_quarantine(path)
    assert list(approved) == ["s/*"]
    assert list(unapproved) == ["s/a"]


def test_quarantine_of_a_whole_suite(make):
    document = make(s=[("a", "failed")])
    text = show(document, {"s/*": {"test": "s/*", "approved_by": "B"}})
    assert "(quarantined)" in text


def test_summary_prints_one_line_per_file(capsys, write, make):
    one = write("one.yaml", make(s=[("a", "passed"), ("b", "failed")]))
    two = write("two.yaml", make(s=[("c", "skipped")]))
    code, out, _ = run(capsys, "summary", one, two)
    assert code == 0
    assert out.splitlines() == [
        f"{one}: 1 passed, 1 failed, 0 skipped, 0 errors",
        f"{two}: 0 passed, 0 failed, 1 skipped, 0 errors",
    ]


# --- merge ---------------------------------------------------------------

def test_merge_writes_a_valid_file(capsys, write, make, tmp_path):
    one = write("one.yaml", make(first=[("a", "passed")]))
    two = write("two.yaml", make(second=[("b", "failed")]))
    output = tmp_path / "merged.yaml"
    code, _, _ = run(capsys, "merge", one, two, "-o", str(output), "--id", "nightly")
    assert code == 0
    merged = load_file(output)
    assert merged["run"]["id"] == "nightly"
    assert merged["totals"]["passed"] == 1 and merged["totals"]["failed"] == 1


# --- diff ----------------------------------------------------------------

def test_diff_finds_new_failures_fixes_and_new_tests(make):
    before = make(s=[("stays", "passed"), ("breaks", "passed"), ("heals", "failed"), ("goes", "passed")])
    after = make(s=[("stays", "passed"), ("breaks", "failed"), ("heals", "passed"), ("arrives", "error")])
    changes = diff(before, after)
    assert changes["new_failures"] == [("s/breaks", "passed", "failed"), ("s/arrives", None, "error")]
    assert changes["fixed"] == [("s/heals", "failed", "passed")]
    assert changes["new_tests"] == [("s/arrives", None, "error")]
    assert changes["removed_tests"] == [("s/goes", "passed", None)]


def test_diff_command_exits_1_on_new_failures(capsys, write, make):
    before = write("before.yaml", make(s=[("a", "passed")]))
    after = write("after.yaml", make(s=[("a", "failed")]))
    code, out, _ = run(capsys, "diff", before, after)
    assert code == 1
    assert "## New failures (1)" in out
    assert "s/a: passed -> failed" in out
    code, out, _ = run(capsys, "diff", after, before, "--json")
    assert code == 0
    assert json.loads(out)["fixed"] == [["s/a", "failed", "passed"]]


# --- export --------------------------------------------------------------

def test_export_json_round_trips(capsys, examples):
    for path in examples:
        code, out, _ = run(capsys, "export", str(path), "--json")
        assert code == 0
        assert validate(json.loads(out)) == load_file(path)


def test_export_junit_has_the_standard_shape(capsys, examples):
    path = next(p for p in examples if p.name == "single-binary.yaml")
    code, out, _ = run(capsys, "export", str(path), "--junit")
    assert code == 0
    root = ET.fromstring(out.split("\n", 1)[1])
    assert root.tag == "testsuites"
    assert (root.get("tests"), root.get("failures"), root.get("errors"), root.get("skipped")) == ("4", "1", "0", "1")
    suites = root.findall("testsuite")
    assert [s.get("name") for s in suites] == ["L1 dsAudio", "L2 dsAudio"]
    cases = suites[0].findall("testcase")
    assert cases[1].get("name") == "Set volume rejects out-of-range value"
    assert cases[1].get("time") == "0.004"
    failure = cases[1].find("failure")
    assert failure.get("message") == "UT_ASSERT_EQUAL(ret, dsERR_INVALID_PARAM) failed: got 0"
    assert suites[1].findall("testcase")[1].find("skipped") is not None
    assert suites[0].find("properties/property").get("value") == "L1"


def test_export_junit_escapes_markup(make):
    document = make(s=[("a <b> & \"c\"", "failed")])
    document["suites"][0]["tests"][0]["message"] = "x < y & z"
    root = ET.fromstring(to_junit(document).split("\n", 1)[1])
    case = root.find("testsuite/testcase")
    assert case.get("name") == "a <b> & \"c\""
    assert case.find("failure").text == "x < y & z"


# --- flaky ---------------------------------------------------------------

def history(make, statuses, commit="abc", device="rack1/slot1", start_day=1):
    runs = []
    for index, status in enumerate(statuses):
        document = make(s=[("steady", "passed"), ("wobbly", status)])
        document["run"]["id"] = f"run-{commit}-{index}"
        document["run"]["started"] = f"2026-12-{start_day + index:02d}T10:00:00Z"
        document["run"]["commit"] = commit
        document["run"]["target"] = {"device": device}
        runs.append(document)
    return runs


def test_flaky_finds_a_test_that_changes_on_the_same_commit(make):
    found = flaky(history(make, ["passed", "failed", "passed", "passed"]))
    assert found == [{"test": "s/wobbly", "commit": "abc", "target": "rack1/slot1",
                      "runs": 4, "passed": 3, "failed": 1, "pass_rate": 0.75}]


def test_flaky_ignores_changes_across_commits_or_targets(make):
    across_commits = history(make, ["passed"], commit="one") + history(make, ["failed"], commit="two")
    across_targets = history(make, ["passed"], device="a") + history(make, ["failed"], device="b")
    assert flaky(across_commits) == []
    assert flaky(across_targets) == []


def test_flaky_since_drops_older_runs(make):
    import datetime
    runs = history(make, ["failed", "passed", "passed"])
    assert flaky(runs, since=datetime.date(2026, 12, 2)) == []
    assert len(flaky(runs, since=datetime.date(2026, 12, 1))) == 1


def test_flaky_command_on_seeded_history(capsys, make, tmp_path):
    folder = tmp_path / "history"
    folder.mkdir()
    for document in history(make, ["passed", "failed", "failed", "passed"]):
        (folder / f"{document['run']['id']}.yaml").write_text(dump(document))
    (folder / "notes.yaml").write_text("not: results\n")
    quarantine = tmp_path / "q.yaml"
    quarantine.write_text(yaml.safe_dump({"quarantine": [{"test": "s/wobbly", "approved_by": "C"}]}))
    code, out, err = run(capsys, "flaky", str(folder), "--quarantine", str(quarantine))
    assert code == 1
    assert "| s/wobbly | abc | rack1/slot1 | 4 | 50% | yes |" in out
    assert "skipping" in err and "notes.yaml" in err
    code, out, _ = run(capsys, "flaky", str(folder), "--since", "2026-12-04", "--json")
    assert code == 0
    assert json.loads(out) == []


def test_flaky_rejects_a_bad_date(capsys, tmp_path):
    code, _, err = run(capsys, "flaky", str(tmp_path), "--since", "yesterday")
    assert code == 2
    assert "YYYY-MM-DD" in err
