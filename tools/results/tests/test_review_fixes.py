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
"""Tests for the review comments on PR #283."""

import json

import jsonschema
import pytest
from conftest import minimal

from ut_results import ResultsError, load, merge
from ut_results.cli import main
from ut_results.report import diff, flaky, is_quarantined, load_quarantine
from ut_results.schema import load_schema


def test_an_empty_approved_by_does_not_quarantine(tmp_path):
    path = tmp_path / "q.yaml"
    path.write_text("quarantine:\n  - {test: s/a, approved_by:}\n  - {test: s/b, approved_by: null}\n"
                    "  - {test: s/c, approved_by: '  '}\n  - {test: s/d, approved_by: Gerald}\n")
    approved, unapproved = load_quarantine(path)
    assert list(approved) == ["s/d"]
    assert sorted(unapproved) == ["s/a", "s/b", "s/c"]


def test_a_failure_in_one_of_two_same_named_suites_is_a_new_failure():
    previous = merge([minimal(S=[("t", "passed")]), minimal(S=[("t", "passed")])])
    current = merge([minimal(S=[("t", "failed")]), minimal(S=[("t", "passed")])])
    assert [key for key, _, _ in diff(previous, current)["new_failures"]] == ["S/t"]


def test_flaky_tells_hosts_apart_by_hostname():
    box_a = minimal(S=[("t", "passed")])
    box_a["run"]["target"] = {"hostname": "box-a"}
    box_b = minimal(S=[("t", "failed")])
    box_b["run"]["target"] = {"hostname": "box-b"}
    assert flaky([box_a, box_b]) == []


def test_exported_json_with_tiny_durations_loads_again():
    document = minimal(S=[("t", "passed")])
    document["suites"][0]["tests"][0]["duration_s"] = 0.000001
    text = json.dumps(document)
    assert "1e-06" in text
    assert load(text)["suites"][0]["tests"][0]["duration_s"] == pytest.approx(1e-6)


def test_merge_keeps_source_when_every_input_agrees():
    first, second = minimal(S=[("t", "passed")]), minimal(T=[("t", "passed")])
    first["source"] = second["source"] = {"commit": "abc123"}
    assert merge([first, second])["source"] == {"commit": "abc123"}
    second["source"] = {"commit": "def456"}
    assert "source" not in merge([first, second])


@pytest.mark.parametrize("command", ["merge", "export"])
def test_an_unwritable_output_is_a_plain_error(capsys, tmp_path, command):
    source = tmp_path / "r.yaml"
    source.write_text(json.dumps(minimal(S=[("t", "passed")])))
    extra = ["--json"] if command == "export" else []
    code = main([command, str(source), *extra, "-o", str(tmp_path / "no" / "dir" / "x")])
    assert code == 2
    assert "cannot write" in capsys.readouterr().err


def test_the_published_schema_accepts_only_major_1():
    schema = load_schema(1)
    document = minimal(S=[("t", "passed")])
    jsonschema.validate(document, schema)
    document["schema"] = "test-results/2"
    with pytest.raises(jsonschema.ValidationError):
        jsonschema.validate(document, schema)


def test_profile_is_a_list_of_files():
    document = minimal(S=[("t", "passed")])
    document["run"]["profile"] = ["a.yaml", "b,with,commas.yaml"]
    load(json.dumps(document))
    document["run"]["profile"] = "a.yaml"
    with pytest.raises(ResultsError):
        load(json.dumps(document))


def test_junit_export_of_a_message_with_an_ansi_escape_parses():
    import xml.etree.ElementTree as ET

    from ut_results.report import to_junit
    document = minimal(S=[("t", "failed")])
    document["suites"][0]["tests"][0]["message"] = "\x1b[31mred\x1b[0m failure"
    xml = to_junit(document)
    failure = ET.fromstring(xml.split("\n", 1)[1]).find(".//failure")
    assert failure.text == "\\x1b[31mred\\x1b[0m failure"
    assert failure.get("message") == "\\x1b[31mred\\x1b[0m failure"


def test_flaky_json_says_which_tests_are_quarantined(capsys, tmp_path):
    for index, status in enumerate(["passed", "failed"]):
        document = minimal(S=[("t", status)])
        document["run"]["id"] = f"run-{index}"
        (tmp_path / f"r{index}.json").write_text(json.dumps(document))
    quarantine = tmp_path / "q.yaml"
    quarantine.write_text("quarantine:\n  - {test: S/t, approved_by: Gerald}\n")
    code = main(["flaky", str(tmp_path), "--json", "--quarantine", str(quarantine)])
    found = json.loads(capsys.readouterr().out)
    assert code == 1
    assert found[0]["quarantined"] is True and found[0]["approved_by"] == "Gerald"


def test_a_test_twice_in_one_merged_file_is_one_observation():
    document = merge([minimal(S=[("t", "passed")]), minimal(S=[("t", "failed")])])
    assert flaky([document]) == []


@pytest.mark.parametrize("command", ["show", "validate"])
def test_a_results_file_that_is_not_utf8_is_a_plain_error(capsys, tmp_path, command):
    path = tmp_path / "r.yaml"
    path.write_bytes(b"schema: test-results/1\nrun: {id: \xff\xfe}\n")
    code = main([command, str(path)])
    out = capsys.readouterr()
    assert code in (1, 2) and "not UTF-8" in out.out + out.err


def test_a_quarantine_file_that_is_not_utf8_is_a_plain_error(tmp_path):
    path = tmp_path / "q.yaml"
    path.write_bytes(b"quarantine:\n  - {test: \xff\xfe}\n")
    with pytest.raises(ResultsError, match="not UTF-8"):
        load_quarantine(path)


def test_slashes_in_names_never_make_two_tests_one():
    previous = minimal(**{"a/b": [("c", "passed")], "a": [("b/c", "failed")]})
    current = minimal(**{"a/b": [("c", "failed")], "a": [("b/c", "passed")]})
    found = diff(previous, current)
    assert [key for key, _, _ in found["new_failures"]] == ["a\\/b/c"]
    assert [key for key, _, _ in found["fixed"]] == ["a/b\\/c"]


def test_a_whole_suite_quarantine_with_a_slash_in_its_name(tmp_path):
    path = tmp_path / "q.yaml"
    path.write_text("quarantine:\n  - {test: 'a\\/b/*', approved_by: Gerald}\n")
    approved, _ = load_quarantine(path)
    document = minimal(**{"a/b": [("c", "failed")], "a": [("b/c", "failed")]})
    held = [key for key, _, _ in diff(minimal(), document)["new_failures"]
            if is_quarantined(key, approved)]
    assert held == ["a\\/b/c"]
