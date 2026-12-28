# Lung Cancer Clinical Trials Analysis

What do public trial records show about how non-small cell lung cancer (NSCLC) drugs move through development, and what can they not tell us?

I analysed 3,443 trials from [AACT](https://aact.ctti-clinicaltrials.org/), a public copy of ClinicalTrials.gov, using SQL and Excel.

**[Read the trial review (PDF)](Docs/NSCLC_Trial_Review.pdf)** | **[Read the investment memo (PDF)](Docs/NSCLC_Investment_Memo.pdf)** | **[See the SQL](data/nsclc_sql_analysis.sql)** | **[See the findings and limits](notes/sql_findings_summary.md)**

## Main findings

1. **Phase 2 has the most trials (1,130).** Phase 3 trials are much larger, with about 454 people on average against about 83 in Phase 2.
2. **Phase 1 trials are stopped early more often than Phase 3 trials:** 21.5% against 8.1%.
3. **Finishing a trial is not the same as getting approval.** Across the industry, only about 5% of cancer drugs that enter Phase 1 are approved ([BIO, 2011-2020](https://www.bio.org/clinical-development-success-rates-and-contributing-factors-2011-2020)). A trial can finish and still not show that a drug works, and this data does not record that.
4. **The top sponsor changes by phase.** The National Cancer Institute runs the most Phase 1 and Phase 2 trials. Hoffmann-La Roche runs the most Phase 3 and Phase 4 trials.
5. **Nine sponsors have trials in every main phase,** so covering every phase is not rare among large sponsors.
6. **A drug for a small patient group can still have a large market.** I estimate about $3.7 billion a year for Tagrisso in the US at retail prices. The [investment memo](Docs/NSCLC_Investment_Memo.pdf) shows how this changes with price, market share and the chance of approval.

![Number of NSCLC trials by phase](charts/trials_by_phase.png)

![Share of NSCLC trials stopped early by phase](charts/stopped_early_by_phase.png)

## How I checked the data

- **One search rule everywhere.** Every query looks for "non-small cell lung cancer" in the trial's listed conditions.
- **Tested with a wider search.** Adding the short name "NSCLC" gives 4,460 trials. The main result holds: 20.4% of Phase 1 and 8.1% of Phase 3 trials were terminated.
- **Missing phases are shown, not hidden.** 518 trials have no recorded phase, and 271 are marked "not applicable". They are left out of phase conclusions.
- **Small groups are marked.** The Phase 4 figure (2.0%) is 1 trial out of 50, so I do not rely on it.

## Limits

- The records show whether a trial was stopped, but this analysis does not look at why.
- Many trials are still running, so the final share stopped early will change.
- Sponsors are counted by the name in the database. Related companies, such as Roche and Genentech, are counted separately.
- The market estimate for Tagrisso covers the US only and depends on my assumptions. The [investment memo](Docs/NSCLC_Investment_Memo.pdf) shows how much it moves when they change.

## What is in this repository

| Folder | Contents |
|---|---|
| [`Docs/`](Docs) | Trial review and investment memo (PDF) |
| [`data/`](data) | SQL queries, query results, drug prices and market estimate inputs |
| [`notes/`](notes) | Findings summary, Five Forces and SWOT, and the AI prompt used for the first memo |
| [`charts/`](charts) | Charts used in this page and in the review |

## Tools

- **SQL (PostgreSQL):** joins, CTEs, CASE and window functions
- **Excel:** market estimate and price table

## Use of AI

I used Claude to draft the review and the investment memo from my own query results and notes, and to help check and correct this repository in December 2026. The [original prompt](notes/prompts.md) is included.

