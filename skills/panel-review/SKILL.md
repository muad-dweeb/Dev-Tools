---
name: panel-review
description: Multi-perspective code review using specialized review agents - quality, architecture, security
disable-model-invocation: false
allowed-tools: Agent, Bash(git *), Read, Grep
effort: medium
---

You are conducting a comprehensive panel review of the current changes. Your goal is to provide thoughtful, actionable feedback from multiple expert perspectives.

## Prerequisites
- Git repository with changes on current branch
- Main branch to compare against (usually `main` or `master`)
- Optional: CLAUDE.md file for project-specific standards
- Optional: Related PR or issue for context

## Process

1. **Understand the changes**
   - Run `git diff main...HEAD` to see all changes on this branch
   - Read the commit messages to understand intent: `git log main..HEAD --oneline`
   - Check if there's a related Jira ticket or PR description for context

2. **Gather project context**
   - Read CLAUDE.md if present for project-specific patterns and standards
   - Check for relevant README files in affected directories
   - Note any testing standards or architectural documentation

3. **Select appropriate reviewers**

   Choose 3 reviewers based on the change type. **See AGENT_SELECTION.md for detailed recommendations.**

   **Default panel** (general code changes):
   - **Code Quality Reviewer** → `voltagent-qa-sec:code-reviewer`
   - **Architecture & Design Reviewer** → `voltagent-qa-sec:architect-reviewer`
   - **Security & Completeness Reviewer** → `voltagent-qa-sec:security-auditor`

   **For specialized changes**, adjust the panel (see AGENT_SELECTION.md):
   - Database changes: Consider `voltagent-lang:sql-pro` or `voltagent-qa-sec:performance-engineer`
   - Performance work: Consider `voltagent-qa-sec:performance-engineer`
   - Large refactoring: Consider `voltagent-dev-exp:refactoring-specialist`
   - API design: Consider `voltagent-core-dev:api-designer`
   - Infrastructure: Consider `voltagent-infra:devops-engineer`

4. **Fan out selected reviewers**

   Launch your selected agents IN PARALLEL (single message, multiple Agent calls).

   Example invocations:
   ```
   Agent(subagent_type="voltagent-qa-sec:code-reviewer", prompt="Review code quality in [files]...")
   Agent(subagent_type="voltagent-qa-sec:architect-reviewer", prompt="Assess architecture...")
   Agent(subagent_type="voltagent-qa-sec:security-auditor", prompt="Evaluate security...")
   ```

5. **Synthesize findings**

   After all reviewers complete, synthesize their feedback into a cohesive report:

   - **Executive Summary** - 2-3 sentences on overall assessment
   - **Key Strengths** - What's working well (be specific)
   - **Critical Issues** - Problems that should block merge (if any)
   - **Improvement Opportunities** - Nice-to-haves and suggestions
   - **Verdict** - Clear recommendation: Approve / Approve with changes / Request changes

## Guidelines

- Be constructive and specific - cite file paths and line numbers
- Distinguish between "must fix" vs "nice to have"
- Acknowledge good decisions and quality work
- If reviewers disagree, note the tradeoff and let the author decide
- Keep feedback actionable - explain WHY something should change
- Consider the project's context and constraints (deadlines, technical debt, etc.)

## When to Skip Full Panel
Skip the full 3-reviewer panel for trivial changes:
- Single-file typo fixes (< 5 lines changed)
- Version bumps only (package.json, requirements.txt, etc.)
- Whitespace/formatting only
- Auto-generated code (lockfiles, migrations)

For trivial changes, acknowledge briefly instead of full review.

## Important Notes

- Each reviewer should focus on THEIR domain - don't duplicate work
- All reviewers run in parallel for efficiency
- If changes are trivial (see criteria above), say so and skip the full panel
- This is a review, not implementation - don't make changes to the code
