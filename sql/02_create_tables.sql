-- ============================================================
-- FIFA WORLD CUP 2026 PLAYER PERFORMANCE ANALYTICS
-- Phase 5 — SQL Project
-- File: 02_create_tables.sql
-- Purpose: Table Creation with Constraints & Normalization
-- ============================================================

USE fifa_world_cup_2026;

-- ============================================================
-- NOTE ON DESIGN:
-- The original dataset is a single flat table with 75 columns.
-- We normalize it into a Star Schema with:
--   - 1 Fact Table:   player_match_stats
--   - 5 Dimension Tables:
--       dim_players     → Player profile data
--       dim_matches     → Match-level data
--       dim_teams       → Team information
--       dim_stadiums    → Stadium/venue data
--       dim_tournament  → Tournament stage reference
-- This design supports efficient querying for analytics &
-- mirrors real-world data warehousing best practices.
-- ============================================================

-- ============================================================
-- DROP TABLES (if re-running the script)
-- Always drop child tables before parent tables
-- ============================================================

DROP TABLE IF EXISTS player_match_stats;
DROP TABLE IF EXISTS dim_players;
DROP TABLE IF EXISTS dim_matches;
DROP TABLE IF EXISTS dim_teams;
DROP TABLE IF EXISTS dim_stadiums;
DROP TABLE IF EXISTS dim_tournament_stages;

-- ============================================================
-- DIMENSION TABLE 1: dim_tournament_stages
-- Stores tournament stage reference data
-- ============================================================

CREATE TABLE dim_tournament_stages (
    stage_id        INT          AUTO_INCREMENT PRIMARY KEY,
    stage_name      VARCHAR(50)  NOT NULL UNIQUE,
    stage_order     INT          NOT NULL,    -- 1=Group Stage, 7=Final
    is_knockout     BOOLEAN      NOT NULL DEFAULT FALSE,

    CONSTRAINT chk_stage_order CHECK (stage_order BETWEEN 1 AND 7)
);

-- Insert reference data
INSERT INTO dim_tournament_stages (stage_name, stage_order, is_knockout) VALUES
    ('Group Stage',       1, FALSE),
    ('Round of 32',       2, TRUE),
    ('Round of 16',       3, TRUE),
    ('Quarter Finals',    4, TRUE),
    ('Semi Finals',       5, TRUE),
    ('Third Place Match', 6, TRUE),
    ('Final',             7, TRUE);

-- ============================================================
-- DIMENSION TABLE 2: dim_stadiums
-- Stores unique stadium/venue information
-- ============================================================

CREATE TABLE dim_stadiums (
    stadium_id      INT           AUTO_INCREMENT PRIMARY KEY,
    stadium_name    VARCHAR(150)  NOT NULL,
    city            VARCHAR(100)  NOT NULL,

    CONSTRAINT uq_stadium_city UNIQUE (stadium_name, city)
);

-- ============================================================
-- DIMENSION TABLE 3: dim_teams
-- Stores national team information
-- ============================================================

CREATE TABLE dim_teams (
    team_id         INT           AUTO_INCREMENT PRIMARY KEY,
    team_name       VARCHAR(100)  NOT NULL UNIQUE,
    nationality     VARCHAR(100)  NOT NULL
);

-- ============================================================
-- DIMENSION TABLE 4: dim_players
-- Stores player profile & biographical data
-- One row per unique player
-- ============================================================

CREATE TABLE dim_players (
    player_id           VARCHAR(10)   PRIMARY KEY,
    player_name         VARCHAR(150)  NOT NULL,
    age                 TINYINT       NOT NULL,
    nationality         VARCHAR(100)  NOT NULL,
    team_id             INT           NOT NULL,
    jersey_number       TINYINT       NOT NULL,
    position            VARCHAR(20)   NOT NULL,
    height_cm           SMALLINT      NOT NULL,
    weight_kg           SMALLINT      NOT NULL,
    preferred_foot      VARCHAR(10)   NOT NULL,
    club_name           VARCHAR(150),
    market_value_eur    BIGINT        NOT NULL DEFAULT 0,

    -- Tournament summary columns
    total_goals_tournament      INT     NOT NULL DEFAULT 0,
    total_assists_tournament    INT     NOT NULL DEFAULT 0,
    total_minutes_tournament    INT     NOT NULL DEFAULT 0,
    player_of_match_awards      INT     NOT NULL DEFAULT 0,
    tournament_rating           DECIMAL(4,2),

    -- Foreign Keys
    CONSTRAINT fk_player_team
        FOREIGN KEY (team_id) REFERENCES dim_teams(team_id),

    -- Check Constraints
    CONSTRAINT chk_age           CHECK (age BETWEEN 15 AND 50),
    CONSTRAINT chk_height        CHECK (height_cm BETWEEN 140 AND 220),
    CONSTRAINT chk_weight        CHECK (weight_kg BETWEEN 40 AND 130),
    CONSTRAINT chk_position      CHECK (position IN ('Goalkeeper', 'Defender', 'Midfielder', 'Forward')),
    CONSTRAINT chk_foot          CHECK (preferred_foot IN ('Left', 'Right')),
    CONSTRAINT chk_market_value  CHECK (market_value_eur >= 0)
);

-- Index for common filter patterns
CREATE INDEX idx_player_position   ON dim_players(position);
CREATE INDEX idx_player_team       ON dim_players(team_id);
CREATE INDEX idx_player_age        ON dim_players(age);
CREATE INDEX idx_player_nationality ON dim_players(nationality);

-- ============================================================
-- DIMENSION TABLE 5: dim_matches
-- Stores individual match information
-- One row per unique match
-- ============================================================

CREATE TABLE dim_matches (
    match_id            VARCHAR(10)   PRIMARY KEY,
    match_date          DATE          NOT NULL,
    stadium_id          INT           NOT NULL,
    stage_id            INT           NOT NULL,
    home_team_id        INT           NOT NULL,
    away_team_id        INT           NOT NULL,
    goals_home_team     TINYINT       NOT NULL DEFAULT 0,
    goals_away_team     TINYINT       NOT NULL DEFAULT 0,

    -- Foreign Keys
    CONSTRAINT fk_match_stadium   FOREIGN KEY (stadium_id) REFERENCES dim_stadiums(stadium_id),
    CONSTRAINT fk_match_stage     FOREIGN KEY (stage_id)   REFERENCES dim_tournament_stages(stage_id),
    CONSTRAINT fk_match_home_team FOREIGN KEY (home_team_id) REFERENCES dim_teams(team_id),
    CONSTRAINT fk_match_away_team FOREIGN KEY (away_team_id) REFERENCES dim_teams(team_id),

    -- Check Constraints
    CONSTRAINT chk_match_goals_home CHECK (goals_home_team >= 0),
    CONSTRAINT chk_match_goals_away CHECK (goals_away_team >= 0)
);

-- Index for common filter patterns
CREATE INDEX idx_match_date    ON dim_matches(match_date);
CREATE INDEX idx_match_stage   ON dim_matches(stage_id);
CREATE INDEX idx_match_stadium ON dim_matches(stadium_id);

-- ============================================================
-- FACT TABLE: player_match_stats
-- Stores per-player per-match performance statistics
-- This is the core analytics table (54,600 rows)
-- ============================================================

CREATE TABLE player_match_stats (
    stat_id             BIGINT        AUTO_INCREMENT PRIMARY KEY,

    -- Foreign Keys (Dimensions)
    player_id           VARCHAR(10)   NOT NULL,
    match_id            VARCHAR(10)   NOT NULL,
    team_id             INT           NOT NULL,
    opponent_team_id    INT           NOT NULL,

    -- Match context
    match_result        CHAR(1)       NOT NULL,    -- 'W', 'D', 'L'
    minutes_played      SMALLINT      NOT NULL DEFAULT 0,

    -- Offensive Statistics
    goals               TINYINT       NOT NULL DEFAULT 0,
    assists             TINYINT       NOT NULL DEFAULT 0,
    shots               TINYINT       NOT NULL DEFAULT 0,
    shots_on_target     TINYINT       NOT NULL DEFAULT 0,
    expected_goals_xg   DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    expected_assists_xa DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    key_passes          TINYINT       NOT NULL DEFAULT 0,
    offsides            TINYINT       NOT NULL DEFAULT 0,

    -- Passing Statistics
    successful_passes   SMALLINT      NOT NULL DEFAULT 0,
    total_passes        SMALLINT      NOT NULL DEFAULT 0,
    pass_accuracy       DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    dribbles_attempted  TINYINT       NOT NULL DEFAULT 0,
    successful_dribbles TINYINT       NOT NULL DEFAULT 0,
    crosses             TINYINT       NOT NULL DEFAULT 0,
    successful_crosses  TINYINT       NOT NULL DEFAULT 0,

    -- Defensive Statistics
    tackles             TINYINT       NOT NULL DEFAULT 0,
    interceptions       TINYINT       NOT NULL DEFAULT 0,
    clearances          TINYINT       NOT NULL DEFAULT 0,
    blocks              TINYINT       NOT NULL DEFAULT 0,
    aerial_duels_won    TINYINT       NOT NULL DEFAULT 0,
    aerial_duels_lost   TINYINT       NOT NULL DEFAULT 0,
    recoveries          TINYINT       NOT NULL DEFAULT 0,
    defensive_actions   TINYINT       NOT NULL DEFAULT 0,

    -- Discipline
    fouls_committed     TINYINT       NOT NULL DEFAULT 0,
    fouls_suffered      TINYINT       NOT NULL DEFAULT 0,
    yellow_cards        TINYINT       NOT NULL DEFAULT 0,
    red_cards           TINYINT       NOT NULL DEFAULT 0,

    -- Goalkeeper Statistics
    saves               TINYINT       NOT NULL DEFAULT 0,
    save_percentage     DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    punches             TINYINT       NOT NULL DEFAULT 0,
    clean_sheet         TINYINT       NOT NULL DEFAULT 0,
    goals_conceded      TINYINT       NOT NULL DEFAULT 0,
    penalty_saves       TINYINT       NOT NULL DEFAULT 0,

    -- Physical Performance
    distance_covered_km DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    sprint_distance_km  DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    top_speed_kmh       DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    accelerations       SMALLINT      NOT NULL DEFAULT 0,
    decelerations       SMALLINT      NOT NULL DEFAULT 0,
    stamina_score       DECIMAL(5,2)  NOT NULL DEFAULT 0.00,

    -- Composite Performance Scores
    player_rating               DECIMAL(4,2)  NOT NULL DEFAULT 0.00,
    performance_score           DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    offensive_contribution      DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    defensive_contribution      DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    possession_impact           DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    pressure_resistance         DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    creativity_score            DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    consistency_score           DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    clutch_performance_score    DECIMAL(5,2)  NOT NULL DEFAULT 0.00,

    -- Foreign Key Constraints
    CONSTRAINT fk_stat_player   FOREIGN KEY (player_id)          REFERENCES dim_players(player_id),
    CONSTRAINT fk_stat_match    FOREIGN KEY (match_id)           REFERENCES dim_matches(match_id),
    CONSTRAINT fk_stat_team     FOREIGN KEY (team_id)            REFERENCES dim_teams(team_id),
    CONSTRAINT fk_stat_opponent FOREIGN KEY (opponent_team_id)   REFERENCES dim_teams(team_id),

    -- Unique Constraint: one record per player per match
    CONSTRAINT uq_player_match UNIQUE (player_id, match_id),

    -- Check Constraints
    CONSTRAINT chk_match_result    CHECK (match_result IN ('W', 'D', 'L')),
    CONSTRAINT chk_minutes_played  CHECK (minutes_played BETWEEN 0 AND 120),
    CONSTRAINT chk_yellow_cards    CHECK (yellow_cards IN (0, 1, 2)),
    CONSTRAINT chk_red_cards       CHECK (red_cards IN (0, 1)),
    CONSTRAINT chk_pass_accuracy   CHECK (pass_accuracy BETWEEN 0.00 AND 1.00),
    CONSTRAINT chk_save_pct        CHECK (save_percentage BETWEEN 0.00 AND 1.00)
);

-- Performance Indexes for common query patterns
CREATE INDEX idx_stat_player        ON player_match_stats(player_id);
CREATE INDEX idx_stat_match         ON player_match_stats(match_id);
CREATE INDEX idx_stat_team          ON player_match_stats(team_id);
CREATE INDEX idx_stat_result        ON player_match_stats(match_result);
CREATE INDEX idx_stat_goals         ON player_match_stats(goals);
CREATE INDEX idx_stat_rating        ON player_match_stats(player_rating);
CREATE INDEX idx_stat_player_match  ON player_match_stats(player_id, match_id);

-- ============================================================
-- VERIFICATION: Show all created tables
-- ============================================================
SHOW TABLES;

SELECT
    TABLE_NAME                  AS table_name,
    TABLE_ROWS                  AS estimated_rows,
    ROUND(DATA_LENGTH / 1024)   AS data_kb
FROM
    information_schema.TABLES
WHERE
    TABLE_SCHEMA = 'fifa_world_cup_2026'
ORDER BY
    TABLE_NAME;
