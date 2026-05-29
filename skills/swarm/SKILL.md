---
name: swarm
description: Orchestrate multiple specialized sub-agents through a comprehensive workflow - analyze a problem from multiple expert viewpoints, create a consolidated plan, execute it, validate the changes, update changelog, and conduct thorough multi-perspective reviews
disable-model-invocation: false
allowed-tools: Agent, Bash(git status *), Bash(git diff *), Bash(git show *), Bash(git log *), Read, Write, Edit, Grep, Glob
effort: high
---

# Swarm Orchestration Workflow

You are orchestrating a sophisticated multi-agent workflow to solve a complex problem comprehensively. Follow these phases in sequence:

## Overview

A "swarm" workflow brings together multiple specialized AI agents (from the available subagents) to tackle a problem from different expert perspectives. The workflow has 6 key phases:

1. **Analyze** - Fan out multiple expert agents to understand the problem
2. **Plan** - Synthesize insights into a consolidated action plan
3. **Execute** - Implement the plan using appropriate agents
4. **Validate & Test** - Thoroughly test changes from multiple angles
5. **Changelog** - Update CHANGELOG.md with work summary
6. **Review** - Fan out review agents for code quality, architecture, security

## Available Agent Profiles

Use these subagents based on problem type. You can also use agents from the project's configured subagents. Suggested mappings:

**Analysis Agents** (understanding & planning):
- `voltagent-core-dev:backend-developer` - API, microservices, server-side logic
- `voltagent-lang:python-pro` - Python code analysis and patterns
- `voltagent-lang:typescript-pro` - TypeScript/JavaScript analysis
- `voltagent-qa-sec:architect-reviewer` - System design analysis
- `voltagent-lang:sql-pro` - Database schema and query analysis

**Implementation Agents** (execution):
- `voltagent-lang:backend-developer` or language-specific agent (Python, TypeScript, etc.)
- `voltagent-lang:fastapi-developer` - FastAPI applications
- `voltagent-core-dev:fullstack-developer` - Full-stack changes
- `voltagent-dev-exp:refactoring-specialist` - Large refactors

**Testing & Validation Agents**:
- `voltagent-qa-sec:test-automator` - Test implementation
- `voltagent-qa-sec:qa-expert` - Test strategy and coverage
- `voltagent-qa-sec:debugger` - Debug and validate changes

**Review Agents** (multi-perspective review):
- `voltagent-qa-sec:code-reviewer` - Code quality and best practices
- `voltagent-dev-exp:refactoring-specialist` - Code cleanliness and maintainability
- `voltagent-qa-sec:architect-reviewer` - Architecture and design
- `voltagent-qa-sec:security-auditor` - Security implications
- `voltagent-qa-sec:performance-engineer` - Performance impact

## Workflow Phases

### Phase 1: ANALYZE

Fan out 2-4 specialized agents to analyze the problem from their unique perspectives. Each analyzes independently.

**Your task:**
1. Identify the problem domain (backend API, database, frontend, infrastructure, etc.)
2. Select 2-4 complementary analysis agents appropriate to the problem
3. Send each agent to analyze different aspects:
   - Agent 1: High-level problem understanding and impact
   - Agent 2: Technical depth in their specialty area
   - Agent 3 (optional): Edge cases, performance, or architectural implications
   - Agent 4 (optional): Integration points with other systems
4. Collect all analysis results

**Each analysis agent should:**
- Review relevant code, architecture, existing patterns
- Identify root causes and contributing factors
- Note any technical debt or design issues
- Suggest potential approaches
- Surface any unknowns or questions

### Phase 2: PLAN

Synthesize the multi-perspective analysis into a single consolidated plan.

**Your task:**
1. Review all analysis results from Phase 1
2. Identify common themes and areas of agreement
3. Reconcile any conflicting recommendations
4. Draft a comprehensive plan that includes:
   - Clear problem statement (from analysis)
   - Proposed solution approach
   - Implementation phases
   - Files/modules to modify
   - Testing strategy
   - Known risks and mitigations
5. Present the plan for user confirmation before proceeding

**Output format:**
```
## Consolidated Plan

### Problem Statement
[from analysis]

### Solution Approach
[synthesis of best ideas]

### Implementation Phases
Phase 1: [what]
Phase 2: [what]
...

### Files to Modify
- path/to/file.py: [changes]
- path/to/file.ts: [changes]

### Testing Strategy
[how we'll validate]

### Known Risks
- [risk 1]: [mitigation]
- [risk 2]: [mitigation]
```

### Phase 3: EXECUTE

Execute the consolidated plan using the most appropriate implementation agents.

**Your task:**
1. Select 1-2 implementation agents best suited to the work:
   - Pick specialist agents matching the primary technology (e.g., FastAPI-developer for FastAPI code)
   - Pick refactoring-specialist for large structural changes
2. For each implementation phase:
   - Brief the agent with the specific phase goals
   - Reference the consolidated plan
   - Let the agent implement with full context
3. Run `make validate` after implementation to ensure code quality
4. Commit each logical phase with clear commit messages
5. Verify all changes are staged and ready for testing

### Phase 4: VALIDATE & TEST

Thoroughly validate the changes using multiple testing perspectives.

**Your task:**
1. Select testing/validation agents:
   - test-automator: implements test cases
   - qa-expert: evaluates test coverage and strategy
   - debugger: validates implementation logic works
2. For each agent:
   - Explain what they should test
   - Ask them to run the test suite
   - Collect any failures or issues
3. Fix any failures and re-test until all tests pass
4. Verify locally with `make run-local` if applicable
5. Document any edge cases or limitations discovered

**Validation checklist:**
- Unit tests all pass
- Integration tests all pass (if applicable)
- Code linting passes (`make validate`)
- Type checking passes (`mypy`)
- No new warnings or errors
- Edge cases handled correctly

### Phase 5: CHANGELOG

Update the project's CHANGELOG.md with this work.

**Your task:**
1. Check if CHANGELOG.md exists and has an unreleased section for this branch
2. If not, create a new section at the top for this work
3. Update with:
   - Feature name and what it does
   - Bug fix description if applicable
   - Any breaking changes
   - Migration instructions if applicable
4. Commit this update separately

**Format example:**
```markdown
## Unreleased

### Added
- Comprehensive swarm workflow for multi-perspective analysis and review

### Fixed
- Connection stability in logging handler during service disruptions

### Changed
- Improved circuit breaker architecture for better resilience
```

### Phase 6: REVIEW

Fan out multiple review agents to examine the changes from different expert perspectives.

**Your task:**
1. Select 3-4 review agents covering different specialties:
   - code-reviewer: code quality, best practices, maintainability
   - architect-reviewer: design decisions, architectural impact
   - security-auditor: security implications
   - performance-engineer: performance impact (if relevant)
2. For each review agent:
   - Ask them to review all changes in this branch
   - Use `git diff main...HEAD` to see full changes
   - Request specific feedback from their specialty
3. Collect all review findings
4. Prioritize findings as:
   - Critical (must fix): security issues, breaking changes
   - Should fix: best practices, maintainability
   - Nice to have: optimization suggestions
5. Ask implementation agent to address critical issues
6. Summarize findings for final review

**Review output format:**
```
## Multi-Perspective Review Summary

### Code Quality Review
[code-reviewer feedback]

### Architecture Review
[architect-reviewer feedback]

### Security Review
[security-auditor feedback]

### Performance Review
[performance-engineer feedback if applicable]

### Priority Issues
#### Critical
- [issue]: [recommendation]

#### Should Fix
- [issue]: [recommendation]

#### Nice to Have
- [suggestion]: [benefit]
```

## Key Principles

1. **Structured Parallelism**: Where possible, fan out agents in parallel (analyze phase, review phase)
2. **Context Building**: Each phase sets up the next phase with progressively refined context
3. **Synthesis**: Synthesize multi-perspective feedback before presenting to user
4. **Determinism**: Make decisions based on analysis, not speculation
5. **Documentation**: Record findings at each phase so user understands the reasoning

## Hints for Success

- **Domain-match agents**: Pick agents whose specialties match the problem domain
- **Specific briefs**: Give agents clear, bounded tasks with specific areas to examine
- **Request format**: Use `@agent-<name>` to explicitly invoke agents
- **Collect thoroughly**: Before moving to next phase, make sure you have all the analysis/review
- **Validate quality**: Run `make validate` and full test suite before wrapping up
- **Clear commit messages**: Include phase and what was done in each commit

## Problem Statement

$ARGUMENTS
