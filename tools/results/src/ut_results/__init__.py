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
"""Read, validate, merge and report common test results files.

The file format is ``test-results/1``, published as a JSON Schema in
``ut_results/schema/test-results-1.json`` and described in
``docs/results-schema.md``. Producers (ut-core's ``-r`` switch,
python_raft, ut-raft) write it; this package reads it.
"""

from ut_results.results import (
    SCHEMA_PREFIX,
    SUPPORTED_MAJORS,
    ResultsError,
    UnsupportedSchemaError,
    ValidationError,
    count_totals,
    dump,
    load,
    load_file,
    merge,
    validate,
)

__version__ = "1.0.0"

__all__ = [
    "SCHEMA_PREFIX",
    "SUPPORTED_MAJORS",
    "ResultsError",
    "UnsupportedSchemaError",
    "ValidationError",
    "__version__",
    "count_totals",
    "dump",
    "load",
    "load_file",
    "merge",
    "validate",
]
