---
name: full-send
description: Use when the user says "full send", either standalone or as part of a task instruction.
---

# Full send

Read the [shared delivery workflow](../full-stop/references/delivery.md) at `~/.agents/skills/full-stop/references/delivery.md`. Follow it through PR readiness. Skip the ready-for-review notification.

The user's full send instruction authorizes merging this task's PR. Verify required approvals and mergeability, then merge the reviewed head using the repository's normal method and protections. If the head changes, repeat verification. Wait for any merge queue to complete. If human action is required, report the blocker.

Once the forge confirms the merge, notify the user with the PR link, merge commit when available, and a brief summary of the changes and verification. Run the shared cleanup steps and settle the thread.
