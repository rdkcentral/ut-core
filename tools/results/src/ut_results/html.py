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
"""An HTML overview of every results file under a folder.

``find_results`` searches a folder and every folder below it for files that
declare ``schema: test-results/...``; ``render`` turns what it found into one
self-contained page (no external CSS, scripts or fonts). ``render`` only
reads the documents it is given, so it can move to its own package later.
"""

import datetime
import html
import pathlib

from ut_results.results import ResultsError, load

PATTERNS = ("*.yaml", "*.yml", "*.json")
MARKER = "test-results/"
STATUSES = ("passed", "failed", "skipped", "errors")


def find_results(root):
    """Return ``(found, problems, ignored)`` for every candidate under ``root``.

    ``found`` is a list of ``(relative path, document)``; ``problems`` a list
    of ``(relative path, reason)`` for files that declare the schema but are
    not valid; ``ignored`` the number of other YAML/JSON files skipped.
    Raises ResultsError when ``root`` is missing or holds no results file.
    """
    root = pathlib.Path(root)
    if not root.exists():
        raise ResultsError(f"results folder not found: {root}")
    if root.is_file():
        candidates, base = [root], root.parent
    else:
        candidates = sorted({p for pattern in PATTERNS for p in root.rglob(pattern)
                             if not any(part.startswith(".") for part in p.relative_to(root).parts)})
        base = root
    found, problems, ignored = [], [], 0
    for path in candidates:
        name = str(path.relative_to(base))
        try:
            text = path.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError) as error:
            problems.append((name, f"cannot be read: {error}"))
            continue
        if MARKER not in text:
            ignored += 1
            continue
        try:
            found.append((name, load(text, name)))
        except ResultsError as error:
            message, prefix = str(error), f"{name}: "
            problems.append((name, message[len(prefix):] if message.startswith(prefix) else message))
    if not found:
        where = "file" if root.is_file() else "folder"
        if problems:
            listed = "; ".join(f"{n}: {r}" for n, r in problems)
            raise ResultsError(f"no valid test-results file in {where} {root}: {listed}")
        raise ResultsError(
            f"no test-results files found in {where} {root} "
            f"(searched {len(candidates)} .yaml/.yml/.json file(s), none declares 'schema: test-results/1'). "
            "A ut-core test binary writes one with -r <file>.")
    return found, problems, ignored


def _e(value):
    return html.escape(str(value), quote=True)


def _totals(document):
    totals = document.get("totals", {})
    return {key: int(totals.get(key, 0) or 0) for key in STATUSES}


def _verdict(totals):
    if totals["errors"]:
        return "error"
    if totals["failed"]:
        return "failed"
    return "passed"


def _started(document):
    return str(document.get("run", {}).get("started", ""))


def _when(document):
    return _started(document).replace("T", " ", 1)


def _target(document):
    target = document.get("run", {}).get("target", {}) or {}
    name = target.get("device") or target.get("hostname") or target.get("platform")
    if name and target.get("platform") and target["platform"] != name:
        name = f"{name} ({target['platform']})"
    parts = [name, target.get("software"), target.get("arch")]
    if target.get("hostname") and target["hostname"] not in (target.get("device"), name):
        parts.append(target["hostname"])
    return " · ".join(str(p) for p in parts if p) or "—"


def _producer(document):
    producer = document.get("run", {}).get("producer", {}) or {}
    text = " ".join(str(producer[k]) for k in ("name", "version") if producer.get(k))
    if producer.get("backend"):
        text += f" ({producer['backend']})"
    return text or "—"


def _seconds(value):
    if value in (None, ""):
        return "—"
    value = float(value)
    if value >= 60:
        return f"{int(value // 60)} min {value % 60:.0f} s"
    return f"{value:.2f} s" if value < 10 else f"{value:.1f} s"


def _bar(totals):
    count = sum(totals.values())
    if not count:
        return '<div class="bar empty"></div>'
    cells = "".join(f'<span class="{key}" style="width:{100 * totals[key] / count:.2f}%"></span>'
                    for key in STATUSES if totals[key])
    return f'<div class="bar" title="{_e(_counts(totals))}">{cells}</div>'


def _counts(totals):
    return ", ".join(f"{totals[k]} {k}" for k in STATUSES if totals[k]) or "no tests"


def _pill(status):
    return f'<span class="pill {_e(status)}">{_e(status)}</span>'


def render(found, problems=(), root=".", title="Test results overview", generated=None, ignored=0):
    """Return the overview page for ``found`` (a list of ``(name, document)``)."""
    generated = generated or datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    runs = sorted(found, key=lambda item: _started(item[1]), reverse=True)
    grand = {key: 0 for key in STATUSES}
    for _, document in runs:
        for key, value in _totals(document).items():
            grand[key] += value
    tests = sum(grand.values())
    ran = tests - grand["skipped"]
    rate = f"{100 * grand['passed'] / ran:.1f}%" if ran else "—"
    bad_runs = sum(1 for _, d in runs if _verdict(_totals(d)) != "passed")
    verdict = "passed" if not bad_runs else ("error" if grand["errors"] and not grand["failed"] else "failed")
    broken = " and ".join(f"{grand[k]} {label}" for k, label in (("failed", "failed"), ("errors", "errored")) if grand[k])
    headline = (f"All {len(runs)} run(s) passed" if not bad_runs
                else f"{broken or 'Errors in'} test(s) in {bad_runs} of {len(runs)} run(s)")
    root = str(pathlib.Path.cwd()) if str(root) in ("", ".") else str(root)

    out = [_HEAD.replace("@TITLE@", _e(title)),
           f'<header><h1>{_e(title)}</h1><p class="muted">Generated {_e(generated)} from '
           f'<code>{_e(root)}</code>: {len(runs)} results file(s)'
           + (f", {ignored} other YAML/JSON file(s) ignored" if ignored else "") + "</p></header>",
           f'<div class="verdict {verdict}">{_e(headline)}</div>',
           '<section class="tiles">']
    for label, value, cls in (("Runs", len(runs), ""), ("Tests", tests, ""), ("Passed", grand["passed"], "passed"),
                              ("Failed", grand["failed"], "failed"), ("Skipped", grand["skipped"], "skipped"),
                              ("Errors", grand["errors"], "error"), ("Pass rate", rate, "")):
        out.append(f'<div class="tile {cls}"><div class="n">{_e(value)}</div><div class="l">{label}</div></div>')
    out.append("</section>")

    if problems:
        out.append('<section><h2>Files that could not be used</h2><table><tr><th>File</th><th>Problem</th></tr>')
        out += [f"<tr><td><code>{_e(n)}</code></td><td>{_e(r)}</td></tr>" for n, r in problems]
        out.append("</table></section>")

    out.append('<section><h2>Runs</h2><table><tr><th></th><th>Started</th><th>Run</th><th>Target</th>'
               '<th>Written by</th><th>Duration</th><th class="num">Pass</th><th class="num">Fail</th>'
               '<th class="num">Skip</th><th class="num">Err</th><th>Share</th><th>File</th></tr>')
    for index, (name, document) in enumerate(runs):
        totals, run = _totals(document), document.get("run", {})
        out.append(
            f'<tr><td>{_pill(_verdict(totals))}</td><td class="nowrap">{_e(_when(document))}</td>'
            f'<td><a href="#run-{index}">{_e(run.get("id", name))}</a></td><td>{_e(_target(document))}</td>'
            f'<td>{_e(_producer(document))}</td><td>{_seconds(run.get("duration_s"))}</td>'
            + "".join(f'<td class="num {k}">{totals[k] or ""}</td>' for k in STATUSES)
            + f'<td>{_bar(totals)}</td><td><code>{_e(name)}</code></td></tr>')
    out.append("</table></section>")

    failures = [(i, d, s, t) for i, (_, d) in enumerate(runs) for s in d.get("suites", [])
                for t in s.get("tests", []) if t.get("status") in ("failed", "error")]
    if failures:
        out.append(f'<section><h2>Failures and errors ({len(failures)})</h2><table><tr><th></th><th>Run</th>'
                   '<th>Suite</th><th>Test</th><th>Message</th><th>Where</th></tr>')
        for index, document, suite, test in failures:
            out.append(f'<tr><td>{_pill(test.get("status"))}</td>'
                       f'<td><a href="#run-{index}">{_e(document.get("run", {}).get("id", ""))}</a></td>'
                       f'<td>{_e(suite.get("name", ""))}</td><td>{_e(test.get("name", ""))}</td>'
                       f'<td class="msg">{_e(test.get("message", ""))}</td>'
                       f'<td><code>{_e(test.get("location", ""))}</code></td></tr>')
        out.append("</table></section>")

    out.append("<section><h2>Every run</h2>")
    for index, (name, document) in enumerate(runs):
        totals, run = _totals(document), document.get("run", {})
        is_open = " open" if _verdict(totals) != "passed" else ""
        out.append(f'<details id="run-{index}"{is_open}><summary>{_pill(_verdict(totals))} '
                   f'<b>{_e(run.get("id", name))}</b> <span class="muted">{_e(_when(document))} · '
                   f'{_e(_target(document))} · {_e(_counts(totals))}</span></summary>')
        facts = [("File", f"<code>{_e(name)}</code>"), ("Written by", _e(_producer(document))),
                 ("Profile", _e(", ".join(run.get("profile") or []) or "—")), ("Commit", _e(run.get("commit", "—"))),
                 ("Duration", _seconds(run.get("duration_s")))]
        out.append('<dl class="facts">' + "".join(f"<dt>{k}</dt><dd>{v}</dd>" for k, v in facts) + "</dl>")
        coverage = document.get("interface_coverage")
        if isinstance(coverage, dict) and coverage.get("functions"):
            untested = coverage.get("untested") or []
            out.append(f'<p>Interface coverage: <b>{_e(coverage.get("tested", 0))} of {_e(coverage["functions"])}</b> '
                       "functions tested" + (": not tested " + ", ".join(f"<code>{_e(u)}</code>" for u in untested)
                                              if untested else "") + "</p>")
        for suite in document.get("suites", []):
            level = f' <span class="tag">{_e(suite["level"])}</span>' if suite.get("level") else ""
            out.append(f'<h3>{_e(suite.get("name", ""))}{level}</h3><table class="tests">'
                       '<tr><th></th><th>Test</th><th>Duration</th><th>Message</th></tr>')
            for test in suite.get("tests", []):
                out.append(f'<tr><td>{_pill(test.get("status", ""))}</td><td>{_e(test.get("name", ""))}</td>'
                           f'<td>{_seconds(test.get("duration_s"))}</td>'
                           f'<td class="msg">{_e(test.get("message", ""))}</td></tr>')
            out.append("</table>")
        out.append("</details>")
    out.append("</section></body></html>\n")
    return "\n".join(out)


_HEAD = """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>@TITLE@</title>
<style>
:root{--ink:#1f2328;--muted:#5b6472;--line:#d8dde4;--pass:#1f7a45;--fail:#ac1c31;--skip:#8f96a1;--err:#b26a00;--pale:#f6f7f9}
body{font:15px/1.45 system-ui,-apple-system,"Segoe UI",sans-serif;color:var(--ink);margin:0 auto;max-width:1280px;padding:24px}
h1{font-size:28px;margin:0 0 4px}h2{font-size:20px;margin:32px 0 10px}h3{font-size:16px;margin:18px 0 6px}
.muted{color:var(--muted)}code{font:13px ui-monospace,Menlo,Consolas,monospace}
.verdict{margin:16px 0;padding:12px 16px;border-radius:10px;font-weight:600;color:#fff}
.verdict.passed{background:var(--pass)}.verdict.failed{background:var(--fail)}.verdict.error{background:var(--err)}
.tiles{display:flex;flex-wrap:wrap;gap:10px}
.tile{flex:1 1 110px;background:var(--pale);border:1px solid var(--line);border-radius:10px;padding:10px 14px}
.tile .n{font-size:24px;font-weight:700}.tile .l{color:var(--muted);font-size:13px}
.tile.passed .n{color:var(--pass)}.tile.failed .n{color:var(--fail)}.tile.skipped .n{color:var(--skip)}.tile.error .n{color:var(--err)}
table{border-collapse:collapse;width:100%;font-size:14px}th,td{text-align:left;padding:6px 8px;border-bottom:1px solid var(--line);vertical-align:top}
th{background:var(--pale);font-weight:600}td.num,th.num{text-align:right}
td.failed{color:var(--fail);font-weight:600}td.errors{color:var(--err);font-weight:600}
.msg{font:13px ui-monospace,Menlo,Consolas,monospace;white-space:pre-wrap;word-break:break-word}
.pill{display:inline-block;min-width:54px;text-align:center;border-radius:999px;padding:1px 8px;font-size:12px;font-weight:600;color:#fff;background:var(--skip)}
.pill.passed{background:var(--pass)}.pill.failed{background:var(--fail)}.pill.error,.pill.errors{background:var(--err)}
.bar{display:flex;width:140px;height:10px;border-radius:5px;overflow:hidden;background:var(--line)}
.bar span{display:block;height:100%}.bar .passed{background:var(--pass)}.bar .failed{background:var(--fail)}
.bar .skipped{background:var(--skip)}.bar .errors{background:var(--err)}
details{border:1px solid var(--line);border-radius:10px;padding:8px 14px;margin:10px 0}
summary{cursor:pointer;padding:4px 0}.tag{font-size:12px;background:#ece8f7;color:#5b3aa0;border-radius:6px;padding:1px 6px}
dl.facts{display:grid;grid-template-columns:max-content 1fr;gap:2px 14px;margin:8px 0}dl.facts dt{color:var(--muted)}dl.facts dd{margin:0}
a{color:#1857a8}.nowrap{white-space:nowrap}
</style></head><body>"""
