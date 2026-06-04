# Agent Selection Guide for Code Review

This guide helps you select the right review panel for different types of changes. Panel-review dynamically recommends reviewers based on your change type, ensuring you get the most relevant perspectives for your code.

## By Change Type

### Feature Additions (General Code)
**Recommended Panel**: Code Reviewer, Architect Reviewer, Security Auditor
- **Primary**: `voltagent-qa-sec:code-reviewer` - Implementation quality and best practices
- **Secondary**: `voltagent-qa-sec:architect-reviewer` - Design patterns and project consistency
- **Tertiary**: `voltagent-qa-sec:security-auditor` - Security implications and data handling

**Focus Areas**: Code clarity, error handling, consistency with existing patterns, potential vulnerabilities

---

### Bug Fixes
**Recommended Panel**: Code Reviewer, Security Auditor, Architect Reviewer
- **Primary**: `voltagent-qa-sec:code-reviewer` - Fix correctness and edge cases
- **Secondary**: `voltagent-qa-sec:security-auditor` - Root cause and security implications
- **Tertiary**: `voltagent-qa-sec:architect-reviewer` - Whether fix aligns with system design

**Focus Areas**: Whether fix is complete, similar issues elsewhere, unintended side effects, test coverage

---

### Refactoring & Code Cleanup
**Recommended Panel**: Refactoring Specialist, Code Reviewer, Architect Reviewer
- **Primary**: `voltagent-dev-exp:refactoring-specialist` - Refactoring quality and safety
- **Secondary**: `voltagent-qa-sec:code-reviewer` - Code clarity after refactoring
- **Tertiary**: `voltagent-qa-sec:architect-reviewer` - Structural improvements

**Focus Areas**: Refactoring safety (no behavior changes), maintainability gains, test coverage preservation

---

### Database & Schema Changes
**Recommended Panel**: SQL Pro, Performance Engineer, Code Reviewer
- **Primary**: `voltagent-lang:sql-pro` - Query correctness and schema design
- **Secondary**: `voltagent-qa-sec:performance-engineer` - Query performance and indexing
- **Tertiary**: `voltagent-qa-sec:code-reviewer` - Migration safety and rollback capability

**Focus Areas**: SQL correctness, data integrity, migration safety, performance implications, backward compatibility

---

### Security-Sensitive Changes
**Recommended Panel**: Security Auditor, Compliance Auditor, Code Reviewer
- **Primary**: `voltagent-qa-sec:security-auditor` - Vulnerability assessment and threat modeling
- **Secondary**: `voltagent-qa-sec:compliance-auditor` - Regulatory and policy compliance
- **Tertiary**: `voltagent-qa-sec:code-reviewer` - Secure coding practices

**Focus Areas**: Authentication/authorization, encryption, data exposure, audit trails, PII handling, compliance requirements

---

### Performance Optimization
**Recommended Panel**: Performance Engineer, Code Reviewer, SQL Pro (if DB-related)
- **Primary**: `voltagent-qa-sec:performance-engineer` - Optimization effectiveness and tradeoffs
- **Secondary**: `voltagent-qa-sec:code-reviewer` - Implementation quality of optimizations
- **Tertiary**: `voltagent-lang:sql-pro` (if database involved) or `voltagent-qa-sec:architect-reviewer` - Impact on system

**Focus Areas**: Measurable improvements, benchmarking approach, caching strategies, query optimization, resource usage

---

### Infrastructure & DevOps
**Recommended Panel**: DevOps Engineer, Security Auditor, Architect Reviewer
- **Primary**: `voltagent-infra:devops-engineer` - Infrastructure correctness and reliability
- **Secondary**: `voltagent-qa-sec:security-auditor` - Infrastructure security posture
- **Tertiary**: `voltagent-qa-sec:architect-reviewer` - Alignment with system architecture

**Focus Areas**: Deployment safety, disaster recovery, monitoring, secrets management, access control, scalability

---

### API Design Changes
**Recommended Panel**: API Designer, Architect Reviewer, Code Reviewer
- **Primary**: `voltagent-core-dev:api-designer` - API contract and usability
- **Secondary**: `voltagent-qa-sec:architect-reviewer` - System design implications
- **Tertiary**: `voltagent-qa-sec:code-reviewer` - Implementation consistency

**Focus Areas**: API versioning, backward compatibility, error responses, documentation, naming conventions, rate limiting

---

### Documentation Changes
**Recommended Panel**: Code Reviewer, Architect Reviewer
- **Primary**: `voltagent-qa-sec:code-reviewer` - Clarity and accuracy
- **Secondary**: `voltagent-qa-sec:architect-reviewer` - Consistency with documentation patterns
- **Optional**: Skip tertiary for pure documentation

**Focus Areas**: Accuracy, clarity, completeness, consistency, examples correctness

---

## Reviewer Specialty Reference

| Agent | Specialty | Code Review Focus |
|-------|-----------|-------------------|
| `code-reviewer` | Code quality, readability, best practices | General code standards, patterns, error handling |
| `architect-reviewer` | System design, patterns, consistency | Project structure, architectural alignment, naming |
| `security-auditor` | Vulnerability assessment, threat modeling | Security gaps, data handling, authentication/authz |
| `performance-engineer` | Performance optimization, benchmarking | Efficiency, scalability, resource usage, caching |
| `refactoring-specialist` | Code cleanup, refactoring safety | Behavior preservation, maintainability gains |
| `compliance-auditor` | Regulatory, policy, audit requirements | Compliance gaps, audit trails, policy adherence |
| `sql-pro` | SQL, database design, query optimization | Query correctness, indexing, schema design |
| `api-designer` | API contracts, usability, versioning | API consistency, backward compatibility, UX |
| `devops-engineer` | Infrastructure, deployment, monitoring | Deployment safety, reliability, monitoring |

---

## Panel Size Guidance

### Use 3 Reviewers (Standard)
- **Feature additions**: Multiple perspectives needed
- **Security changes**: Critical domain needing thorough review
- **Database changes**: Risk requires specialized expertise
- **API changes**: High visibility, multiple stakeholders affected
- **Infrastructure changes**: Operational risk requires thorough review
- **Significant refactoring**: Complex changes affecting many areas

### Use 2 Reviewers (Focused)
- **Simple bug fixes**: Clear scope, low risk
- **Documentation updates**: Clarity + consistency check sufficient
- **Minor performance tweaks**: Engineer + general reviewer
- **Style or formatting cleanup**: Quick secondary validation
- **Targeted refactoring**: Well-scoped, low-risk improvements

### Use 1 Reviewer (Fast Track)
- **Trivial changes** (as defined in SKILL.md):
  - Single-file typo fixes (< 5 lines changed)
  - Version bumps only (package.json, requirements.txt, etc.)
  - Whitespace or formatting only
  - Auto-generated code (lockfiles, migrations)

---

## Customizing Your Review Panel

### Override the Default Panel

If you need specific reviewers for your change, customize the panel:

**Example 1: You want a performance expert on your database migration**
```
/panel-review --reviewers sql-pro,performance-engineer,code-reviewer
```

**Example 2: Security-focused review for an auth change**
```
/panel-review --reviewers security-auditor,compliance-auditor,code-reviewer
```

**Example 3: Quick two-reviewer check for a small fix**
```
/panel-review --reviewers code-reviewer,architect-reviewer
```

### Agent Invocation Reference

When panel-review selects reviewers, it invokes them with:

```
@agent-voltagent-qa-sec:code-reviewer [review prompt]
```

For marketplace agents (from the swarm network):
```
@agent-voltagent-core-dev:api-designer [review prompt]
@agent-voltagent-infra:devops-engineer [review prompt]
```

Full agent names use the format: `voltagent-{team}:{specialty}`

---

## Change Type Detection

Panel-review automatically detects your change type by analyzing:

1. **File types changed**
   - `*.sql`, migrations, schema files → Database/SQL reviewer
   - `infrastructure/`, Terraform, Docker → DevOps reviewer
   - `api/`, `routes/`, `endpoints/` → API Designer
   - `docs/`, `*.md` → Documentation-focused panel

2. **Commit messages and PR description**
   - Keywords: "security", "vulnerability" → Security-focused
   - Keywords: "performance", "optimize" → Performance Engineer
   - Keywords: "refactor", "cleanup" → Refactoring Specialist
   - Keywords: "API", "contract", "schema" → Specialized reviewers

3. **Risk assessment**
   - Database/security changes → 3 reviewers (high risk)
   - Documentation only → 2 reviewers (low risk)
   - Trivial changes → 1 reviewer or skip

---

## Tips for Better Reviews

1. **Be specific about change type**: Mention "database migration" or "security fix" in your description
2. **Provide context**: Link to relevant tickets, design docs, or architecture decisions
3. **Request specific focus**: If you want particular attention on performance, say so
4. **Use smaller panels for speed**: 1-2 reviewers for simple changes, reserve 3 for complex ones
5. **Chain reviews when needed**: Start with 2 reviewers, then add specialized reviewer based on feedback

---

## See Also

- `SKILL.md` - Full panel-review skill documentation
- `EXAMPLES.md` - Example review workflows
- `../swarm/AGENT_SELECTION.md` - Selection guide for implementation workflows
