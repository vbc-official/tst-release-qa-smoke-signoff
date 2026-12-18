---
name: tst-release-qa-smoke-signoff
description: >-
  Use when: Preparing to deploy a release candidate, hotfix, or major feature to production. Executes a disciplined pre-release verification gate covering build artifacts, migrations, critical smoke tests, rollback readiness, and a clear Go/No-Go production signoff. Produces: Verified release SHA, env/secret check, and migration safety check. | Kích hoạt khi cần: Bộ Smoke Test QA trước phát hành và phê duyệt Go/No-Go - Thực thi cổng kiểm tra kỷ luật trước phát hành gồm build artifact, migration, smoke test trọng yếu, phương án rollback và quyết định Go/No-Go lên production..
---

# Pre-Release QA Smoke Suite and Production Go-No-Go Signoff (Bộ Smoke Test QA trước phát hành và phê duyệt Go/No-Go)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Testing, Debugging & Quality | **Repository:** `vbc-official/tst-release-qa-smoke-signoff`
> **VI Summary:** Thực thi cổng kiểm tra kỷ luật trước phát hành gồm build artifact, migration, smoke test trọng yếu, phương án rollback và quyết định Go/No-Go lên production.

## 1. When to Use / Khi nào kích hoạt
- Preparing to deploy a release candidate, hotfix, or major feature to production.
- Verifying staging/canary health immediately after deploying and before shifting full traffic.
- Standardizing a repeatable release checklist so critical checks are never skipped under time pressure.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Verify the exact release artifact/SHA that will run in production, not an unbuilt local working tree.
- Every release must have a tested, fast rollback or feature-flag kill switch before Go-live.
- Run a focused, high-signal smoke suite covering critical revenue/auth/health paths rather than waiting hours on flaky low-priority tests.
- Make an explicit, evidence-backed Go or No-Go decision; any unmitigated P0/P1 failure is an automatic No-Go.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Release Candidate** | Git tag/SHA, container image digest, and changelog/PR list. |
| **Target Environment** | Staging/canary URL and production deployment method (rolling, blue/green, canary). |
| **Migration & Config Diff** | Pending DB migrations, env vars, secrets, and feature flags. |
| **Smoke Suite** | Critical health checks and end-to-end smoke journeys (login, core CRUD, checkout/API). |

## 4. Step-by-Step Workflow / Quy trình thực hiện
### Step 1: Audit Release Scope, Migrations, and Env Config
  - Review included commits/PRs, verify required env vars/secrets exist in production, and confirm DB migrations are backward-compatible.
  - Confirm the rollback procedure (previous image tag, feature flag toggle, or down-migration safety) is ready.

### Step 2: Verify Clean Build, Typecheck, and CI Gate
  - Confirm all required CI checks (unit, integration, lint, security scan, build) are green on the exact release SHA.
  - Verify zero uncommitted hotfixes or unmerged dependency changes.

### Step 3: Execute Staging / Canary Smoke Suite
  - Run automated smoke tests against the deployed staging/canary build: `/health` / readiness probe, auth login, core read/write flow, and critical integrations.
  - Check browser console, network 5xx count, and server error logs during the smoke run.

### Step 4: Check Observability and Alert Readiness
  - Confirm error-tracking, latency dashboards, and paging alerts are active and receiving telemetry from the release candidate.
  - Verify baseline error rate and p95 latency show no regression.

### Step 5: Issue Explicit Go / No-Go Signoff
  - Summarize passed/failed checks, known accepted risks, and rollback trigger thresholds.
  - Issue `GO` only if all P0/P1 gates pass; otherwise issue `NO-GO` with exact blocking items.

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Automatic No-Go Triggers: Failing healthcheck, failing P0 smoke flow, unverified destructive migration, or missing rollback path.
- Artifact Parity Rule: Test and sign off on the exact immutable commit SHA / container digest being promoted.
- Post-Deploy Window: Monitor error rate and p95 latency for at least 15-30 minutes after production rollout.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Signing off based on local dev tests while production env vars or migrations were never tested in staging.
- [!] Deploying a schema migration without verifying how to roll back if the new app code crashes.
- [!] Treating a vague 'looks fine' as signoff instead of recording concrete smoke-test evidence.

### Verification Checklist
- [ ] Verified release SHA, env/secret check, and migration safety check.
- [ ] Green CI and passing staging/canary smoke test evidence.
- [ ] Confirmed rollback plan and active observability dashboards.
- [ ] Written Go / No-Go signoff summary.
