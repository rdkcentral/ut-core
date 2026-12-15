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
"""Check a document against a published JSON Schema.

Only the JSON Schema keywords the results schemas use are supported, so
the package needs nothing beyond PyYAML. ``SUPPORTED_KEYWORDS`` lists
them; a schema using any other keyword is refused rather than half
checked (the package tests enforce this).
"""

import json
import re
from pathlib import Path

ANNOTATIONS = {"$schema", "$id", "$comment", "title", "description", "examples", "$defs"}
SUPPORTED_KEYWORDS = ANNOTATIONS | {
    "type", "required", "properties", "items", "enum", "pattern",
    "minimum", "minItems", "maxItems", "$ref",
}

_TYPES = {
    "object": lambda v: isinstance(v, dict),
    "array": lambda v: isinstance(v, list),
    "string": lambda v: isinstance(v, str),
    "boolean": lambda v: isinstance(v, bool),
    "integer": lambda v: isinstance(v, int) and not isinstance(v, bool),
    "number": lambda v: isinstance(v, (int, float)) and not isinstance(v, bool),
    "null": lambda v: v is None,
}


def load_schema(major):
    """Return the published JSON Schema for ``test-results/<major>``."""
    # beside this file, not importlib.resources.files: that needs Python 3.9,
    # and the RDK build image (Ubuntu 20.04) has 3.8
    path = Path(__file__).resolve().parent / "schema" / f"test-results-{major}.json"
    with path.open("r", encoding="utf-8") as handle:
        return json.load(handle)


def unsupported_keywords(schema):
    """Return the set of keywords in ``schema`` this checker can't apply."""
    found = set()

    def walk(node):
        if not isinstance(node, dict):
            return
        for key, value in node.items():
            if key not in SUPPORTED_KEYWORDS:
                found.add(key)
            if key in ("properties", "$defs"):
                for child in value.values():
                    walk(child)
            elif key == "items":
                walk(value)

    walk(schema)
    return found


def check(document, schema):
    """Return a list of ``"<path>: <problem>"`` strings; empty when valid."""
    errors = []
    _check(document, schema, schema, "$", errors)
    return errors


def _resolve(ref, root):
    if not ref.startswith("#/"):
        raise ValueError(f"only local $ref is supported: {ref}")
    node = root
    for part in ref[2:].split("/"):
        node = node[part]
    return node


def _check(value, schema, root, path, errors):
    if "$ref" in schema:
        schema = _resolve(schema["$ref"], root)

    expected = schema.get("type")
    if expected is not None:
        names = expected if isinstance(expected, list) else [expected]
        if not any(_TYPES[name](value) for name in names):
            errors.append(f"{path}: expected {' or '.join(names)}, got {_describe(value)}")
            return

    if "enum" in schema and value not in schema["enum"]:
        allowed = ", ".join(str(item) for item in schema["enum"])
        errors.append(f"{path}: {value!r} is not one of {allowed}")

    if "pattern" in schema and isinstance(value, str) and re.search(schema["pattern"], value) is None:
        errors.append(f"{path}: {value!r} does not match {schema['pattern']}")

    if "minimum" in schema and _TYPES["number"](value) and value < schema["minimum"]:
        errors.append(f"{path}: {value} is less than {schema['minimum']}")

    if isinstance(value, dict):
        for name in schema.get("required", []):
            if name not in value:
                errors.append(f"{path}: missing required field '{name}'")
        for name, child in schema.get("properties", {}).items():
            if name in value:
                _check(value[name], child, root, f"{path}.{name}", errors)

    if isinstance(value, list):
        errors.extend(f"{path}: {problem}" for problem in _length_problems(len(value), schema))
        if "items" in schema:
            for index, item in enumerate(value):
                _check(item, schema["items"], root, f"{path}[{index}]", errors)


def _length_problems(count, schema):
    """Yield what is wrong with a list of ``count`` items under ``schema``."""
    lowest, highest = schema.get("minItems"), schema.get("maxItems")
    if lowest is not None and count < lowest:
        yield f"needs at least {lowest} items"
    if highest is not None and count > highest:
        yield f"allows at most {highest} items"


def _describe(value):
    if value is None:
        return "null"
    if isinstance(value, bool):
        return "boolean"
    if isinstance(value, dict):
        return "object"
    if isinstance(value, list):
        return "array"
    return type(value).__name__
