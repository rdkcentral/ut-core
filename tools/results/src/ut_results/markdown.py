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
"""A Markdown overview of every results file under a folder.

The same overview as ``ut_results.html``, written as GitHub-flavoured
Markdown so it renders when opened on GitHub, in a wiki or in a PR
comment. It uses the same search (``html.find_results``).
"""

import datetime
import html as htmllib
import pathlib

from ut_results.html import STATUSES, _counts, _producer, _seconds, _target, _totals, _verdict, _when

ICON = {"passed": "✅", "failed": "❌", "error": "⚠️", "errors": "⚠️", "skipped": "⏭️"}


def _cell(value):
    """Text safe for a Markdown table cell: escaped, one line, no pipes."""
    text = htmllib.escape(str(value), quote=False).replace("|", "\\|")
    return "<br>".join(line for line in text.splitlines()) if text else ""


def _code(value):
    return f"`{str(value).replace('`', '')}`" if value else ""


def render(found, problems=(), root=".", title="Test results overview", generated=None, ignored=0):
    """Return the overview of ``found`` (a list of ``(name, document)``) as Markdown."""
    generated = generated or datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    root = str(pathlib.Path.cwd()) if str(root) in ("", ".") else str(root)
    runs = sorted(found, key=lambda item: str(item[1].get("run", {}).get("started", "")), reverse=True)
    grand = {key: 0 for key in STATUSES}
    for _, document in runs:
        for key, value in _totals(document).items():
            grand[key] += value
    tests = sum(grand.values())
    ran = tests - grand["skipped"]
    rate = f"{100 * grand['passed'] / ran:.1f}%" if ran else "—"
    bad_runs = sum(1 for _, d in runs if _verdict(_totals(d)) != "passed")
    broken = " and ".join(f"{grand[k]} {label}" for k, label in (("failed", "failed"), ("errors", "errored")) if grand[k])

    out = [f"# {_cell(title)}", "",
           f"Generated {generated} from {_code(root)}: {len(runs)} results file(s)"
           + (f", {ignored} other YAML/JSON file(s) ignored" if ignored else "") + ".", ""]
    out.append(f"> **✅ All {len(runs)} run(s) passed.**" if not bad_runs
               else f"> **❌ {broken or 'Errors in'} test(s) in {bad_runs} of {len(runs)} run(s).**")
    out += ["", "| Runs | Tests | ✅ Passed | ❌ Failed | ⏭️ Skipped | ⚠️ Errors | Pass rate |",
            "|---:|---:|---:|---:|---:|---:|---:|",
            f"| {len(runs)} | {tests} | {grand['passed']} | {grand['failed']} | {grand['skipped']} | {grand['errors']} | {rate} |",
            ""]

    if problems:
        out += ["## Files that could not be used", "", "| File | Problem |", "|---|---|"]
        out += [f"| {_code(n)} | {_cell(r)} |" for n, r in problems]
        out.append("")

    by_target = {}
    for _, document in runs:
        entry = by_target.setdefault(_target(document), {"runs": 0, **{k: 0 for k in STATUSES}})
        entry["runs"] += 1
        for key, value in _totals(document).items():
            entry[key] += value
    if len(by_target) > 1:
        out += ["## By target", "", "| Target | Runs | Passed | Failed | Skipped | Errors |",
                "|---|---:|---:|---:|---:|---:|"]
        for name, entry in sorted(by_target.items()):
            out.append(f"| {_cell(name)} | {entry['runs']} | {entry['passed']} | {entry['failed'] or ''} "
                       f"| {entry['skipped'] or ''} | {entry['errors'] or ''} |")
        out.append("")

    failures = [(d, s, t) for _, d in runs for s in d.get("suites", [])
                for t in s.get("tests", []) if t.get("status") in ("failed", "error")]
    if failures:
        out += [f"## Failures and errors ({len(failures)})", "",
                "| | Run | Suite | Test | Message | Where |", "|---|---|---|---|---|---|"]
        for document, suite, test in failures:
            out.append(f"| {ICON[test['status']]} | {_cell(document.get('run', {}).get('id', ''))} "
                       f"| {_cell(suite.get('name', ''))} | {_cell(test.get('name', ''))} "
                       f"| {_cell(test.get('message', ''))} | {_code(test.get('location'))} |")
        out.append("")

    out += ["## Runs", "", "| | Started | Run | Target | Written by | Duration | Pass | Fail | Skip | Err | File |",
            "|---|---|---|---|---|---:|---:|---:|---:|---:|---|"]
    for name, document in runs:
        totals, run = _totals(document), document.get("run", {})
        out.append(f"| {ICON[_verdict(totals)]} | {_cell(_when(document))} | {_cell(run.get('id', name))} "
                   f"| {_cell(_target(document))} | {_cell(_producer(document))} | {_seconds(run.get('duration_s'))} | "
                   + " | ".join(str(totals[k] or "") for k in STATUSES) + f" | {_code(name)} |")
    out.append("")

    out += ["## Every run", ""]
    for name, document in runs:
        totals, run = _totals(document), document.get("run", {})
        is_open = " open" if _verdict(totals) != "passed" else ""
        summary = (f"<details{is_open}><summary>{ICON[_verdict(totals)]} <b>{_cell(run.get('id', name))}</b>: "
                   f"{_cell(_counts(totals))}</summary>")
        facts = (f"File {_code(name)} · written by {_cell(_producer(document))} · "
                 f"profile {_cell(', '.join(run.get('profile') or []) or '—')} · commit {_cell(run.get('commit', '—'))}")
        out += [summary, "", facts, ""]
        coverage = document.get("interface_coverage")
        if isinstance(coverage, dict) and coverage.get("functions"):
            untested = coverage.get("untested") or []
            out += [f"Interface coverage: **{coverage.get('tested', 0)} of {coverage['functions']}** functions tested"
                    + (": not tested " + ", ".join(_code(u) for u in untested) if untested else "") + ".", ""]
        for suite in document.get("suites", []):
            level = f" ({suite['level']})" if suite.get("level") else ""
            out += [f"**{_cell(suite.get('name', ''))}**{level}", "", "| | Test | Duration | Message |", "|---|---|---:|---|"]
            for test in suite.get("tests", []):
                out.append(f"| {ICON.get(test.get('status'), '')} | {_cell(test.get('name', ''))} "
                           f"| {_seconds(test.get('duration_s'))} | {_cell(test.get('message', ''))} |")
            out.append("")
        out += ["</details>", ""]
    return "\n".join(out)
