# Session 4 presentation outline

## From a fair comparison to a realistic policy

**Format:** Quarto RevealJS presentation (`presentation.qmd`)
**Teaching time:** about 31 minutes, inside a 30 to 40 minute window
**Audience:** Public health learners with varied experience
**Organising case study:** Would reducing poverty improve oral health?
**Core argument:** A useful causal analysis must make a fair comparison, describe an intervention that could plausibly occur, and state honestly how much the resulting estimate deserves to be believed.

## Learning outcomes

By the end of the presentation, learners should be able to:

1. explain why a causal outcome is a probability rather than a guaranteed individual result;
2. read a confidence interval as a property of the method, and interpret an interval that crosses 1.00;
3. recognise regression, weighting, and standardisation as three routes to the same fair comparison, and state what each one has to get right;
4. explain why shifting an exposure distribution can be more defensible than setting everyone to one value;
5. distinguish an interventional mediation estimate from a claim about mechanism; and
6. apply a structured risk-of-bias tool and explain why sophisticated analysis cannot repair unmeasured confounding.

## Structure

Thirty-four content slides after the title, at roughly 50 seconds each. The deck runs one idea per slide rather than a few dense slides, because a slide that has to carry three ideas ends up teaching none of them well.

| Time | Slides | Section | What it does |
|---|---|---|---|
| 0:00–3:10 | 2–5 | Setup | The published estimate, the bridge from Session 3, the study with PIR and the two poverty lines, the three obstacles. |
| 3:10–8:40 | 6–10 | Chance and what a number means | Potential outcomes as probabilities, why the question is asked of populations, three sources of chance, what a confidence interval means, intervals that cross 1.00. |
| 8:40–16:30 | 11–18 | The fair comparison | The crude confounded comparison, three ways of confounder adjustment, regression with its two limits, weighting step by step, covariate balance, standardisation, the three adjusted estimates, the assumptions none of them removes. |
| 16:30–21:15 | 19–23 | A policy that could be delivered | The intervention a binary exposure implies, positivity failure under a static intervention, static interventions against modified treatment policies, the distribution animation, absolute against relative poverty reduction. |
| 21:15–26:35 | 24–30 | Pathways | Intervening on pathways, the limits of Baron and Kenny, exposure-induced mediator-outcome confounding, cross-world quantities, three mediation frameworks, the five trial arms with the share of the disparity each closes, reporting without overclaiming. |
| 26:35–29:35 | 31–34 | Appraisal | Choosing a risk-of-bias tool, specifying the target trial first, the seven ROBINS-E domains and the overall rating, what does not reduce risk of bias. |
| 29:35–30:35 | 35 | Close | Five questions for appraising a causal estimate, the closing message, the reflection prompt. |

Points held in the speaker notes rather than given their own slide: the three reporting scales and the warning that a ratio alone misleads (notes for slide 23), how support varies inside a confidence interval (slide 10), the three things a modified treatment policy does not give you (slide 23), what "shifted" means for a mediator and why it is the same substitution used earlier for income (slide 29), and the published E-values (slide 33).

The five trial arms and the share of the disparity each one closes sit in a single table on slide 29, so the design and its results can be explained together. Arms 1 and 2 are named unexposed and exposed rather than by income level, because the exposure in this analysis is poverty.

## Explainer animations

Every staged animation is driven by the space bar through invisible RevealJS fragments of the form `<span class="cue fragment" data-scene="ipw" data-step="3"></span>`. The presenter advances the explanation with the same key used for everything else, and stepping backwards returns the scene to the previous state. All scene code lives in `presentation-script.html`.

| Scene | Slide | Steps | What the audience sees |
|---|---|---|---|
| Dot grids | 6 | entrance | 100 squares fill in for each of Ana's two futures, 45 against 28. |
| `ci` | 9 | 4 | Five studies, then all twenty, then the interval that misses the truth, then the five that cross 1.00 while the effect is real in every one. |
| `ipw` | 14 | 4 | The imbalance, the propensity score, the weight, each person scaled to the population they stand in for, then the balanced comparison. |
| `mtp` | 22 | 3 | The observed income histogram, a 50% cut in absolute poverty, the target moved to the relative line, a 50% cut in relative poverty. Pale ghost bars keep the starting point visible. |
| Count-up | 2 | entrance | 0 to 3.8 million. |

Everything else is built from RevealJS fragments and CSS, including the ROBINS-E domain build, the balance table, and the five-arm table.

## Conventions held across the deck

- Slide titles are plain descriptive headings that name the topic, in the register of a methods paper rather than a trade talk. The argument of each slide sits in its takeaway line, not in the heading.
- Visual explanation first, technical name second. Modified treatment policy, propensity score, interventional effect, and g-computation are all named only after the underlying move is on screen.
- One colour mapping throughout: teal for the fair comparison and the defensible option, gold for warnings and unsupported regions, red for the problem and the high-risk judgement, blue for the outcome.
- Published results and teaching results are labelled with a persistent chip in the top right corner, and the two are never mixed on one slide.
- Two class names are deliberately non-obvious. Boxed asides use `keynote` rather than `callout`, because Quarto claims `callout` and rewrites any div carrying it, silently dropping the variant and fragment classes. Paragraph classes that set their own spacing are repeated with a `.reveal` prefix in the stylesheet, because Reveal's own `.reveal p` rule outranks a bare class selector.
- Every slide's speaker notes open with its time budget and close with a `[Sources]` block naming the activity page or paper the content came from.
- Essential claims sit on the slide; supporting detail sits in the notes.

## Deliberate omissions

Left to the website, the notes, or a longer workshop:

- all R code and the formulas behind each method;
- the technical comparison of model dependence and doubly robust estimators beyond one sentence;
- controlled, natural, and interventional direct and indirect effects treated in full;
- the ROBINS-E signalling questions and the full tool-selection table; and
- E-values, which are named in the speaker notes for the domains slide rather than shown.

The worked ROBINS-E assessment in this deck rates confounding as **some concerns** and the study overall as **some concerns**. Activity 5 on the website still records that domain as high risk, so the two need reconciling before the session runs.

## Files

| File | Role |
|---|---|
| `presentation.qmd` | Source. Slides, speaker notes, and sources. |
| `presentation.css` | Stylesheet. Design tokens at the top, then one block per component. |
| `presentation-script.html` | Animation scenes and the fragment-driven step driver. |
| `presentation.html` | Rendered deck, self-contained. Rebuild with `quarto render presentation.qmd`. |
