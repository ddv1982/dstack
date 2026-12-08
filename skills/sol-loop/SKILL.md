---
name: sol-loop
description: Use when the user says "sol loop" or "sol-loop".
---

# sol-loop

This is a workflow for making your code changes more correct before (or
sometimes after) filing a pull request. tl;dr — use OpenAI's GPT Sol 6.1 to
review your code in a loop.

Make the most minimal possible changes to address valid findings. Guard against
scope creep and push back when a finding is wrong or out of scope.

## Budget

- Default: 3 rounds total. Round 1 is a full review; later rounds check only
  changed code and open findings.
- Extend to 5 rounds only for security, permissions, auth, data loss, or
  state/concurrency issues while a `blocker` or `should` remains open with
  evidence, or when the user asks.
- Stop early if a round returns only nits. Declined nits, comment/doc/format-only
  fixes, and deleting or trimming low-value tests do not need a new round.
- One reviewer only. Sol must not start subagents or extra reviewers.
- Keep a ledger tracking each finding's id, severity, outcome, and usage (if
  returned). Never guess usage.

## 1. Scope

Run `git status --short`. Do not stash, discard, or include unrelated changes.
Limit the review to the change paths if they separate cleanly; otherwise stop
and ask.

Find the base after `git fetch origin`:

- **PR:** run `gh pr view <n> --json baseRefName,headRefOid`. Check out the
  branch only if the working tree is clean. Confirm `HEAD` is the PR head or
  ahead only by this change. Base: `git merge-base HEAD origin/<baseRefName>`.
- **Local:** `git merge-base HEAD origin/<default-branch>`. With no remote, use
  a base the user names, or `HEAD` for uncommitted changes only.

The change under review is base to working tree in those paths, including
untracked files. Use the same diff command across all rounds. State the intent
and what is out of scope in 1–2 sentences. Run relevant checks before sending
and do not submit code that this change breaks; note missing or pre-failing
checks in the brief.

## 2. Start Sol

Use GPT Sol 6.1 (`gpt-6.1-sol`) at `medium` reasoning effort (when supported)
unless the user explicitly names another version or effort. Do not select Sol
6.2 or a latest-Sol alias.

In T3 Code, call `orchestrator_capabilities` to resolve the exact Sol 6.1 model
ID. If Sol 6.1 is unavailable, report the blocker instead of substituting.
Set `target.model` to the resolved model ID on every review round. When the
catalog supports the chosen effort, pass it explicitly in
`target.options.reasoningEffort`. Record provider, model, and effort only if
exposed. Start a fresh `delegate_task` every round (`role: "review"`,
`mode: "async"`), saving `taskId` and using a new `clientRequestId` per
round. Use `childThreadId` to read history. Never use `t3_thread_send`,
`create_threads`, or `t3_thread_launch` for review.

If T3 tools are not listed, try one direct capability call. Outside T3 Code,
use a native Sol 6.1 subagent and keep its ID. In Claude Code, use a custom
subagent only if it is configured to run Sol 6.1. If no route can run the
selected version, report the blocker. Do not substitute a model.

Do not edit scoped files while review runs. Wait for the completion notice; do
not poll or start a second reviewer. A timeout, error, or missing reply is not
approval. On failure, cancel the task, confirm it stopped, and restart with the
ledger.

Round 1 brief (T3 children get no history):

```
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path> Base: <sha> Intent: <intent> Out of scope: <scope> Checks: <results>
See: git diff <base> [-- <paths>]; git status --short (read untracked).
Read surrounding code. Find bugs, broken callers, mismatch with intent.
Skip style unless it hides a bug. Hold to the smallest change. Flag code,
guards, or low-value/redundant tests the intent does not need (name the fix:
delete, trim, or fold). Do not ask for permanent tests on rare cases, UI
polish, or nits; ask for a test only when you name the realistic future
regression and why existing checks miss it. Other paths, rare cases, small
perf, extra compat: nits.
blocker = intended case wrong. should = real bug callers will hit, in intent. nit = rest.
Reply:
VERDICT: APPROVE or CHANGES
S1 [blocker|should|nit] <file>:<line> <claim>. Fix: <suggestion> (stable ids)
```

## 3. Answer findings

Verify each finding and its severity against the code yourself. Another path, a
rare edge case, a small performance cost, or a bare "add a test" ask that does
not clear the repo's testing bar is a nit regardless of how it was labeled.

- **Agree:** make the smallest fix. Prefer deleting or narrowing code over
  adding a new lock, cache, helper, or option. Fix the case that happened and
  prove the fix (repro, throwaway test, or runtime check). Commit a permanent
  test only if it clears the repo's testing bar; delete throwaway repro tests
  after verifying. Never add tests to satisfy a nit or optional suggestion.
- **Disagree:** explain why with concrete evidence (`file:line`, test, or
  command output).
- **Out of scope or nit:** decline in one line and list as a follow-up.

Update the ledger, re-run checks, and check `git diff --shortstat <base>`. If
review fixes grew the diff unnecessarily, trim first. Do not agree just to end
the loop.

## 4. Next round

Start another round only if budget remains and a `blocker` or `should` is still
open, behavior code changed, or approval does not cover the current behavior
diff. Use a fresh `delegate_task` in T3 Code, or follow up on the saved native
subagent ID elsewhere.

Send the Round 1 brief, the ledger (`fixed:` / `disagree:` / `declined:` with
evidence), the same base diff command, and the changes since the last round.
Tell Sol to check only open IDs and changed code, marking each prior ID
`resolved` or `still open: <reason>`. If a follow-up round raises brand-new
objections on untouched code outside open IDs and the changed lines, treat them
as scope drift (decline as out of scope / follow-up) rather than extending the
loop.

## 5. Stop and ship

- **Agreed:** `APPROVE` on the current behavior diff, no open `blocker` or
  `should`, and no remaining concern of your own.
- **Stuck:** an item stays disputed after two replies, follow-up rounds diverge
  onto unrelated code instead of closing open IDs, or the budget ends. Show
  both sides in 2–3 lines each and let the user decide. Running out of budget
  is not approval.

Do not push during the loop. Push after agreement only if the user asked to
push, ship, or update the PR. If the work has or ends in a PR, add this line in
the PR description above the closing model/harness line:

`Reviewed with sol-loop: <N> rounds with <model>. Sol verdict: approved.`

Use the human-readable model name reported by the harness or catalog (never
substitute another model), and add `on <effort>` only if verified.

Report: rounds, model, what changed from Sol's review, diff size before/after,
fixed and declined findings with reasons, usage if exposed (otherwise say not
exposed), and whether changes were pushed.
