# Pre-Release QA Smoke Suite and Production Go-No-Go Signoff (Bộ Smoke Test QA trước phát hành và phê duyệt Go/No-Go)

> **Category / Danh mục:** Testing, Debugging & Quality | **Repository:** `vbc-official/tst-release-qa-smoke-signoff` | **License:** MIT

- **EN:** Executes a disciplined pre-release verification gate covering build artifacts, migrations, critical smoke tests, rollback readiness, and a clear Go/No-Go production signoff.
- **VI:** **Bộ Smoke Test QA trước phát hành và phê duyệt Go/No-Go** - Thực thi cổng kiểm tra kỷ luật trước phát hành gồm build artifact, migration, smoke test trọng yếu, phương án rollback và quyết định Go/No-Go lên production.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Pre-Release QA Smoke Suite and Production Go-No-Go Signoff** (**Bộ Smoke Test QA trước phát hành và phê duyệt Go/No-Go**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Preparing to deploy a release candidate, hotfix, or major feature to production.
- Verifying staging/canary health immediately after deploying and before shifting full traffic.
- Standardizing a repeatable release checklist so critical checks are never skipped under time pressure.

**Sample Prompts (EN / VI):**
- *"Use `tst-release-qa-smoke-signoff` to execute Pre-Release QA Smoke Suite and Production Go-No-Go Signoff for my current project."*
- *"Áp dụng skill `tst-release-qa-smoke-signoff` (Bộ Smoke Test QA trước phát hành và phê duyệt Go/No-Go) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Pre-Release QA Smoke Suite and Production Go-No-Go Signoff."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Verify the exact release artifact/SHA that will run in production, not an unbuilt local working tree.
- Every release must have a tested, fast rollback or feature-flag kill switch before Go-live.
- Run a focused, high-signal smoke suite covering critical revenue/auth/health paths rather than waiting hours on flaky low-priority tests.
- Make an explicit, evidence-backed Go or No-Go decision; any unmitigated P0/P1 failure is an automatic No-Go.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Release Candidate** | Git tag/SHA, container image digest, and changelog/PR list. |
| **Target Environment** | Staging/canary URL and production deployment method (rolling, blue/green, canary). |
| **Migration & Config Diff** | Pending DB migrations, env vars, secrets, and feature flags. |
| **Smoke Suite** | Critical health checks and end-to-end smoke journeys (login, core CRUD, checkout/API). |

**Sample JSON Payload (`input.json`):**
```json
{
  "Release Candidate": "<Git tag/SHA, container image digest, and changel>",
  "Target Environment": "<Staging/canary URL and production deployment met>",
  "Migration & Config Diff": "<Pending DB migrations, env vars, secrets, and fe>",
  "Smoke Suite": "<Critical health checks and end-to-end smoke jour>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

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

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Automatic No-Go Triggers: Failing healthcheck, failing P0 smoke flow, unverified destructive migration, or missing rollback path.
- Artifact Parity Rule: Test and sign off on the exact immutable commit SHA / container digest being promoted.
- Post-Deploy Window: Monitor error rate and p95 latency for at least 15-30 minutes after production rollout.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Signing off based on local dev tests while production env vars or migrations were never tested in staging.
- [!] Deploying a schema migration without verifying how to roll back if the new app code crashes.
- [!] Treating a vague 'looks fine' as signoff instead of recording concrete smoke-test evidence.

### Verification Checklist
- [ ] Verified release SHA, env/secret check, and migration safety check.
- [ ] Green CI and passing staging/canary smoke test evidence.
- [ ] Confirmed rollback plan and active observability dashboards.
- [ ] Written Go / No-Go signoff summary.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/tst-release-qa-smoke-signoff.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\tst-release-qa-smoke-signoff` (Windows) or `~/.gemini/config/plugins/tst-release-qa-smoke-signoff` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/tst-release-qa-smoke-signoff/` into `.agents/skills/tst-release-qa-smoke-signoff` or `.claude/skills/tst-release-qa-smoke-signoff`.

### Repository Layout / Cấu trúc tệp
```text
tst-release-qa-smoke-signoff/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/tst-release-qa-smoke-signoff/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
