# VoltAgent Development Tools

Claude CLI installer with 6 specialized plugins and a multi-agent orchestration skill for complex problem-solving.

**Quick start:** `bash install.sh --yes`

## What Gets Installed

| Component                 | What It Is                                                        |
|---------------------------|-------------------------------------------------------------------|
| **VoltAgent Marketplace** | Access to 6 specialized plugin collections                        |
| **6 Plugins**             | Backend dev, infrastructure, languages, QA/security, and more     |
| **Swarm Skill**           | Multi-agent orchestration for complex problems (`/swarm` command) |
| **Panel Review Skill**     | Multi-perspective code review using specialized agents (`/panel-review` command) |

## Prerequisites

- **Claude CLI** v1.0+ ([download](https://claude.ai/download))
- **Bash** 4.0+
- **Git**
- **macOS, Linux, or WSL**

Verify: `claude --version && bash --version && git --version`

## Installation

### Quick Install
```bash
bash install.sh --yes
```

### Installation Options
```bash
bash install.sh              # Interactive
bash install.sh --yes        # Non-interactive
bash install.sh --dry-run    # Preview changes
bash install.sh --verbose    # Detailed output
```

### Verify Installation
```bash
claude plugin list           # Check plugins installed
ls ~/.claude/skills/         # Check skills installed
/swarm "test problem"        # Test swarm skill
```

## Usage

### Using the Swarm Skill

For complex problems requiring multiple expert perspectives:

```
/swarm Optimize N+1 queries in user account creation flow
```

The swarm runs a 6-phase workflow:
1. **ANALYZE** - Multiple agents analyze from different angles
2. **PLAN** - Synthesize findings into action plan
3. **EXECUTE** - Implement with specialist agents
4. **VALIDATE** - Test from multiple perspectives
5. **CHANGELOG** - Update project documentation
6. **REVIEW** - Multi-perspective code review

Use `/swarm` when you need:
- Multiple expert perspectives
- Complex changes requiring thorough review
- High-risk implementations
- Large refactoring projects
- Performance or security-critical work

### Using Individual Agents

For simpler problems, invoke specific agents:

```
@agent-voltagent-core-dev:backend-developer
Implement the database connection pool refactoring
```

**Key agents by domain:**
- **Backend:** `backend-developer`, `fullstack-developer`
- **Languages:** `python-pro`, `typescript-pro`, `fastapi-developer`, `sql-pro`
- **QA/Security:** `code-reviewer`, `test-automator`, `security-auditor`, `debugger`, `performance-engineer`
- **Development:** `refactoring-specialist`

For detailed agent profiles, see [Agent Selection Guide](./skills/swarm/AGENT_SELECTION.md).

## Troubleshooting

### Claude CLI not found
Install from https://claude.ai/download and add to your PATH.

### Skills not loading
1. Restart Claude Code
2. Verify: `ls ~/.claude/skills/swarm/`
3. Reinstall: `bash install.sh --yes`

### Plugin installation fails
1. Check network connection
2. Update marketplace: `claude plugin marketplace update`
3. Run verbose: `bash install.sh --verbose`

### Permission denied errors
Check write access: `touch ~/.claude/test_file && rm ~/.claude/test_file`

### Dry-run doesn't install
That's expected! Dry-run previews changes. Remove `--dry-run` to actually install.

### Already installed warnings
Expected! The installer is idempotent and safe to run multiple times.

For more troubleshooting, see [Troubleshooting Guide](./skills/swarm/README.md#troubleshooting).

## Documentation

- [Swarm Skill Guide](./skills/swarm/SKILL.md) - Complete workflow documentation
- [Agent Selection](./skills/swarm/AGENT_SELECTION.md) - Agent profiles and recommendations
- [Quick Reference](./skills/swarm/QUICK_REFERENCE.md) - Checklists and commands
- [Examples](./skills/swarm/EXAMPLES.md) - Worked examples with agent invocations
- [Skill README](./skills/swarm/README.md) - Skill overview and details

## Uninstall

```bash
# Remove plugins
claude plugin remove voltagent-core-dev
claude plugin remove voltagent-dev-exp
claude plugin remove voltagent-infra
claude plugin remove voltagent-lang
claude plugin remove voltagent-meta
claude plugin remove voltagent-qa-sec

# Remove marketplace
claude plugin marketplace remove VoltAgent/awesome-claude-code-subagents

# Remove skills
rm -rf ~/.claude/skills/swarm/
```

Backups are saved in `~/.claude/backups/` if you need to restore.

## Contributing

To add new skills:

1. Create a skill directory in `./skills/`
2. Add `SKILL.md` with proper YAML frontmatter
3. Include documentation and examples
4. Test with: `bash install.sh --dry-run`
5. Commit with clear messages

For skill format details, see [Claude Code skill documentation](https://code.claude.com/docs/en/skills.md).

## Project Structure

```
dev-tools/
├── install.sh              # Installer script
├── README.md               # This file
├── skills/
│   ├── swarm/              # Swarm orchestration skill
│   │   ├── SKILL.md        # Main workflow definition
│   │   ├── AGENT_SELECTION.md
│   │   ├── QUICK_REFERENCE.md
│   │   ├── EXAMPLES.md
│   │   └── README.md
│   └── panel-review/       # Multi-perspective code review skill
│       └── SKILL.md        # Workflow definition
└── .claude/settings.local.json
```

## License

Provided as-is for use with Claude CLI.
