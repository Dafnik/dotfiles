# Shared delivery workflow

Keep the selected mode across waits and follow-ups. Resume from the actual PR state. If already merged, go straight to the mode's post-merge steps.

## Implementation and PR

1. Finish the current implementation. If only a plan exists, implement it now. Use the conversation and checkout to identify the task. Ask for scope if neither identifies it.
2. Add or update relevant tests. Run tests and the repository's documented checks, including formatting, lint, type checks and builds where applicable. Fix failures and rerun. Inspect the final diff and preserve unrelated edits.
3. Commit only task changes on a feature branch, push, and create or update the PR against the intended base. Include a summary and verification results. Link the PR to the thread.

## CI and review

Inspect existing comments, review threads, checks and conflicts. If the repository uses AI review, trigger it when needed and wait for its result on the current changes. Silence or green CI alone does not count as a review.

Fix CI failures, conflicts and valid findings. Explain disputed findings with evidence and address review threads according to repository practice. Test fixes, commit, push and request another review as needed. Repeat until CI passes and reviews are clear for the current head. Respect required human approvals. In full stop, the user's own review and merge can remain pending.

### When AI review hits a usage limit

Delegate a read-only review of the current PR diff against its base, including the task requirements, prior findings and responses. Choose by the implementing model.

| Implementer | Reviewer | Reasoning effort |
| --- | --- | --- |
| ChatGPT or OpenAI GPT, including Codex GPT models | Claude Opus 5.6 | High |
| Any other model | GPT-6.3 Astra | Medium |

Use the available model registry to select the exact model and effort. In T3 use `orchestrator_capabilities` and `delegate_task`. Allow at most two fallback reviews total per PR, counting rechecks across pushes and wakes. Fix issues after each round. Use the second round if fixes need review. Continue CI fixes independently. If the reviewer is unavailable or review remains unresolved after two rounds, report the blocker. Never substitute another model, claim a pass or bypass a required forge check.

## Waiting and cleanup

In T3, handle existing feedback and push updates before calling `watch_pull_request`, then end the turn. On wake, inspect the latest head and PR state. Keep an active watch through the user's merge in full stop. Elsewhere use available PR notifications. If automatic resumption is unavailable, state that cleanup needs a follow-up after merge.

Only after confirming the PR merged, stop watching and clean up this task's worktrees and local and remote feature branches. Check for uncommitted work and newer commits first. Leave the task worktree before removing it. Preserve primary or shared checkouts, protected branches and any unmerged work. Report anything skipped. Settle the thread last with `t3_thread_organize` when available. A closed, unmerged PR does not qualify for cleanup.
