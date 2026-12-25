-- ============================================================
-- FIFA WORLD CUP 2026 PLAYER PERFORMANCE ANALYTICS
-- Phase 5 — SQL Project
-- File: 05_views.sql
-- Purpose: Reusable SQL Views for Power BI & Reporting
-- ============================================================

USE fifa_world_cup_2026;

-- ============================================================
-- DROP VIEWS (clean re-run)
-- ============================================================
DROP VIEW IF EXISTS vw_player_tournament_summary;
DROP VIEW IF EXISTS vw_team_performance_summary;
DROP VIEW IF EXISTS vw_top_scorers;
DROP VIEW IF EXISTS vw_top_assisters;
DROP VIEW IF EXISTS vw_goalkeeper_stats;
DROP VIEW IF EXISTS vw_discipline_summary;
DROP VIEW IF EXISTS vw_physical_performance;
DROP VIEW IF EXISTS vw_match_summary;
DROP VIEW IF EXISTS vw_mvp_leaderboard;
DROP VIEW IF EXISTS vw_position_benchmarks;

-- ============================================================
-- VIEW 1: Player Tournament Summary
-- Purpose: Complete per-player tournament statistics
--          Used by Power BI Player Performance page
-- ============================================================
CREATE VIEW vw_player_tournament_summary AS
SELECT
    p.player_id,
    p.player_name,
    t.team_name                              AS team,
    p.nationality,
    p.position,
    p.age,
    p.preferred_foot,
    p.height_cm,
    p.weight_kg,
    p.club_name,
    FORMAT(p.market_value_eur, 0)            AS market_value_eur,
    p.player_of_match_awards,
    p.tournament_rating,

    -- Match participation
    COUNT(s.match_id)                        AS matches_played,
    SUM(s.minutes_played)                    AS total_minutes_played,

    -- Attacking
    SUM(s.goals)                             AS total_goals,
    SUM(s.assists)                           AS total_assists,
    SUM(s.goals) + SUM(s.assists)            AS goal_contributions,
    SUM(s.shots)                             AS total_shots,
    SUM(s.shots_on_target)                   AS total_shots_on_target,
    ROUND(SUM(s.expected_goals_xg), 2)       AS total_xg,
    ROUND(SUM(s.expected_assists_xa), 2)     AS total_xa,
    ROUND(SUM(s.goals) / NULLIF(SUM(s.shots), 0) * 100, 2)
                                             AS shot_conversion_pct,

    -- Passing
    SUM(s.total_passes)                      AS total_passes,
    SUM(s.successful_passes)                 AS successful_passes,
    ROUND(AVG(s.pass_accuracy), 3)           AS avg_pass_accuracy,
    SUM(s.key_passes)                        AS total_key_passes,

    -- Defensive
    SUM(s.tackles)                           AS total_tackles,
    SUM(s.interceptions)                     AS total_interceptions,
    SUM(s.clearances)                        AS total_clearances,
    SUM(s.blocks)                            AS total_blocks,
    SUM(s.aerial_duels_won)                  AS total_aerial_won,

    -- Discipline
    SUM(s.yellow_cards)                      AS total_yellow_cards,
    SUM(s.red_cards)                         AS total_red_cards,
    SUM(s.fouls_committed)                   AS total_fouls_committed,

    -- Physical
    ROUND(SUM(s.distance_covered_km), 2)     AS total_distance_km,
    ROUND(MAX(s.top_speed_kmh), 2)           AS max_speed_kmh,
    ROUND(AVG(s.stamina_score), 2)           AS avg_stamina_score,

    -- Performance Scores
    ROUND(AVG(s.player_rating), 2)           AS avg_player_rating,
    ROUND(AVG(s.performance_score), 2)       AS avg_performance_score,
    ROUND(AVG(s.offensive_contribution), 2)  AS avg_offensive_contribution,
    ROUND(AVG(s.defensive_contribution), 2)  AS avg_defensive_contribution,
    ROUND(AVG(s.creativity_score), 2)        AS avg_creativity_score,
    ROUND(AVG(s.consistency_score), 2)       AS avg_consistency_score,
    ROUND(AVG(s.clutch_performance_score),2) AS avg_clutch_score

FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id   = t.team_id
WHERE
    s.minutes_played > 0
GROUP BY
    p.player_id, p.player_name, t.team_name, p.nationality,
    p.position, p.age, p.preferred_foot, p.height_cm, p.weight_kg,
    p.club_name, p.market_value_eur, p.player_of_match_awards, p.tournament_rating;

-- ============================================================
-- VIEW 2: Team Performance Summary
-- Purpose: Team-level aggregated tournament performance
--          Used by Power BI Team Performance page
-- ============================================================
CREATE VIEW vw_team_performance_summary AS
WITH team_wins AS (
    SELECT
        team_id,
        COUNT(DISTINCT match_id)                                AS matches_played,
        SUM(CASE WHEN match_result = 'W' THEN 1 ELSE 0 END)    AS wins,
        SUM(CASE WHEN match_result = 'D' THEN 1 ELSE 0 END)    AS draws,
        SUM(CASE WHEN match_result = 'L' THEN 1 ELSE 0 END)    AS losses,
        SUM(goals)                                              AS goals_scored,
        SUM(assists)                                            AS assists,
        SUM(yellow_cards)                                       AS yellow_cards,
        SUM(red_cards)                                          AS red_cards,
        SUM(shots)                                              AS total_shots,
        ROUND(AVG(player_rating), 2)                            AS avg_player_rating,
        ROUND(AVG(pass_accuracy), 3)                            AS avg_pass_accuracy,
        SUM(tackles)                                            AS total_tackles,
        ROUND(SUM(distance_covered_km), 2)                      AS total_distance_km
    FROM player_match_stats
    GROUP BY team_id
)
SELECT
    t.team_name,
    t.nationality,
    tw.matches_played,
    tw.wins,
    tw.draws,
    tw.losses,
    tw.wins * 3 + tw.draws                              AS total_points,
    ROUND(tw.wins * 100.0 / tw.matches_played, 2)       AS win_rate_pct,
    tw.goals_scored,
    tw.assists,
    ROUND(tw.goals_scored * 1.0 / tw.matches_played, 2) AS goals_per_match,
    tw.total_shots,
    ROUND(tw.goals_scored * 100.0 / NULLIF(tw.total_shots, 0), 2)
                                                        AS shot_conversion_pct,
    tw.yellow_cards,
    tw.red_cards,
    tw.avg_player_rating,
    tw.avg_pass_accuracy,
    tw.total_tackles,
    tw.total_distance_km
FROM
    team_wins tw
    INNER JOIN dim_teams t ON tw.team_id = t.team_id;

-- ============================================================
-- VIEW 3: Top Goal Scorers Leaderboard
-- Purpose: Tournament top scorers with xG analysis
--          Used by Power BI Goals & Assists page
-- ============================================================
CREATE VIEW vw_top_scorers AS
SELECT
    RANK() OVER (ORDER BY SUM(s.goals) DESC, SUM(s.shots_on_target) DESC)
                                             AS goal_rank,
    p.player_name,
    t.team_name                              AS team,
    p.position,
    p.age,
    p.nationality,
    SUM(s.goals)                             AS total_goals,
    SUM(s.assists)                           AS total_assists,
    SUM(s.shots)                             AS total_shots,
    SUM(s.shots_on_target)                   AS shots_on_target,
    ROUND(SUM(s.expected_goals_xg), 2)       AS total_xg,
    ROUND(SUM(s.goals) - SUM(s.expected_goals_xg), 2)
                                             AS xg_overperformance,
    ROUND(SUM(s.goals) / NULLIF(SUM(s.shots), 0) * 100, 2)
                                             AS conversion_rate_pct,
    COUNT(s.match_id)                        AS matches_played,
    ROUND(SUM(s.goals) * 1.0 / COUNT(s.match_id), 3)
                                             AS goals_per_match
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON s.team_id   = t.team_id
GROUP BY
    p.player_name, t.team_name, p.position, p.age, p.nationality;

-- ============================================================
-- VIEW 4: Top Assist Providers Leaderboard
-- Purpose: Tournament top assisters with creativity metrics
-- ============================================================
CREATE VIEW vw_top_assisters AS
SELECT
    RANK() OVER (ORDER BY SUM(s.assists) DESC, SUM(s.key_passes) DESC)
                                             AS assist_rank,
    p.player_name,
    t.team_name                              AS team,
    p.position,
    p.age,
    p.nationality,
    SUM(s.assists)                           AS total_assists,
    SUM(s.goals)                             AS total_goals,
    ROUND(SUM(s.expected_assists_xa), 2)     AS total_xa,
    ROUND(SUM(s.assists) - SUM(s.expected_assists_xa), 2)
                                             AS xa_overperformance,
    SUM(s.key_passes)                        AS total_key_passes,
    ROUND(AVG(s.creativity_score), 2)        AS avg_creativity,
    ROUND(AVG(s.possession_impact), 2)       AS avg_possession_impact,
    COUNT(s.match_id)                        AS matches_played,
    ROUND(SUM(s.assists) * 1.0 / COUNT(s.match_id), 3)
                                             AS assists_per_match
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON s.team_id   = t.team_id
GROUP BY
    p.player_name, t.team_name, p.position, p.age, p.nationality;

-- ============================================================
-- VIEW 5: Goalkeeper Performance
-- Purpose: Specialized GK analysis view
--          Used by Power BI Goalkeeper Analysis section
-- ============================================================
CREATE VIEW vw_goalkeeper_stats AS
SELECT
    p.player_name,
    t.team_name                              AS team,
    p.nationality,
    p.age,
    p.height_cm,
    FORMAT(p.market_value_eur, 0)            AS market_value_eur,
    COUNT(s.match_id)                        AS matches_played,
    SUM(s.minutes_played)                    AS total_minutes,
    SUM(s.saves)                             AS total_saves,
    SUM(s.goals_conceded)                    AS goals_conceded,
    SUM(s.clean_sheet)                       AS clean_sheets,
    SUM(s.penalty_saves)                     AS penalty_saves,
    SUM(s.punches)                           AS total_punches,
    ROUND(
        SUM(s.saves) * 100.0 / NULLIF(SUM(s.saves) + SUM(s.goals_conceded), 0),
    2)                                       AS save_pct,
    ROUND(SUM(s.goals_conceded) * 1.0 / COUNT(s.match_id), 2)
                                             AS goals_conceded_per_match,
    ROUND(AVG(s.player_rating), 2)           AS avg_rating
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id   = t.team_id
WHERE
    p.position = 'Goalkeeper'
    AND s.minutes_played > 0
GROUP BY
    p.player_name, t.team_name, p.nationality, p.age, p.height_cm, p.market_value_eur
HAVING
    COUNT(s.match_id) >= 1;

-- ============================================================
-- VIEW 6: Discipline Summary
-- Purpose: Cards and fouls analysis across teams and positions
--          Used by Power BI Discipline page
-- ============================================================
CREATE VIEW vw_discipline_summary AS
SELECT
    p.player_name,
    t.team_name                             AS team,
    p.position,
    p.nationality,
    SUM(s.yellow_cards)                     AS total_yellow_cards,
    SUM(s.red_cards)                        AS total_red_cards,
    SUM(s.fouls_committed)                  AS total_fouls_committed,
    SUM(s.fouls_suffered)                   AS total_fouls_suffered,
    COUNT(s.match_id)                       AS matches_played,
    ROUND(SUM(s.fouls_committed) * 1.0 / COUNT(s.match_id), 2)
                                            AS fouls_per_match,
    CASE
        WHEN SUM(s.red_cards) >= 1       THEN 'HIGH RISK'
        WHEN SUM(s.yellow_cards) >= 4    THEN 'HIGH RISK'
        WHEN SUM(s.yellow_cards) = 3     THEN 'MEDIUM RISK'
        WHEN SUM(s.yellow_cards) = 2     THEN 'LOW RISK'
        ELSE 'No Risk'
    END                                     AS discipline_risk_flag
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id   = t.team_id
GROUP BY
    p.player_name, t.team_name, p.position, p.nationality;

-- ============================================================
-- VIEW 7: Physical Performance
-- Purpose: Athletic metrics for Power BI Physical page
-- ============================================================
CREATE VIEW vw_physical_performance AS
SELECT
    p.player_name,
    t.team_name                              AS team,
    p.position,
    p.age,
    p.height_cm,
    p.weight_kg,
    COUNT(s.match_id)                        AS matches_played,
    ROUND(SUM(s.distance_covered_km), 2)     AS total_distance_km,
    ROUND(AVG(s.distance_covered_km), 2)     AS avg_distance_per_match,
    ROUND(SUM(s.sprint_distance_km), 2)      AS total_sprint_km,
    ROUND(MAX(s.top_speed_kmh), 2)           AS max_speed_kmh,
    ROUND(AVG(s.stamina_score), 2)           AS avg_stamina,
    SUM(s.accelerations)                     AS total_accelerations,
    SUM(s.decelerations)                     AS total_decelerations
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id   = t.team_id
WHERE
    s.distance_covered_km > 0
GROUP BY
    p.player_name, t.team_name, p.position, p.age, p.height_cm, p.weight_kg;

-- ============================================================
-- VIEW 8: Match Summary
-- Purpose: Match-level data for timeline and match analysis
-- ============================================================
CREATE VIEW vw_match_summary AS
SELECT
    m.match_id,
    m.match_date,
    ts.stage_name,
    ts.stage_order,
    ts.is_knockout,
    ht.team_name            AS home_team,
    at.team_name            AS away_team,
    m.goals_home_team,
    m.goals_away_team,
    m.goals_home_team + m.goals_away_team
                            AS total_goals_in_match,
    CASE
        WHEN m.goals_home_team > m.goals_away_team THEN ht.team_name
        WHEN m.goals_home_team < m.goals_away_team THEN at.team_name
        ELSE 'Draw'
    END                     AS match_winner,
    ABS(m.goals_home_team - m.goals_away_team)
                            AS goal_margin,
    s.stadium_name,
    s.city
FROM
    dim_matches           m
    INNER JOIN dim_tournament_stages ts ON m.stage_id     = ts.stage_id
    INNER JOIN dim_teams             ht ON m.home_team_id = ht.team_id
    INNER JOIN dim_teams             at ON m.away_team_id = at.team_id
    INNER JOIN dim_stadiums           s ON m.stadium_id   = s.stadium_id;

-- ============================================================
-- VIEW 9: MVP Leaderboard
-- Purpose: Composite MVP scoring for executive dashboard
-- ============================================================
CREATE VIEW vw_mvp_leaderboard AS
SELECT
    RANK() OVER (
        ORDER BY
            (AVG(s.player_rating) * 30)
            + (SUM(s.goals) * 5)
            + (SUM(s.assists) * 3)
            + (AVG(s.performance_score) * 20)
            + (AVG(s.consistency_score) * 10)
            + (AVG(s.clutch_performance_score) * 15)
            - (SUM(s.yellow_cards) * 2)
            - (SUM(s.red_cards) * 10) DESC
    )                                            AS mvp_rank,
    p.player_name,
    t.team_name                                  AS team,
    p.position,
    p.age,
    p.nationality,
    FORMAT(p.market_value_eur, 0)                AS market_value_eur,
    p.player_of_match_awards                     AS potm_awards,
    COUNT(s.match_id)                            AS matches_played,
    SUM(s.goals)                                 AS total_goals,
    SUM(s.assists)                               AS total_assists,
    SUM(s.goals) + SUM(s.assists)                AS goal_contributions,
    ROUND(AVG(s.player_rating), 2)               AS avg_rating,
    ROUND(AVG(s.performance_score), 2)           AS avg_perf_score,
    ROUND(AVG(s.offensive_contribution), 2)      AS avg_offensive,
    ROUND(AVG(s.defensive_contribution), 2)      AS avg_defensive,
    ROUND(AVG(s.consistency_score), 2)           AS avg_consistency,
    ROUND(AVG(s.clutch_performance_score), 2)    AS avg_clutch,
    SUM(s.yellow_cards)                          AS yellow_cards,
    ROUND(
        (AVG(s.player_rating) * 30)
        + (SUM(s.goals) * 5)
        + (SUM(s.assists) * 3)
        + (AVG(s.performance_score) * 20)
        + (AVG(s.consistency_score) * 10)
        + (AVG(s.clutch_performance_score) * 15)
        - (SUM(s.yellow_cards) * 2)
        - (SUM(s.red_cards) * 10),
    2)                                           AS mvp_composite_score
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id   = t.team_id
WHERE
    s.player_rating > 0
GROUP BY
    p.player_id, p.player_name, t.team_name, p.position, p.age,
    p.nationality, p.market_value_eur, p.player_of_match_awards
HAVING
    COUNT(s.match_id) >= 4;

-- ============================================================
-- VIEW 10: Position Benchmarks
-- Purpose: Average stats per position — used for comparison
--          Used as reference in player cards and Power BI tooltips
-- ============================================================
CREATE VIEW vw_position_benchmarks AS
SELECT
    p.position,
    COUNT(DISTINCT p.player_id)               AS total_players,
    ROUND(AVG(s.goals), 4)                    AS benchmark_goals_per_match,
    ROUND(AVG(s.assists), 4)                  AS benchmark_assists_per_match,
    ROUND(AVG(s.tackles), 4)                  AS benchmark_tackles_per_match,
    ROUND(AVG(s.interceptions), 4)            AS benchmark_interceptions,
    ROUND(AVG(s.pass_accuracy), 4)            AS benchmark_pass_accuracy,
    ROUND(AVG(s.player_rating), 2)            AS benchmark_player_rating,
    ROUND(AVG(s.distance_covered_km), 2)      AS benchmark_distance_km,
    ROUND(AVG(s.offensive_contribution), 2)   AS benchmark_offensive_contribution,
    ROUND(AVG(s.defensive_contribution), 2)   AS benchmark_defensive_contribution,
    ROUND(AVG(p.market_value_eur), 0)         AS avg_market_value_eur
FROM
    player_match_stats s
    INNER JOIN dim_players p ON s.player_id = p.player_id
WHERE
    s.minutes_played > 0
GROUP BY
    p.position;

-- ============================================================
-- VERIFY ALL VIEWS
-- ============================================================
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- Quick spot-check
SELECT * FROM vw_team_performance_summary ORDER BY total_points DESC LIMIT 5;
SELECT * FROM vw_top_scorers               WHERE total_goals > 0 ORDER BY goal_rank LIMIT 5;
SELECT * FROM vw_mvp_leaderboard           ORDER BY mvp_rank LIMIT 5;

-- ============================================================
-- END OF VIEWS FILE
-- Total Views: 10
-- ============================================================
