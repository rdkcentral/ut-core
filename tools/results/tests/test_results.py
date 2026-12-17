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
"""The schema, the validator and merge (test-results/1)."""

import json

import jsonschema
import pytest
import yaml

from ut_results import ResultsError, UnsupportedSchemaError, ValidationError, dump, load, load_file, merge, validate
from ut_results.schema import load_schema, unsupported_keywords


def test_examples_are_valid(examples):
    assert examples, "no examples found"
    for path in examples:
        assert load_file(path)["schema"] == "test-results/1"


def test_examples_pass_a_full_json_schema_validator(examples):
    schema = load_schema(1)
    jsonschema.Draft202012Validator.check_schema(schema)
    for path in examples:
        jsonschema.validate(yaml.safe_load(path.read_text()), schema)


def test_schema_uses_only_keywords_the_checker_applies():
    assert unsupported_keywords(load_schema(1)) == set()


@pytest.mark.parametrize("path, field", [
    ((), "schema"), ((), "run"), ((), "totals"), ((), "suites"),
    (("run",), "id"), (("run",), "started"), (("totals",), "errors"),
    (("suites", 0), "name"), (("suites", 0, "tests", 0), "status"),
])
def test_missing_required_field_is_rejected(make, path, field):
    document = make(s=[("t", "passed")])
    node = document
    for part in path:
        node = node[part]
    del node[field]
    with pytest.raises(ValidationError) as caught:
        validate(document)
    assert field in str(caught.value)


def test_unknown_major_version_is_rejected_with_a_clear_message(make):
    document = make(s=[("t", "passed")])
    document["schema"] = "test-results/2"
    with pytest.raises(UnsupportedSchemaError, match="test-results/2 is not supported.*upgrade"):
        validate(document)


def test_malformed_schema_field_is_rejected(make):
    document = make(s=[("t", "passed")])
    document["schema"] = "results-1"
    with pytest.raises(ValidationError, match="test-results/<major>"):
        validate(document)


def test_unknown_extra_fields_are_accepted(make):
    document = make(s=[("t", "passed")])
    document["future_block"] = {"anything": [1, 2]}
    document["run"]["new_field"] = "x"
    document["suites"][0]["tests"][0]["retries"] = 2
    assert validate(document) is document


@pytest.mark.parametrize("change, expected", [
    (lambda d: d["suites"][0]["tests"][0].update(status="broken"), "not one of"),
    (lambda d: d["suites"][0].update(level="L9"), "not one of"),
    (lambda d: d["totals"].update(passed=-1), "less than 0"),
    (lambda d: d["run"].update(duration_s="slow"), "expected number"),
    (lambda d: d["totals"].update(passed=True), "expected integer"),
])
def test_wrong_values_are_rejected(make, change, expected):
    document = make(s=[("t", "passed")])
    change(document)
    with pytest.raises(ValidationError, match=expected):
        validate(document)


def test_totals_must_match_the_tests(make):
    document = make(s=[("a", "passed"), ("b", "failed")])
    document["totals"]["failed"] = 0
    with pytest.raises(ValidationError, match="totals.failed"):
        validate(document)


def test_yaml_and_json_both_load(make):
    document = make(s=[("t", "passed")])
    assert load(dump(document)) == document
    assert load(json.dumps(document)) == document


def test_yaml_quirks_survive_a_round_trip(make):
    document = make(s=[("no", "passed"), ("1.0", "passed"), ("on: off", "passed")])
    text = dump(document)
    names = [t["name"] for t in load(text)["suites"][0]["tests"]]
    assert names == ["no", "1.0", "on: off"]


def test_not_yaml_is_a_results_error():
    with pytest.raises(ResultsError, match="not valid YAML"):
        load("a: [unclosed")


def test_merge_combines_suites_and_recounts(make):
    one = make(first=[("a", "passed"), ("b", "failed")])
    two = make(second=[("c", "skipped"), ("d", "error")])
    two["run"]["started"] = "2026-12-11T09:00:00Z"
    two["run"]["duration_s"] = 2.5
    merged = merge([one, two], run_id="combined")
    validate(merged)
    assert [s["name"] for s in merged["suites"]] == ["first", "second"]
    assert merged["totals"] == {"passed": 1, "failed": 1, "skipped": 1, "errors": 1}
    assert merged["run"]["id"] == "combined"
    assert merged["run"]["started"] == "2026-12-11T09:00:00Z"
    assert merged["run"]["duration_s"] == 3.5
    assert merged["run"]["producer"]["name"] == "ut-results"


def test_merge_keeps_target_only_when_inputs_agree(make):
    one, two = make(a=[("t", "passed")]), make(b=[("t", "passed")])
    one["run"]["target"] = {"platform": "llama"}
    two["run"]["target"] = {"platform": "llama"}
    assert merge([one, two])["run"]["target"] == {"platform": "llama"}
    two["run"]["target"] = {"platform": "other"}
    assert "target" not in merge([one, two])["run"]


def test_merges_of_different_runs_with_the_same_start_get_different_ids(make):
    a, b, c = (make(s=[("t", "passed")]) for _ in range(3))
    for document, run_id in ((a, "run-a"), (b, "run-b"), (c, "run-c")):
        document["run"]["id"] = run_id
    assert merge([a, b])["run"]["id"] != merge([a, c])["run"]["id"]
    assert merge([a, b])["run"]["id"] == merge([a, b])["run"]["id"]


def test_merge_concatenates_brick_blocks(examples):
    record = load_file(next(p for p in examples if p.name == "test-record.yaml"))
    merged = merge([record, record])
    assert merged["kind"] == "test-record"
    assert len(merged["packages"]) == 2
    assert len(merged["measurements"]) == 2
    assert len(merged["coverage"]["files"]) == 2


def test_merge_refuses_invalid_input(make):
    bad = make(a=[("t", "passed")])
    bad["schema"] = "test-results/9"
    with pytest.raises(UnsupportedSchemaError):
        merge([make(a=[("t", "passed")]), bad])
    with pytest.raises(ResultsError):
        merge([])
