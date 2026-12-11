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
"""Command line: ``ut-results <command>``.

Commands: validate, show, summary, merge, diff, export, flaky, html, markdown. Exit codes:
0 success, 1 the check failed (invalid file, new failures, flaky tests
found), 2 usage or read error.
"""

import argparse
import json
import pathlib
import sys

from ut_results import __version__, html, markdown, report
from ut_results.results import ResultsError, dump, load_file, merge


def _add_quarantine(parser):
    parser.add_argument("--quarantine", metavar="FILE",
                        help="approved quarantine list (YAML); quarantined tests are marked")


def build_parser():
    parser = argparse.ArgumentParser(prog="ut-results", description="Read common test results files (test-results/1).")
    parser.add_argument("--version", action="version", version=f"%(prog)s {__version__}")
    commands = parser.add_subparsers(dest="command", required=True)

    sub = commands.add_parser("validate", help="check files against the schema")
    sub.add_argument("files", nargs="+")

    sub = commands.add_parser("show", help="Markdown summary of one file")
    sub.add_argument("file")
    sub.add_argument("--slowest", type=int, default=5, metavar="N", help="list the N slowest tests (default 5)")
    _add_quarantine(sub)

    sub = commands.add_parser("summary", help="one line of totals per file")
    sub.add_argument("files", nargs="+")

    sub = commands.add_parser("merge", help="combine files into one run-level file")
    sub.add_argument("files", nargs="+")
    sub.add_argument("-o", "--output", help="write here instead of stdout")
    sub.add_argument("--id", dest="run_id", help="run.id for the merged file")

    sub = commands.add_parser("diff", help="compare with a previous run; exit 1 on new failures")
    sub.add_argument("previous")
    sub.add_argument("current")
    sub.add_argument("--json", action="store_true", help="print JSON instead of Markdown")

    sub = commands.add_parser("export", help="convert to JSON or JUnit XML")
    sub.add_argument("file")
    form = sub.add_mutually_exclusive_group(required=True)
    form.add_argument("--json", action="store_true")
    form.add_argument("--junit", action="store_true")
    sub.add_argument("-o", "--output", help="write here instead of stdout")

    sub = commands.add_parser("flaky", help="tests whose status changed on the same commit and target")
    sub.add_argument("paths", nargs="+", help="results files, or directories searched for *.yaml, *.yml, *.json")
    sub.add_argument("--since", metavar="YYYY-MM-DD", help="ignore runs that started before this date")
    sub.add_argument("--json", action="store_true", help="print JSON instead of Markdown")
    _add_quarantine(sub)

    for name, default, what in (("html", "results-overview.html", "an HTML page"),
                                ("markdown", "results-overview.md", "a Markdown page (renders on GitHub)")):
        sub = commands.add_parser(name, help=f"{what}: an overview of every results file under a folder")
        sub.add_argument("path", nargs="?", help="results folder (searched recursively) or one file; "
                                                 "default: the current folder")
        sub.add_argument("-o", "--output", default=default, help=f"page to write (default: {default})")
        sub.add_argument("--title", default="Test results overview")
    return parser


def _write(text, output):
    if output:
        try:
            pathlib.Path(output).write_text(text, encoding="utf-8")
        except OSError as error:
            raise ResultsError(f"cannot write {output}: {error.strerror}") from None
    else:
        sys.stdout.write(text)


def _history(paths):
    """Load every results file under ``paths``; warn about and skip the rest."""
    documents = []
    for path in map(pathlib.Path, paths):
        if path.is_dir():
            candidates = sorted(p for pattern in ("*.yaml", "*.yml", "*.json") for p in path.rglob(pattern))
        else:
            candidates = [path]
        for candidate in candidates:
            try:
                documents.append(load_file(candidate))
            except ResultsError as error:
                if not path.is_dir():
                    raise
                print(f"skipping {error}", file=sys.stderr)
    return documents


def run(args):
    if args.command == "validate":
        failed = 0
        for name in args.files:
            try:
                load_file(name)
                print(f"{name}: valid")
            except ResultsError as error:
                failed += 1
                print(f"invalid: {error}")
        return 1 if failed else 0

    if args.command == "show":
        quarantine, _ = report.load_quarantine(args.quarantine)
        _write(report.show(load_file(args.file), quarantine, args.slowest), None)
        return 0

    if args.command == "summary":
        for name in args.files:
            print(report.summary_line(load_file(name), name))
        return 0

    if args.command == "merge":
        merged = merge([load_file(name) for name in args.files], run_id=args.run_id)
        _write(dump(merged), args.output)
        return 0

    if args.command == "diff":
        changes = report.diff(load_file(args.previous), load_file(args.current))
        if args.json:
            _write(json.dumps(changes, indent=2) + "\n", None)
        else:
            _write(report.diff_markdown(changes, args.previous, args.current), None)
        return 1 if changes["new_failures"] else 0

    if args.command == "export":
        document = load_file(args.file)
        _write(report.to_json(document) if args.json else report.to_junit(document), args.output)
        return 0

    if args.command == "flaky":
        since = report.parse_since(args.since) if args.since else None
        quarantine, _ = report.load_quarantine(args.quarantine)
        found = report.flaky(_history(args.paths), since)
        if args.json:
            for item in found:
                entry = report.is_quarantined(item["test"], quarantine)
                item["quarantined"] = entry is not None
                if entry is not None:
                    item["approved_by"] = entry.get("approved_by")
            _write(json.dumps(found, indent=2) + "\n", None)
        else:
            _write(report.flaky_markdown(found, quarantine), None)
        return 1 if found else 0

    if args.command in ("html", "markdown"):
        # xts 2.0 can hand arguments over with surrounding spaces.
        args.path = args.path.strip() if args.path else None
        args.output = args.output.strip()
        if not args.path:
            args.path = "."
            print(f"ut-results: no results folder given; searching {pathlib.Path.cwd()} and below",
                  file=sys.stderr)
        found, problems, ignored = html.find_results(args.path)
        for name, reason in problems:
            print(f"ut-results: skipped {name}: {reason}", file=sys.stderr)
        renderer = html.render if args.command == "html" else markdown.render
        page = renderer(found, problems, root=args.path, title=args.title.strip(), ignored=ignored)
        _write(page, args.output)
        failed = sum(html._totals(d)["failed"] + html._totals(d)["errors"] for _, d in found)
        print(f"Wrote {args.output}: {len(found)} results file(s), {failed} failed or errored test(s)"
              + (f", {len(problems)} file(s) skipped" if problems else ""))
        return 0

    raise AssertionError(args.command)


def main(argv=None):
    args = build_parser().parse_args(argv)
    try:
        return run(args)
    except ResultsError as error:
        print(f"ut-results: {error}", file=sys.stderr)
        return 2
