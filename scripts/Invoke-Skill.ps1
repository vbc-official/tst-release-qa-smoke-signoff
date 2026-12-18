<#
.SYNOPSIS
PowerShell runner for standalone skill repository tst-release-qa-smoke-signoff.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/tst-release-qa-smoke-signoff'
)

$ErrorActionPreference = 'Stop'
$SkillId = '125'
$SkillSlug = 'tst-release-qa-smoke-signoff'
$RepoUrl = 'https://github.com/vbc-official/tst-release-qa-smoke-signoff.git'

$RequiredInputs = @(
    @{ Field = 'Release Candidate'; Detail = 'Git tag/SHA, container image digest, and changelog/PR list.' },
    @{ Field = 'Target Environment'; Detail = 'Staging/canary URL and production deployment method (rolling, blue/green, canary).' },
    @{ Field = 'Migration & Config Diff'; Detail = 'Pending DB migrations, env vars, secrets, and feature flags.' },
    @{ Field = 'Smoke Suite'; Detail = 'Critical health checks and end-to-end smoke journeys (login, core CRUD, checkout/API).' }
)
$Checklist = @(
    'Verified release SHA, env/secret check, and migration safety check.',
    'Green CI and passing staging/canary smoke test evidence.',
    'Confirmed rollback plan and active observability dashboards.',
    'Written Go / No-Go signoff summary.'
)

$WorkflowSteps = @(
    @{ Step = 'Audit Release Scope, Migrations, and Env Config'; Actions = @('Review included commits/PRs, verify required env vars/secrets exist in production, and confirm DB migrations are backward-compatible.', 'Confirm the rollback procedure (previous image tag, feature flag toggle, or down-migration safety) is ready.') },
    @{ Step = 'Verify Clean Build, Typecheck, and CI Gate'; Actions = @('Confirm all required CI checks (unit, integration, lint, security scan, build) are green on the exact release SHA.', 'Verify zero uncommitted hotfixes or unmerged dependency changes.') },
    @{ Step = 'Execute Staging / Canary Smoke Suite'; Actions = @('Run automated smoke tests against the deployed staging/canary build: `/health` / readiness probe, auth login, core read/write flow, and critical integrations.', 'Check browser console, network 5xx count, and server error logs during the smoke run.') },
    @{ Step = 'Check Observability and Alert Readiness'; Actions = @('Confirm error-tracking, latency dashboards, and paging alerts are active and receiving telemetry from the release candidate.', 'Verify baseline error rate and p95 latency show no regression.') },
    @{ Step = 'Issue Explicit Go / No-Go Signoff'; Actions = @('Summarize passed/failed checks, known accepted risks, and rollback trigger thresholds.', 'Issue `GO` only if all P0/P1 gates pass; otherwise issue `NO-GO` with exact blocking items.') }
)
$Rules = @(
    'Automatic No-Go Triggers: Failing healthcheck, failing P0 smoke flow, unverified destructive migration, or missing rollback path.',
    'Artifact Parity Rule: Test and sign off on the exact immutable commit SHA / container digest being promoted.',
    'Post-Deploy Window: Monitor error rate and p95 latency for at least 15-30 minutes after production rollout.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Pre-Release QA Smoke Suite and Production Go-No-Go Signoff'
            Category = 'Testing, Debugging & Quality'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
