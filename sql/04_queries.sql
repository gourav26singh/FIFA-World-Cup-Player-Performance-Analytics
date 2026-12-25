-- ============================================================
-- FIFA WORLD CUP 2026 PLAYER PERFORMANCE ANALYTICS
-- Phase 5 — SQL Project
-- File: 04_queries.sql
-- Purpose: 40+ Business Queries covering all SQL concepts
-- ============================================================
-- CONCEPTS COVERED:
--   SELECT, WHERE, GROUP BY, HAVING, ORDER BY
--   Aggregate Functions, JOINs, Subqueries
--   Correlated Subqueries, CTEs, Window Functions
--   Ranking Functions, CASE Statements
-- ============================================================

USE fifa_world_cup_2026;

-- ============================================================
-- ████████████████████████████████████████████████████████████
-- SECTION 1: BASIC SELECT, WHERE, ORDER BY
-- ████████████████████████████████████████████████████████████
-- ============================================================

-- ─────────────────────────────────────────────────────────────
-- Q1: List all players with their team, position, and market value
-- Business Question: Who are all the players in the tournament?
-- Concept: SELECT, ORDER BY
-- ─────────────────────────────────────────────────────────────
SELECT
    p.player_id,
    p.player_name,
    t.team_name          AS team,
    p.position,
    p.age,
    p.preferred_foot,
    FORMAT(p.market_value_eur, 0)  AS market_value_eur,
    p.tournament_rating
FROM
    dim_players  p
    INNER JOIN dim_teams t ON p.team_id = t.team_id
ORDER BY
    p.tournament_rating DESC,
    p.player_name ASC;

-- ─────────────────────────────────────────────────────────────
-- Q2: List all Forwards aged under 23 (Young Forwards)
-- Business Question: Who are the young attacking talents in this tournament?
-- Concept: SELECT, WHERE with multiple conditions
-- Performance Tip: Index on position and age columns recommended
-- ─────────────────────────────────────────────────────────────
SELECT
    p.player_id,
    p.player_name,
    t.team_name        AS team,
    p.age,
    p.height_cm,
    FORMAT(p.market_value_eur, 0)  AS market_value_eur,
    p.total_goals_tournament       AS tournament_goals,
    p.tournament_rating
FROM
    dim_players p
    INNER JOIN dim_teams t ON p.team_id = t.team_id
WHERE
    p.position = 'Forward'
    AND p.age < 23
ORDER BY
    p.age ASC,
    p.tournament_rating DESC;

-- ─────────────────────────────────────────────────────────────
-- Q3: Find players who won at least 1 Player of the Match award
-- Business Question: Which players were named Player of the Match?
-- Concept: WHERE, ORDER BY
-- ─────────────────────────────────────────────────────────────
SELECT
    p.player_name,
    t.team_name              AS team,
    p.position,
    p.player_of_match_awards AS potm_awards,
    p.total_goals_tournament AS total_goals,
    p.tournament_rating
FROM
    dim_players p
    INNER JOIN dim_teams t ON p.team_id = t.team_id
WHERE
    p.player_of_match_awards >= 1
ORDER BY
    p.player_of_match_awards DESC,
    p.tournament_rating DESC;

-- ─────────────────────────────────────────────────────────────
-- Q4: Find matches played in the Final or Semi Finals
-- Business Question: What were the knockout stage deciding matches?
-- Concept: WHERE with IN, JOIN
-- ─────────────────────────────────────────────────────────────
SELECT
    m.match_id,
    m.match_date,
    ts.stage_name,
    ht.team_name   AS home_team,
    at.team_name   AS away_team,
    m.goals_home_team,
    m.goals_away_team,
    s.stadium_name,
    s.city
FROM
    dim_matches           m
    INNER JOIN dim_tournament_stages ts ON m.stage_id     = ts.stage_id
    INNER JOIN dim_teams             ht ON m.home_team_id = ht.team_id
    INNER JOIN dim_teams             at ON m.away_team_id = at.team_id
    INNER JOIN dim_stadiums           s ON m.stadium_id   = s.stadium_id
WHERE
    ts.stage_name IN ('Semi Finals', 'Final', 'Third Place Match')
ORDER BY
    ts.stage_order DESC,
    m.match_date;


-- ============================================================
-- ████████████████████████████████████████████████████████████
-- SECTION 2: AGGREGATE FUNCTIONS, GROUP BY, HAVING
-- ████████████████████████████████████████████████████████████
-- ============================================================

-- ─────────────────────────────────────────────────────────────
-- Q5: Total goals and assists by position
-- Business Question: Which position contributes the most offensively?
-- Concept: GROUP BY, Aggregate Functions (SUM, AVG, COUNT)
-- ─────────────────────────────────────────────────────────────
SELECT
    p.position,
    COUNT(DISTINCT p.player_id)         AS total_players,
    SUM(s.goals)                        AS total_goals,
    SUM(s.assists)                      AS total_assists,
    ROUND(AVG(s.goals), 3)              AS avg_goals_per_match,
    ROUND(AVG(s.assists), 3)            AS avg_assists_per_match,
    ROUND(AVG(s.player_rating), 2)      AS avg_player_rating,
    ROUND(AVG(s.pass_accuracy), 3)      AS avg_pass_accuracy,
    SUM(s.yellow_cards)                 AS total_yellow_cards,
    SUM(s.red_cards)                    AS total_red_cards
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
GROUP BY
    p.position
ORDER BY
    total_goals DESC;

-- ─────────────────────────────────────────────────────────────
-- Q6: Top 10 goal-scoring teams of the tournament
-- Business Question: Which teams scored the most goals?
-- Concept: GROUP BY, SUM, ORDER BY, LIMIT
-- ─────────────────────────────────────────────────────────────
SELECT
    t.team_name,
    SUM(s.goals)                         AS total_goals,
    SUM(s.assists)                       AS total_assists,
    SUM(s.shots)                         AS total_shots,
    SUM(s.shots_on_target)               AS total_shots_on_target,
    ROUND(SUM(s.goals) / NULLIF(SUM(s.shots), 0) * 100, 2)
                                         AS shot_conversion_rate_pct,
    ROUND(AVG(s.player_rating), 2)       AS avg_team_rating,
    COUNT(DISTINCT s.match_id)           AS matches_played
FROM
    player_match_stats s
    INNER JOIN dim_teams t ON s.team_id = t.team_id
GROUP BY
    t.team_name
ORDER BY
    total_goals DESC
LIMIT 10;

-- ─────────────────────────────────────────────────────────────
-- Q7: Teams with more than 5 yellow cards (HAVING clause)
-- Business Question: Which teams had the most disciplinary issues?
-- Concept: GROUP BY, HAVING, Aggregate Functions
-- Interview Tip: HAVING filters on aggregated results;
--               WHERE filters on individual rows BEFORE aggregation.
-- ─────────────────────────────────────────────────────────────
SELECT
    t.team_name,
    SUM(s.yellow_cards)    AS total_yellow_cards,
    SUM(s.red_cards)       AS total_red_cards,
    SUM(s.fouls_committed) AS total_fouls_committed,
    COUNT(DISTINCT s.match_id) AS matches_played,
    ROUND(SUM(s.yellow_cards) / COUNT(DISTINCT s.match_id), 2)
                           AS yellow_cards_per_match
FROM
    player_match_stats s
    INNER JOIN dim_teams t ON s.team_id = t.team_id
GROUP BY
    t.team_name
HAVING
    SUM(s.yellow_cards) > 5
ORDER BY
    total_yellow_cards DESC;

-- ─────────────────────────────────────────────────────────────
-- Q8: Average player rating by nationality (min 3 players)
-- Business Question: Which nationalities produce the highest-rated players?
-- Concept: GROUP BY, HAVING with COUNT filter, AVG
-- ─────────────────────────────────────────────────────────────
SELECT
    p.nationality,
    COUNT(DISTINCT p.player_id)          AS total_players,
    ROUND(AVG(s.player_rating), 2)       AS avg_player_rating,
    ROUND(AVG(s.performance_score), 2)   AS avg_performance_score,
    SUM(s.goals)                         AS total_goals,
    SUM(s.assists)                       AS total_assists
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
WHERE
    s.player_rating > 0
GROUP BY
    p.nationality
HAVING
    COUNT(DISTINCT p.player_id) >= 3
ORDER BY
    avg_player_rating DESC
LIMIT 20;

-- ─────────────────────────────────────────────────────────────
-- Q9: Goals scored by tournament stage
-- Business Question: How does scoring intensity change across stages?
-- Concept: GROUP BY, SUM, JOIN multiple tables
-- ─────────────────────────────────────────────────────────────
SELECT
    ts.stage_name,
    ts.stage_order,
    ts.is_knockout,
    COUNT(DISTINCT m.match_id)  AS total_matches,
    SUM(s.goals)                AS total_goals,
    ROUND(SUM(s.goals) / COUNT(DISTINCT m.match_id), 2)
                                AS goals_per_match,
    SUM(s.yellow_cards)         AS total_yellow_cards,
    SUM(s.red_cards)            AS total_red_cards
FROM
    player_match_stats s
    INNER JOIN dim_matches           m  ON s.match_id  = m.match_id
    INNER JOIN dim_tournament_stages ts ON m.stage_id  = ts.stage_id
GROUP BY
    ts.stage_name,
    ts.stage_order,
    ts.is_knockout
ORDER BY
    ts.stage_order;

-- ─────────────────────────────────────────────────────────────
-- Q10: Top 10 players by total goals (tournament leaders)
-- Business Question: Who are the top scorers of the tournament?
-- Concept: GROUP BY, SUM, LIMIT
-- ─────────────────────────────────────────────────────────────
SELECT
    p.player_name,
    t.team_name         AS team,
    p.position,
    p.age,
    SUM(s.goals)        AS total_goals,
    SUM(s.assists)      AS total_assists,
    SUM(s.shots)        AS total_shots,
    ROUND(SUM(s.goals) / NULLIF(SUM(s.shots), 0) * 100, 2)
                        AS conversion_rate_pct,
    ROUND(SUM(s.expected_goals_xg), 2)   AS total_xg,
    ROUND(SUM(s.goals) - SUM(s.expected_goals_xg), 2)
                        AS xg_overperformance,
    COUNT(s.match_id)   AS matches_played
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON s.team_id   = t.team_id
GROUP BY
    p.player_name, t.team_name, p.position, p.age
ORDER BY
    total_goals DESC,
    conversion_rate_pct DESC
LIMIT 10;


-- ============================================================
-- ████████████████████████████████████████████████████████████
-- SECTION 3: JOINs (INNER, LEFT, SELF)
-- ████████████████████████████████████████████████████████████
-- ============================================================

-- ─────────────────────────────────────────────────────────────
-- Q11: Match details with both team names (INNER JOIN)
-- Business Question: What were the scorelines in each match?
-- Concept: INNER JOIN with multiple tables, alias
-- ─────────────────────────────────────────────────────────────
SELECT
    m.match_id,
    m.match_date,
    ts.stage_name,
    ht.team_name          AS home_team,
    at.team_name          AS away_team,
    m.goals_home_team,
    m.goals_away_team,
    CASE
        WHEN m.goals_home_team > m.goals_away_team THEN CONCAT(ht.team_name, ' Win')
        WHEN m.goals_home_team < m.goals_away_team THEN CONCAT(at.team_name, ' Win')
        ELSE 'Draw'
    END                   AS match_outcome,
    s.stadium_name,
    s.city
FROM
    dim_matches           m
    INNER JOIN dim_tournament_stages ts ON m.stage_id     = ts.stage_id
    INNER JOIN dim_teams             ht ON m.home_team_id = ht.team_id
    INNER JOIN dim_teams             at ON m.away_team_id = at.team_id
    INNER JOIN dim_stadiums           s ON m.stadium_id   = s.stadium_id
ORDER BY
    m.match_date,
    ts.stage_order;

-- ─────────────────────────────────────────────────────────────
-- Q12: Players who played in the Final (LEFT JOIN use case)
-- Business Question: Who participated in the tournament Final?
-- Concept: Multiple JOINs, filter by stage
-- ─────────────────────────────────────────────────────────────
SELECT
    p.player_name,
    t.team_name             AS team,
    p.position,
    s.minutes_played,
    s.goals,
    s.assists,
    s.player_rating,
    s.yellow_cards,
    s.red_cards,
    m.match_date
FROM
    player_match_stats s
    INNER JOIN dim_players           p  ON s.player_id = p.player_id
    INNER JOIN dim_teams             t  ON s.team_id   = t.team_id
    INNER JOIN dim_matches           m  ON s.match_id  = m.match_id
    INNER JOIN dim_tournament_stages ts ON m.stage_id  = ts.stage_id
WHERE
    ts.stage_name = 'Final'
    AND s.minutes_played > 0
ORDER BY
    t.team_name,
    p.position,
    s.player_rating DESC;

-- ─────────────────────────────────────────────────────────────
-- Q13: Goalkeeper performance across the tournament
-- Business Question: How did goalkeepers perform as a group?
-- Concept: INNER JOIN, WHERE, Aggregate Functions
-- ─────────────────────────────────────────────────────────────
SELECT
    p.player_name,
    t.team_name                              AS team,
    COUNT(s.match_id)                        AS matches,
    SUM(s.minutes_played)                    AS total_minutes,
    SUM(s.saves)                             AS total_saves,
    SUM(s.goals_conceded)                    AS total_goals_conceded,
    SUM(s.clean_sheet)                       AS clean_sheets,
    SUM(s.penalty_saves)                     AS penalty_saves,
    ROUND(AVG(CASE WHEN s.saves + s.goals_conceded > 0
              THEN s.saves * 100.0 / (s.saves + s.goals_conceded)
              ELSE 0 END), 2)               AS avg_save_pct,
    ROUND(AVG(s.player_rating), 2)           AS avg_rating
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON s.team_id   = t.team_id
WHERE
    p.position = 'Goalkeeper'
    AND s.minutes_played > 0
GROUP BY
    p.player_name, t.team_name
HAVING
    COUNT(s.match_id) >= 2
ORDER BY
    clean_sheets DESC,
    avg_save_pct DESC;

-- ─────────────────────────────────────────────────────────────
-- Q14: Defensive workload by position and team
-- Business Question: Which teams have the most defensive activity?
-- Concept: Multi-table JOIN, GROUP BY
-- ─────────────────────────────────────────────────────────────
SELECT
    t.team_name,
    p.position,
    SUM(s.tackles)          AS total_tackles,
    SUM(s.interceptions)    AS total_interceptions,
    SUM(s.clearances)       AS total_clearances,
    SUM(s.blocks)           AS total_blocks,
    SUM(s.defensive_actions) AS total_defensive_actions,
    ROUND(AVG(s.defensive_contribution), 2) AS avg_defensive_contribution
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON s.team_id   = t.team_id
WHERE
    s.minutes_played > 0
GROUP BY
    t.team_name, p.position
ORDER BY
    t.team_name, total_defensive_actions DESC;


-- ============================================================
-- ████████████████████████████████████████████████████████████
-- SECTION 4: SUBQUERIES & CORRELATED SUBQUERIES
-- ████████████████████████████████████████████████████████████
-- ============================================================

-- ─────────────────────────────────────────────────────────────
-- Q15: Players with above-average player rating
-- Business Question: Who are the above-average performers?
-- Concept: Subquery in WHERE clause
-- ─────────────────────────────────────────────────────────────
SELECT
    p.player_name,
    t.team_name       AS team,
    p.position,
    ROUND(AVG(s.player_rating), 2)       AS avg_rating,
    ROUND(
        AVG(s.player_rating) - (SELECT AVG(player_rating)
                                FROM player_match_stats
                                WHERE player_rating > 0), 2
    )                                    AS rating_vs_avg,
    SUM(s.goals)                         AS total_goals,
    SUM(s.assists)                       AS total_assists
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON s.team_id   = t.team_id
WHERE
    s.player_rating > 0
GROUP BY
    p.player_name, t.team_name, p.position
HAVING
    AVG(s.player_rating) > (
        SELECT AVG(player_rating)
        FROM   player_match_stats
        WHERE  player_rating > 0
    )
ORDER BY
    avg_rating DESC
LIMIT 25;

-- ─────────────────────────────────────────────────────────────
-- Q16: Top scorer from each team (Subquery)
-- Business Question: Who is the leading goal scorer for each team?
-- Concept: Subquery in FROM (derived table)
-- ─────────────────────────────────────────────────────────────
SELECT
    ranked.team_name,
    ranked.player_name,
    ranked.position,
    ranked.total_goals,
    ranked.total_assists
FROM (
    SELECT
        t.team_name,
        p.player_name,
        p.position,
        SUM(s.goals)    AS total_goals,
        SUM(s.assists)  AS total_assists,
        ROW_NUMBER() OVER (
            PARTITION BY t.team_name
            ORDER BY SUM(s.goals) DESC, SUM(s.assists) DESC
        ) AS goal_rank
    FROM
        player_match_stats s
        INNER JOIN dim_players p ON s.player_id = p.player_id
        INNER JOIN dim_teams   t ON s.team_id   = t.team_id
    GROUP BY
        t.team_name, p.player_name, p.position
) AS ranked
WHERE
    ranked.goal_rank = 1
ORDER BY
    ranked.total_goals DESC,
    ranked.team_name;

-- ─────────────────────────────────────────────────────────────
-- Q17: Players who scored more goals than their team's average
-- Business Question: Which players outperformed their team's average goal output?
-- Concept: Correlated Subquery
-- Interview Tip: A correlated subquery references the outer query's table.
--               It runs once per row — use CTEs for better performance.
-- ─────────────────────────────────────────────────────────────
SELECT
    p.player_name,
    t.team_name          AS team,
    p.position,
    SUM(s.goals)         AS player_total_goals,
    (
        SELECT ROUND(AVG(inner_s.goals), 3)
        FROM   player_match_stats inner_s
               INNER JOIN dim_players inner_p ON inner_s.player_id = inner_p.player_id
        WHERE  inner_p.team_id = p.team_id
    )                    AS team_avg_goals_per_match
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON s.team_id   = t.team_id
GROUP BY
    p.player_name, t.team_name, p.position, p.team_id
HAVING
    SUM(s.goals) > (
        SELECT AVG(inner_s.goals) * COUNT(DISTINCT s2.match_id)
        FROM   player_match_stats inner_s
               INNER JOIN dim_players inner_p ON inner_s.player_id = inner_p.player_id
               JOIN player_match_stats s2 ON s2.player_id = p.player_id
        WHERE  inner_p.team_id = p.team_id
        LIMIT 1
    )
ORDER BY
    player_total_goals DESC
LIMIT 20;

-- ─────────────────────────────────────────────────────────────
-- Q18: Teams that have at least one player with a red card
-- Business Question: Which teams had disciplinary incidents?
-- Concept: EXISTS correlated subquery
-- ─────────────────────────────────────────────────────────────
SELECT DISTINCT
    t.team_name,
    t.nationality,
    (
        SELECT COUNT(*)
        FROM   player_match_stats  s2
               INNER JOIN dim_players p2 ON s2.player_id = p2.player_id
        WHERE  p2.team_id = t.team_id
               AND s2.red_cards > 0
    ) AS players_with_red_cards
FROM
    dim_teams t
WHERE
    EXISTS (
        SELECT 1
        FROM   player_match_stats  s
               INNER JOIN dim_players p ON s.player_id = p.player_id
        WHERE  p.team_id = t.team_id
               AND s.red_cards > 0
    )
ORDER BY
    players_with_red_cards DESC;


-- ============================================================
-- ████████████████████████████████████████████████████████████
-- SECTION 5: CTEs (Common Table Expressions)
-- ████████████████████████████████████████████████████████████
-- ============================================================

-- ─────────────────────────────────────────────────────────────
-- Q19: Player Performance Summary using CTE
-- Business Question: What is the overall performance profile of each player?
-- Concept: CTE (WITH clause)
-- Interview Tip: CTEs improve readability vs nested subqueries
--               and can be referenced multiple times.
-- ─────────────────────────────────────────────────────────────
WITH player_summary AS (
    SELECT
        s.player_id,
        COUNT(s.match_id)                        AS matches_played,
        SUM(s.goals)                             AS total_goals,
        SUM(s.assists)                           AS total_assists,
        SUM(s.goals) + SUM(s.assists)            AS goal_contributions,
        ROUND(AVG(s.player_rating), 2)           AS avg_rating,
        ROUND(AVG(s.performance_score), 2)       AS avg_performance_score,
        SUM(s.yellow_cards)                      AS yellow_cards,
        SUM(s.red_cards)                         AS red_cards,
        ROUND(SUM(s.distance_covered_km), 2)     AS total_distance_km,
        ROUND(AVG(s.pass_accuracy), 3)           AS avg_pass_accuracy,
        ROUND(AVG(s.offensive_contribution), 2)  AS avg_offensive,
        ROUND(AVG(s.defensive_contribution), 2)  AS avg_defensive
    FROM
        player_match_stats s
    WHERE
        s.minutes_played > 0
    GROUP BY
        s.player_id
)
SELECT
    p.player_name,
    t.team_name                   AS team,
    p.position,
    p.age,
    ps.matches_played,
    ps.total_goals,
    ps.total_assists,
    ps.goal_contributions,
    ps.avg_rating,
    ps.avg_performance_score,
    ps.yellow_cards,
    ps.red_cards,
    ps.total_distance_km,
    ps.avg_pass_accuracy,
    ps.avg_offensive,
    ps.avg_defensive
FROM
    player_summary ps
    INNER JOIN dim_players p ON ps.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id    = t.team_id
ORDER BY
    ps.avg_rating DESC,
    ps.goal_contributions DESC;

-- ─────────────────────────────────────────────────────────────
-- Q20: Multiple CTEs — Team Win Rate + Goal Difference Analysis
-- Business Question: Which teams were most dominant overall?
-- Concept: Multiple CTEs chained together
-- ─────────────────────────────────────────────────────────────
WITH team_results AS (
    -- Step 1: Aggregate match results per team
    SELECT
        s.team_id,
        COUNT(DISTINCT s.match_id)                              AS matches_played,
        SUM(CASE WHEN s.match_result = 'W' THEN 1 ELSE 0 END)  AS wins,
        SUM(CASE WHEN s.match_result = 'D' THEN 1 ELSE 0 END)  AS draws,
        SUM(CASE WHEN s.match_result = 'L' THEN 1 ELSE 0 END)  AS losses,
        SUM(s.goals)                                            AS goals_scored
    FROM
        player_match_stats s
    GROUP BY
        s.team_id
),
team_conceded AS (
    -- Step 2: Goals conceded (from opponent perspective)
    SELECT
        s.opponent_team_id        AS team_id,
        SUM(s.goals)              AS goals_conceded
    FROM
        player_match_stats s
    GROUP BY
        s.opponent_team_id
),
team_metrics AS (
    -- Step 3: Combine scored and conceded
    SELECT
        r.team_id,
        r.matches_played,
        r.wins,
        r.draws,
        r.losses,
        r.goals_scored,
        COALESCE(c.goals_conceded, 0)            AS goals_conceded,
        r.goals_scored - COALESCE(c.goals_conceded, 0) AS goal_difference,
        ROUND(r.wins * 100.0 / r.matches_played, 2)    AS win_rate_pct,
        r.wins * 3 + r.draws                           AS points
    FROM
        team_results r
        LEFT JOIN team_conceded c ON r.team_id = c.team_id
)
SELECT
    t.team_name,
    tm.matches_played,
    tm.wins,
    tm.draws,
    tm.losses,
    tm.goals_scored,
    tm.goals_conceded,
    tm.goal_difference,
    tm.win_rate_pct,
    tm.points
FROM
    team_metrics tm
    INNER JOIN dim_teams t ON tm.team_id = t.team_id
ORDER BY
    tm.points DESC,
    tm.goal_difference DESC,
    tm.goals_scored DESC;

-- ─────────────────────────────────────────────────────────────
-- Q21: xG Overperformers using CTE
-- Business Question: Which players are elite finishers (scoring beyond xG)?
-- Concept: CTE, Derived Metric, HAVING
-- ─────────────────────────────────────────────────────────────
WITH xg_analysis AS (
    SELECT
        s.player_id,
        SUM(s.goals)                AS actual_goals,
        ROUND(SUM(s.expected_goals_xg), 2) AS total_xg,
        ROUND(SUM(s.goals) - SUM(s.expected_goals_xg), 2) AS xg_overperformance,
        COUNT(s.match_id)           AS matches,
        ROUND(SUM(s.goals) / NULLIF(SUM(s.shots), 0) * 100, 2)
                                    AS conversion_rate_pct
    FROM
        player_match_stats s
    GROUP BY
        s.player_id
    HAVING
        SUM(s.goals) > 0
        AND SUM(s.shots) > 0
)
SELECT
    p.player_name,
    t.team_name                    AS team,
    p.position,
    xa.actual_goals,
    xa.total_xg,
    xa.xg_overperformance,
    xa.conversion_rate_pct,
    xa.matches,
    CASE
        WHEN xa.xg_overperformance >  3 THEN 'Elite Finisher'
        WHEN xa.xg_overperformance >  1 THEN 'Good Finisher'
        WHEN xa.xg_overperformance >= 0 THEN 'On Par'
        ELSE 'Underperforming'
    END                            AS finisher_category
FROM
    xg_analysis xa
    INNER JOIN dim_players p ON xa.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id    = t.team_id
ORDER BY
    xa.xg_overperformance DESC
LIMIT 20;


-- ============================================================
-- ████████████████████████████████████████████████████████████
-- SECTION 6: WINDOW FUNCTIONS & RANKING FUNCTIONS
-- ████████████████████████████████████████████████████████████
-- ============================================================

-- ─────────────────────────────────────────────────────────────
-- Q22: Rank players by goals within each position
-- Business Question: Who is the top goal scorer in each position?
-- Concept: ROW_NUMBER(), RANK(), DENSE_RANK() Window Functions
-- Interview Tip: ROW_NUMBER = no ties | RANK = ties skip numbers
--               DENSE_RANK = ties no skip
-- ─────────────────────────────────────────────────────────────
SELECT
    p.player_name,
    t.team_name         AS team,
    p.position,
    SUM(s.goals)        AS total_goals,
    SUM(s.assists)      AS total_assists,
    RANK()       OVER (PARTITION BY p.position ORDER BY SUM(s.goals) DESC)
                        AS rank_in_position,
    DENSE_RANK() OVER (PARTITION BY p.position ORDER BY SUM(s.goals) DESC)
                        AS dense_rank_in_position,
    ROW_NUMBER() OVER (PARTITION BY p.position ORDER BY SUM(s.goals) DESC, SUM(s.assists) DESC)
                        AS row_num_in_position
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON s.team_id   = t.team_id
GROUP BY
    p.player_name, t.team_name, p.position
ORDER BY
    p.position,
    total_goals DESC;

-- ─────────────────────────────────────────────────────────────
-- Q23: Running total of goals by tournament stage
-- Business Question: How did cumulative goal scoring build up across stages?
-- Concept: SUM() OVER (ORDER BY) — Running Total Window Function
-- ─────────────────────────────────────────────────────────────
WITH goals_by_stage AS (
    SELECT
        ts.stage_name,
        ts.stage_order,
        SUM(s.goals)           AS stage_goals,
        COUNT(DISTINCT m.match_id) AS stage_matches
    FROM
        player_match_stats s
        INNER JOIN dim_matches           m  ON s.match_id = m.match_id
        INNER JOIN dim_tournament_stages ts ON m.stage_id = ts.stage_id
    GROUP BY
        ts.stage_name, ts.stage_order
)
SELECT
    stage_name,
    stage_order,
    stage_goals,
    stage_matches,
    ROUND(stage_goals * 1.0 / stage_matches, 2)     AS goals_per_match,
    SUM(stage_goals) OVER (ORDER BY stage_order)    AS cumulative_goals,
    ROUND(
        stage_goals * 100.0 /
        SUM(stage_goals) OVER (), 2
    )                                               AS pct_of_total_goals
FROM
    goals_by_stage
ORDER BY
    stage_order;

-- ─────────────────────────────────────────────────────────────
-- Q24: Player rating percentile within position
-- Business Question: Where does each player rank percentile-wise in their position?
-- Concept: NTILE(), PERCENT_RANK() Window Functions
-- ─────────────────────────────────────────────────────────────
WITH player_avg_rating AS (
    SELECT
        s.player_id,
        ROUND(AVG(s.player_rating), 2) AS avg_rating,
        COUNT(s.match_id)              AS matches_played
    FROM
        player_match_stats s
    WHERE
        s.player_rating > 0
    GROUP BY
        s.player_id
    HAVING
        COUNT(s.match_id) >= 2
)
SELECT
    p.player_name,
    t.team_name                   AS team,
    p.position,
    par.avg_rating,
    par.matches_played,
    NTILE(4) OVER (
        PARTITION BY p.position
        ORDER BY par.avg_rating DESC
    )                             AS quartile,      -- 1 = top 25%
    ROUND(
        PERCENT_RANK() OVER (
            PARTITION BY p.position
            ORDER BY par.avg_rating ASC
        ) * 100, 1
    )                             AS percentile_rank -- 100 = best
FROM
    player_avg_rating par
    INNER JOIN dim_players p ON par.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id     = t.team_id
ORDER BY
    p.position,
    par.avg_rating DESC;

-- ─────────────────────────────────────────────────────────────
-- Q25: Match-by-match goal trend for top players (LAG/LEAD)
-- Business Question: How did top players' goal scoring evolve match by match?
-- Concept: LAG(), LEAD() Window Functions
-- ─────────────────────────────────────────────────────────────
WITH top_scorers_list AS (
    SELECT player_id
    FROM   player_match_stats
    GROUP  BY player_id
    ORDER  BY SUM(goals) DESC
    LIMIT  10
),
match_goals AS (
    SELECT
        s.player_id,
        m.match_date,
        ts.stage_name,
        s.goals                  AS match_goals,
        LAG(s.goals)  OVER (PARTITION BY s.player_id ORDER BY m.match_date)
                                 AS prev_match_goals,
        LEAD(s.goals) OVER (PARTITION BY s.player_id ORDER BY m.match_date)
                                 AS next_match_goals,
        SUM(s.goals)  OVER (PARTITION BY s.player_id ORDER BY m.match_date
                            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
                                 AS running_goal_total
    FROM
        player_match_stats s
        INNER JOIN dim_matches           m  ON s.match_id = m.match_id
        INNER JOIN dim_tournament_stages ts ON m.stage_id = ts.stage_id
    WHERE
        s.player_id IN (SELECT player_id FROM top_scorers_list)
)
SELECT
    p.player_name,
    t.team_name       AS team,
    mg.match_date,
    mg.stage_name,
    mg.match_goals,
    mg.prev_match_goals,
    mg.next_match_goals,
    mg.running_goal_total,
    CASE
        WHEN mg.goals  > COALESCE(mg.prev_match_goals, 0) THEN 'Improving'
        WHEN mg.goals  < COALESCE(mg.prev_match_goals, 0) THEN 'Declining'
        ELSE 'Stable'
    END               AS form_trend
FROM
    match_goals mg
    INNER JOIN dim_players p ON mg.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id    = t.team_id
ORDER BY
    p.player_name,
    mg.match_date;

-- ─────────────────────────────────────────────────────────────
-- Q26: Overall tournament top 10 leaderboard with ranking
-- Business Question: Who are the best all-around players of the tournament?
-- Concept: Window RANK(), composite scoring
-- ─────────────────────────────────────────────────────────────
WITH player_composite AS (
    SELECT
        s.player_id,
        COUNT(s.match_id)                       AS matches,
        ROUND(AVG(s.player_rating), 2)          AS avg_rating,
        SUM(s.goals)                            AS goals,
        SUM(s.assists)                          AS assists,
        ROUND(AVG(s.performance_score), 2)      AS avg_perf_score,
        ROUND(AVG(s.offensive_contribution), 2) AS avg_offensive,
        ROUND(AVG(s.defensive_contribution), 2) AS avg_defensive
    FROM
        player_match_stats s
    WHERE
        s.player_rating > 0
    GROUP BY
        s.player_id
    HAVING
        COUNT(s.match_id) >= 3
)
SELECT
    RANK() OVER (ORDER BY pc.avg_rating DESC, pc.goals DESC, pc.assists DESC)
                           AS overall_rank,
    p.player_name,
    t.team_name            AS team,
    p.position,
    p.age,
    pc.matches,
    pc.goals,
    pc.assists,
    pc.goals + pc.assists  AS goal_contributions,
    pc.avg_rating,
    pc.avg_perf_score,
    pc.avg_offensive,
    pc.avg_defensive
FROM
    player_composite pc
    INNER JOIN dim_players p ON pc.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id    = t.team_id
ORDER BY
    overall_rank
LIMIT 10;


-- ============================================================
-- ████████████████████████████████████████████████████████████
-- SECTION 7: CASE STATEMENTS
-- ████████████████████████████████████████████████████████████
-- ============================================================

-- ─────────────────────────────────────────────────────────────
-- Q27: Classify players by age group and performance tier
-- Business Question: How do performance tiers vary across age groups?
-- Concept: CASE WHEN, GROUP BY on CASE expression
-- ─────────────────────────────────────────────────────────────
SELECT
    CASE
        WHEN p.age BETWEEN 15 AND 21 THEN 'Under 21 (Youth)'
        WHEN p.age BETWEEN 22 AND 25 THEN '22-25 (Rising)'
        WHEN p.age BETWEEN 26 AND 29 THEN '26-29 (Prime)'
        WHEN p.age BETWEEN 30 AND 33 THEN '30-33 (Veteran)'
        ELSE '34+ (Senior)'
    END                                              AS age_group,
    CASE
        WHEN AVG(s.player_rating) >= 8.0 THEN 'Elite'
        WHEN AVG(s.player_rating) >= 6.5 THEN 'Good'
        WHEN AVG(s.player_rating) >= 5.0 THEN 'Average'
        WHEN AVG(s.player_rating) >  0   THEN 'Below Average'
        ELSE 'Inactive'
    END                                              AS performance_tier,
    COUNT(DISTINCT p.player_id)                      AS player_count,
    ROUND(AVG(s.player_rating), 2)                   AS avg_rating,
    SUM(s.goals)                                     AS total_goals,
    SUM(s.assists)                                   AS total_assists,
    ROUND(AVG(FORMAT(p.market_value_eur, 0)), 0)     AS avg_market_value_eur
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
WHERE
    s.minutes_played > 0
GROUP BY
    age_group, performance_tier
ORDER BY
    MIN(p.age),
    avg_rating DESC;

-- ─────────────────────────────────────────────────────────────
-- Q28: Player classification — Offensive / Defensive / Balanced
-- Business Question: How should players be categorized tactically?
-- Concept: CASE WHEN with multiple conditions
-- ─────────────────────────────────────────────────────────────
SELECT
    p.player_name,
    t.team_name                       AS team,
    p.position,
    ROUND(AVG(s.offensive_contribution), 2) AS avg_offensive,
    ROUND(AVG(s.defensive_contribution), 2) AS avg_defensive,
    CASE
        WHEN AVG(s.offensive_contribution) >= 60
             AND AVG(s.defensive_contribution) >= 60  THEN 'Complete Player'
        WHEN AVG(s.offensive_contribution) >= 60      THEN 'Offensive Specialist'
        WHEN AVG(s.defensive_contribution) >= 60      THEN 'Defensive Specialist'
        WHEN AVG(s.offensive_contribution) >= 40
             AND AVG(s.defensive_contribution) >= 40  THEN 'Balanced Contributor'
        ELSE 'Utility Player'
    END                               AS player_classification,
    ROUND(AVG(s.player_rating), 2)    AS avg_rating,
    COUNT(s.match_id)                 AS matches_played
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON s.team_id   = t.team_id
WHERE
    s.minutes_played > 0
GROUP BY
    p.player_name, t.team_name, p.position
HAVING
    COUNT(s.match_id) >= 2
ORDER BY
    player_classification,
    avg_rating DESC;

-- ─────────────────────────────────────────────────────────────
-- Q29: Discipline Risk Flag by player
-- Business Question: Which players are at suspension risk?
-- Concept: CASE WHEN for risk classification
-- ─────────────────────────────────────────────────────────────
SELECT
    p.player_name,
    t.team_name                       AS team,
    p.position,
    SUM(s.yellow_cards)               AS total_yellow_cards,
    SUM(s.red_cards)                  AS total_red_cards,
    SUM(s.fouls_committed)            AS total_fouls,
    CASE
        WHEN SUM(s.red_cards) >= 1       THEN 'HIGH RISK (Red Card)'
        WHEN SUM(s.yellow_cards) >= 4    THEN 'HIGH RISK (4+ Yellows)'
        WHEN SUM(s.yellow_cards) = 3     THEN 'MEDIUM RISK (3 Yellows)'
        WHEN SUM(s.yellow_cards) = 2     THEN 'LOW RISK (2 Yellows)'
        ELSE 'No Risk'
    END                               AS discipline_risk,
    COUNT(DISTINCT s.match_id)        AS matches_played
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON s.team_id   = t.team_id
GROUP BY
    p.player_name, t.team_name, p.position
HAVING
    SUM(s.yellow_cards) >= 2
    OR SUM(s.red_cards) >= 1
ORDER BY
    SUM(s.red_cards) DESC,
    SUM(s.yellow_cards) DESC;

-- ─────────────────────────────────────────────────────────────
-- Q30: Stadium usage and goal-scoring environment
-- Business Question: Which stadiums hosted the most goals?
-- Concept: CASE WHEN, GROUP BY, Multi-JOIN
-- ─────────────────────────────────────────────────────────────
SELECT
    st.stadium_name,
    st.city,
    COUNT(DISTINCT m.match_id)                  AS total_matches,
    SUM(s.goals)                                AS total_goals,
    ROUND(SUM(s.goals) * 1.0 / COUNT(DISTINCT m.match_id), 2)
                                                AS goals_per_match,
    CASE
        WHEN SUM(s.goals) / COUNT(DISTINCT m.match_id) >= 4 THEN 'High Scoring Venue'
        WHEN SUM(s.goals) / COUNT(DISTINCT m.match_id) >= 2.5 THEN 'Average Scoring Venue'
        ELSE 'Low Scoring Venue'
    END                                         AS venue_category,
    SUM(s.yellow_cards)                         AS total_yellow_cards
FROM
    player_match_stats s
    INNER JOIN dim_matches   m  ON s.match_id  = m.match_id
    INNER JOIN dim_stadiums  st ON m.stadium_id = st.stadium_id
GROUP BY
    st.stadium_name, st.city
ORDER BY
    goals_per_match DESC;


-- ============================================================
-- ████████████████████████████████████████████████████████████
-- SECTION 8: ADVANCED ANALYTICS QUERIES
-- ████████████████████████████████████████████████████████████
-- ============================================================

-- ─────────────────────────────────────────────────────────────
-- Q31: Player form analysis — last 3 matches vs overall
-- Business Question: Who is in the best form heading into the later rounds?
-- Concept: CTE, ROW_NUMBER(), conditional aggregation
-- ─────────────────────────────────────────────────────────────
WITH match_numbered AS (
    SELECT
        s.player_id,
        s.goals,
        s.assists,
        s.player_rating,
        m.match_date,
        ROW_NUMBER() OVER (
            PARTITION BY s.player_id
            ORDER BY m.match_date DESC
        ) AS match_recency_rank
    FROM
        player_match_stats s
        INNER JOIN dim_matches m ON s.match_id = m.match_id
    WHERE
        s.minutes_played > 0
),
form_summary AS (
    SELECT
        player_id,
        ROUND(AVG(CASE WHEN match_recency_rank <= 3 THEN player_rating END), 2)
                AS last3_avg_rating,
        ROUND(AVG(player_rating), 2)
                AS overall_avg_rating,
        SUM(CASE WHEN match_recency_rank <= 3 THEN goals ELSE 0 END)
                AS last3_goals,
        SUM(goals)
                AS overall_goals
    FROM match_numbered
    GROUP BY player_id
    HAVING COUNT(*) >= 3
)
SELECT
    p.player_name,
    t.team_name             AS team,
    p.position,
    fs.overall_avg_rating,
    fs.last3_avg_rating,
    ROUND(fs.last3_avg_rating - fs.overall_avg_rating, 2)
                            AS form_change,
    fs.last3_goals,
    fs.overall_goals,
    CASE
        WHEN fs.last3_avg_rating > fs.overall_avg_rating + 0.5 THEN 'Hot Form'
        WHEN fs.last3_avg_rating < fs.overall_avg_rating - 0.5 THEN 'Poor Form'
        ELSE 'Consistent'
    END                     AS form_status
FROM
    form_summary fs
    INNER JOIN dim_players p ON fs.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id    = t.team_id
WHERE
    fs.overall_avg_rating > 0
ORDER BY
    fs.last3_avg_rating DESC
LIMIT 20;

-- ─────────────────────────────────────────────────────────────
-- Q32: Value-for-money players (high rating, low market value)
-- Business Question: Which players are hidden gems with undervalued market prices?
-- Concept: CTEs, calculated metrics, ratio analysis
-- ─────────────────────────────────────────────────────────────
WITH player_perf AS (
    SELECT
        s.player_id,
        ROUND(AVG(s.player_rating), 2)     AS avg_rating,
        SUM(s.goals)                       AS total_goals,
        SUM(s.assists)                     AS total_assists,
        COUNT(s.match_id)                  AS matches_played
    FROM
        player_match_stats s
    WHERE
        s.player_rating > 0
    GROUP BY
        s.player_id
    HAVING
        COUNT(s.match_id) >= 3
)
SELECT
    p.player_name,
    t.team_name                      AS team,
    p.position,
    p.age,
    FORMAT(p.market_value_eur, 0)    AS market_value_eur,
    pp.avg_rating,
    pp.total_goals,
    pp.total_assists,
    pp.matches_played,
    ROUND(pp.avg_rating / (p.market_value_eur / 1000000.0), 4)
                                     AS rating_per_million_eur,
    CASE
        WHEN p.market_value_eur < 5000000  AND pp.avg_rating >= 7.0 THEN 'Hidden Gem'
        WHEN p.market_value_eur < 20000000 AND pp.avg_rating >= 7.5 THEN 'Undervalued'
        WHEN p.market_value_eur > 50000000 AND pp.avg_rating >= 8.0 THEN 'Worth the Price'
        WHEN p.market_value_eur > 50000000 AND pp.avg_rating < 7.0  THEN 'Overvalued'
        ELSE 'Fair Value'
    END                              AS valuation_status
FROM
    player_perf pp
    INNER JOIN dim_players p ON pp.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id    = t.team_id
ORDER BY
    rating_per_million_eur DESC
LIMIT 25;

-- ─────────────────────────────────────────────────────────────
-- Q33: Head-to-Head team comparison
-- Business Question: How did two specific teams compare in their matchup?
-- Concept: Self-JOIN / filtered aggregation
-- ─────────────────────────────────────────────────────────────
-- (Replace 'Spain' and 'France' with any two teams from the dataset)
WITH spain_stats AS (
    SELECT
        'Spain'                          AS team_name,
        SUM(s.goals)                     AS total_goals,
        SUM(s.assists)                   AS total_assists,
        ROUND(AVG(s.player_rating), 2)   AS avg_rating,
        SUM(s.shots)                     AS total_shots,
        ROUND(AVG(s.pass_accuracy), 3)   AS avg_pass_acc,
        SUM(s.tackles)                   AS total_tackles,
        SUM(s.yellow_cards)              AS yellow_cards,
        SUM(s.minutes_played)            AS total_minutes
    FROM player_match_stats s
         INNER JOIN dim_players p ON s.player_id = p.player_id
         INNER JOIN dim_teams   t ON s.team_id   = t.team_id
    WHERE t.team_name = 'Spain'
),
france_stats AS (
    SELECT
        'France'                         AS team_name,
        SUM(s.goals)                     AS total_goals,
        SUM(s.assists)                   AS total_assists,
        ROUND(AVG(s.player_rating), 2)   AS avg_rating,
        SUM(s.shots)                     AS total_shots,
        ROUND(AVG(s.pass_accuracy), 3)   AS avg_pass_acc,
        SUM(s.tackles)                   AS total_tackles,
        SUM(s.yellow_cards)              AS yellow_cards,
        SUM(s.minutes_played)            AS total_minutes
    FROM player_match_stats s
         INNER JOIN dim_players p ON s.player_id = p.player_id
         INNER JOIN dim_teams   t ON s.team_id   = t.team_id
    WHERE t.team_name = 'France'
)
SELECT * FROM spain_stats
UNION ALL
SELECT * FROM france_stats;

-- ─────────────────────────────────────────────────────────────
-- Q34: Passing performance — accuracy tiers by team
-- Business Question: Which teams have the best ball retention through passing?
-- Concept: CTE, CASE, GROUP BY
-- ─────────────────────────────────────────────────────────────
WITH team_passing AS (
    SELECT
        t.team_name,
        ROUND(AVG(s.pass_accuracy), 3)      AS avg_pass_accuracy,
        SUM(s.total_passes)                 AS total_passes,
        SUM(s.successful_passes)            AS successful_passes,
        SUM(s.key_passes)                   AS key_passes,
        COUNT(DISTINCT s.match_id)          AS matches_played
    FROM
        player_match_stats s
        INNER JOIN dim_teams t ON s.team_id = t.team_id
    WHERE
        s.minutes_played > 0
    GROUP BY
        t.team_name
)
SELECT
    team_name,
    avg_pass_accuracy,
    total_passes,
    successful_passes,
    key_passes,
    matches_played,
    ROUND(key_passes * 1.0 / matches_played, 2)   AS key_passes_per_match,
    CASE
        WHEN avg_pass_accuracy >= 0.85 THEN 'Excellent Passers'
        WHEN avg_pass_accuracy >= 0.75 THEN 'Good Passers'
        WHEN avg_pass_accuracy >= 0.65 THEN 'Average Passers'
        ELSE 'Below Average'
    END                                           AS passing_tier
FROM
    team_passing
ORDER BY
    avg_pass_accuracy DESC;

-- ─────────────────────────────────────────────────────────────
-- Q35: Physical endurance leaders — top distance covered
-- Business Question: Who are the hardest-running players?
-- Concept: CTE, Window Function, RANK()
-- ─────────────────────────────────────────────────────────────
WITH physical_stats AS (
    SELECT
        s.player_id,
        SUM(s.distance_covered_km)          AS total_distance_km,
        SUM(s.sprint_distance_km)           AS total_sprint_km,
        ROUND(AVG(s.top_speed_kmh), 2)      AS avg_top_speed,
        ROUND(AVG(s.stamina_score), 2)      AS avg_stamina,
        SUM(s.accelerations)                AS total_accelerations,
        COUNT(s.match_id)                   AS matches
    FROM
        player_match_stats s
    WHERE
        s.distance_covered_km > 0
    GROUP BY
        s.player_id
)
SELECT
    RANK() OVER (ORDER BY ps.total_distance_km DESC) AS distance_rank,
    p.player_name,
    t.team_name                 AS team,
    p.position,
    ROUND(ps.total_distance_km, 2)  AS total_distance_km,
    ROUND(ps.total_sprint_km, 2)    AS total_sprint_km,
    ps.avg_top_speed,
    ps.avg_stamina,
    ps.total_accelerations,
    ps.matches,
    ROUND(ps.total_distance_km / ps.matches, 2) AS km_per_match
FROM
    physical_stats ps
    INNER JOIN dim_players p ON ps.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id    = t.team_id
ORDER BY
    distance_rank
LIMIT 15;

-- ─────────────────────────────────────────────────────────────
-- Q36: Clutch performers in knockout stage
-- Business Question: Who performed best when it mattered most?
-- Concept: CTE, CASE, JOIN with tournament_stages
-- ─────────────────────────────────────────────────────────────
WITH knockout_perf AS (
    SELECT
        s.player_id,
        ROUND(AVG(s.player_rating), 2)   AS knockout_avg_rating,
        SUM(s.goals)                     AS knockout_goals,
        SUM(s.assists)                   AS knockout_assists,
        ROUND(AVG(s.clutch_performance_score), 2)
                                         AS avg_clutch_score,
        COUNT(s.match_id)                AS knockout_matches
    FROM
        player_match_stats s
        INNER JOIN dim_matches           m  ON s.match_id = m.match_id
        INNER JOIN dim_tournament_stages ts ON m.stage_id = ts.stage_id
    WHERE
        ts.is_knockout = TRUE
        AND s.minutes_played >= 45
    GROUP BY
        s.player_id
    HAVING
        COUNT(s.match_id) >= 2
),
overall_perf AS (
    SELECT
        s.player_id,
        ROUND(AVG(s.player_rating), 2)   AS overall_avg_rating
    FROM
        player_match_stats s
    WHERE
        s.player_rating > 0
    GROUP BY
        s.player_id
)
SELECT
    p.player_name,
    t.team_name                  AS team,
    p.position,
    kp.knockout_avg_rating,
    op.overall_avg_rating,
    ROUND(kp.knockout_avg_rating - op.overall_avg_rating, 2)
                                 AS clutch_uplift,
    kp.knockout_goals,
    kp.knockout_assists,
    kp.avg_clutch_score,
    kp.knockout_matches
FROM
    knockout_perf kp
    INNER JOIN overall_perf op  ON kp.player_id = op.player_id
    INNER JOIN dim_players  p   ON kp.player_id = p.player_id
    INNER JOIN dim_teams    t   ON p.team_id    = t.team_id
ORDER BY
    kp.avg_clutch_score DESC,
    clutch_uplift DESC
LIMIT 15;

-- ─────────────────────────────────────────────────────────────
-- Q37: Top assist providers with their recipients (creativity)
-- Business Question: Who are the most creative players?
-- Concept: CTE, RANK(), multiple metrics
-- ─────────────────────────────────────────────────────────────
WITH assist_leaders AS (
    SELECT
        s.player_id,
        SUM(s.assists)                      AS total_assists,
        ROUND(SUM(s.expected_assists_xa), 2) AS total_xa,
        SUM(s.key_passes)                   AS total_key_passes,
        ROUND(AVG(s.creativity_score), 2)   AS avg_creativity,
        ROUND(AVG(s.possession_impact), 2)  AS avg_possession_impact,
        COUNT(s.match_id)                   AS matches_played
    FROM
        player_match_stats s
    GROUP BY
        s.player_id
    HAVING
        SUM(s.assists) > 0
)
SELECT
    RANK() OVER (ORDER BY al.total_assists DESC, al.avg_creativity DESC)
                            AS assist_rank,
    p.player_name,
    t.team_name             AS team,
    p.position,
    al.total_assists,
    al.total_xa,
    ROUND(al.total_assists - al.total_xa, 2)
                            AS xa_overperformance,
    al.total_key_passes,
    al.avg_creativity,
    al.avg_possession_impact,
    al.matches_played,
    ROUND(al.total_assists * 1.0 / al.matches_played, 3)
                            AS assists_per_match
FROM
    assist_leaders al
    INNER JOIN dim_players p ON al.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id    = t.team_id
ORDER BY
    assist_rank
LIMIT 15;

-- ─────────────────────────────────────────────────────────────
-- Q38: Team consistency — standard deviation of ratings
-- Business Question: Which teams perform most consistently?
-- Concept: STDDEV(), CTE, CASE
-- ─────────────────────────────────────────────────────────────
WITH team_consistency AS (
    SELECT
        t.team_name,
        COUNT(DISTINCT s.match_id)          AS matches_played,
        ROUND(AVG(s.player_rating), 2)      AS avg_team_rating,
        ROUND(STDDEV(s.player_rating), 3)   AS rating_stddev,
        MIN(s.player_rating)                AS min_rating,
        MAX(s.player_rating)                AS max_rating
    FROM
        player_match_stats s
        INNER JOIN dim_teams t ON s.team_id = t.team_id
    WHERE
        s.player_rating > 0
    GROUP BY
        t.team_name
    HAVING
        COUNT(DISTINCT s.match_id) >= 3
)
SELECT
    team_name,
    matches_played,
    avg_team_rating,
    rating_stddev,
    min_rating,
    max_rating,
    ROUND(max_rating - min_rating, 2)       AS rating_range,
    CASE
        WHEN rating_stddev < 0.5  THEN 'Very Consistent'
        WHEN rating_stddev < 1.0  THEN 'Consistent'
        WHEN rating_stddev < 1.5  THEN 'Moderate'
        ELSE 'Inconsistent'
    END                                     AS consistency_label
FROM
    team_consistency
ORDER BY
    avg_team_rating DESC,
    rating_stddev ASC;

-- ─────────────────────────────────────────────────────────────
-- Q39: Pivot-style analysis — Goals by position and tournament stage
-- Business Question: How does offensive output vary by position across stages?
-- Concept: Conditional Aggregation (CASE inside SUM — simulates PIVOT)
-- ─────────────────────────────────────────────────────────────
SELECT
    p.position,
    SUM(CASE WHEN ts.stage_name = 'Group Stage'    THEN s.goals ELSE 0 END)
                                    AS group_stage_goals,
    SUM(CASE WHEN ts.stage_name = 'Round of 32'    THEN s.goals ELSE 0 END)
                                    AS round_of_32_goals,
    SUM(CASE WHEN ts.stage_name = 'Round of 16'    THEN s.goals ELSE 0 END)
                                    AS round_of_16_goals,
    SUM(CASE WHEN ts.stage_name = 'Quarter Finals' THEN s.goals ELSE 0 END)
                                    AS quarter_final_goals,
    SUM(CASE WHEN ts.stage_name = 'Semi Finals'    THEN s.goals ELSE 0 END)
                                    AS semi_final_goals,
    SUM(CASE WHEN ts.stage_name = 'Final'          THEN s.goals ELSE 0 END)
                                    AS final_goals,
    SUM(s.goals)                    AS total_goals
FROM
    player_match_stats s
    INNER JOIN dim_players           p  ON s.player_id = p.player_id
    INNER JOIN dim_matches           m  ON s.match_id  = m.match_id
    INNER JOIN dim_tournament_stages ts ON m.stage_id  = ts.stage_id
GROUP BY
    p.position
ORDER BY
    total_goals DESC;

-- ─────────────────────────────────────────────────────────────
-- Q40: Tournament MVP candidate — composite score ranking
-- Business Question: Who should be named Tournament MVP?
-- Concept: CTEs, composite scoring, RANK()
-- ─────────────────────────────────────────────────────────────
WITH mvp_metrics AS (
    SELECT
        s.player_id,
        COUNT(s.match_id)                           AS matches,
        ROUND(AVG(s.player_rating), 3)              AS avg_rating,
        SUM(s.goals)                                AS goals,
        SUM(s.assists)                              AS assists,
        ROUND(AVG(s.performance_score), 2)          AS avg_perf_score,
        ROUND(AVG(s.offensive_contribution), 2)     AS avg_offensive,
        ROUND(AVG(s.defensive_contribution), 2)     AS avg_defensive,
        ROUND(AVG(s.consistency_score), 2)          AS avg_consistency,
        ROUND(AVG(s.clutch_performance_score), 2)   AS avg_clutch,
        SUM(s.yellow_cards)                         AS yellow_cards,
        SUM(s.red_cards)                            AS red_cards,
        -- Composite MVP Score (weighted formula)
        ROUND(
            (AVG(s.player_rating) * 30)
            + (SUM(s.goals) * 5)
            + (SUM(s.assists) * 3)
            + (AVG(s.performance_score) * 20)
            + (AVG(s.consistency_score) * 10)
            + (AVG(s.clutch_performance_score) * 15)
            - (SUM(s.yellow_cards) * 2)
            - (SUM(s.red_cards) * 10),
        2)                                          AS mvp_composite_score
    FROM
        player_match_stats s
    WHERE
        s.player_rating > 0
    GROUP BY
        s.player_id
    HAVING
        COUNT(s.match_id) >= 4
)
SELECT
    RANK() OVER (ORDER BY mm.mvp_composite_score DESC)
                            AS mvp_rank,
    p.player_name,
    t.team_name             AS team,
    p.position,
    p.age,
    mm.matches,
    mm.goals,
    mm.assists,
    mm.goals + mm.assists   AS goal_contributions,
    mm.avg_rating,
    mm.avg_perf_score,
    mm.avg_offensive,
    mm.avg_defensive,
    mm.avg_consistency,
    mm.avg_clutch,
    mm.yellow_cards,
    mm.mvp_composite_score
FROM
    mvp_metrics mm
    INNER JOIN dim_players p ON mm.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id    = t.team_id
ORDER BY
    mvp_rank
LIMIT 10;

-- ============================================================
-- END OF QUERIES FILE
-- Total Queries: 40
-- Concepts: SELECT, WHERE, GROUP BY, HAVING, ORDER BY,
--           Aggregate Functions, INNER/LEFT JOIN,
--           Subqueries, Correlated Subqueries, CTEs,
--           Window Functions (ROW_NUMBER, RANK, DENSE_RANK,
--           NTILE, PERCENT_RANK, LAG, LEAD, SUM OVER,
--           Running Totals), CASE Statements, PIVOT simulation
-- ============================================================
