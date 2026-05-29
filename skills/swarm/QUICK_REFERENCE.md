# Swarm Workflow Quick Reference

## The 6 Phases at a Glance

```
[Problem] → [ANALYZE] → [PLAN] → [EXECUTE] → [VALIDATE] → [CHANGELOG] → [REVIEW] → [Done]
   ↓         (Fan out)   (1 agent)  (1-2)    (Multi-angle)  (Update MD)   (Fan out)
 Problem    2-4 agents   Synthesize Implement   Test fixes   Commit       3-4 agents
 statement  in parallel  findings   changes     & commit    separately   in parallel
```

## Checkpoint Checklist

### After ANALYZE
- [ ] Got 2-4 agent analyses
- [ ] Each agent examined different aspect
- [ ] Key findings documented
- [ ] Ready to synthesize?

### After PLAN
- [ ] Plan is comprehensive and clear
- [ ] Implementation phases defined
- [ ] Test strategy outlined
- [ ] User approved?

### After EXECUTE
- [ ] Code changes complete per plan
- [ ] `make validate` passes
- [ ] All commits are logical and clear
- [ ] Ready for testing?

### After VALIDATE & TEST
- [ ] All unit tests pass
- [ ] All integration tests pass
- [ ] No lint/type errors
- [ ] No critical bugs found

### After CHANGELOG
- [ ] CHANGELOG.md updated
- [ ] Changes clearly described
- [ ] Commit message is clear
- [ ] Ready for review?

### After REVIEW
- [ ] All multi-perspective reviews collected
- [ ] Issues prioritized (Critical/Should Fix/Nice to Have)
- [ ] Critical issues addressed
- [ ] Ready to merge?

## Common Commands

```bash
# Validate code quality
make validate

# Run all tests
make test

# Run only unit tests (fast)
make test-unit-fast

# Check git status
git status

# See what changed
git diff main...HEAD

# View commits
git log --oneline -10
```

## Agent Invocation Quick Copy

```
@agent-voltagent-core-dev:backend-developer
@agent-voltagent-lang:python-pro
@agent-voltagent-lang:fastapi-developer
@agent-voltagent-qa-sec:code-reviewer
@agent-voltagent-qa-sec:architect-reviewer
@agent-voltagent-qa-sec:security-auditor
@agent-voltagent-qa-sec:test-automator
@agent-voltagent-qa-sec:debugger
@agent-voltagent-dev-exp:refactoring-specialist
```

## Key Tips

1. **Explicit Invocation**: Always use `@agent-<name>` for swarm phases to guarantee the right agent runs
2. **Clear Briefs**: Tell each agent exactly what to examine and what to report back
3. **Wait for Completion**: Collect all results before moving to next phase
4. **Commit Often**: Create commits at logical boundaries (per phase, per file group)
5. **Validate First**: Always run `make validate` before moving to test phase
6. **Review Changes**: Check `git diff main...HEAD` to see full scope before review phase
7. **Prioritize Issues**: Distinguish critical (must fix) from nice-to-have suggestions

## Problem Type → Agent Selection

| Problem Type | Analysis | Implementation | Testing | Review |
|--------------|----------|-----------------|---------|--------|
| **Backend API** | backend-developer, python-pro | backend-developer | test-automator, debugger | code-reviewer, architect-reviewer |
| **Database** | sql-pro, database-admin | sql-pro | test-automator, perf-engineer | sql-pro, code-reviewer |
| **Security** | security-auditor, architect | python-pro + security | penetration-tester | security-auditor, code-reviewer |
| **Refactor** | architect, refactoring-specialist | refactoring-specialist | test-automator, qa-expert | refactoring-specialist, code-reviewer |
| **Performance** | perf-engineer, sql-pro | perf-engineer | perf-engineer, test-automator | perf-engineer, code-reviewer |

## When to Use Swarm vs Single Agent

**Use `/swarm`:**
- Complex problems with many moving parts
- Need multiple expert perspectives
- High-risk changes requiring thorough review
- Performance-critical or security-sensitive work
- Large refactoring or architecture changes

**Use direct agent invocation:**
- Simple, bounded changes
- Familiar problem with clear solution
- Quick bug fixes
- Small feature additions

## Exit Conditions

Stop the swarm workflow when:
- All phases completed
- All tests passing
- All critical review issues addressed
- CHANGELOG updated
- All agents report completion
- User is satisfied with results

Ready to merge when:
- All validation checkpoints met
- All review feedback addressed
- Git history is clean (logical commits)
- All tests passing
- No critical issues remaining
