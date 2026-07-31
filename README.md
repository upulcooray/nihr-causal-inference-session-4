# NIHR causal inference course — Session 4

**From a fair comparison to a realistic policy**

Live site: <https://upulcooray.github.io/nihr-causal-inference-session-4/>

Fourth session of a short course on causal inference for a non-technical
public-health audience. Session 3 established counterfactual reasoning,
randomisation, causal diagrams, and standardisation. Session 4 takes those tools
to a question nobody can randomise.

The case study throughout is a published analysis of what would happen to oral
health in the United States if poverty were reduced (Cooray et al., *J Dent Res*
2025, [doi:10.1177/00220345251323183](https://doi.org/10.1177/00220345251323183)).

## Contents

| Page | Topic |
| --- | --- |
| `index.qmd` | Session overview and learning objectives |
| `case-study.qmd` | The poverty and oral health study, PIR, absolute vs relative poverty |
| `activity-1.qmd` | Counterfactual reasoning and the role of probability |
| `activity-2.qmd` | Controlling confounding: regression, inverse probability weighting, g-computation |
| `activity-3.qmd` | Modified treatment policies: why shifting beats setting |
| `activity-4.qmd` | Interventional mediation analysis, with socioeconomic position as the exposure |
| `activity-5.qmd` | Risk-of-bias assessment tools (RoB 2, ROBINS-I, ROBINS-E, GRADE) |
| `summary.qmd` | Session summary and glossary |

Each activity ends with a response form that submits to a shared Google Form
(configured in `forms-config.js`), and with worked solutions.

## Numbers on the site

Two kinds appear, and they are labelled everywhere they are used.

- **Real results** come from the published study.
- **Teaching numbers** come from `data/poverty_oral.csv`, a 3,000-row simulated
  dataset built for this course so that methods can be checked against a known
  answer. `data/make_data.R` is the generator. These are not estimates of
  anything real.

## Building locally

Requires [Quarto](https://quarto.org) and R with `tidyverse`.

```bash
quarto render          # build to _site/
quarto preview         # live preview
```

Every `Show R code` panel on the site reproduces the number printed beside it.
No specialist causal-inference packages are needed; the methods are built from
`glm()`, `predict()`, and arithmetic so participants can read them.

## Publishing

```bash
quarto publish gh-pages
```

## Other sessions

- [Session 1](https://upulcooray.github.io/nihr-causal-inference-session-1/)
- [Session 2](https://upulcooray.github.io/nihr-causal-inference-session-2/)
- [Session 3](https://upulcooray.github.io/nihr-causal-inference-session-3/)
