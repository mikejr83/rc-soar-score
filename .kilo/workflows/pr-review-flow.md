---
name: PR Review Revision Pipeline
description: Two-stage subagent workflow that inherits the active session model while varying reasoning effort between planning (xhigh) and implementation (low).
---

# PR Review Revision Workflow

Run these steps sequentially using the `task` subagent tool so child agents inherit the current session's model and provider. Do not use `agent_manager`.

<Sequence>
  <Step subtitle="Context Preparation" title="Gather PR Context & Review Findings">
    Collect review comments, inline suggestions, and the branch diff into `.kilo/pr_context.md` (for example, `git diff origin/main...HEAD > .kilo/pr_context.md` plus pasted review threads).
    Confirm `.kilo/pr_context.md` and `.kilo/PR_REVISION_PLAN.md` are ignored in `.gitignore`.
  </Step>

  <Step subtitle="Phase 1: Planning (pr-planner)" title="Generate Revision Strategy">
    Delegate via `task` to `pr-planner` (inherits active model, uses `variant: xhigh`):

    > "Read `.kilo/pr_context.md` and inspect the referenced files. Analyze the root cause of the review feedback and draft a step-by-step resolution plan. Write the final output strictly to `.kilo/PR_REVISION_PLAN.md`."
  </Step>

  <Step subtitle="Optional Gate" title="Review & Approve Plan">
    Verify `.kilo/PR_REVISION_PLAN.md` has accurate `Allowed Files`, minimal deltas, and concrete verification commands before delegating edits.
  </Step>

  <Step subtitle="Phase 2: Execution (pr-implementer)" title="Apply Code Changes & Verify">
    Delegate via `task` to `pr-implementer` (inherits active model, uses `variant: low`):

    > "Read `.kilo/PR_REVISION_PLAN.md` and apply the exact modifications to the listed files. Do not modify files outside the plan. Once edits are applied, run the specified verification suite."
  </Step>

  <Step subtitle="Final Verification" title="Stage Changes & Update PR">
    Inspect `git status` and `git diff` to verify scope and test output, then commit and push to the feature branch.
  </Step>
</Sequence>
