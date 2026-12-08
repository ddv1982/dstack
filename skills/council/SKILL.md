---
name: council
description: Trigger this if the user says 'council'.
---

# Council

Before an audit, address outstanding PR comments, fix known issues, and run
relevant checks. Give council the updated implementation; do not defer known
fixes until reviews return. If the user wants to discard the implementation
and explore new ideas, skip fixes to code being replaced.

## Selecting delegates

Bring in three delegates to help with the user's request, usually for review
or feedback. Use one strong model from each of three different providers at
`high` reasoning effort.

- If the user's instructions name council members, use those.
- Otherwise use GPT Sol 6.1 (`gpt-6.1-sol`) for the OpenAI member and the
  latest flagship model from each of the other two providers (for example,
  Claude Opus and Gemini's flagship model). Do not select Sol 6.2 or a
  latest-Sol alias.

In T3 Code, call `orchestrator_capabilities` to resolve the exact model IDs,
then `delegate_task` to start one delegate per model in parallel. Elsewhere,
use the harness's subagent tools. If you cannot reach three providers, or Sol
6.1 or any named member is unavailable, report the blocker instead of
substituting.

## Running reviews

Give each delegate the request and relevant context neutrally — state the goal,
diff, and checks without priming them with your own conclusions or asking them
to confirm your approach. For review or feedback, keep their work read-only:
instruct them not to edit files, commit, push, comment on PRs, watch PRs, or
start subagents.

Do not wait idle. When a result arrives, verify its findings against the code
at once and decide what to fix while the other delegates finish. Do not edit
files while any delegate is still reviewing the same checkout. If the user's
instructions mark a delegate as non-blocking, do not wait for it; treat a late
result as feedback and do not record its score.

A timeout, error, or missing reply from a blocking delegate is not approval.
Cancel it, confirm it stopped, and retry once; if it still fails, report the
blocker rather than substituting.

## Rounds and scope

For a code review, ask each delegate for a score out of 10. Tell code-review
delegates not to deduct points for missing permanent tests on narrow fixes, UI
polish, or exotic edges when the author provides verification proof, and to
flag low-value or redundant new tests in the diff.

Count each full review pass as one round; a fresh review after fixes starts a
new round. In T3 Code, always start a fresh `delegate_task` per round — never
reuse a child thread with `t3_thread_send`.

Collect the responses and summarize useful findings, disagreements, and
recommended next steps. If you agree with their recommendations, make the
smallest changes needed and request a fresh review covering the updated diff.

- Default cap: 3 rounds total, unless the user asks for more.
- Stop early when all blocking delegates are satisfied or only nits remain.
- If a disagreement persists or the round cap is reached, summarize both sides
  concisely and let the user decide.
- Fight scope creep on every round. Never add tests or extract helpers solely
  to satisfy optional nits or chase a higher score once real bugs are fixed.

## Reporting

If the work ends in a pull request, put the results in the PR description
immediately above the closing model/harness line:

```markdown
## Council review

Rounds: 2

| Delegate | Round 1 | Round 2 |
| --- | --- | --- |
| Claude Opus | 7/10 | 9/10 |
| GPT Sol 6.1 | 8/10 | 10/10 |
| Gemini | 7/10 | 9/10 |
```

If a delegate gives no score, write `no score`. Do not invent one.
If the PR is already open, edit the description; do not post a comment for
this. If there is no PR, include the same table in the final reply only.
