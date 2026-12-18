#!/usr/bin/env python3
"""Python runner and input validator for tst-release-qa-smoke-signoff."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "125",
  "slug": "tst-release-qa-smoke-signoff",
  "title": "Pre-Release QA Smoke Suite and Production Go-No-Go Signoff",
  "description": "Executes a disciplined pre-release verification gate covering build artifacts, migrations, critical smoke tests, rollback readiness, and a clear Go/No-Go production signoff.",
  "category": "Testing, Debugging & Quality",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Release Candidate",
      "detail": "Git tag/SHA, container image digest, and changelog/PR list."
    },
    {
      "field": "Target Environment",
      "detail": "Staging/canary URL and production deployment method (rolling, blue/green, canary)."
    },
    {
      "field": "Migration & Config Diff",
      "detail": "Pending DB migrations, env vars, secrets, and feature flags."
    },
    {
      "field": "Smoke Suite",
      "detail": "Critical health checks and end-to-end smoke journeys (login, core CRUD, checkout/API)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Audit Release Scope, Migrations, and Env Config",
      "actions": [
        "Review included commits/PRs, verify required env vars/secrets exist in production, and confirm DB migrations are backward-compatible.",
        "Confirm the rollback procedure (previous image tag, feature flag toggle, or down-migration safety) is ready."
      ]
    },
    {
      "stepTitle": "Verify Clean Build, Typecheck, and CI Gate",
      "actions": [
        "Confirm all required CI checks (unit, integration, lint, security scan, build) are green on the exact release SHA.",
        "Verify zero uncommitted hotfixes or unmerged dependency changes."
      ]
    },
    {
      "stepTitle": "Execute Staging / Canary Smoke Suite",
      "actions": [
        "Run automated smoke tests against the deployed staging/canary build: `/health` / readiness probe, auth login, core read/write flow, and critical integrations.",
        "Check browser console, network 5xx count, and server error logs during the smoke run."
      ]
    },
    {
      "stepTitle": "Check Observability and Alert Readiness",
      "actions": [
        "Confirm error-tracking, latency dashboards, and paging alerts are active and receiving telemetry from the release candidate.",
        "Verify baseline error rate and p95 latency show no regression."
      ]
    },
    {
      "stepTitle": "Issue Explicit Go / No-Go Signoff",
      "actions": [
        "Summarize passed/failed checks, known accepted risks, and rollback trigger thresholds.",
        "Issue `GO` only if all P0/P1 gates pass; otherwise issue `NO-GO` with exact blocking items."
      ]
    }
  ],
  "rules": [
    "Automatic No-Go Triggers: Failing healthcheck, failing P0 smoke flow, unverified destructive migration, or missing rollback path.",
    "Artifact Parity Rule: Test and sign off on the exact immutable commit SHA / container digest being promoted.",
    "Post-Deploy Window: Monitor error rate and p95 latency for at least 15-30 minutes after production rollout."
  ],
  "pitfalls": [
    "Signing off based on local dev tests while production env vars or migrations were never tested in staging.",
    "Deploying a schema migration without verifying how to roll back if the new app code crashes.",
    "Treating a vague 'looks fine' as signoff instead of recording concrete smoke-test evidence."
  ],
  "checklist": [
    "Verified release SHA, env/secret check, and migration safety check.",
    "Green CI and passing staging/canary smoke test evidence.",
    "Confirmed rollback plan and active observability dashboards.",
    "Written Go / No-Go signoff summary."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
