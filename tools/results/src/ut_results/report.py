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
"""Turn results files into summaries, diffs, exports and flaky reports."""

import datetime
import json
import re
import xml.etree.ElementTree as ET

import yaml

from ut_results.results import ResultsError, iter_tests, started_time, test_key

FAILING = ("failed", "error")


# --- Quarantine ----------------------------------------------------------

def load_quarantine(path):
    """Read a quarantine list; return ``(approved, unapproved)`` mappings.

    The file is YAML::

        quarantine:
          - test: "L1 dsAudio/Set volume rejects out-of-range value"
            reason: "Fails one run in five on llama; ticket #123"
            approved_by: "Jane Doe"

    ``test`` is ``<suite>/<test>``, or ``<suite>/*`` for a whole suite.
    An entry only counts once a person has filled in ``approved_by``.
    """
    if path is None:
        return {}, {}
    try:
        with open(path, "r", encoding="utf-8") as handle:
            data = yaml.safe_load(handle) or {}
    except OSError as error:
        raise ResultsError(f"{path}: {error.strerror}") from None
    except UnicodeDecodeError:
        raise ResultsError(f"{path}: not UTF-8 text") from None
    except yaml.YAMLError as error:
        raise ResultsError(f"{path}: not valid YAML: {error}") from None
    entries = data.get("quarantine", []) if isinstance(data, dict) else None
    if not isinstance(entries, list):
        raise ResultsError(f"{path}: expected a 'quarantine' list")
    approved, unapproved = {}, {}
    for entry in entries:
        if not isinstance(entry, dict) or not entry.get("test"):
            raise ResultsError(f"{path}: each quarantine entry needs a 'test'")
        approver = entry.get("approved_by")
        target = approved if isinstance(approver, str) and approver.strip() else unapproved
        target[str(entry["test"])] = entry
    return approved, unapproved


def is_quarantined(key, quarantine):
    """Return the quarantine entry covering ``key`` (``suite/test``), if any."""
    if key in quarantine:
        return quarantine[key]
    suite = key.split("/", 1)[0]
    return quarantine.get(f"{suite}/*")


# --- show / summary ------------------------------------------------------

def summary_line(document, source=None):
    """One line: ``<id>: N passed, N failed, N skipped, N errors``."""
    totals = document["totals"]
    name = source or document["run"]["id"]
    return (f"{name}: {totals['passed']} passed, {totals['failed']} failed, "
            f"{totals['skipped']} skipped, {totals['errors']} errors")


def show(document, quarantine=None, slowest=5):
    """Return a Markdown summary: totals, failures, slowest tests,
    interface coverage and quarantined tests."""
    quarantine = quarantine or {}
    run = document["run"]
    totals = document["totals"]
    producer = run.get("producer", {})
    lines = [f"# Test results: {run['id']}", ""]
    facts = [f"Started {run['started']}"]
    if "duration_s" in run:
        facts.append(f"took {run['duration_s']:.3f} s")
    if producer:
        made = " ".join(str(producer[k]) for k in ("name", "version") if k in producer)
        if producer.get("backend"):
            made += f" ({producer['backend']})"
        facts.append(f"by {made}")
    target = run.get("target") or {}
    if target:
        facts.append("on " + ", ".join(f"{k} {v}" for k, v in target.items()))
    if run.get("profile"):
        facts.append(f"profile {', '.join(run['profile'])}")
    lines += ["; ".join(facts) + ".", ""]

    lines += ["| Passed | Failed | Skipped | Errors |", "|---|---|---|---|",
              f"| {totals['passed']} | {totals['failed']} | {totals['skipped']} | {totals['errors']} |", ""]

    failures = [(s, t) for s, t in iter_tests(document) if t["status"] in FAILING]
    lines.append(f"## Failures ({len(failures)})")
    lines.append("")
    if not failures:
        lines.append("None.")
    for suite, test in failures:
        mark = " (quarantined)" if is_quarantined(test_key(suite, test), quarantine) else ""
        detail = f"- **{suite['name']}** / {test['name']}: {test['status']}{mark}"
        if test.get("location"):
            detail += f" at `{test['location']}`"
        lines.append(detail)
        if test.get("message"):
            for message_line in str(test["message"]).splitlines():
                lines.append(f"  - {message_line}")
    lines.append("")

    timed = [(s, t) for s, t in iter_tests(document) if "duration_s" in t]
    if timed and slowest:
        timed.sort(key=lambda pair: pair[1]["duration_s"], reverse=True)
        lines += ["## Slowest tests", "", "| Test | Seconds |", "|---|---|"]
        for suite, test in timed[:slowest]:
            lines.append(f"| {suite['name']} / {test['name']} | {test['duration_s']:.3f} |")
        lines.append("")

    coverage = document.get("interface_coverage")
    if coverage:
        lines += ["## Interface coverage", "",
                  f"{coverage['tested']} of {coverage['functions']} interface functions have a test."]
        if coverage.get("untested"):
            lines.append("Untested: " + ", ".join(f"`{name}`" for name in coverage["untested"]))
        lines.append("")

    held = [(s, t) for s, t in iter_tests(document) if is_quarantined(test_key(s, t), quarantine)]
    if quarantine:
        lines += [f"## Quarantined tests ({len(held)} in this run)", ""]
        for key, entry in quarantine.items():
            reason = entry.get("reason", "no reason given")
            lines.append(f"- {key}: {reason} (approved by {entry['approved_by']})")
        lines.append("")
    return "\n".join(lines)


# --- diff ----------------------------------------------------------------

_RANK = {"passed": 0, "skipped": 1, "failed": 2, "error": 3}


def _statuses(document):
    """Map ``suite/test`` to its status. A merged file can hold the same
    name twice (two binaries with the same suite); the worst status wins,
    so a failure in one copy is never hidden by a pass in another."""
    statuses = {}
    for suite, test in iter_tests(document):
        key, status = test_key(suite, test), test["status"]
        if key not in statuses or _RANK.get(status, 0) > _RANK.get(statuses[key], 0):
            statuses[key] = status
    return statuses


def diff(previous, current):
    """Compare two runs. Return a mapping of lists of ``(key, before, after)``:
    ``new_failures``, ``fixed``, ``new_tests``, ``removed_tests``, ``changed``."""
    before, after = _statuses(previous), _statuses(current)
    result = {"new_failures": [], "fixed": [], "new_tests": [], "removed_tests": [], "changed": []}
    for key, status in after.items():
        if key not in before:
            result["new_tests"].append((key, None, status))
            if status in FAILING:
                result["new_failures"].append((key, None, status))
            continue
        old = before[key]
        if old == status:
            continue
        if status in FAILING and old not in FAILING:
            result["new_failures"].append((key, old, status))
        elif old in FAILING and status == "passed":
            result["fixed"].append((key, old, status))
        else:
            result["changed"].append((key, old, status))
    for key, status in before.items():
        if key not in after:
            result["removed_tests"].append((key, status, None))
    return result


def diff_markdown(changes, previous_name, current_name):
    """Render the output of :func:`diff` as Markdown."""
    titles = (("new_failures", "New failures"), ("fixed", "Fixed"),
              ("new_tests", "New tests"), ("removed_tests", "Removed tests"),
              ("changed", "Other status changes"))
    lines = [f"# Changes from {previous_name} to {current_name}", ""]
    for key, title in titles:
        rows = changes[key]
        lines.append(f"## {title} ({len(rows)})")
        lines.append("")
        for name, old, new in rows:
            lines.append(f"- {name}: {old or 'absent'} -> {new or 'absent'}")
        if not rows:
            lines.append("None.")
        lines.append("")
    return "\n".join(lines)


# --- export --------------------------------------------------------------

def to_json(document):
    """Return ``document`` as indented JSON."""
    return json.dumps(document, indent=2, default=str) + "\n"


def to_junit(document):
    """Return ``document`` as JUnit XML, for CI dashboards."""
    root = ET.Element("testsuites", name=str(document["run"]["id"]))
    totals = {"tests": 0, "failures": 0, "errors": 0, "skipped": 0, "time": 0.0}
    for suite in document["suites"]:
        tests = suite.get("tests", [])
        counts = {
            "tests": len(tests),
            "failures": sum(t["status"] == "failed" for t in tests),
            "errors": sum(t["status"] == "error" for t in tests),
            "skipped": sum(t["status"] == "skipped" for t in tests),
            "time": sum(t.get("duration_s", 0) for t in tests),
        }
        element = ET.SubElement(root, "testsuite", name=suite["name"],
                                **{k: _num(v) for k, v in counts.items()})
        for key, value in counts.items():
            totals[key] += value
        if suite.get("level"):
            properties = ET.SubElement(element, "properties")
            ET.SubElement(properties, "property", name="level", value=suite["level"])
        for test in tests:
            case = ET.SubElement(element, "testcase", classname=suite["name"], name=test["name"],
                                 time=_num(test.get("duration_s", 0)))
            if test.get("location"):
                case.set("file", test["location"].rsplit(":", 1)[0])
            message = test.get("message", "")
            if test["status"] == "failed":
                ET.SubElement(case, "failure", message=message.splitlines()[0] if message else "").text = message
            elif test["status"] == "error":
                ET.SubElement(case, "error", message=message.splitlines()[0] if message else "").text = message
            elif test["status"] == "skipped":
                ET.SubElement(case, "skipped", message=message)
    for key, value in totals.items():
        root.set(key, _num(value))
    _indent(root)
    text = ET.tostring(root, encoding="unicode")
    return '<?xml version="1.0" encoding="UTF-8"?>\n' + _XML_FORBIDDEN.sub(_visible, text) + "\n"


def _indent(element, level=0):
    """Indent an XML tree in place, two spaces a level, as ET.indent does.

    ET.indent needs Python 3.9; the RDK build image (Ubuntu 20.04) has 3.8.
    Only whitespace around elements changes, never an element's own text.
    """
    pad = "\n" + "  " * level
    children = list(element)
    if children:
        if not (element.text or "").strip():
            element.text = pad + "  "
        for child in children:
            _indent(child, level + 1)
        if not (children[-1].tail or "").strip():
            children[-1].tail = pad
    if level and not (element.tail or "").strip():
        element.tail = pad


# Characters XML 1.0 does not allow even escaped (ANSI colour codes in a
# test's output, for example). They are written as visible \xNN text.
_XML_FORBIDDEN = re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f\ufffe\uffff]")


def _visible(match):
    return f"\\x{ord(match.group()):02x}"


def _num(value):
    if isinstance(value, float):
        return f"{value:.6f}".rstrip("0").rstrip(".") or "0"
    return str(value)


# --- flaky ---------------------------------------------------------------

def flaky(documents, since=None):
    """Find tests whose status changed between runs on the same commit
    and target.

    ``documents`` is a list of results mappings (history). Runs are
    grouped by ``(commit, target)``: the commit is ``run.commit`` or
    ``source.commit``, the target is ``run.target`` (``device`` first,
    then ``platform``, then ``hostname``). Runs that record neither are grouped together,
    so history from one checkout and one box still works. ``since`` is a
    ``datetime.date``; older runs are ignored.

    Returns a list of mappings sorted by pass rate: ``test``, ``commit``,
    ``target``, ``runs``, ``passed``, ``failed``, ``pass_rate``.
    """
    groups = {}
    for document in documents:
        if since is not None:
            started = started_time(document)
            if started is None or started.date() < since:
                continue
        commit = document["run"].get("commit") or document.get("source", {}).get("commit")
        target = document["run"].get("target") or {}
        target_name = target.get("device") or target.get("platform") or target.get("hostname")
        # One observation per test per file: a merged file can hold the same
        # suite/test twice, and the worst status stands for that run.
        for name, status in _statuses(document).items():
            if status == "skipped":
                continue
            groups.setdefault((name, commit, target_name), []).append(status)

    found = []
    for (name, commit, target_name), statuses in groups.items():
        passed = statuses.count("passed")
        if passed == 0 or passed == len(statuses):
            continue
        found.append({
            "test": name,
            "commit": commit,
            "target": target_name,
            "runs": len(statuses),
            "passed": passed,
            "failed": len(statuses) - passed,
            "pass_rate": round(passed / len(statuses), 4),
        })
    found.sort(key=lambda item: (item["pass_rate"], item["test"]))
    return found


def flaky_markdown(found, quarantine=None):
    """Render the output of :func:`flaky` as Markdown."""
    quarantine = quarantine or {}
    lines = [f"# Flaky tests ({len(found)})", ""]
    if not found:
        lines.append("None: every test kept the same status on the same commit and target.")
        return "\n".join(lines) + "\n"
    lines += ["| Test | Commit | Target | Runs | Pass rate | Quarantined |", "|---|---|---|---|---|---|"]
    for item in found:
        held = "yes" if is_quarantined(item["test"], quarantine) else "no"
        lines.append(f"| {item['test']} | {item['commit'] or 'unknown'} | {item['target'] or 'unknown'} | "
                     f"{item['runs']} | {item['pass_rate'] * 100:.0f}% | {held} |")
    return "\n".join(lines) + "\n"


def parse_since(value):
    """Parse ``--since`` (``YYYY-MM-DD``)."""
    try:
        return datetime.date.fromisoformat(value)
    except ValueError:
        raise ResultsError(f"--since: {value!r} is not a YYYY-MM-DD date") from None
