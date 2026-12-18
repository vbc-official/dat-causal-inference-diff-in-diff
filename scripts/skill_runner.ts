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
