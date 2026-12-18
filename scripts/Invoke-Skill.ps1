<#
.SYNOPSIS
PowerShell runner for standalone skill repository dat-causal-inference-diff-in-diff.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/dat-causal-inference-diff-in-diff'
)

$ErrorActionPreference = 'Stop'
$SkillId = '215'
$SkillSlug = 'dat-causal-inference-diff-in-diff'
$RepoUrl = 'https://github.com/vbc-official/dat-causal-inference-diff-in-diff.git'

$RequiredInputs = @(
    @{ Field = 'Panel Dataset'; Detail = 'Unit-period observations (e.g., city-week) covering both pre and post periods.' },
    @{ Field = 'Treatment Assignment'; Detail = 'Indicator of which units received the intervention and exact launch date.' },
    @{ Field = 'Outcome Metric'; Detail = 'Target KPI (sales, signups, retention) measured consistently across treated and control units.' },
    @{ Field = 'Covariates'; Detail = 'Time-varying controls or unit attributes for matching.' }
)
$Checklist = @(
    'Pre-treatment parallel trends chart and event-study lead test results.',
    'DiD regression table with ATT estimate, clustered standard errors, 95% CI, and p-value.',
    'Placebo test result confirming zero spurious effect in pre-period.',
    'Clear causal interpretation and validity caveats.'
)

$WorkflowSteps = @(
    @{ Step = 'Construct Balanced Panel and Select Control Group'; Actions = @('Ensure treated and control units are observed consistently across pre and post periods.', 'Match or weight control units (e.g., propensity/covariate matching) if raw baseline levels or trends diverge.') },
    @{ Step = 'Test Parallel Trends Assumption'; Actions = @('Plot mean outcome over time for treated vs control groups across at least 6-12 pre-treatment periods.', 'Run an event-study regression with pre-period interaction leads; confirm pre-period differences are statistically indistinguishable from zero.') },
    @{ Step = 'Estimate DiD Treatment Effect'; Actions = @('Fit Two-Way Fixed Effects (unit FE + time FE) or canonical DiD regression: Y_it = alpha_i + lambda_t + delta * (Treat_i * Post_t) + epsilon_it.', 'Compute cluster-robust standard errors clustered by unit (or treatment group).') },
    @{ Step = 'Run Placebo and Sensitivity Checks'; Actions = @('Run an in-time placebo test using a fake launch date inside the pre-period; expect zero effect.', 'Check for spillover/contamination between nearby treated and control regions.') },
    @{ Step = 'Report Causal Effect and Limitations'; Actions = @('Report point estimate (ATT), 95% CI, p-value, and relative % lift over counterfactual.', 'State any remaining threats to validity (concurrent regional shocks or spillovers).') }
)
$Rules = @(
    'Canonical DiD Estimate: delta = (Y_treat_post - Y_treat_pre) - (Y_ctrl_post - Y_ctrl_pre).',
    'Counterfactual Treated Post = Y_treat_pre + (Y_ctrl_post - Y_ctrl_pre).',
    'Cluster standard errors at the assignment unit level (e.g., city/store), not the daily observation level.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Quasi-Experimental Impact Analysis with Difference-in-Differences'
            Category = 'Data Analytics & Spreadsheets'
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
