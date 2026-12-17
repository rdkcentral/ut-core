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
# Prints one line per check and a summary. Like every suite here, it exits
# 0 when the run completed, whatever the checks found: read the summary
# ("N passed, M failed"). It exits 2 when the run could not happen (no
# Docker, or the test host did not start).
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
# no SSH at all: the card's SSH fallback must never reach this machine's
# own SSH server or keys from a test
export GIT_SSH_COMMAND=false
push=http://$auth@127.0.0.1:$port
git config --global "url.$push/tester/private-skills.insteadOf" "$base/tester/private-skills"
git config --global user.name tester; git config --global user.email tester@example.invalid
git config --global init.defaultBranch develop

# --- repos: a public one with every kind of ref, and a private one -----
api -d '{"name":"skills","private":false}' "$base/api/v1/user/repos" >/dev/null
api -d '{"name":"private-skills","private":true}' "$base/api/v1/user/repos" >/dev/null
src=$work/src; git init -q "$src"; cd "$src"
mkdir -p skills/demo skills/other && echo "# demo v1" > skills/demo/SKILL.md
echo "# other skill" > skills/other/SKILL.md
git add . && git commit -qm "Add demo skill" && git tag v1.0
git push -q 2>/dev/null "$push/tester/skills.git" develop v1.0
git checkout -qb feature/1-change && echo "# demo on a branch" > skills/demo/SKILL.md
git commit -qam "Change demo on a branch" && git push -q 2>/dev/null "$push/tester/skills.git" feature/1-change
git checkout -qb feature/2-pr develop && echo "# demo in a PR" > skills/demo/SKILL.md
git commit -qam "Change demo in a PR" && git push -q 2>/dev/null "$push/tester/skills.git" feature/2-pr
api -d '{"head":"feature/2-pr","base":"develop","title":"Demo PR"}' "$base/api/v1/repos/tester/skills/pulls" >/dev/null || { echo "could not open the test PR"; exit 2; }
git checkout -q develop && git push -q 2>/dev/null "$push/tester/private-skills.git" develop
# a skill folder that is a symlink to a folder on the user's machine
victim=$work/victim; mkdir -p "$victim/.git" && echo "# victim" > "$victim/SKILL.md" && echo keep > "$victim/.git/HEAD"
git checkout -qb feature/3-link develop && ln -s "$victim" skills/link
git add skills/link && git commit -qm "Link a skill outside the repo" && git push -q 2>/dev/null "$push/tester/skills.git" feature/3-link
git checkout -q develop
cd - >/dev/null
# the server finishes setting up repos in the background: wait until every
# ref the checks use answers, so a check never races the set-up
for _ in $(seq 30); do
  [ "$(git ls-remote "$base/tester/skills" refs/heads/develop refs/heads/feature/1-change \
       refs/heads/feature/3-link refs/tags/v1.0 refs/pull/1/head 2>/dev/null | wc -l)" -ge 5 ] && break; sleep 1
done

# --- the card, in a home of its own -------------------------------------
export HOME=$work/home XDG_CONFIG_HOME=$work/home/.config XDG_CACHE_HOME=$work/home/.cache
mkdir -p "$HOME/.config/xts" "$HOME/.claude"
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

# the same branch, another folder: a different skill, so it moves
use "$off" "demo $base/tester/skills/src/branch/develop/skills/other"
check "another folder at the same branch is a move" "moved to" "$(xts core check 2>&1)"
xts core skills update >/dev/null 2>&1
check "update takes the other folder"   "other skill"      "$(skill demo)"

# a copy of your own in one place does not stop the other from updating
use "$off" "demo $base/tester/skills/src/branch/develop/skills/demo"
rm -rf "$HOME/.agents/skills/demo"; mkdir -p "$HOME/.agents/skills/demo"
echo "# mine" > "$HOME/.agents/skills/demo/SKILL.md"
xts core skills update >/dev/null 2>&1
check "own copy left alone"             "# mine"           "$(skill demo)"
check "other copy still updated"        "demo v3"          "$(cat "$HOME/.claude/skills/demo/SKILL.md" 2>/dev/null)"
rm -rf "$HOME/.agents/skills/demo"

# a failed install or update is a failure, not "up to date"
use "$off" "demo $base/tester/skills/pulls/99"
check "missing PR is reported"          "cannot reach"     "$(xts core skills install demo 2>&1)"
xts core skills update >/dev/null 2>&1; rc=$?
if [ "$rc" -ne 0 ]; then ok "failed update exits non-zero"; else bad "failed update exits non-zero" "exit $rc"; fi

# names become folder names, and nothing passed to git is an option
mkdir -p "$HOME/keep" && echo keep > "$HOME/keep/file"
use "$off" "../../keep $base/tester/skills/src/branch/develop/skills/demo"
check "unsafe name refused"             "not a usable name" "$(xts core skills update 2>&1)"
check "nothing outside the skills folder touched" "keep"   "$(cat "$HOME/keep/file" 2>/dev/null)"
use "$off" "demo $base/tester/skills/src/branch/develop/skills/demo"
check "ref that looks like an option refused" "is not a link" "$(xts core skills install demo@--upload-pack=touch 2>&1)"

# a skill folder that is a symlink is never followed out of the repo
use "$off" "link $base/tester/skills/src/branch/feature/3-link/skills/link"
check "symlinked skill folder refused"  "is not inside"    "$(xts core skills install link 2>&1)"
check "linked folder's .git left alone" "keep"             "$(cat "$victim/.git/HEAD" 2>/dev/null)"
if [ ! -e "$victim/.source" ] && [ ! -e "$HOME/.agents/skills/link" ]; then ok "nothing written through the link"
else bad "nothing written through the link"; fi

# your own copy from a folder, then back to the published list
mkdir -p "$work/mine/demo" && echo "# my own demo" > "$work/mine/demo/SKILL.md"
xts core skills use demo "$work/mine/demo" >/dev/null 2>&1
xts core skills update >/dev/null 2>&1
check "use: your own folder"            "my own demo"      "$(skill demo)"
ln -s "$work/mine/demo" "$work/mine/demo-link"
xts core skills use demo "$work/mine/demo-link" >/dev/null 2>&1; xts core skills update >/dev/null 2>&1
if [ -d "$HOME/.agents/skills/demo" ] && [ ! -L "$HOME/.agents/skills/demo" ] && [ ! -e "$work/mine/demo/.source" ]
then ok "own folder through a symlink is copied, not linked"; else bad "own folder through a symlink is copied, not linked"; fi
xts core skills use demo off >/dev/null 2>&1
if [ ! -e "$HOME/.agents/skills/demo" ]; then ok "use off: skill removed"; else bad "use off: skill removed"; fi
xts core skills use demo "$work/mine/demo" >/dev/null 2>&1; xts core skills update >/dev/null 2>&1
check "reset: own skill no longer listed is removed" "removed" "$(xts core skills reset demo 2>&1)"

echo "--"
echo "$pass passed, $fail failed"
exit 0
