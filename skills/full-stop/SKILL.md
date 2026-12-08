---
name: full-stop
description: Trigger this if the user says 'full stop' or 'full-stop', even as a closing "Full stop." that reads like emphasis.
---

# Full Stop

Do the same work as `full-send`, but stop with the PR ready for the user to
merge. Never merge it.

Read [full-send](../full-send/SKILL.md) and follow its workflow, testing
permission, proof rules, review, and babysitting steps. An explicit "full stop"
request authorizes all of that — including direct use of the test methods Proof
needs even when a project file says to ask first — without a separate "full
send" request. Its merge and post-merge cleanup permissions do not apply; the
overrides below take precedence.

## No merging

You may commit, push, rebase, fix conflicts, and use `--force-with-lease` on
this task's branch. Never merge, enable auto-merge, enter a merge queue, push
to the default branch, bypass branch protection, or delegate those actions.

If a PR already exists, disable existing auto-merge and remove it from any
merge queue before work begins, and check again before each push. Report any
changes you make. If you cannot prevent automatic merging, report the blocker
before proceeding.

If you include compatible Dependabot updates per `full-send`, leave the
superseded Dependabot PRs open and their head branches intact (since this PR is
not merged yet) and list them in the handoff for post-merge cleanup.

## Stop at the gate

Use `full-send`'s merge gate (including its *Stalled Codex review* rule) as the
readiness check, and replace its merge and final report steps with a handoff.
Proof and `sol-loop` review must cover the final diff; recheck behavior changes
and meaningful conflict fixes before handoff.

Fetch the target branch and verify the live PR's head, base, checks, reviews,
and mergeability. Confirm it is open, not a draft, and not set to merge without
the user. If someone else already merged it, report that instead.

- **Ready to merge:** the merge gate passes. Leave the PR open and unmerged.
- **Waiting for required approval:** only human approval remains. Confirm that
  this is the actual blocker.
- **Blocked:** explain what prevents readiness, what you tried, and what is
  needed. Follow `full-send`'s rules for asking the user.

In T3 Code, call `unwatch_pull_request` before the handoff or a question.
Report the PR link, final head, verdict, proof, reviewer outcome, decisions
made for the user, any included Dependabot PRs to clean up after merge, and
remaining risks. Explicitly state whether the PR is still open and unmerged.
