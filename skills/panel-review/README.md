# Panel Review Skill - Structured Code Review

A practical Claude Code skill for getting structured code reviews from multiple specialized reviewers in a single coordinated workflow. Get code quality, architecture, and security perspectives on your changes.

## Quick Start

```bash
/panel-review
```

Invoked without arguments, panel-review analyzes recent changes (staged or modified files) and collects feedback from 2-3 reviewers based on the scope of changes.

To review specific changes, provide context:
```bash
/panel-review Review the authentication middleware addition in api/auth.py
```

## What Panel Review Does

Panel review orchestrates multiple specialist reviewers in parallel to provide comprehensive feedback on your code:

1. **Fast track** for trivial changes (version bumps, documentation, formatting) - brief acknowledgment
2. **Standard panel** for typical changes (features, refactoring) - 2-3 reviewers providing focused perspectives
3. **Synthesis** - combines reviewer feedback into a structured summary with verdict

## When to Use

**Use `/panel-review` for:**
- Feature additions and bug fixes
- Code quality and architecture feedback
- Getting multiple perspectives before merge
- Changes you want second opinions on
- Learning feedback (what could be better?)

**Use direct agent invocation for:**
- Trivial changes (version bumps, comments)
- Changes you've already vetted thoroughly
- Simple bug fixes with clear solutions

**Use `/swarm` instead for:**
- Complex multi-phase problems
- High-risk architectural changes
- Changes spanning multiple services
- When you need analysis + implementation + testing

## How It Works

Panel review runs in 2 phases:

### Phase 1: Parallel Review
2-3 specialist reviewers examine your changes independently:
- **Code Reviewer** - code quality, style, maintainability
- **Architect Reviewer** (for non-trivial changes) - design patterns, architecture
- **Security Auditor** (for sensitive changes) - security implications, vulnerabilities

### Phase 2: Synthesis
Combines feedback into:
- Executive summary of findings
- Strengths in the implementation
- Issues to address (organized by severity)
- Clear verdict: approved, approved-with-comments, or needs-work

## Output Format

Simple, scannable output:

```
PANEL REVIEW SUMMARY
====================

Executive Summary: [1-2 sentence overview of the changes and overall assessment]

Strengths:
- [Strength 1]
- [Strength 2]

Issues:
- [Critical/Major/Minor] [Issue description]
- [Critical/Major/Minor] [Issue description]

Verdict: [APPROVED / APPROVED_WITH_COMMENTS / NEEDS_WORK]
```

## See Also

See `EXAMPLES.md` for 2 complete examples:
1. Trivial change (version bump)
2. Feature addition (authentication middleware)

## Best Practices

1. **Stage your changes** - Use `git add` to prepare what you want reviewed
2. **Provide context** - Brief description helps reviewers understand intent
3. **Review early** - Get feedback before you've invested heavily
4. **Address feedback** - Re-run panel-review after changes
5. **Know your change scope** - Trivial changes get faster review

## Comparison with Other Skills

| Scenario | Skill |
|----------|-------|
| Quick review before merge | `/panel-review` |
| Single expert opinion | `@agent-code-reviewer` |
| Problem requires analysis + fix + testing | `/swarm` |
| You just need opinions, no action | `/panel-review` |

## References

- For multi-phase complex problems: See `../swarm/README.md`
- Claude Code Skills: https://code.claude.com/docs/en/skills.md
