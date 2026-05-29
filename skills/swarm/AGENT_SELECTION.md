# Agent Selection Guide

This guide helps you choose the right agents for different problem types and phases.

## By Problem Domain

### Backend API Changes
**Analysis**: `voltagent-core-dev:backend-developer`, `voltagent-lang:python-pro` or language-specific agent
**Implementation**: Same as analysis, or `voltagent-core-dev:fullstack-developer` for complex changes
**Testing**: `voltagent-qa-sec:test-automator`, `voltagent-qa-sec:debugger`
**Review**: `voltagent-qa-sec:code-reviewer`, `voltagent-core-dev:api-designer`, `voltagent-qa-sec:architect-reviewer`

### Database/Query Changes
**Analysis**: `voltagent-lang:sql-pro`, `voltagent-infra:database-administrator`
**Implementation**: `voltagent-lang:sql-pro`, `voltagent-qa-sec:performance-engineer`
**Testing**: `voltagent-qa-sec:test-automator`, `voltagent-qa-sec:qa-expert`
**Review**: `voltagent-lang:sql-pro`, `voltagent-qa-sec:performance-engineer`, `voltagent-qa-sec:code-reviewer`

### Infrastructure/DevOps
**Analysis**: `voltagent-infra:devops-engineer`, `voltagent-infra:cloud-architect`
**Implementation**: `voltagent-infra:deployment-engineer`, `voltagent-infra:terraform-engineer`
**Testing**: `voltagent-qa-sec:qa-expert`, `voltagent-infra:devops-engineer`
**Review**: `voltagent-infra:cloud-architect`, `voltagent-qa-sec:security-auditor`, `voltagent-qa-sec:architect-reviewer`

### Security/Compliance
**Analysis**: `voltagent-qa-sec:security-auditor`, `voltagent-qa-sec:architect-reviewer`
**Implementation**: `voltagent-lang:python-pro` or language-specific, `voltagent-qa-sec:security-auditor`
**Testing**: `voltagent-qa-sec:penetration-tester`, `voltagent-qa-sec:test-automator`
**Review**: `voltagent-qa-sec:security-auditor`, `voltagent-qa-sec:code-reviewer`, `voltagent-qa-sec:compliance-auditor`

### Large Refactoring
**Analysis**: `voltagent-qa-sec:architect-reviewer`, `voltagent-dev-exp:refactoring-specialist`
**Implementation**: `voltagent-dev-exp:refactoring-specialist`, language-specific agent
**Testing**: `voltagent-qa-sec:test-automator`, `voltagent-qa-sec:qa-expert`
**Review**: `voltagent-dev-exp:refactoring-specialist`, `voltagent-qa-sec:code-reviewer`, `voltagent-qa-sec:architect-reviewer`

### Performance Optimization
**Analysis**: `voltagent-qa-sec:performance-engineer`, `voltagent-lang:sql-pro` (if DB-related)
**Implementation**: Language-specific agent, `voltagent-qa-sec:performance-engineer`
**Testing**: `voltagent-qa-sec:performance-engineer`, `voltagent-qa-sec:test-automator`
**Review**: `voltagent-qa-sec:performance-engineer`, `voltagent-qa-sec:code-reviewer`

## Agent Specialty Summary

| Agent | Specialty | Best For |
|-------|-----------|----------|
| `backend-developer` | APIs, microservices, server logic | Complex backend changes |
| `python-pro` | Python-specific code | Python implementations |
| `fastapi-developer` | FastAPI applications | FastAPI-specific work |
| `sql-pro` | SQL, databases, queries | Database changes |
| `code-reviewer` | Code quality, best practices | Code review phase |
| `architect-reviewer` | System design, architecture | Design review phase |
| `security-auditor` | Security implications | Security review phase |
| `performance-engineer` | Performance optimization | Performance analysis |
| `refactoring-specialist` | Code cleanup, refactoring | Large refactors |
| `test-automator` | Test implementation | Building test suites |
| `qa-expert` | Test strategy, coverage | Test planning |
| `debugger` | Fixing bugs, root cause analysis | Validation/fixing phase |
| `devops-engineer` | Infrastructure, CI/CD | DevOps changes |
| `cloud-architect` | Cloud architecture | Infrastructure design |

## Agent Invocation Syntax

To invoke an agent explicitly in your swarm workflow:

```
@agent-voltagent-core-dev:backend-developer [task]
```

For built-in agents from the base Claude Code:
```
@agent-code-reviewer [task]
```

Key: Use `@agent-` prefix, then the agent name. For marketplace agents, use the full scoped name like `voltagent-core-dev:backend-developer`.

## Parallel vs Sequential

### Parallel Agents (Fan Out)
Use multiple agents in parallel for:
- **Analysis phase**: Different agents examine different aspects independently
- **Review phase**: Different reviewers evaluate different properties simultaneously

Request: "Use these agents in parallel..." or "I'll need analysis from [agent1], [agent2], and [agent3]"

### Sequential Agents (Chain)
Use sequential execution for:
- **Implementation**: Each phase depends on previous phase completion
- **Validation**: Each test depends on previous phase working

Request: "First use [agent1] to..., then use [agent2] to..."
