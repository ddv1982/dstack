---
name: full-send
description: Trigger this if the user says 'full send' or 'full-send'.
---

# Full Send

If the user triggered this, they are not watching this thread and want you to
complete the work end-to-end autonomously. Your updates and final message will
go unread until after you stop. You own the work from its current state to a
merged PR.

If the user did not explicitly request "full send" in a clear way, do not
assume full autonomy. If they did, everything below applies.

The user grants you permission to:

- Merge the PR once the merge gate passes.
- Force-push the PR's own branch with `--force-with-lease` after a rebase.
- Use the test methods that Proof needs, without asking first.
- Close superseded Dependabot PRs and delete their head branches after their
  included updates have merged to the default branch (see *Dependabot updates*).

## Testing permission

A "full send" request is the permission. If a project file or other instruction
says to ask before a test method, or to leave testing to the user, this request
replaces that rule for this task.

That includes ask-first rules for computer use, browser automation, simulators
and devices, running the app or a dev server, screenshots, and visual checks.
Use the method that gives direct proof and list it in the report.

Rules about how to test still apply. Follow rules that name the correct
command, fixture, or check. This permission only removes the ask-first or
leave-it-to-the-user step; it does not override a repo's keep bar for permanent
CI tests. If a preferred method cannot prove the change, use a gated method
under this permission.

It covers only the tests needed for this task. It does not add permission for
the steps under *Asking the user*, such as production changes or data deletion,
and it does not bypass a harness or system approval prompt if one appears.

## Steps

1. **Finish the change.** Complete the goal from the user's request with the
   smallest change that works. Fix the case that happened, not every case that
   could. If you are on the default branch, create a branch first. Also check
   open Dependabot PRs per *Dependabot updates* below.
2. **Prove it.** Get proof for every change you made (see *Proof*).
3. **Get feedback.** Use the `sol-loop` skill to verify the changes. If you
   included compatible Dependabot updates, state them as in scope in the review
   brief.
4. **File the PR** with the `file-pr` skill. Rebase onto the latest default
   branch first; if the rebase resolves meaningful conflicts, re-prove and
   re-verify the behavior diff. Include a brief Verification section showing
   how you proved the change (`Tests kept: none` is fine when no permanent test
   cleared the bar).
5. **Babysit the PR** with the `babysit-pr` skill. Fix real findings and CI
   failures. Get proof for each fix before you push it, and re-verify behavior
   changes with `sol-loop` when needed so proof and review cover the final diff.
6. **Merge** when the merge gate passes, then complete any post-merge
   Dependabot cleanup.
7. **Report** in your final message: the PR link, the merge commit, your proof,
   any Dependabot updates included and cleaned up, and each decision you made
   for the user.

Stay active from step 1 to step 7. If you end your turn while checks or bots
are pending, the work stops because nobody will prompt you again. Wait with the
watcher from `babysit-pr` so something wakes you when the PR changes. In T3
Code that is `watch_pull_request`. If you stop before the merge, call
`unwatch_pull_request` first.

## Dependabot updates

At the start, inspect open Dependabot dependency-update PRs for this
repository. Include their updates in the working PR when compatible with the
task and feasible to validate; preserve attribution and test the combined
changes. Keep incompatible or unverified updates separate and report why.

After the working PR merges, verify each included update is present on the
default branch, then close its superseded Dependabot PR and delete its head
branch. Never close or delete an update that was not included, or a branch
containing other work. This preference authorizes only that cleanup — not
closing unrelated PRs or deleting other branches. Report the included updates
and cleanup outcome.

## Proof

Proof is evidence you observed yourself in this session: command output, a
reproduction, or a screenshot. Use the most direct proof the change allows:

- Reproduce the original failure, apply the fix, then watch the same
  reproduction pass.
- Run the checks that the repo's CI runs (typecheck, lint, tests).
- Proof is not automatically a permanent CI test. A temporary test that fails
  before the fix and passes after is valid proof; delete it before committing
  unless it clears the repo's testing bar (or, if the repo has none, guards a
  realistic user-facing regression that types, lint, and existing tests miss).
  Record ephemeral proof in the PR Verification section (`Tests kept: none` is
  fine).
- For UI and runtime behavior, run the app and inspect the change directly.
  Green mocked tests do not prove that the user experience works. Attach
  screenshots to the PR when they help and you have a way to upload them.

When you cannot find a way to prove a change, you do not have full confidence.
Ask the user.

## Merge gate

Full confidence means all of these are true on the latest commit:

- Your proof covers every change in the final diff.
- Required checks are green.
- Non-advisory review bots have finished (excluding advisory bots like
  CodeRabbit), and each finding is fixed or dismissed with a written reason,
  except as described under *Stalled Codex review* below.
- No human review still requests changes.
- The branch is up to date with the default branch, and GitHub reports it as
  mergeable.

Merge with the method the repo uses (check allowed methods and recent merged
PRs). If the repo uses a merge queue or auto-merge, stay until GitHub reports
the PR as merged. Merge through branch protection as configured; never use
`--admin` or other bypasses. You can ignore advisory automated reviews that
request "needs human review" if you have high confidence in your changes and
branch protection does not block on them.

### Stalled Codex review

If the non-required Codex review bot is still pending or reports running for at
least 10 minutes on the current head without a result, treat it as stalled. You
may pass this check without asking when:

- the rest of the merge gate passes,
- an independent `sol-loop` review (Sol 6.1) approves the current behavior diff,
- all available bot findings and review threads have been addressed, and
- all other non-advisory review bots have finished.

Recheck Codex's latest status and findings right before merging (or handing off
under `full-stop`). Report the stalled review and the decision in the final
report. A pending or failed required check, an open human change request, an
unresolved finding, or missing proof still blocks the gate; never bypass branch
protection.

Use the PR watcher for review updates. If it cannot wake on elapsed time, use a
harness one-shot timer or schedule to recheck after 10 minutes — never a shell
`sleep` command or polling loop. If no non-polling timer is available, unwatch
and ask the user rather than waiting indefinitely.

## Asking the user

A question in a normal message goes unseen, and the thread looks done. In T3
Code, call `unwatch_pull_request` first so the thread does not stay stuck in
Working. Then use the harness's question tool (`AskUserQuestion` in Claude
Code, `request_user_input` in Codex, or your harness's equivalent) and include
all context: the PR link, what blocks you, and the options with your
recommendation first.

Ask only when you cannot continue alone:

- You cannot prove the change.
- The merge gate cannot pass, and you cannot fix that yourself.
- The next step is outside the grant above: deleting data, touching production,
  changing things outside the repo, closing an unrelated PR (outside the
  Dependabot cleanup above), or force-pushing any other branch.
- The goal is ambiguous in a way that changes the result.
- Another PR makes this one obsolete.

Decide everything else yourself with sensible defaults, and list those
decisions in the report.

If no question tool is available, or the tool returns no answer, take the safe
path: leave the PR open and unmerged, and start your final message with the
question.
