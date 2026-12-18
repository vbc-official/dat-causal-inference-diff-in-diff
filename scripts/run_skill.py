#!/usr/bin/env python3
"""Python runner and input validator for dat-causal-inference-diff-in-diff."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "215",
  "slug": "dat-causal-inference-diff-in-diff",
  "title": "Quasi-Experimental Impact Analysis with Difference-in-Differences",
  "description": "Evaluates the causal impact of policy, pricing, or marketing launches where randomized A/B testing is impossible, using Difference-in-Differences (DiD), parallel-trends checks, and placebo tests.",
  "category": "Data Analytics & Spreadsheets",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Panel Dataset",
      "detail": "Unit-period observations (e.g., city-week) covering both pre and post periods."
    },
    {
      "field": "Treatment Assignment",
      "detail": "Indicator of which units received the intervention and exact launch date."
    },
    {
      "field": "Outcome Metric",
      "detail": "Target KPI (sales, signups, retention) measured consistently across treated and control units."
    },
    {
      "field": "Covariates",
      "detail": "Time-varying controls or unit attributes for matching."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Construct Balanced Panel and Select Control Group",
      "actions": [
        "Ensure treated and control units are observed consistently across pre and post periods.",
        "Match or weight control units (e.g., propensity/covariate matching) if raw baseline levels or trends diverge."
      ]
    },
    {
      "stepTitle": "Test Parallel Trends Assumption",
      "actions": [
        "Plot mean outcome over time for treated vs control groups across at least 6-12 pre-treatment periods.",
        "Run an event-study regression with pre-period interaction leads; confirm pre-period differences are statistically indistinguishable from zero."
      ]
    },
    {
      "stepTitle": "Estimate DiD Treatment Effect",
      "actions": [
        "Fit Two-Way Fixed Effects (unit FE + time FE) or canonical DiD regression: Y_it = alpha_i + lambda_t + delta * (Treat_i * Post_t) + epsilon_it.",
        "Compute cluster-robust standard errors clustered by unit (or treatment group)."
      ]
    },
    {
      "stepTitle": "Run Placebo and Sensitivity Checks",
      "actions": [
        "Run an in-time placebo test using a fake launch date inside the pre-period; expect zero effect.",
        "Check for spillover/contamination between nearby treated and control regions."
      ]
    },
    {
      "stepTitle": "Report Causal Effect and Limitations",
      "actions": [
        "Report point estimate (ATT), 95% CI, p-value, and relative % lift over counterfactual.",
        "State any remaining threats to validity (concurrent regional shocks or spillovers)."
      ]
    }
  ],
  "rules": [
    "Canonical DiD Estimate: delta = (Y_treat_post - Y_treat_pre) - (Y_ctrl_post - Y_ctrl_pre).",
    "Counterfactual Treated Post = Y_treat_pre + (Y_ctrl_post - Y_ctrl_pre).",
    "Cluster standard errors at the assignment unit level (e.g., city/store), not the daily observation level."
  ],
  "pitfalls": [
    "Using DiD when treated and control groups were already diverging in the pre-period (violating parallel trends).",
    "Ignoring serial correlation in panel data, producing artificially tiny p-values.",
    "Applying standard Two-Way Fixed Effects blindly when treatment rolls out in staggered waves with heterogeneous effects."
  ],
  "checklist": [
    "Pre-treatment parallel trends chart and event-study lead test results.",
    "DiD regression table with ATT estimate, clustered standard errors, 95% CI, and p-value.",
    "Placebo test result confirming zero spurious effect in pre-period.",
    "Clear causal interpretation and validity caveats."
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
