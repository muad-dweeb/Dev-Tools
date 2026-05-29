# Swarm Skill - Multi-Agent Orchestration Workflow

A production-ready Claude Code skill for orchestrating multiple specialized sub-agents through a comprehensive 6-phase workflow to solve complex problems from multiple expert perspectives.

## Quick Start

```bash
/swarm [problem description]
```

Example:
```
/swarm Database queries in account creation are slow due to N+1 problem. Need to optimize.
```

## The 6 Phases

1. **ANALYZE** - Fan out 2-4 agents to analyze from different perspectives
2. **PLAN** - Synthesize into a consolidated action plan
3. **EXECUTE** - Implement using specialist agents
4. **VALIDATE & TEST** - Test from multiple angles
5. **CHANGELOG** - Update CHANGELOG.md
6. **REVIEW** - Fan out reviewers for code quality, architecture, security

## Key Features

- **Intelligent agent selection** by problem type and domain
- **Structured parallelism** in analyze and review phases
- **Multi-perspective synthesis** of findings
- **Git integration** with logical commits and clear history
- **Quality assurance** - validates code, runs tests
- **High-effort reasoning** for complex problems

## Files

- `SKILL.md` - Main workflow instructions
- `AGENT_SELECTION.md` - Agent selection guide by problem type
- `QUICK_REFERENCE.md` - Checklists and command reference
- `EXAMPLES.md` - 3 worked examples (database, security, refactoring)
- `README.md` - This file

## When to Use

**Use `/swarm` for:**
- Complex problems with many moving parts
- Need multiple expert perspectives
- High-risk changes requiring thorough review
- Performance-critical or security-sensitive work
- Large refactoring or architecture changes

**Use direct agent invocation for:**
- Simple, bounded changes
- Familiar problems with clear solutions
- Quick bug fixes
- Small feature additions

## Agent Selection

| Problem Type | Analysis | Implementation | Testing | Review |
|--------------|----------|-----------------|---------|--------|
| **Backend API** | backend-developer, python-pro | backend-developer | test-automator, debugger | code-reviewer, architect |
| **Database** | sql-pro, database-admin | sql-pro | test-automator, qa-expert | sql-pro, code-reviewer |
| **Security** | security-auditor, architect | python-pro + security | penetration-tester | security-auditor, code-reviewer |
| **Refactor** | architect, refactoring-specialist | refactoring-specialist | test-automator, qa-expert | refactoring-specialist, code-reviewer |
| **Performance** | perf-engineer, sql-pro | perf-engineer | perf-engineer, test-automator | perf-engineer, code-reviewer |

See `AGENT_SELECTION.md` for complete details.

## Best Practices

1. **Domain-match your agents** - Pick agents whose specialties align
2. **Give explicit, bounded tasks** - Clear scope prevents wasted analysis
3. **Use @agent prefix** - Guarantees correct agent runs
4. **Collect thoroughly** - Get complete information before next phase
5. **Validate early** - Run `make validate` before testing phase
6. **Commit strategically** - One logical commit per phase
7. **Prioritize issues** - Distinguish critical from nice-to-have

## Workflow Diagram

```
ANALYZE (Fan out 2-4 agents)
    ↓
[Collect analysis]
    ↓
PLAN (Synthesize findings)
    ↓
[Review & approve plan]
    ↓
EXECUTE (Implement)
    ↓
[Run make validate]
    ↓
VALIDATE & TEST (Multi-angle)
    ↓
CHANGELOG (Update docs)
    ↓
REVIEW (Fan out reviewers)
    ↓
[Prioritize findings]
    ↓
DONE - Ready to merge
```

## Examples

See `EXAMPLES.md` for 3 complete worked examples:
1. Database query optimization (N+1 problem)
2. Security vulnerability fix
3. Large refactoring project

## Troubleshooting

**Skill not loading?**
- Restart Claude Code session
- Verify `ls ~/.claude/skills/swarm/`
- Check SKILL.md frontmatter syntax

**Agent not responding?**
- Verify agent name with `@agent-` prefix
- Check agent is available
- Some agents require marketplace plugins

**Too much context?**
- Review agents run in parallel (not extra context)
- Reduce agents per phase if needed
- Use built-in Explore agent for large codebases (cheaper)

## Installation

Already installed at `~/.claude/skills/swarm/`

Available in all Claude Code sessions immediately.

To share with teammates: Copy `~/.claude/skills/swarm/` to `.claude/skills/swarm/` in your project directory and commit to git.

## Documentation

- **SKILL.md**: Complete workflow instructions and phase details
- **AGENT_SELECTION.md**: Detailed agent selection guide
- **QUICK_REFERENCE.md**: Checklists, commands, tables
- **EXAMPLES.md**: Complete worked examples with agent invocations

## References

- Claude Code Skills: https://code.claude.com/docs/en/skills.md
- Claude Code Subagents: https://code.claude.com/docs/en/sub-agents.md
