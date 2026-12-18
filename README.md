# Quasi-Experimental Impact Analysis with Difference-in-Differences (Phân tích tác động nhân quả chuẩn thực nghiệm với Difference-in-Differences)

> **Category / Danh mục:** Data Analytics & Spreadsheets | **Repository:** `vbc-official/dat-causal-inference-diff-in-diff` | **License:** MIT

- **EN:** Evaluates the causal impact of policy, pricing, or marketing launches where randomized A/B testing is impossible, using Difference-in-Differences (DiD), parallel-trends checks, and placebo tests.
- **VI:** **Phân tích tác động nhân quả chuẩn thực nghiệm với Difference-in-Differences** - Đánh giá tác động nhân quả của chính sách, giá bán hoặc chiến dịch marketing khi không thể chạy A/B test ngẫu nhiên bằng phương pháp DiD, kiểm tra xu hướng song song và placebo.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Quasi-Experimental Impact Analysis with Difference-in-Differences** (**Phân tích tác động nhân quả chuẩn thực nghiệm với Difference-in-Differences**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Measuring the lift of a regional campaign, store rollout, or policy change that could not be randomized at the user level.
- Separating true treatment impact from broader macro trends or seasonality using a matched control group.
- Auditing an observational 'before vs after' claim that lacked a control group.

**Sample Prompts (EN / VI):**
- *"Use `dat-causal-inference-diff-in-diff` to execute Quasi-Experimental Impact Analysis with Difference-in-Differences for my current project."*
- *"Áp dụng skill `dat-causal-inference-diff-in-diff` (Phân tích tác động nhân quả chuẩn thực nghiệm với Difference-in-Differences) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Quasi-Experimental Impact Analysis with Difference-in-Differences."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Never rely on simple before-vs-after comparisons; always benchmark treated units against an untreated control group.
- Verify the Parallel Trends assumption in the pre-treatment period visually and statistically before trusting DiD estimates.
- Use cluster-robust standard errors at the level of treatment assignment (e.g., region or store) to avoid overstating significance.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Panel Dataset** | Unit-period observations (e.g., city-week) covering both pre and post periods. |
| **Treatment Assignment** | Indicator of which units received the intervention and exact launch date. |
| **Outcome Metric** | Target KPI (sales, signups, retention) measured consistently across treated and control units. |
| **Covariates** | Time-varying controls or unit attributes for matching. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Panel Dataset": "<Unit-period observations (e.g., city-week) cover>",
  "Treatment Assignment": "<Indicator of which units received the interventi>",
  "Outcome Metric": "<Target KPI (sales, signups, retention) measured >",
  "Covariates": "<Time-varying controls or unit attributes for mat>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Construct Balanced Panel and Select Control Group
  - Ensure treated and control units are observed consistently across pre and post periods.
  - Match or weight control units (e.g., propensity/covariate matching) if raw baseline levels or trends diverge.

### Step 2: Test Parallel Trends Assumption
  - Plot mean outcome over time for treated vs control groups across at least 6-12 pre-treatment periods.
  - Run an event-study regression with pre-period interaction leads; confirm pre-period differences are statistically indistinguishable from zero.

### Step 3: Estimate DiD Treatment Effect
  - Fit Two-Way Fixed Effects (unit FE + time FE) or canonical DiD regression: Y_it = alpha_i + lambda_t + delta * (Treat_i * Post_t) + epsilon_it.
  - Compute cluster-robust standard errors clustered by unit (or treatment group).

### Step 4: Run Placebo and Sensitivity Checks
  - Run an in-time placebo test using a fake launch date inside the pre-period; expect zero effect.
  - Check for spillover/contamination between nearby treated and control regions.

### Step 5: Report Causal Effect and Limitations
  - Report point estimate (ATT), 95% CI, p-value, and relative % lift over counterfactual.
  - State any remaining threats to validity (concurrent regional shocks or spillovers).

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Canonical DiD Estimate: delta = (Y_treat_post - Y_treat_pre) - (Y_ctrl_post - Y_ctrl_pre).
- Counterfactual Treated Post = Y_treat_pre + (Y_ctrl_post - Y_ctrl_pre).
- Cluster standard errors at the assignment unit level (e.g., city/store), not the daily observation level.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Using DiD when treated and control groups were already diverging in the pre-period (violating parallel trends).
- [!] Ignoring serial correlation in panel data, producing artificially tiny p-values.
- [!] Applying standard Two-Way Fixed Effects blindly when treatment rolls out in staggered waves with heterogeneous effects.

### Verification Checklist
- [ ] Pre-treatment parallel trends chart and event-study lead test results.
- [ ] DiD regression table with ATT estimate, clustered standard errors, 95% CI, and p-value.
- [ ] Placebo test result confirming zero spurious effect in pre-period.
- [ ] Clear causal interpretation and validity caveats.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/dat-causal-inference-diff-in-diff.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\dat-causal-inference-diff-in-diff` (Windows) or `~/.gemini/config/plugins/dat-causal-inference-diff-in-diff` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/dat-causal-inference-diff-in-diff/` into `.agents/skills/dat-causal-inference-diff-in-diff` or `.claude/skills/dat-causal-inference-diff-in-diff`.

### Repository Layout / Cấu trúc tệp
```text
dat-causal-inference-diff-in-diff/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/dat-causal-inference-diff-in-diff/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
