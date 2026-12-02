# Tending the open upstream MoarVM pull requests

- **Author:** ab5tract
- **Date:** 2026-12-01
- **Mode:** BRAINSTORM (concept review of an operational plan; no plan document exists yet)
- **Subject:** rebase eight open PR branches against MoarVM/MoarVM, add three amendments, push, and bring CI to the base commit's result

## Reviewer status

| Reviewer | Status |
| --- | --- |
| `egm-design` | completed |
| `egm-codebase-details` | completed |
| `egm-zoom-out` | completed |
| `egm-comprehension` | completed |
| `egm-implementation-readiness` | completed |
| `egm-structural` | completed |
| `egm-inventive-catalyst` | completed |

All seven ran on the first attempt. None could run git, open GitHub or Azure, or read a PR branch. Everything they report about upstream main, the PR branches, commit messages and Azure behaviour is inference unless a file and line is cited. File references are relative to `/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/`; the records are under `traces/llm/bench/`.

---

## Overview

**Status, 2026-12-01: the author adopted the reviewers' proposals as they stand.** The concept as it now reads:

- Eight PRs are worked on; the four green, unamended ones are left alone.
- The five with failed CI (#2069, #2073, #2074, #2085, #2086) are rebased onto main's tip. After a rebase the tree CI builds (the merge of the branch into main) equals the branch itself, so a local check tests what CI will build.
- The three amended PRs are not rebased. #2080 and #2084 each get one added commit and an ordinary push. #2081 has the amendment folded into its one commit.
- Nothing is pushed until the facts in "Facts to establish first" are known, the local base passes, and each branch has passed its local check.
- #2073 and #2074 are pushed only after the local global-destruction experiment (B1), and its outcome decides push, hold or report.
- #2069 is pushed first, alone. The others follow in one wave after its run has been read.
- Every failure is classified in writing by the table in M7 before any re-push. Each branch has a budget of three pushes, with at most one retrigger of an unchanged tree. Each branch ends in one of four named states (B2).
- The agent writes mechanical description updates and amendment disclosure without approval. Any statement about a failure, the #2080 comment, and marking a draft ready go to the author with full text.

What the original concept said, and why it could not run as written, follows.

The original concept: rebase eight PR branches onto upstream main's tip `19fc0d8d9`, add amendments to three of them, check locally on Linux, force-push all eight at once, and re-push until each PR's CI equals the base commit's result. Failures are sorted into "from the PR's change" or not; real ones are diagnosed and fixed only inside the PR's own change.

The reviewers agree the direction is workable and that the author's nine decisions can stand. They also agree the concept cannot be executed as written. Four problems block it:

1. **The two global-destruction PRs (#2073, #2074) would be declared healthy on one green run.** The one test that bears on them has never been run on upstream, and CI barely exercises the code they change.
2. **"Re-push until it matches" turns an intermittent real failure into "done".** Every recorded failure hit one or two jobs of the matrix, which is the signature of an intermittent fault. Retrying selects for green. There is no stop rule and no end state for a branch that cannot go green.
3. **"Matches the result of the commit it sits on" has no fixed reference**, and the premise behind the whole rebase (an un-rebased branch must fail nqp's version check) does not fit its own evidence.
4. **The approved PR #2080 has a window in which it carries unreviewed code with no notice**, because the push needs no approval and the comment does.

Beyond these, the #2080 amendment is larger than the concept says, none of the three amendments has ever been built the way upstream builds, the existing local build recipe cannot pass nqp's version gate, and several terms ("own change", "changed assumption", "arbitrary failure") would be read differently by two careful executors.

Three changes fix most of this at low cost: a local three-tree stress experiment before #2073/#2074 go anywhere; a canary push of #2069 before the rest; and written rules (classification table, push budget, terminal states) agreed before the first push.

---

## Analysis

### Blockers

#### B1. #2073 and #2074 should not be pushed before a local global-destruction experiment
Lenses: all seven.

- The port carries both fixes and still segfaults in about 2 % of full-cleanup stress runs. The record says this was "never run on upstream MoarVM or with the C collector" (`cfix-open-bugs.md` 702-737). The record's own next step for that bug says a fix must define what full cleanup does with threads still running: wait, stop at a safepoint, or skip freeing. That is the subject of these two PRs.
- The GoldfishContext overstates the evidence. The "C build" that crashed is C REPRs with the port's Zig collector, on stress prefixes only; base prefixes were 120/120 clean (`cfix-open-bugs.md` 716-721). So the observation may be about the port's collector and not about upstream C. Nobody knows.
- CI cannot settle it. In the port tree, global destruction runs only under `--full-cleanup` (`src/main.c` 310-316). The only CI step that passes that flag is `valgrind --leak-check=full raku --full-cleanup -e ''` on the 14 ubuntu-24.04 entries (`azure-pipelines.yml` 348-353). It runs an empty program, with no background thread and no small nursery. macOS jobs have no such step, so the earlier macOS failures of #2073 and #2074 may not have run the changed code at all (to be checked against the PR diffs).
- #2073 failed `Lin_MVM` and not `MVM_gcc`. Those two entries have the same options if gcc is the Linux default (`azure-pipelines.yml` 87-92, 107-112). Its child #2074 failed a third job. That pattern is intermittent, not deterministic.
- A deadlock at exit in a PR named "suspend-others" or "wait" could hold each job to the 180-minute timeout (`azure-pipelines.yml` 202) on the maintainers' shared pool.

Recommendation, before either branch is pushed:

1. Build upstream trees with `Configure.pl` in a real clone: main tip, main plus the #2071 copy, #2073, #2074. Build each default and with a small nursery and GC debug. The two defines are `#ifndef`-guarded in the port tree (`src/gc/collect.h` 3-4, `src/gc/debug.h` 7-8); confirm the same on upstream.
2. Run `blocked.nqp` under `--full-cleanup`, about 300 runs per tree, and loop CI's literal valgrind step. The driver `tools/bench/gc/cleanup.sh` and its programs are port-only and must be copied out.
3. Sample size: 0 failures in 149 runs excludes a rate of 2 % or more at 95 %; 300 runs excludes 1 % at 95 %. Report "below 1 % at 95 % on this machine", never "absent".
4. Outcomes:
   - Main alone crashes: an upstream bug that predates the PRs. Disclose it in the descriptions.
   - Only the PR trees crash: stop and report under decision 4.
   - Nothing crashes: the port's collector is implicated. Say that.
5. Loop rule for these two: a segfault, abort, timeout or leak-check failure in CI is presumed caused by the PR until the same signature is shown on base. No retrigger to green.

Cost: a few hours of local time and no public act. Both PRs are drafts with nobody waiting.

#### B2. The re-push rule selects for green, has no stop, and has no end state for a branch that cannot match
Lenses: design, comprehension, zoom-out, structural, implementation-readiness, codebase-details, inventive-catalyst.

- A re-push is a second sample. A failure that occurs in a few percent of runs disappears on retry, and decision 1 then calls the branch done.
- Decisions 4 and 6 contradict each other whenever a real failure's cause lies outside the PR's change: the branch can never match, and the loop has no exit.
- The mechanism is unstated. Pushing the same SHA starts nothing; a retrigger needs a new SHA (a no-op amend of the tip) and shows maintainers a force-push with no content change. A push while a run is in progress probably cancels that run (the `pr:` block at `azure-pipelines.yml` 4-5 sets no `autoCancel`; Azure's default is believed to be on, not verified).
- Rough odds, assuming the old failures were steady noise (unknown): about 2 % per job, so a full matrix run is all green roughly 60 % of the time. Expect about three of eight PRs red on the first push for reasons unrelated to them.
- Decision 4 bounds the scope of a fix. Nothing bounds the effort of a diagnosis.

Recommendation: keep decisions 1, 4 and 6 and add these rules.

- Classify every failure in writing (job, step, log excerpt, class, evidence) before any re-push. "It passed on retry" is never evidence by itself.
- Every push carries a recorded reason: fix or retrigger.
- An identical tree is retriggered at most once per branch, and only when every failure is classified as not from the change.
- A budget of three pushes per branch (the first plus two). The author should confirm the number.
- The same job and signature failing twice on one PR and on no sibling is treated as real.
- No push to a branch whose run is unfinished. Save the logs first.
- For intermittent signatures the evidence is a rate comparison, base against base plus PR over N local runs.
- Terminal states per branch, with the group done when every branch is in one and the hand-off is delivered:
  - DONE: matched and described.
  - STOPPED-REPORTED: real failure out of scope, or budget reached, with a written finding.
  - HELD-NOT-PUSHED: failed a local gate, or the rebase needed a design choice.
  - EXTERNAL-CHANGE: a maintainer merged, closed, commented or pushed during the work.
- State that partial completion is a valid end.

#### B3. The done criterion has no fixed reference, and the rebase premise is unconfirmed
Lenses: all seven.

- A CI result is not a property of the MoarVM commit. Each job clones nqp `main` and rakudo `main` at job start (`azure-pipelines.yml` 43-45, 239; `tools/build/checkout-repos-for-test.pl` 52-53). The base commit's green run used older nqp and rakudo heads. The script prints no SHAs on success.
- CI checks out `$(Build.SourceVersion)` (`azure-pipelines.yml` 45). For GitHub PRs Azure normally builds the merge of the PR head into the target branch, not the head. This is general Azure behaviour and was not verified. If it holds:
  - a fresh run on an un-rebased branch already contains `fbae51aca` and passes nqp's version gate;
  - the comparison base is main's tip at run time, whatever the branch was rebased onto;
  - #2080, #2081 and #2084 need no rebase and no force-push: one added commit and an ordinary push would do, and the reviewer keeps GitHub's "changes since your review" view.
- The one "known" cause does not fit its data. A version refusal fails every job; #2069 failed one. The surviving log is most likely from a later re-run of that single job, which reuses the old source against new nqp. If so, the original cause is unknown for all five PRs, not four, and a maintainer has already tried the re-run button.
- Three of the six old failed jobs were gcc libffi variants, on three unrelated code areas. That points at a job-specific flake on base and should be checked first.
- Read literally, a red PR on a red base "matches". Three of main's last six commits were all red, possibly because nqp moved ahead of MoarVM and not because of MoarVM defects.
- The checkout's `azure-pipelines.yml` is the port branch's copy. It defines 21 active matrix entries (58-196), with two more commented out (149-159). The context says 23 jobs passed.

Recommendation:

1. Before fixing the plan, read the #2069 log's checkout step: which ref and SHA were built, which attempt it was, and what version string MoarVM reported. Query the GitHub check-run summaries of the four "not found" builds; summaries may outlive Azure logs.
2. Read the job list from `git show origin/main:azure-pipelines.yml` and from the base run. Compare job names, not counts.
3. Define "matches" as: every job green; or each failing job has a signature also seen on base, in main's history, or on a sibling pushed in the same wave whose change cannot reach the failing step.
4. Record done as an event: branch head, main SHA, nqp SHA, rakudo SHA, build id, per-job result. Later drift does not reopen a recorded done.
5. Fetch main immediately before pushing. Do not push while its tip is red or pending. State whether the base stays frozen at `19fc0d8d9` if main moves.
6. Find out why every job was red on `eb4d3dd59` (the #2072 squash) before stacking #2073 and #2074 on it.

#### B4. Approved #2080 can be merged on its old approval while holding unreviewed code
Lenses: comprehension, structural, design, inventive-catalyst, implementation-readiness, zoom-out.

- The concept reads as if the re-review comment were pre-authorised. Decision 2 says any interaction other than a force-push or a description edit needs approval of its full text. The two disagree.
- Between push and comment, the PR shows "approved" and may go green. Five PRs of the series merged in two weeks, so a merge in that window is plausible.
- The added commit changes what successful writes return, not only what is rejected: `buf16.new(1,2,3).write-uint64(1,1)` leaves 5 elements, not 9 (`ob-fixes.md` 499-501). The approved description says "Every rejected access throws an exception that already exists" (`cfix-B.md` 211).

Recommendation: the author approves the comment text before #2080 is pushed. Post it within minutes of the push, naming the added commit's SHA and the range-diff result, with "CI pending" stated. Re-fetch the PR's state immediately before pushing. Push #2080 once; any later content-changing push to it goes to the author first. If the author is unavailable, hold #2080 back from the group.

### Major findings

#### M1. The #2080 amendment is not "OB8" alone, and it makes the approved description false in named places
Lenses: codebase-details, structural, comprehension, design, inventive-catalyst, zoom-out, implementation-readiness.

- Commit `48fd69052` carries OB8 and OB16 (`ob-fixes.md` 1586). OB16 changes two message texts to "requires an integer or num type" (510-513). That is two bug ids in one commit, against the earlier plan's own rule, and a wording choice added to an approved PR.
- After the amendment these parts of the #2080 description are wrong (`cfix-B.md`; the live body may differ): the quoted message at 216 and 329-331; "asks set_size_internal for offset + count elements" at 228-229; the three "Unable to allocate an array of N elements" numbers at 287-289, which become offset + 1 and offset + 2 (`ob-fixes.md` 599-600).
- Ordering constraint: the new `count / elem_size` is safe only after the third commit's `elem_size == 0` test (port `src/6model/reprs/VMArray.c` 1135, 1150). Folded into the second commit it would divide by zero on storage-less kinds. It must be a commit after the third.
- The record's "spare bytes are zero" claim holds for growth inside existing storage only with a later fix (area Z) that is not upstream (`ob-fixes.md` 500-502, 592-594). The description must not claim it.
- The commit was dry-run against origin/main only, where 2 of 3 hunks failed, and it is recorded as depending on "#2077's rules". #2077 is open and not in this group. Application to the #2080 branch alone is untested.

Recommendation: the author decides whether OB16 goes in; if not, split the commit. Re-derive the amendment on the rebased branch, re-run the description's own programs on the pushed tree, and replace the quoted output. State the behaviour change first in the body.

#### M2. The three amendments have never been built or run on an upstream build
Lenses: comprehension, structural, design, codebase-details, inventive-catalyst, implementation-readiness.

- The Perl build path was not exercised for any of the changed C; every port prefix used the Zig collector; the campaign's only ASAN runs were four other programs (`ob-fixes.md` 1521-1530). The local check is therefore the first validation of this code on upstream, not a regression check.
- Their tests are Zig unit tests in the port (`ob-fixes.md` 275-279, 581-595). The reproducers assume port prefixes. OB10 has no reproducer.
- OB10 (#2084) was verified by reading only (1320-1322), with reachability "doubtful" and priority low (`cfix-open-bugs.md` 585-603). It adds one GC allocation per append, including once per string-heap entry while nqp compiles; the cost is unmeasured and is still listed as open owner decision 6 (`ob-fixes.md` 1222-1226, 1633-1634). A defect in it shows as a build failure in every job. A maintainer may see a cost on a hot path for a leak that needs an array near 2**60 elements.
- CI runs only Rakudo's `t` (`azure-pipelines.yml` 330). Nobody has run roast's Buf write tests against OB8's new element counts.
- The commit messages were written for the port. Per the record they name OB ids, area letters and PR numbers; `48fd69052` names #2080 and `02289298c` names #2081, which reads oddly inside those PRs, and a `#NNNN` in a pushed commit adds a cross-reference to that PR's timeline. The messages themselves were not read.
- The Windows jobs use MSVC, which has never compiled these commits.

Recommendation, as a gate per amended branch before push:

1. Cherry-pick onto the rebased branch in the clone. Confirm with `git show --stat` that only upstream C files are touched. Rewrite the message for upstream readers; do not use `cherry-pick -x`.
2. Build with gcc and clang, plain and with `--asan --no-mimalloc`. Build nqp and rakudo against it.
3. Run the existing programs on branch and on base and keep the outputs: `OB8-write-buf-growth.nqp`, `OB8-write-uint64.raku`, `OB16-num-buf-message.nqp`, `B-buf-grid.nqp` with `grid-check.py` (#2080); `OB12-anon-recompose.nqp`, `R-recompose-matrix.nqp` (#2081); `E-encode-state.nqp` and the encode-append probe (#2084).
4. For OB10: time an nqp build with and without it. Consider a local-only fault-injection build that forces the resize to throw, run under valgrind or LeakSanitizer before and after.
5. Run roast's Buf write test files locally against #2080.
6. Read the three diffs for constructs MSVC rejects.
7. If an amended PR goes red in CI, drop the amendment commit first.

#### M3. Commit shape: separate commits on top, with one exception
Lenses: comprehension, structural, design, zoom-out, inventive-catalyst, codebase-details, implementation-readiness.

- A rebase plus an amendment in one force-push leaves the reviewer no useful compare link; the view includes upstream's changes (general GitHub behaviour, not verified here).
- The earlier plan lists the OB8 and OB10 defects as "candidates for further PRs" (`traces/llm/plans/2026-11-19-vmarray-c-fixes.md` 202-208). Both exist on origin/main independent of the PRs. Only OB12 corrects text that #2081 itself introduces. Decision 3 stands; the consequence is that two of the three amendments are separate bugs riding on PRs for other bugs, after the maintainers asked for one PR per fix.

Recommendation:

- #2080: OB8 as a fourth commit after the three approved ones. Show with `git range-diff` that the three are unchanged in content. Edit the body's "one commit per bug" line.
- #2084: OB10 as a separate last commit, described as droppable, with its cost and reachability disclosed.
- #2081: fold OB12. The PR has one commit and no reviews, and the amendment edits the line that commit adds.
- In each description, say the added commit can be dropped or split out on request. The author should approve that offer's wording, having already rejected a second wave.

#### M4. The stacked GC branches have no stated rules
Lenses: design, structural, comprehension, inventive-catalyst, implementation-readiness, codebase-details, zoom-out.

- "The PR's own change" is undefined. For #2074, is #2073's commit its own? For #2073, is #2071's?
- Dropping #2072's commit assumes the squash `eb4d3dd59` equals the original. A maintainer may have edited it, and a plain `git rebase` drops the commit only if the patch-ids match.
- Two independent rebases give the shared commits different SHAs.
- The rebased #2071 commit never gets a CI run alone, and the copy drifts if #2071 changes in review. When #2071 merges (as a squash), both branches need another rebase and run; #2074 again when #2073 merges. The effort creates a standing obligation.

Recommendation:

- Own change means the commits unique to that PR. A fix needed in an inherited commit is made in the PR that owns it and the stack is rebuilt. A fix needed in #2071's commit means stop and report, since #2071 is not pushed.
- Build each branch explicitly: start from origin/main, cherry-pick the #2071 commit, then the PR's own. Build #2074 by cherry-picking its one commit onto #2073's new head.
- Prove the dropped commit with `git patch-id --stable` against `eb4d3dd59`. If they differ, record the diff; that is a changed assumption for the description.
- Stop if the #2071 commit does not apply to main with an empty range-diff. Decision 9 would no longer hold.
- Run local checks bottom-up (main, plus #2071 copy, plus #2073, plus #2074) so a failure is attributed to a layer.
- The re-push unit is the pair. Push with `--atomic`.
- The hand-off lists the events that reopen the work. The author should decide whether both stay draft until #2071 merges; the simplest merge order is #2071, then #2073, then #2074.

#### M5. #2085's conflict is semantic, not only textual
Lenses: design, codebase-details, inventive-catalyst, implementation-readiness, comprehension.

- The fix enumerates the config keys for which `spawn_setup` reads a pipe (`merge_bytes`, `stdout_bytes`, `stderr_bytes`, `pty`) and refuses a read with no stored type (`cfix-O.md` 33-59). The claim that Proc::Async always binds the type was verified at an old rakudo commit only (76-78).
- Upstream #2087 changed 40 lines of the same file and is the commit nqp now requires. If it added or changed a reading path, a textually clean resolution can throw on nqp's own use and fail every job, or leave a path unchecked.
- A PR that conflicts with main may get no CI run at all (inference).

Recommendation: re-derive the key list against the new `procops.c`. Re-check the callers in nqp and rakudo main. Re-run `O-buf-type-cases.nqp` in all modes under ASAN. A mechanical resolution is in scope; one that needs a design choice goes to the author. Update the key list in the description.

#### M6. Pushing eight at once is the costly way to learn the environment is unhealthy
Lenses: design, zoom-out, structural, codebase-details, inventive-catalyst, implementation-readiness.

- Eight pushes queue 168 jobs by the checkout's file (184 if the matrix has 23), each with a 180-minute timeout, on a shared pool of unknown size.
- If nqp or rakudo main is broken that hour, eight PRs go red together: three that are green today and one that is approved, in front of maintainers who already converted PRs to draft over red CI.
- The premise that a rebase fixes the "Build NQP" stop is untested until the first run.

Recommendation: decision 8 says "can", not "must". Push #2069 alone first; it has one commit and the lowest risk. Read its run, including the checkout step, then push the rest in one wave. The wave is still useful: the same job, step and message failing on PRs with disjoint diffs marks a common cause. Hold the GC pair for B1. Re-trigger only failing branches, in one batch.

#### M7. The classification is binary and has no procedure
Lenses: comprehension, structural, design, implementation-readiness, inventive-catalyst.

"From the PR's change or not" hides different actions. "Could the change cause it" is always yes for #2086 (deserialization runs in every test) and for the GC pair. Proposed table, to be written into the plan before the first push:

| Evidence | Class | Action |
| --- | --- | --- |
| Fails before "Build MoarVM" (apt, checkout, clone, agent lost), or times out with no test output | Infrastructure | One retrigger |
| The version gate, or every job fails alike | Downstream or base | Pause; do not re-push until the cause is gone |
| Same job, step and signature on most siblings in the wave | Common cause | Compare with a local base build; no re-push |
| Same signature on a sibling whose diff cannot reach the step, or in main's history | Flake on base | Counts as matched; record it |
| Fails in "Build MoarVM" on one compiler or OS | From the change (amendment or conflict resolution) | Fix |
| Only this PR; test area matches the change, or reproduces locally on branch and not on base | From the change | Diagnose under decision 4 |
| Only this PR; unrelated area; no local reproduction; first occurrence | Probable flake | One retrigger; record the signature |
| Only this PR; same job and signature twice | From the change | Diagnose or stop |
| Segfault, abort or leak-check failure on #2073, #2074, #2084 or #2086 | From the change until shown on base | No retrigger |
| macOS or Windows only | Undetermined unless a Linux analogue reproduces | Log excerpt and reasoned cause, or stop and report |

Limits of siblings as controls: #2073 and #2074 share commits; #2080 and #2081 both touch `VMArray.c`; jobs start at different times and may clone different nqp and rakudo heads. Write a short prediction per PR before pushing ("if this PR is broken, expect X at step Y").

For macOS: `--no-c11-atomics` is a Configure option that also runs on Linux (`azure-pipelines.yml` 173-184), so #2074's old failing configuration is half reproducible. `Configure.pl` also has `--tsan`, which finds races independent of the OS scheduler, at the cost of possible noise.

#### M8. The existing local build recipe cannot reproduce CI
Lenses: codebase-details, implementation-readiness, structural, design, comprehension.

- Earlier builds came from `git archive` copies (`cfix-ledger.md` 11; `cfix-B.md` 13). Without `.git`, `Configure.pl` takes the version from the `VERSION` file (`Configure.pl` 136-147), which is older than nqp's new minimum. Such a build stops at "Build NQP".
- The old scripts pin nqp `305ff2f77` and rakudo `c6d6fc3c6b`, which predate the gate. The nqp checkout beside the working tree is the port's and cannot build on upstream MoarVM.
- The earlier runs swapped only libmoar under prebuilt nqp and rakudo. CI builds both under the PR's VM; that is the largest workload, and the libffi failures may have been in a build step.
- `make test` is not CI's command. CI runs `prove -j2 -r` over nine nqp test directories and `prove -j2 -vlr t` in rakudo (`azure-pipelines.yml` 314, 330), then the leak step.
- The host is Manjaro; CI is ubuntu-24.04 and 22.04. Local results are analogues unless a container is used.

Recommendation: a new recipe. Real clones with tags and submodules, laid out as CI does; fresh upstream nqp `main` and rakudo `main` at recorded SHAs; CI's literal commands. Show that the base passes locally before any branch is checked. Per branch, run the previously failed Linux variant plus default gcc, not the full matrix:

| Branch | Full CI chain | Extra |
| --- | --- | --- |
| main tip (control) | `MVM_gcc`, `MVM_gcc_libffi` | every configuration used below |
| #2069 | `MVM_gcc_libffi` | `MVM_gcc_njit` |
| #2073, #2074 | `MVM_gcc` with the leak step | clang, no-C11-atomics, malloc, each with the leak step; the B1 runs |
| #2085 | `MVM_gcc_njit_libffi` | the O reproducers; `MVM_gcc` |
| #2086 | `MVM_gcc_libffi` | `MVM_gcc_malloc`; ASAN if time allows |
| #2080 | `MVM_gcc` | `MVM_gcc_njit`; ASAN with the grid and OB8 programs |
| #2081 | `MVM_gcc` | the OB12 program |
| #2084 | `MVM_gcc` with the leak step | ASAN with the E grid |

One reviewer estimates five to six hours run serially; nqp and rakudo build times are not in the records. valgrind and ASAN do not work under `ulimit -v`; earlier campaigns used a `systemd-run` memory cap.

#### M9. Preconditions and push safety are unstated
Lenses: comprehension, structural, design, implementation-readiness, codebase-details.

- The working checkout is the port branch with untracked files and a submodule; it cannot switch branches. The earlier plan forbids worktrees, `git stash`, `reset --hard` and `clean` (plan 22-24). The precedent is a plain clone (`cfix-ledger.md` 83). The plan must say whether those rules carry over and where the clones live.
- The records carry stale head SHAs in places (`cfix-O.md` 5 against `cfix-ledger.md` 87). The files do not say where the local #2069, #2073 and #2074 branches live.
- A maintainer who can convert to draft may also be able to push.

Recommendation:

- Take heads from the fork and from GitHub at start. Stop if a local branch differs.
- Keep backup refs of the eight old tips in the durable checkout, not under `/tmp`, and write the SHAs into the record.
- Push only to the fork remote, with `--force-with-lease` pinned to each recorded tip.
- A fresh clone has no repo-local config. Set `user.email` explicitly and check author and committer on every commit before pushing.
- Re-read all eight PR states and heads immediately before pushing.
- Note that pushes are one-way: restoring an old tip puts the branch on the old base, where a new run may stop at "Build NQP". Rollback fixes content mistakes only.

#### M10. Description edits: two kinds of text, a narrow trigger, and a risk of overwriting maintainers
Lenses: comprehension, structural, design, implementation-readiness.

- "Changed assumption" is undefined. Every description says nqp's and Rakudo's `make test` give the same per-file results as before; that was measured on the old base with pinned nqp and rakudo (`cfix-D.md` 121-122). A rebase leaves it untested.
- A PR that is only rebased (#2069) gets no edit under the rule, so its force-push is explained nowhere.
- Mechanical updates (new base, commit list, amendment disclosure, re-derived output) differ from claims (a diagnosed failure, "the earlier failure was not this PR's"). The second kind is a statement to maintainers, and the causes of the old failures are unknown.
- A maintainer edited #2082's body (`cfix-ledger.md` 102). The drafts in the records are not the live text. Descriptions also cross-reference each other, and five siblings have merged.

Recommendation: define a changed assumption as any sentence the new branch state makes false or untested, and check each description sentence by sentence. Start every edit from the live body and store the diff. Mechanical edits and amendment disclosure go in at push time so text and code agree. Diagnosis text and any statement about an earlier or current failure go to the author with full text. Say "log no longer available, cause unknown" for the old failures. No internal ids ("OB8", "amendment", "area", "campaign").

Minimum content of a description update (top of the body, dated):

- Rebased onto main at which SHA and date, and why.
- Whether content changed: "no change other than the rebase", or one line per change (conflict resolved where and how; commit added; commit dropped).
- The commit list now, each mapped to the commit before.
- The old CI failure: which job, and the cause as read from a log or "unknown".
- Which claims were re-run on the new base and which were not.

Additional for #2073 and #2074: the first commit is PR #2071's and whether it is unchanged apart from the rebase; #2072's commit was dropped because it merged; which commit to review; the requested merge order; that the branch will be rebased again once #2071 merges.

Minimum content of the #2080 re-review comment:

- One commit was added after the approval: SHA and title.
- What it changes in behaviour, with one before/after example, and any message text change.
- The three approved commits are unchanged apart from the rebase, and how that was checked.
- Why it was added here and not as a later PR, with an offer to move it out if preferred.
- CI state at the time of posting.
- Phrased as a notice and a request, not an instruction.

#### M11. Failure evidence disappears
Lenses: design, codebase-details, structural, implementation-readiness, inventive-catalyst.

Four of the five failed builds are already "not found", which fits a short retention period for PR runs (inference). Save the timeline, every failed job's full log, the attempt number and the three SHAs into `traces` as soon as each run ends. Do the same now for the base run and the three red main commits, as a signature library. Tabulate main's and other contributors' PR runs by job, step and test; those runs cost nothing and serve as the control group.

#### M12. The plan ends before the goal, and the hand-off is undefined
Lenses: zoom-out, structural.

Green CI is a proxy for "a maintainer can merge". The concept stops at green drafts. Per branch the hand-off should give: terminal state, evidence level (one green run is weak for the GC pair), run ids, what the description now says. Decisions for the author with full text, in one consolidated draft and not one request per PR: which drafts to mark ready and in what order, given the earlier worry about flooding; whether #2074 stays draft until #2073 merges; wording about any real failure; the OB16 and OB10 choices; the list of C changes the port must mirror. The context table shows four drafts (#2073, #2074, #2085, #2086), not five; take draft state from GitHub at start.

#### M13. Amendment candidates the concept does not mention
Lens: codebase-details.

- OB1 (`30134b931`) applies only on top of #2077, an untouched PR (`ob-fixes.md` 1590, 1612). "No amendment" for the four untouched PRs is a choice, not a fact.
- OB5 (`fd8f245f5`) is the same defect as #2086 in `MVMHash.c`. #2086's description says the other helpers were checked; the record says other files were not (`cfix-D.md` 68-69).
- OB9 was meant to follow #2083, now merged; it needs its own PR.
- The later campaign has about ten more C fix areas queued for upstream (`ob-fixes.md` 1600-1614). How these eight are handled sets the tone for those.

Recommendation: record a decision for each, even if the decision is "not in this effort".

### Nits

- nqp's and rakudo's branch is `main`, not master (`azure-pipelines.yml` 44).
- `Lin_MVM` and `Mac_MVM` are ordinary matrix entries that pass no `--cc`, not a different kind of job. `Lin_MVM` is `--debug=3` with the leak check; `Mac_MVM` has no options and no leak check.
- The GoldfishContext's summary of CI ("builds MoarVM, builds nqp, runs tests") omits the Rakudo build, Rakudo's `t`, and the leak step.
- Each CI step requires the previous one to succeed, so a failure hides every later step.
- "Full text" for marking a draft ready: the action has no text. Define what the author is shown.
- "Named cause": suggest function, mechanism in one sentence, and evidence. "Scope": which commits and files a fix would touch.
- #2081's description should mention `<anon>` (`cfix-R.md` 170-171).
- One stray core dump from the earlier campaign was never explained (`cfix-ledger.md` 91).
- Re-derived amendments will differ from the port's commits; record the mapping.
- Check with a merge-tree of the three amended tips that #2080, #2081 and #2084 still do not conflict. The earlier no-conflict check predates the amendments and the merged siblings.

### Contradictions and how each can be resolved

| Contradiction | Resolution | Cost |
| --- | --- | --- |
| A push is the only CI instrument and also a public act | Canary first; siblings in one wave as controls; main's and others' run history as a free control group. With the author: an Azure project or macOS workflow on the fork | One CI cycle of delay. The fork route needs account setup and pushes outside the eight branches |
| A single "base result" against flaky jobs and a moving base | Per-job match rules written before the push (M7); done recorded as an event (B3) | About eight short paragraphs of writing |
| #2080 should stay approved as reviewed, yet carry the amendment | Fourth commit, empty range-diff on the first three, comment approved in advance | The body's "one commit per bug" line changes; #2080's push waits on the author |
| #2073/#2074 must carry #2071's commit, yet #2071 is untouched | Say so in the first lines of each description; keep both draft until #2071 merges | Slower; one more rebase later |
| Bounded work against "re-push until it matches" | Terminal states and a push budget (B2) | Some PRs end not green, which decision 4 already accepts |
| Local Linux against macOS failures | `--no-c11-atomics` and `--tsan` builds on Linux | One build each; TSan may be noisy |
| The undiagnosed 2 % segfault against presenting the GC pair as healthy | The B1 experiment before any push | A few hours, local only |
| Less calendar time against maintainer load | Canary, then a wave; stage the ready-for-review requests in merge order | One CI cycle |

---

### Verified after the review (2026-12-01, by the launching session)

Blocker 3 asked for one cheap check. It was run against Azure's public build record for #2069 (build 2219):

- The build's source is `refs/pull/2069/merge` at `0d9032ca6`. CI builds the merge of the PR into main, not the PR
  branch's own tip.
- The build was queued on 2026-11-16. The failed job `T MVM_gcc_libffi` is attempt 2, started 2026-11-24. The
  "moar … is too old" message comes from that re-run: it reused the merge commit of 2026-11-16 while nqp's `main`
  had moved on.

What follows from this:

- The cause of the original failure is unknown for all five failed PRs, #2069 included.
- No branch needs a rebase to pass nqp's version check. Any push makes Azure build a new merge with main's
  current tip.
- #2080, #2081 and #2084 need an added commit and an ordinary push, not a rebase or a force-push, unless the
  amendment has to be folded into an existing commit.
- For the five failed PRs a push is needed only because nothing else starts a run. A rebase is one way to make
  that push; it is not required.
- "The commit it sits on" means main's tip at the time of the push, joined with whatever nqp `main` and rakudo
  `main` are when each job starts.

## Goals vs. Non-Goals

### Goals

- Each of the eight branches ends in a named terminal state with a written record: DONE, STOPPED-REPORTED, HELD-NOT-PUSHED or EXTERNAL-CHANGE.
- For a DONE branch: a recorded CI run in which every job is green, or every failing job is matched to base or to an unrelated sibling by a rule written before the push.
- The three amendments are built and run on upstream's build before they are pushed, sit in reviewable commits, and are disclosed in the PR text.
- #2080's reviewer learns of the changed code at the moment it changes.
- Every failed job's log is saved and every failure is classified in writing before the next push.
- The author receives one hand-off with the pending decisions and their full texts.
- Maintainer load stays low: few force-pushes, no retrigger loops, no comments beyond the one on #2080 unless the author approves them.

### Non-Goals

- No rebase or push of #2070, #2071, #2077 or #2082.
- No new PRs in this effort, including for OB1, OB5 and OB9.
- No diagnosis or fix of the port's global-destruction segfault beyond the three-tree experiment that says whether upstream shows it.
- No fix outside a PR's own commits. A cause in an inherited commit, in #2071, in nqp or in rakudo is reported, not fixed.
- No standing "keep everything rebased" loop. Rebase again only when a maintainer asks or a listed reopening event occurs.
- No retriggering to green. A green run obtained by retry is not evidence.
- No marking of drafts as ready by the agent.
- No full Linux matrix locally for every branch.

---

## Alternatives Weighed

The four alternatives the author already rejected are not reopened. The reviewers raised these.

| Alternative | For | Against | Reviewers' leaning |
| --- | --- | --- | --- |
| Canary push of #2069, then the rest in one wave | Tests the rebase premise, run time and the day's environment at the cost of one PR's notifications | One CI cycle of delay; the canary does not share its minute with the others | Adopt (six lenses) |
| Hold #2073 and #2074 until the local experiment, and possibly until #2071 merges | Avoids presenting an untested path as healthy; both are drafts | Slower; the pair stays stale | Adopt the experiment gate (all seven); the wait for #2071 is the author's call |
| Amendments as separate top commits | Reviewer reads one hunk; cheap exit by dropping the commit | #2080's body must change; more commits per PR | Adopt for #2080 and #2084; fold for #2081 |
| No rebase for #2080, #2081, #2084: one added commit and an ordinary push | Keeps GitHub's "changes since your review" view; no force-push on an approved PR | Valid only if Azure builds the merge ref, which was unverified at review time | Adopted: the merge ref was verified after the review (see "Verified after the review") |
| Two-stage push for the amended PRs: rebase first, amendment second | A failure is attributable; the compare view isolates the amendment | Three extra CI runs and three extra notifications | Weigh only if the no-rebase route is unavailable |
| Ask a maintainer to re-run a failed job instead of a retrigger push | One job instead of the whole matrix; no force-push event | Needs an approved comment and a maintainer's click; fails if nqp has raised its minimum since | Keep as the author's option for a suspected flake |
| CI on the fork (author's own Azure project, or a macOS workflow) | Full matrix with macOS and Windows, unlimited re-runs, no upstream noise. The pipeline takes MoarVM from the local checkout, so it needs no edits | Author's time; a free-parallelism grant can take days; pushes branches outside the eight, which touches decision 8 | Author's decision; the largest gain if more campaigns follow |
| Ubuntu 24.04 and 22.04 containers for local checks | Compiler and library parity with CI | Setup; unknown whether a container runtime is installed | Adopt if a runtime is available |
| Leave OB10 out of #2084 until its cost is measured | Does not put an unmeasured hot-path cost on a PR that fixes a reproduced heap overflow | Conflicts with decision 3 unless the author agrees | Measure first; the author decides |
| One approved question to the maintainer who drafted the PRs: batch or one at a time, amendments in place or as follow-ups | Removes guesswork about maintainer preference | One more notification; needs the author's text | Author's option |
| A throwaway draft PR equal to main's tip as a pure control | A clean control run | Needs approval and adds noise | Not recommended |

---

## Key Decisions & Staging for Next Steps

### Decisions taken (author, 2026-12-01: "adopt the reviewers' proposals as they stand")

The numbers are those of the reviewers' original list of eleven.

| # | Question | Outcome |
| --- | --- | --- |
| 2 | Is OB10's cost measured before it goes into #2084? | Yes. An nqp build is timed with and without it. The number goes to the author, who then decides whether OB10 rides on #2084 (owner decision 6 in `ob-fixes.md`). Until then #2084 is prepared with OB10 as a separate last commit and not pushed. |
| 3 | Push budget per branch | Three pushes (the first plus two), with at most one retrigger of an unchanged tree. |
| 4 | #2080 re-review comment | The author approves the text before #2080 is pushed. It is posted within minutes of the push. If the author is unavailable, #2080 is held back from the wave. |
| 5 | Terminal states | The four states of B2 are accepted, including a branch left red with a written finding and a branch held unpushed while the others go. |
| 6a | Do #2073 and #2074 wait for the three-tree experiment? | Yes. |
| 7 | Base if main moves | Settled by the verification: CI merges each branch with main's tip at push time. Main is fetched immediately before each push; no push while its tip is red or pending. A branch is re-checked locally only if main's new commits touch a file the branch touches. This reading is the launching session's, following B3 item 5. |
| 8 | Description text without approval | Mechanical updates and amendment disclosure: yes. Any statement about an earlier or current failure: to the author with full text. This narrows the author's earlier answer that description edits need no approval. |
| 11a | Working rules | The earlier plan's rules carry over: no worktree, no `git stash`, no `reset --hard`, no `clean` in the durable checkout; work in plain clones. |
| 11b | Container runtime | Checked: `podman` and `docker` are installed. `valgrind` is not installed on the host, so CI's leak step is run in an Ubuntu container. |

Also adopted without a separate question: the canary push of #2069 (M6), the commit shapes of M3, the stack rules of M4, the classification table of M7, the local recipe of M8, the push-safety rules of M9, the description contents of M10, the saving of CI evidence of M11, and the hand-off of M12.

### Still open for the author

None of these blocks the preparation stages.

| # | Question | What happens until it is answered |
| --- | --- | --- |
| 1 | Does OB16's message change go into #2080 with OB8? The reviewers left this to the author. | The amendment is prepared as two commits, OB8 and OB16, so OB16 can be dropped without rework. Needed before the #2080 comment is drafted. |
| 6b | Do #2073 and #2074 stay draft until #2071 merges? | Marking a draft ready is the author's act in any case. Asked again in the hand-off. |
| 9 | May the agent push non-PR branches to the fork, and is a CI project on the fork wanted? | No such push is made. Only the eight branches are pushed. |
| 10 | OB1 (on #2077) and OB5 (the #2086 defect in `MVMHash.c`): left out on purpose? | Left out, as the Non-Goals say. OB5 could ride on #2086 if the author asks. |

### Facts to establish first (no public act)

1. Done, see "Verified after the review": the #2069 build used the merge ref, and its surviving log is from a re-run. (Was: the #2069 log's checkout step: ref and SHA built, attempt number, version string.)
2. `origin/main`'s copy of `azure-pipelines.yml`: job names, and what the 23 are.
3. Why every job was red on `eb4d3dd59`, and on the fast_float commits.
4. Patch-id of the #2072 commit carried in #2073 against `eb4d3dd59`.
5. What #2087 changed in `src/io/procops.c`.
6. The history of the gcc libffi jobs on main and on other contributors' PRs.
7. Whether upstream dismisses approvals on a new push, and whether the pipeline cancels a run in progress on a new push.
8. The live PR bodies, states and head SHAs, and the check-run summaries of the old heads.
9. Whether #2073/#2074 change any exit path other than `--full-cleanup`, and whether any nqp or rakudo test that CI runs passes that flag.

### Proposed staging

| Stage | Scope | Content | Gate |
| --- | --- | --- | --- |
| 0. Preparation | group | The facts above; backup refs; a plain clone; local base built with current nqp and rakudo main, SHAs recorded | Base passes locally; author's decisions taken |
| 1. Rebase | the five failed PRs only; GC pair bottom-up | Explicit cherry-pick construction for the pair; semantic re-audit for #2085 | `range-diff` reviewed; a design choice in a conflict goes to the author |
| 2. Amendments | #2080, #2081, #2084, on their existing bases (no rebase) | Re-derive on the branch; rewrite messages; separate commits except #2081; local checks build the merge with main, as CI does | Reproducers flip on the branch alone; descriptions' programs re-run |
| 3. Local check | per branch | The matrix in M8; ASAN for amended branches | Equal to local base |
| 4. GC experiment | #2073, #2074 | Three or four trees, 300 runs each, plus the looped leak step | Outcome decides push, hold or report |
| 5. Pre-push | group | Re-read PR states and main; author approves the #2080 comment; written predictions per PR | Main's tip green and unchanged |
| 6. Push | canary, then wave | #2069 first; then the rest with pinned leases; #2080 comment at once | Canary run read, including its checkout step |
| 7. Read and classify | per branch | Save logs and SHAs; classify by the table; bounded loop | Budget; terminal state reached |
| 8. Describe | per branch | Edit from the live body; store the diff | Failure statements approved by the author |
| 9. Hand-off | group | State table; evidence levels; decisions for the author; reopening events; C changes for the port to mirror | Delivered |

### Record to keep per branch

PR; branch; GitHub state at start; old tip; backup ref; old base; own commits; carried commits; new base; amendment (bug id, port commit, new commit, hunks taken); `range-diff` result; local configurations and results with nqp and rakudo SHAs; per push: time, head SHA, tree SHA, reason, build id, per-job result, saved log paths; class and table row for each failure; action taken; description diff or "none"; comment text and link (#2080); evidence level; terminal state; decisions pending with the author. Add read-only rows for #2071 and the four untouched PRs.

### What reviewers could not verify

- Azure's behaviour: merge-ref builds, cancellation of a run in progress, whether drafts build on push, pool size, log retention.
- That #2069's surviving log is from a re-run.
- The flake-rate arithmetic and the expected number of red PRs.
- Anything about the contents of the PR branches, the amendment commits' messages, the #2072 squash, #2087, or upstream main's CI file.
- That the amendment commits apply to the rebased branches, and that they touch only upstream C files.
- That #2073/#2074 change only the `--full-cleanup` path.
- That roast tests the element counts OB8 changes.
- All time estimates beyond the recorded figures.
