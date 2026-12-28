# SQL Findings Summary

Data source: AACT, a public copy of ClinicalTrials.gov. All results below use the same 3,443 trials.

## How trials were chosen

- A trial is included if one of its listed conditions contains "non-small cell lung cancer".
- A wider search that also accepts the short name "NSCLC" finds 4,460 trials. I used it as a check, not as the main dataset.
- **Limitation:** the main search misses 1,017 trials that only the wider search finds.

## Query 1 and 2: Trial list and lead sponsor

- **Question:** Which NSCLC trials exist, and who runs them?
- **Method:** Filtered trials using the `conditions` table, then joined the `sponsors` table to add the lead sponsor.
- **Result:** 3,443 trials with phase, status, enrollment and lead sponsor.

## Query 3: Trial count and size by phase

- **Question:** Where is development activity concentrated?
- **Finding:** Phase 2 has the most trials (1,130), followed by Phase 1 (590) and Phase 3 (418).
- **Trial size is a different picture:** Phase 3 trials enroll about 454 people on average, against about 83 in Phase 2.
- **Data check:** 518 trials have no recorded phase, and 271 are marked "not applicable". They are left out of the phase conclusions. The trials with no recorded phase average about 1,201 people, so many may be observational studies.

## Query 4: Trials stopped early, by phase

- **Question:** How does the share of terminated trials change by phase?

| Phase | All trials | Terminated | Share of all trials | Share of ended trials* |
|---|---|---|---|---|
| Early Phase 1 | 32 | 6 | 18.8% | 40.0% |
| Phase 1 | 590 | 127 | 21.5% | 36.3% |
| Phase 1/2 | 376 | 63 | 16.8% | 38.2% |
| Phase 2 | 1,130 | 130 | 11.5% | 24.3% |
| Phase 2/3 | 58 | 7 | 12.1% | 30.4% |
| Phase 3 | 418 | 34 | 8.1% | 17.9% |
| Phase 4 | 50 | 1 | 2.0% | 4.0% |

*Ended trials are those marked completed or terminated. This leaves out trials that are still running.

- **Finding:** Phase 1 trials are stopped early more often than Phase 3 trials, on both measures.
- **Overall:** 414 of 3,443 trials (12.0%) were terminated.
- **Check with the wider search:** the result holds. Phase 1 is 20.4% and Phase 3 is 8.1%.
- **Be careful with small groups:** the Phase 4 figure is 1 trial out of 50. In the wider search it is 5 out of 75 (6.7%).

**What this does not show:** a trial can finish and still fail to prove that a drug works. The share of trials stopped early is not a drug's chance of approval.

## Query 5, 5b and 6: Who runs the trials

- **Question:** Who runs the most NSCLC trials, and does that change by phase?
- **Finding:** The National Cancer Institute runs the most Phase 1 trials (26), Phase 1/2 trials (11) and Phase 2 trials (44). Hoffmann-La Roche runs the most Phase 3 trials (34) and Phase 4 trials (7).
- **Nine sponsors have trials in each of Phases 1, 2, 3 and 4:** Hoffmann-La Roche, AstraZeneca, Eli Lilly, Sun Yat-sen University, Bristol-Myers Squibb, Betta Pharmaceuticals, Pfizer, Genentech and Amgen.
- **Limitation:** sponsors are counted by the name in the database. Genentech is part of Roche but is counted separately.

## SQL used

SELECT, WHERE, subqueries, JOIN, GROUP BY, HAVING, COUNT, AVG, CASE, CTEs and window functions (RANK, PARTITION BY).
