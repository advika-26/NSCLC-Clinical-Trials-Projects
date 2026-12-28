-- ============================================================
-- NSCLC Clinical Trials Analysis
-- Data source: AACT (Aggregate Analysis of ClinicalTrials.gov)
-- Language: PostgreSQL
--
-- Every query uses the same search rule:
--   a trial counts as NSCLC if one of its listed conditions
--   contains the words "non-small cell lung cancer".
-- ============================================================


-- Query 1: Base NSCLC trial pull
-- Question: Which NSCLC trials exist, and what are their basic details?
select nct_id, phase, overall_status, enrollment, start_date
from studies
where nct_id in (
    select nct_id from conditions
    where downcase_name like '%non-small cell lung cancer%'
);


-- Check on Query 1: how many more trials does a wider search find?
-- This also picks up trials that only use the short name "NSCLC".
-- It is used to test the main results, not to produce them.
select nct_id, phase, overall_status, enrollment, start_date
from studies
where nct_id in (
    select nct_id from conditions
    where downcase_name like '%non-small cell lung cancer%'
       or downcase_name like '%nsclc%'
);


-- Query 2: Add the lead sponsor with a JOIN
-- Question: Who is running each trial?
select s.nct_id, s.phase, s.overall_status, s.enrollment, sp.name as sponsor_name
from studies s
join sponsors sp on s.nct_id = sp.nct_id
where s.nct_id in (
    select nct_id from conditions
    where downcase_name like '%non-small cell lung cancer%'
)
and sp.lead_or_collaborator = 'lead';


-- Query 3: Trial count and average enrollment by phase
-- Question: Where is development activity concentrated, and how big are the trials?
select
    s.phase,
    count(*) as trial_count,
    round(avg(s.enrollment), 1) as avg_enrollment
from studies s
where s.nct_id in (
    select nct_id from conditions
    where downcase_name like '%non-small cell lung cancer%'
)
group by s.phase
order by trial_count desc;


-- Query 4: Share of trials stopped early, by phase, using a CTE
-- Question: How does the share of terminated trials change by phase?
--
-- terminated_pct_of_all   = terminated / all trials in the phase
-- terminated_pct_of_ended = terminated / (completed + terminated)
-- The second figure leaves out trials that are still running,
-- because they have not had the chance to finish or stop yet.
--
-- Counting terminated trials in the same step as the totals keeps the
-- trials with no recorded phase. Joining two tables on phase loses them,
-- because in SQL an empty (NULL) value never equals another NULL.
with phase_counts as (
    select
        phase,
        count(*) as total_trials,
        sum(case when overall_status = 'COMPLETED' then 1 else 0 end) as completed_trials,
        sum(case when overall_status = 'TERMINATED' then 1 else 0 end) as terminated_trials
    from studies
    where nct_id in (
        select nct_id from conditions
        where downcase_name like '%non-small cell lung cancer%'
    )
    group by phase
)
select
    phase,
    total_trials,
    completed_trials,
    terminated_trials,
    round(100.0 * terminated_trials / total_trials, 1) as terminated_pct_of_all,
    round(100.0 * terminated_trials / nullif(completed_trials + terminated_trials, 0), 1) as terminated_pct_of_ended
from phase_counts
order by terminated_pct_of_all desc;


-- Query 5: Rank sponsors by trial count within each phase, using a window function
-- Question: Who runs the most NSCLC trials, and does that change by phase?
select
    sp.name as sponsor_name,
    s.phase,
    count(*) as trial_count,
    rank() over (partition by s.phase order by count(*) desc) as rank_within_phase
from studies s
join sponsors sp on s.nct_id = sp.nct_id
where s.nct_id in (
    select nct_id from conditions
    where downcase_name like '%non-small cell lung cancer%'
)
and sp.lead_or_collaborator = 'lead'
group by sp.name, s.phase
order by s.phase, rank_within_phase, sponsor_name;


-- Query 5b: Top-ranked sponsor in each phase (subquery around a window function)
-- Question: Who is the number 1 sponsor in each phase?
select sponsor_name, phase, trial_count, rank_within_phase
from (
    select
        sp.name as sponsor_name,
        s.phase,
        count(*) as trial_count,
        rank() over (partition by s.phase order by count(*) desc) as rank_within_phase
    from studies s
    join sponsors sp on s.nct_id = sp.nct_id
    where s.nct_id in (
        select nct_id from conditions
        where downcase_name like '%non-small cell lung cancer%'
    )
    and sp.lead_or_collaborator = 'lead'
    group by sp.name, s.phase
) ranked
where rank_within_phase = 1
order by phase, sponsor_name;


-- Query 6: Sponsors with trials in every main phase
-- Question: Which sponsors have at least one trial in each of Phases 1, 2, 3 and 4?
-- Combined phases (such as Phase 1/2) are not counted here.
select sp.name as sponsor_name, count(*) as trials_in_phases_1_to_4
from studies s
join sponsors sp on s.nct_id = sp.nct_id
where s.nct_id in (
    select nct_id from conditions
    where downcase_name like '%non-small cell lung cancer%'
)
and sp.lead_or_collaborator = 'lead'
and s.phase in ('PHASE1', 'PHASE2', 'PHASE3', 'PHASE4')
group by sp.name
having count(distinct s.phase) = 4
order by trials_in_phases_1_to_4 desc, sponsor_name;
