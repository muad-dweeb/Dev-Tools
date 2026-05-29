# Swarm Workflow Examples

These examples show how to use `/swarm` for different types of problems.

## Example 1: Database Query Optimization

**Problem**: "Slow account creation endpoint due to N+1 queries in the account provisioning flow"

### Phase 1: ANALYZE
Fan out 3 agents in parallel:

```
@agent-voltagent-lang:sql-pro
Analyze the current database queries in the account creation flow. 
Find N+1 queries, missing indexes, and poorly optimized queries. 
Show the current queries and their performance impact.

@agent-voltagent-qa-sec:performance-engineer
Profile the account creation endpoint. Identify bottlenecks. 
Show which operations take the longest and where time is spent.

@agent-voltagent-core-dev:backend-developer
Review the account creation logic and how it interacts with the database. 
Find areas where query efficiency can be improved. Look for caching opportunities.
```

### Phase 2: PLAN
Synthesize findings into plan:
- Replace N+1 queries with batch/join queries
- Add missing indexes
- Implement query result caching where appropriate
- Test approach: benchmark before/after, ensure no regressions

### Phase 3: EXECUTE
```
@agent-voltagent-lang:sql-pro
Implement the query optimizations identified in the plan. 
Update the database queries to use joins and batch operations. 
Add any necessary indexes.
```

### Phase 4: VALIDATE & TEST
```
@agent-voltagent-qa-sec:test-automator
Run the full test suite. Verify no regressions in existing functionality.
Report any test failures.

@agent-voltagent-qa-sec:performance-engineer
Run performance benchmarks. Measure improvement from optimization. 
Verify the endpoint is now faster.
```

### Phase 5: CHANGELOG
Add to CHANGELOG.md:
```
### Improved
- Optimized account creation endpoint performance by 60% through query batching and indexing
```

### Phase 6: REVIEW
```
@agent-voltagent-lang:sql-pro
Review the SQL changes for correctness, efficiency, and maintainability.

@agent-voltagent-qa-sec:performance-engineer
Verify performance improvements are sustained and measurement methodology is sound.

@agent-voltagent-qa-sec:code-reviewer
Review the Python/API changes for code quality and best practices.
```

---

## Example 2: Security Vulnerability Fix

**Problem**: "API endpoints missing authentication checks on sensitive operations"

### Phase 1: ANALYZE
```
@agent-voltagent-qa-sec:security-auditor
Audit all API endpoints for authentication/authorization gaps. 
Identify which operations should require which permission levels.
Map current implementations to expected security model.

@agent-voltagent-core-dev:api-designer
Review the API security architecture. 
Are authentication checks applied consistently?
What's the security model for different operations?

@agent-voltagent-qa-sec:penetration-tester
Test the API for common vulnerabilities related to authentication. 
Try accessing sensitive endpoints without valid credentials.
```

### Phase 2: PLAN
Synthesize into security fix plan:
- Add authentication decorators to unprotected endpoints
- Ensure authorization checks reflect security model
- Add audit logging for sensitive operations
- Test approach: security test suite verification

### Phase 3: EXECUTE
```
@agent-voltagent-core-dev:backend-developer
Implement authentication and authorization fixes to API endpoints.
Add security decorators and checks. Add audit logging.
Reference the security model from the plan.
```

### Phase 4: VALIDATE & TEST
```
@agent-voltagent-qa-sec:test-automator
Write security tests verifying:
- Unauthenticated requests are rejected
- Unauthorized users can't access protected operations
- Authenticated users can access appropriate operations

@agent-voltagent-qa-sec:penetration-tester
Re-test the fixed endpoints. Verify vulnerabilities are closed.
```

### Phase 5: CHANGELOG
```
### Security
- Fixed authentication gaps in account management endpoints
- Added authorization checks for sensitive operations
```

### Phase 6: REVIEW
```
@agent-voltagent-qa-sec:security-auditor
Review security fixes for completeness and correctness.

@agent-voltagent-qa-sec:code-reviewer
Review code quality and maintainability of fixes.

@agent-voltagent-qa-sec:compliance-auditor
Verify fixes meet security compliance requirements.
```

---

## Example 3: Large Refactoring

**Problem**: "Extract shared logging handler code into reusable circuit breaker pattern to reduce duplication"

### Phase 1: ANALYZE
```
@agent-voltagent-qa-sec:architect-reviewer
Analyze current logging handler architecture. Identify duplication.
Propose a clean abstraction using circuit breaker pattern.

@agent-voltagent-dev-exp:refactoring-specialist
Review logging handler code for refactoring opportunities.
Find duplicated patterns and areas for extraction.

@agent-voltagent-core-dev:backend-developer
Understand how logging is currently used across the codebase.
Identify integration points and constraints.
```

### Phase 2: PLAN
Create comprehensive refactoring plan:
- Extract circuit breaker pattern into utility module
- Update all handlers to use new pattern
- Preserve all existing behavior
- Phase implementation: 1) Create pattern, 2) Migrate handlers, 3) Test, 4) Cleanup
- Test approach: run full test suite, verify behavior unchanged

### Phase 3: EXECUTE
```
@agent-voltagent-dev-exp:refactoring-specialist
Execute the refactoring plan. Create the circuit breaker pattern.
Migrate all handlers to use it. Ensure backward compatibility.
```

### Phase 4: VALIDATE & TEST
```
@agent-voltagent-qa-sec:test-automator
Run full test suite. Ensure all logging behavior is preserved.
Check for any regressions.

@agent-voltagent-qa-sec:qa-expert
Verify test coverage hasn't decreased. All code paths still exercised.
```

### Phase 5: CHANGELOG
```
### Changed
- Refactored logging handler to use circuit breaker pattern (internal change)
- Improved logging handler reliability during service disruptions
```

### Phase 6: REVIEW
```
@agent-voltagent-dev-exp:refactoring-specialist
Review refactoring for code cleanliness and pattern correctness.

@agent-voltagent-qa-sec:code-reviewer
Review for maintainability, readability, best practices.

@agent-voltagent-qa-sec:architect-reviewer
Review architecture of new pattern. Ensure it's extensible and clean.
```

---

## Common Patterns

### Data-Heavy Analysis
If your problem involves complex data analysis:
1. Analysis: sql-pro, data-scientist, architect-reviewer
2. Implementation: sql-pro, python-pro
3. Testing: test-automator, qa-expert
4. Review: sql-pro, performance-engineer

### Multi-Service Changes
If your changes span multiple services:
1. Analysis: architect-reviewer, backend-developer
2. Implementation: fullstack-developer, backend-developer
3. Testing: test-automator, qa-expert
4. Review: architect-reviewer, code-reviewer, security-auditor

### Infrastructure Changes
If your changes involve infrastructure:
1. Analysis: cloud-architect, devops-engineer
2. Implementation: terraform-engineer, deployment-engineer
3. Testing: qa-expert, devops-engineer
4. Review: cloud-architect, security-auditor
