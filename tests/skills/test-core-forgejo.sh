#!/usr/bin/env bash
#
# If not stated otherwise in this file or this component's LICENSE file the
# following copyright and licenses apply:
#
# Copyright 2026 RDK Management
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# Test the core skills card (skills/core.xts) against a throwaway
# Forgejo in Docker. Nothing here touches anyone's own hosts: the server,
# its user and repos exist only for this run and are removed after.
#
#   tests/skills/test-core-forgejo.sh skills/core.xts
#
# Prints one line per check and a summary; exits 0 when the run completed
# (read the summary for the result), 2 when the test host could not start.
set -u
card=$(realpath "${1:?usage: $0 <skills/core.xts>}")
image=${FORGEJO_IMAGE:-codeberg.org/forgejo/forgejo:11}
work=$(mktemp -d); name=xts-skills-test-$$
pass=0; fail=0
ok()  { pass=$((pass+1)); echo "PASS  $1"; }
bad() { fail=$((fail+1)); echo "FAIL  $1"; [ -n "${2:-}" ] && echo "      $2"; }
check() { # check <label> <expected text> <actual output>
  case "$3" in *"$2"*) ok "$1";; *) bad "$1" "expected '$2' in: $(echo "$3" | tr '\n' ' ' | cut -c1-200)";; esac
}
cleanup() { docker rm -f "$name" >/dev/null 2>&1; rm -rf "$work"; }
trap cleanup EXIT

# --- a throwaway Forgejo ------------------------------------------------
docker run -d --name "$name" -p 127.0.0.1::3000 \
  -e FORGEJO__security__INSTALL_LOCK=true \
  -e FORGEJO__server__ROOT_URL=http://localhost/ \
  -e FORGEJO__repository__DEFAULT_BRANCH=develop \
  "$image" >/dev/null || { echo "could not start $image"; exit 2; }
port=$(docker port "$name" 3000/tcp | head -1 | cut -d: -f2)
base=http://127.0.0.1:$port
for _ in $(seq 60); do curl -fs "$base/api/v1/version" >/dev/null && break; sleep 1; done
curl -fs "$base/api/v1/version" >/dev/null || { echo "Forgejo did not start"; exit 2; }
docker exec -u git "$name" forgejo admin user create --admin --username tester \
  --password 'test-only-123' --email tester@example.invalid --must-change-password=false >/dev/null \
  || { echo "could not create the test user"; exit 2; }
# the server exists only for this run, so its password is not a secret
auth=tester:test-only-123
api() { curl -fs -u "$auth" -H 'Content-Type: application/json' "$@"; }
# set-up pushes log in directly; the card reaches the public repo
# with no login, and the private one only through a url rewrite in git's
# own config, the way a user's credential helper or rewrite would
export GIT_CONFIG_GLOBAL=$work/gitconfig GIT_TERMINAL_PROMPT=0
push=http://$auth@127.0.0.1:$port
git config --global "url.$push/tester/private-skills.insteadOf" "$base/tester/private-skills"
git config --global user.name tester; git config --global user.email tester@example.invalid
git config --global init.defaultBranch develop

# --- repos: a public one with every kind of ref, and a private one -----
api -d '{"name":"skills","private":false}' "$base/api/v1/user/repos" >/dev/null
api -d '{"name":"private-skills","private":true}' "$base/api/v1/user/repos" >/dev/null
src=$work/src; git init -q "$src"; cd "$src"
mkdir -p skills/demo && echo "# demo v1" > skills/demo/SKILL.md
git add . && git commit -qm "Add demo skill" && git tag v1.0
git push -q 2>/dev/null "$push/tester/skills.git" develop v1.0
git checkout -qb feature/1-change && echo "# demo on a branch" > skills/demo/SKILL.md
git commit -qam "Change demo on a branch" && git push -q 2>/dev/null "$push/tester/skills.git" feature/1-change
git checkout -qb feature/2-pr develop && echo "# demo in a PR" > skills/demo/SKILL.md
git commit -qam "Change demo in a PR" && git push -q 2>/dev/null "$push/tester/skills.git" feature/2-pr
api -d '{"head":"feature/2-pr","base":"develop","title":"Demo PR"}' "$base/api/v1/repos/tester/skills/pulls" >/dev/null || { echo "could not open the test PR"; exit 2; }
git checkout -q develop && git push -q 2>/dev/null "$push/tester/private-skills.git" develop
cd - >/dev/null

# --- the card, in a home of its own -------------------------------------
export HOME=$work/home; mkdir -p "$HOME/.config/xts" "$HOME/.claude"
cp "$card" "$work/core.xts"
xts alias add "$work/core.xts" --name core >/dev/null || { echo "xts could not add the card"; exit 2; }
use() { printf '%s\n' "$@" > "$HOME/.config/xts/core-skills.list"; }
skill() { cat "$HOME/.agents/skills/$1/SKILL.md" 2>/dev/null; }

# only our test skills: switch the published ones off
off="xts off
ut-raft off"

use "$off" "demo $base/tester/skills/src/branch/develop/skills/demo"
out=$(xts core skills install demo 2>&1)
check "branch link installs"            "installed demo"   "$out"
check "branch link gets develop"        "demo v1"          "$(skill demo)"
check "status ok after install"         "ok"               "$(xts core skills status 2>&1)"
if [ -z "$(xts core check 2>&1)" ]; then ok "check silent when current"; else bad "check printed something when current"; fi

use "$off" "demo $base/tester/skills/src/branch/feature/1-change/skills/demo"
xts core skills update >/dev/null 2>&1
check "branch with a slash"             "demo on a branch" "$(skill demo)"

use "$off" "demo $base/tester/skills/src/tag/v1.0/skills/demo"
xts core skills update >/dev/null 2>&1
check "tag link"                        "demo v1"          "$(skill demo)"

use "$off" "demo $base/tester/skills/pulls/1"
xts core skills update >/dev/null 2>&1
check "pull request link"               "demo in a PR"     "$(skill demo)"

use "$off" "demo $base/tester/skills"
xts core skills update >/dev/null 2>&1
check "bare repo link (default branch)" "demo v1"          "$(skill demo)"

use "$off" "demo $base/tester/private-skills/src/branch/develop/skills/demo"
git config --global --unset "url.$push/tester/private-skills.insteadOf"
check "private repo without access is unreachable" "cannot" "$(xts core skills install demo 2>&1)"
git config --global "url.$push/tester/private-skills.insteadOf" "$base/tester/private-skills"
xts core skills update >/dev/null 2>&1
check "private repo, through git's own access" "demo v1"   "$(skill demo)"

# a new commit on the listed branch is seen and taken
cd "$src" && echo "# demo v2" > skills/demo/SKILL.md && git commit -qam "Update demo" \
  && git push -q 2>/dev/null "$push/tester/skills.git" develop && cd - >/dev/null
use "$off" "demo $base/tester/skills/src/branch/develop/skills/demo"
xts core skills update >/dev/null 2>&1
cd "$src" && echo "# demo v3" > skills/demo/SKILL.md && git commit -qam "Update demo again" \
  && git push -q 2>/dev/null "$push/tester/skills.git" develop && cd - >/dev/null
check "check sees a moved branch"       "moved"            "$(xts core check 2>&1)"
xts core skills update >/dev/null 2>&1
check "update takes the new commit"     "demo v3"          "$(skill demo)"

use "$off" "demo $base/tester/skills/pulls/99"
check "missing PR is reported"          "cannot reach"     "$(xts core skills install demo 2>&1)"

echo "--"
echo "$pass passed, $fail failed"
exit 0
