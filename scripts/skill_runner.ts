import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
