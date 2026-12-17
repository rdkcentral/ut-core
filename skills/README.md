# Core agent skills

What every RDK engineer's AI CLI tool should know, installed with xts from the projects that own them. [core.xts](core.xts) lists them; install them with:

```bash
xts alias add https://raw.githubusercontent.com/rdkcentral/ut-core/develop/skills/core.xts --name core
```

Adding the alias offers to install them (`--yes` skips the question), and `xts alias refresh core` offers again, so skills added to the set install too ([xts_core #122](https://github.com/rdkcentral/xts_core/issues/122)). With an xts older than that, run `xts core skills install` after adding the alias.

How to install, update, and replace a skill with your own is on the xts wiki: [Core skills](https://github.com/rdkcentral/xts_core/wiki/xts%E2%80%90core%E2%80%90skills).

## The core set

| Skill | What it teaches | Status |
| --- | --- | --- |
| `xts` | Finding, running and writing test suites with xts | Installable ([skills/xts](https://github.com/rdkcentral/xts_core/tree/develop/skills/xts)) |
| `ut-raft` | Running a ut-core suite binary on a box: ut-raft drives the suite's menu over the console, for L1-L3 on target and L3 stimulus ([ut-raft](https://github.com/rdkcentral/ut-raft)) | Installable from its PR branch ([ut-raft #70](https://github.com/rdkcentral/ut-raft/pull/70)) |
| `ut` | Writing L1-L3 tests with ut-core, and reading the results file | Planned ([ut-core #284](https://github.com/rdkcentral/ut-core/issues/284)) |
| `git-flow` | Branches, rebasing onto develop only just before a merge, merge commits, 50/72 commit messages, issues and PRs | Planned ([ut-core #284](https://github.com/rdkcentral/ut-core/issues/284)) |
| `rdk-engineering` | The RDK standards (Doxygen, changing an interface, versioning), the L1-L5 testing strategy (Brick Model), fixing forward, triggering suites through xts | Planned ([ut-core #284](https://github.com/rdkcentral/ut-core/issues/284)) |
| `uplift` | Bringing code up to a new interface version: from the interface and the code (URL or directory) to an issue, a branch, updated code and tests, and a PR | Planned ([ut-core #296](https://github.com/rdkcentral/ut-core/issues/296)) |
| `ut-control` | KVP profiles, the control plane and logging for ut-core tests | Planned ([ut-control #136](https://github.com/rdkcentral/ut-control/issues/136)) |
| `halif` | Changing an AIDL interface in rdk-halif-aidl, from edit to freeze, with binder set up through `xts halif` | Planned ([rdk-halif-aidl #1132](https://github.com/rdkcentral/rdk-halif-aidl/issues/1132)) |
| `raft` | python_raft itself, the framework under ut-raft: racks, consoles, power and capture; writing L4 tests; repeated runs and their combined results ([python_raft](https://github.com/rdkcentral/python_raft)) | Planned ([python_raft #245](https://github.com/rdkcentral/python_raft/issues/245)) |
| `sc` | Building and testing in RDK images with `sc docker` | Planned ([sc #93](https://github.com/rdkcentral/sc/issues/93)) |
| `allocator` | Booking a box and running on it | Planned ([xts_allocator_server #35](https://github.com/rdkcentral/xts_allocator_server/issues/35)) |

## Adding a skill

Add one line to the list in [core.xts](core.xts): its name and a link to where it comes from.

```text
xts        https://github.com/rdkcentral/xts_core/tree/develop/skills/xts
ut-raft    https://github.com/rdkcentral/ut-raft/pull/70
```

The link can be on GitHub, GitLab, or Forgejo or Gitea: a branch or tag (`/tree/<ref>` on GitHub, `/-/tree/<ref>` on GitLab, `/src/branch/<ref>` or `/src/tag/<ref>` on Forgejo, optionally followed by the skill's folder), a pull or merge request (`/pull/<n>`, `/-/merge_requests/<n>` or `/pulls/<n>`), or just the repo (its default branch). To install one skill from a request: `xts core skills install xts@pull/111`, or `name@mr/<n>` on GitLab. Code is fetched with git, so private repos work with the access you already have; a link that needs a login over https is tried over SSH too. The folder is `skills/<name>` unless the link names another. A PR link pulls the PR's code, so a skill can be tried before it merges; when the PR merges, change its line to the `develop` link.

When it merges, everyone with the alias sees the new skill in `xts core check`, after `xts alias refresh core`.

## Testing

`xts ut-core test hosts` runs [tests/skills/test-core-forgejo.sh](../tests/skills/test-core-forgejo.sh): a throwaway Forgejo in Docker, with every link form, private access, `status`, `check` and `update`. The server is removed when the run ends. Run it when `core.xts` changes; it needs Docker and takes about 20 seconds.
