# Panel Review Examples

These examples show how `/panel-review` handles different types of changes.

## Example 1: Trivial Change - Version Bump

**Change**: Update version in package.json from 1.0.5 to 1.0.6

**Invocation**:
```bash
/panel-review
```

**What happens**: Panel review detects this is a trivial change (single file, version bump pattern). Skip full panel, provide brief acknowledgment.

**Output**:
```
PANEL REVIEW - TRIVIAL CHANGE
=============================

Quick Review: Version bump in package.json (1.0.5 → 1.0.6)

Verdict: APPROVED

No issues identified. This is a straightforward version update.
```

**Key difference**: Trivial changes skip the full panel review process entirely. Panel review recognizes version bumps, documentation-only changes, and formatting fixes, and provides instant approval.

---

## Example 2: Feature Addition - Authentication Middleware

**Change**: Adding authentication middleware to validate API requests

**Files changed**:
- `api/middleware/auth.py` - New middleware implementation
- `api/routes.py` - Integrated middleware into request pipeline
- `tests/test_auth.py` - Tests for new middleware

**Invocation**:
```bash
/panel-review Adds JWT authentication middleware to validate API requests before routing. Checks Bearer tokens and populates request context with user info.
```

**What happens**: Panel review detects this is a feature addition (multiple files, new functionality). Runs full 3-reviewer panel in parallel.

---

### Phase 1: Parallel Review

**Code Reviewer feedback:**
```
Code Quality Review
===================

Strengths:
- Clean separation of concerns, middleware is focused
- Good use of decorators for optional auth
- Error handling covers main cases
- Tests are comprehensive

Issues:
- Minor: Inconsistent error response format in one code path
- Minor: Token validation logic could use docstring
```

**Architect Reviewer feedback:**
```
Architecture Review
===================

Strengths:
- Good middleware pattern choice
- Request context mutation is appropriate here
- Integration point is well-chosen in pipeline

Issues:
- Major: No configuration for token algorithms - should be configurable
- Minor: Consider dependency injection for secret key
```

**Security Auditor feedback:**
```
Security Review
===============

Strengths:
- Proper use of Bearer token pattern
- Token validation is done before route handling

Issues:
- Critical: Secret key is hardcoded in config - must externalize
- Major: No rate limiting on failed auth attempts
- Major: Token expiration not validated
- Minor: Consider adding request ID for audit logging
```

---

### Phase 2: Synthesis

**Output**:
```
PANEL REVIEW SUMMARY
====================

Executive Summary: Authentication middleware implementation is architecturally sound 
and well-tested, but has critical security issues that must be addressed before merge. 
Secret key handling and token validation need immediate fixes.

Strengths:
- Clean middleware pattern with good separation of concerns
- Comprehensive test coverage including error cases
- Appropriate use of decorators for optional authentication
- Well-integrated into existing request pipeline

Issues:
- [Critical] Secret key is hardcoded in configuration - externalize to environment variables
- [Critical] Token expiration is not validated - add expiration check
- [Major] No rate limiting on authentication failures - vulnerable to brute force
- [Major] Token algorithm not configurable - should support multiple algorithms
- [Minor] Inconsistent error response format in one error path
- [Minor] Add docstrings to token validation logic

Verdict: NEEDS_WORK

Next steps: Address critical security issues (secret key, token expiration, rate limiting), 
then re-run panel review.
```

---

## Using Panel Review Results

**When verdict is APPROVED:**
- Ready to merge
- You can proceed to PR

**When verdict is APPROVED_WITH_COMMENTS:**
- Changes are good to merge
- Consider addressing issues in follow-up work or as documented tech debt

**When verdict is NEEDS_WORK:**
- Address critical and major issues before merge
- Run panel review again after changes to confirm fixes
- Minor issues can sometimes be deferred with explicit decision

## Common Scenarios

### Small Bug Fix
- Usually: APPROVED or APPROVED_WITH_COMMENTS
- Time: 2-3 minutes
- Reviewers: Code reviewer (sometimes architect)

### New Feature
- Usually: NEEDS_WORK initially (architecture + security review catches issues)
- After fixes: APPROVED_WITH_COMMENTS
- Time: 5-10 minutes
- Reviewers: All 3 (code, architecture, security)

### Refactoring
- Usually: APPROVED_WITH_COMMENTS (code quality excellent, minor style notes)
- Time: 3-5 minutes
- Reviewers: Code reviewer, architect

### Configuration/Infrastructure
- Usually: APPROVED or NEEDS_WORK depending on scope
- Time: 3-5 minutes
- Reviewers: Code reviewer, architect, maybe security

## Re-running After Changes

After addressing feedback:
```bash
/panel-review Addressed feedback: externalized secret key, added token expiration check, implemented rate limiting
```

Panel review will focus on whether your changes resolved the flagged issues.
