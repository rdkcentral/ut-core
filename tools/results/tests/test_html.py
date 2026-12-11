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
"""Tests for ``ut-results html``: the overview page of a results folder."""

import pathlib
import shutil

import pytest

from ut_results.cli import main
from ut_results.html import find_results, render
from ut_results.results import ResultsError

EXAMPLES = pathlib.Path(__file__).resolve().parent.parent / "examples"


@pytest.fixture
def tree(tmp_path):
    """A results folder: two valid files one level down, one broken file, one unrelated YAML."""
    (tmp_path / "nightly" / "a").mkdir(parents=True)
    for example in EXAMPLES.glob("*.yaml"):
        shutil.copy(example, tmp_path / "nightly" / "a" / example.name)
    (tmp_path / "other.yaml").write_text("foo: 1\n")
    (tmp_path / "broken.yaml").write_text("schema: test-results/1\nrun: {}\n")
    return tmp_path


def run(capsys, *argv):
    code = main(list(argv))
    out = capsys.readouterr()
    return code, out.out, out.err


def test_a_missing_folder_is_reported_by_name(capsys, tmp_path):
    code, _, err = run(capsys, "html", str(tmp_path / "nope"), "-o", str(tmp_path / "x.html"))
    assert code == 2
    assert "results folder not found" in err and "nope" in err


def test_a_folder_without_results_says_how_to_make_them(capsys, tmp_path):
    (tmp_path / "other.yaml").write_text("foo: 1\n")
    code, _, err = run(capsys, "html", str(tmp_path), "-o", str(tmp_path / "x.html"))
    assert code == 2
    assert "no test-results files found" in err and "-r <file>" in err
    assert not (tmp_path / "x.html").exists()


def test_a_folder_of_only_broken_files_lists_what_is_wrong(capsys, tmp_path):
    (tmp_path / "broken.yaml").write_text("schema: test-results/1\nrun: {}\n")
    code, _, err = run(capsys, "html", str(tmp_path), "-o", str(tmp_path / "x.html"))
    assert code == 2
    assert "broken.yaml" in err and "totals" in err


def test_the_folder_is_searched_recursively_and_bad_files_are_skipped_with_a_reason(tree):
    found, problems, ignored = find_results(tree)
    assert sorted(name for name, _ in found) == ["nightly/a/single-binary.yaml", "nightly/a/test-record.yaml"]
    assert [name for name, _ in problems] == ["broken.yaml"]
    assert ignored == 1


def test_with_no_folder_given_the_current_folder_is_searched(capsys, tree, monkeypatch):
    monkeypatch.chdir(tree)
    code, out, err = run(capsys, "html")
    assert code == 0
    assert "no results folder given" in err and "skipped broken.yaml" in err
    assert "2 results file(s)" in out
    assert (tree / "results-overview.html").exists()


def test_the_page_shows_totals_failures_and_every_run(capsys, tree):
    page_path = tree / "out.html"
    code, _, _ = run(capsys, "html", str(tree), "-o", str(page_path), "--title", "Nightly")
    assert code == 0
    page = page_path.read_text()
    assert page.startswith("<!DOCTYPE html>") and "<title>Nightly</title>" in page
    assert "Set volume rejects out-of-range value" in page          # the failure is listed
    assert "test_l1_dsAudio.c:412" in page                          # with where it failed
    assert "Files that could not be used" in page and "broken.yaml" in page
    assert "1 failed test(s) in 1 of 2 run(s)" in page
    assert "<script" not in page and "http://" not in page.replace("http://www.apache.org", "")


def test_text_from_results_files_is_escaped():
    document = {"schema": "test-results/1", "run": {"id": "<b>x</b>", "started": "2026-12-11T10:00:00Z"},
                "totals": {"passed": 0, "failed": 1, "skipped": 0, "errors": 0},
                "suites": [{"name": "s", "tests": [{"name": "<script>alert(1)</script>", "status": "failed"}]}]}
    page = render([("a.yaml", document)])
    assert "<script>alert" not in page and "&lt;script&gt;alert(1)" in page


def test_an_unwritable_page_is_a_plain_error(capsys, tree):
    code, _, err = run(capsys, "html", str(tree), "-o", str(tree / "no" / "dir" / "x.html"))
    assert code == 2
    assert "cannot write" in err


def test_find_results_refuses_a_missing_path(tmp_path):
    with pytest.raises(ResultsError):
        find_results(tmp_path / "missing")


def test_the_example_history_is_valid_and_shows_each_kind_of_result():
    found, problems, _ = find_results(EXAMPLES / "history")
    assert len(found) == 75 and not problems
    page = render(found, root="history")
    assert "suite setup failed: no HDMI input on the vDevice" in page   # errors
    assert "Ping every logical address" in page                         # the flaky one
    assert "not supported on a vDevice" in page                         # skipped


def test_the_example_history_has_one_flaky_test():
    from ut_results.report import flaky
    found, _, _ = find_results(EXAMPLES / "history")
    assert {item["test"] for item in flaky([d for _, d in found])} == {"L2 hdmiCec/Ping every logical address"}


def test_the_markdown_overview_has_the_same_content(capsys, tree):
    page_path = tree / "out.md"
    code, out, _ = run(capsys, "markdown", str(tree), "-o", str(page_path), "--title", "Nightly")
    assert code == 0 and "2 results file(s)" in out
    page = page_path.read_text()
    assert page.startswith("# Nightly")
    assert "Set volume rejects out-of-range value" in page and "`test_l1_dsAudio.c:412`" in page
    assert "## Files that could not be used" in page and "broken.yaml" in page
    assert "<script" not in page


def test_markdown_table_cells_survive_pipes_newlines_and_markup():
    from ut_results.markdown import render as render_md
    document = {"schema": "test-results/1", "run": {"id": "a|b", "started": "2026-12-11T10:00:00Z"},
                "totals": {"passed": 0, "failed": 1, "skipped": 0, "errors": 0},
                "suites": [{"name": "s", "tests": [{"name": "<b>x</b>", "status": "failed",
                                                     "message": "line 1\nline | 2"}]}]}
    page = render_md([("a.yaml", document)])
    assert "a\\|b" in page and "&lt;b&gt;x&lt;/b&gt;" in page and "line 1<br>line \\| 2" in page


def test_a_missing_folder_is_reported_for_markdown_too(capsys, tmp_path):
    code, _, err = run(capsys, "markdown", str(tmp_path / "nope"))
    assert code == 2 and "results folder not found" in err
