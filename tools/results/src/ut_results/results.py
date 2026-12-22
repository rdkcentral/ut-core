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
"""Load, validate, merge and write ``test-results/<major>`` files."""

import datetime
import hashlib
import json
import re

import yaml

from ut_results import schema as _schema

SCHEMA_PREFIX = "test-results/"
SUPPORTED_MAJORS = (1,)
STATUSES = ("passed", "failed", "skipped", "error")
_TOTAL_KEYS = {"passed": "passed", "failed": "failed", "skipped": "skipped", "error": "errors"}


class ResultsError(Exception):
    """A results file can't be read or doesn't follow the schema."""


class UnsupportedSchemaError(ResultsError):
    """The file declares a schema major version this reader doesn't know."""


class ValidationError(ResultsError):
    """The file breaks the schema; ``problems`` lists each break."""

    def __init__(self, problems, source=None):
        self.problems = list(problems)
        where = f"{source}: " if source else ""
        super().__init__(where + "; ".join(self.problems))


def schema_major(document):
    """Return the major version declared by ``document``'s ``schema`` field."""
    declared = document.get("schema") if isinstance(document, dict) else None
    if declared is None:
        raise ValidationError(["$: missing required field 'schema'"])
    match = re.fullmatch(r"test-results/([0-9]+)", str(declared))
    if match is None:
        raise ValidationError([f"$.schema: {declared!r} is not test-results/<major>"])
    return int(match.group(1))


def validate(document, source=None):
    """Check ``document`` and return it; raise ``ResultsError`` if it's wrong.

    Unknown fields are accepted. An unknown major version is refused with
    a message naming the versions this reader supports.
    """
    if not isinstance(document, dict):
        raise ValidationError(["$: a results file must be a mapping"], source)
    try:
        major = schema_major(document)
    except ValidationError as error:
        raise ValidationError(error.problems, source) from None
    if major not in SUPPORTED_MAJORS:
        known = ", ".join(f"{SCHEMA_PREFIX}{m}" for m in SUPPORTED_MAJORS)
        where = f"{source}: " if source else ""
        raise UnsupportedSchemaError(
            f"{where}{SCHEMA_PREFIX}{major} is not supported by this reader "
            f"(supports {known}); upgrade ut-results to read it"
        )
    problems = _schema.check(document, _schema.load_schema(major))
    if not problems:
        problems = _check_totals(document)
    if problems:
        raise ValidationError(problems, source)
    return document


def _check_totals(document):
    counted = count_totals(document.get("suites", []))
    problems = []
    for key, value in counted.items():
        if document["totals"].get(key) != value:
            problems.append(
                f"$.totals.{key}: says {document['totals'].get(key)} "
                f"but the suites hold {value}"
            )
    return problems


def count_totals(suites):
    """Count test statuses across ``suites`` into a ``totals`` mapping."""
    totals = {"passed": 0, "failed": 0, "skipped": 0, "errors": 0}
    for suite in suites:
        for test in suite.get("tests", []):
            key = _TOTAL_KEYS.get(test.get("status"))
            if key is not None:
                totals[key] += 1
    return totals


def load(text, source=None):
    """Parse YAML or JSON ``text`` with a safe loader and validate it.

    JSON is read with the JSON decoder first: PyYAML's safe loader reads
    JSON numbers such as ``1e-06`` as strings."""
    if text.lstrip()[:1] in ("{", "["):
        try:
            return validate(json.loads(text), source)
        except json.JSONDecodeError:
            pass
    try:
        document = yaml.safe_load(text)
    except yaml.YAMLError as error:
        where = f"{source}: " if source else ""
        raise ResultsError(f"{where}not valid YAML: {error}") from None
    return validate(document, source)


def load_file(path):
    """Read and validate the results file at ``path``."""
    try:
        with open(path, "r", encoding="utf-8") as handle:
            text = handle.read()
    except OSError as error:
        raise ResultsError(f"{path}: {error.strerror}") from None
    except UnicodeDecodeError:
        raise ResultsError(f"{path}: not UTF-8 text") from None
    return load(text, str(path))


def dump(document, stream=None):
    """Write ``document`` as block-style YAML; strings that YAML could
    misread (``no``, ``1.0``) are quoted by the dumper."""
    return yaml.safe_dump(
        document, stream, sort_keys=False, default_flow_style=False,
        allow_unicode=True, width=1000,
    )


def merge(documents, run_id=None, producer=None):
    """Combine several results files into one run-level file.

    Suites are kept in order, totals recounted, ``run.started`` is the
    earliest start and ``run.duration_s`` the sum. ``run.target`` and
    ``run.profile`` and ``source`` are kept when every input agrees. Coverage files,
    packages and measurements are concatenated.
    """
    if not documents:
        raise ResultsError("nothing to merge")
    for document in documents:
        validate(document)

    runs = [d["run"] for d in documents]
    started = min(r["started"] for r in runs)
    # Inputs' run.id values are unique, so a digest of them tells merges apart.
    digest = hashlib.sha256("\n".join(str(r["id"]) for r in runs).encode()).hexdigest()[:12]
    merged_run = {
        "id": run_id or f"{started}-merged-{digest}",
        "started": started,
        "duration_s": round(sum(r.get("duration_s", 0) for r in runs), 6),
        "producer": producer or {"name": "ut-results", "version": _version()},
    }
    for key in ("target", "profile", "commit"):
        values = [r.get(key) for r in runs]
        if values[0] is not None and all(v == values[0] for v in values):
            merged_run[key] = values[0]

    suites = [suite for d in documents for suite in d["suites"]]
    merged = {
        "schema": f"{SCHEMA_PREFIX}{max(SUPPORTED_MAJORS)}",
        "run": merged_run,
        "totals": count_totals(suites),
        "suites": suites,
    }
    sources = [d.get("source") for d in documents]
    if sources[0] is not None and all(s == sources[0] for s in sources):
        merged["source"] = sources[0]
    kinds = {d.get("kind") for d in documents}
    if len(kinds) == 1 and None not in kinds:
        merged["kind"] = kinds.pop()
    for key in ("packages", "measurements"):
        items = [item for d in documents for item in d.get(key, [])]
        if items:
            merged[key] = items
    files = [f for d in documents for f in d.get("coverage", {}).get("files", [])]
    if files:
        merged["coverage"] = {"files": files}
    coverages = [d["interface_coverage"] for d in documents if "interface_coverage" in d]
    if len(coverages) == 1:
        merged["interface_coverage"] = coverages[0]
    return merged


def started_time(document):
    """Return ``run.started`` as an aware datetime, or None if unparsable."""
    value = str(document.get("run", {}).get("started", ""))
    try:
        parsed = datetime.datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError:
        return None
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=datetime.timezone.utc)
    return parsed


def iter_tests(document):
    """Yield ``(suite, test)`` pairs from ``document``."""
    for suite in document.get("suites", []):
        for test in suite.get("tests", []):
            yield suite, test


def _escape(name):
    return str(name).replace("\\", "\\\\").replace("/", "\\/")


def test_key(suite, test):
    """Return the identity of a test across runs: ``suite/test``.

    A ``/`` or ``\\`` inside either name is escaped with ``\\``, so the
    key splits back into the same two names: suite ``a/b`` with test
    ``c`` is ``a\\/b/c``, never the same key as suite ``a`` with test
    ``b/c``. Names without either character are unchanged.
    """
    return f"{_escape(suite['name'])}/{_escape(test['name'])}"


def key_suite(key):
    """Return the suite part of a :func:`test_key`, still escaped."""
    escaped = False
    for index, char in enumerate(key):
        if escaped:
            escaped = False
        elif char == "\\":
            escaped = True
        elif char == "/":
            return key[:index]
    return key


def _version():
    from ut_results import __version__
    return __version__
