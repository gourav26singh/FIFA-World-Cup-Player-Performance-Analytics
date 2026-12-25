-- ============================================================
-- FIFA WORLD CUP 2026 PLAYER PERFORMANCE ANALYTICS
-- Phase 5 — SQL Project
-- File: 03_data_import.sql
-- Purpose: Python-based Data Loading Script
-- Note: Run the Python script first, then validate with these
--       SQL verification queries.
-- ============================================================

-- ============================================================
-- NOTE FOR DATA IMPORT:
-- MySQL's LOAD DATA INFILE requires:
--   1. MySQL server configured with secure_file_priv
--   2. File placed in the MySQL data directory
--
-- RECOMMENDED APPROACH: Use the Python script below
-- (save as scripts/load_data_to_mysql.py) which uses
-- SQLAlchemy + pandas for a robust, production-safe import.
-- ============================================================

/*
===============================================================
PYTHON DATA LOADING SCRIPT (scripts/load_data_to_mysql.py)
===============================================================

import pandas as pd
from sqlalchemy import create_engine, text
import numpy as np

# ── Database Connection ──────────────────────────────────────
DB_USER     = "root"
DB_PASSWORD = "your_password"
DB_HOST     = "localhost"
DB_PORT     = 3306
DB_NAME     = "fifa_world_cup_2026"

engine = create_engine(
    f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}",
    pool_pre_ping=True
)

# ── Load cleaned dataset ─────────────────────────────────────
df = pd.read_csv("../data/processed/clean_fifa_world_cup_2026.csv")
print(f"Loaded {len(df):,} rows × {len(df.columns)} columns")

# ──────────────────────────────────────────────────────────────
# 1. POPULATE dim_tournament_stages (already seeded in DDL)
# ──────────────────────────────────────────────────────────────
# Already inserted via 02_create_tables.sql
print("dim_tournament_stages: already seeded")

# ──────────────────────────────────────────────────────────────
# 2. POPULATE dim_stadiums
# ──────────────────────────────────────────────────────────────
stadiums = df[["stadium", "city"]].drop_duplicates().reset_index(drop=True)
stadiums.columns = ["stadium_name", "city"]
stadiums.to_sql("dim_stadiums", engine, if_exists="append", index=False)
print(f"dim_stadiums: {len(stadiums)} rows inserted")

# ──────────────────────────────────────────────────────────────
# 3. POPULATE dim_teams
# ──────────────────────────────────────────────────────────────
teams = df[["team", "nationality"]].drop_duplicates(subset=["team"]).reset_index(drop=True)
teams.columns = ["team_name", "nationality"]
teams.to_sql("dim_teams", engine, if_exists="append", index=False)
print(f"dim_teams: {len(teams)} rows inserted")

# Load team_id mapping
with engine.connect() as conn:
    team_map = pd.read_sql("SELECT team_id, team_name FROM dim_teams", conn)
    team_id_lookup = dict(zip(team_map["team_name"], team_map["team_id"]))

# ──────────────────────────────────────────────────────────────
# 4. POPULATE dim_players
# ──────────────────────────────────────────────────────────────
player_cols = [
    "player_id", "player_name", "age", "nationality", "team",
    "jersey_number", "position", "height_cm", "weight_kg",
    "preferred_foot", "club_name", "market_value_eur",
    "total_goals_tournament", "total_assists_tournament",
    "total_minutes_tournament", "player_of_match_awards", "tournament_rating"
]
players = df[player_cols].drop_duplicates(subset=["player_id"]).copy()
players["team_id"] = players["team"].map(team_id_lookup)
players = players.drop(columns=["team"])
players.to_sql("dim_players", engine, if_exists="append", index=False)
print(f"dim_players: {len(players)} rows inserted")

# ──────────────────────────────────────────────────────────────
# 5. POPULATE dim_matches
# ──────────────────────────────────────────────────────────────
with engine.connect() as conn:
    stadium_map = pd.read_sql("SELECT stadium_id, stadium_name, city FROM dim_stadiums", conn)
    stage_map   = pd.read_sql("SELECT stage_id, stage_name FROM dim_tournament_stages", conn)

stadium_lookup = {(r["stadium_name"], r["city"]): r["stadium_id"] for _, r in stadium_map.iterrows()}
stage_lookup   = dict(zip(stage_map["stage_name"], stage_map["stage_id"]))

match_cols = ["match_id", "match_date", "stadium", "city", "team",
              "opponent_team", "tournament_stage", "goals_team", "goals_opponent"]
matches_raw = df[match_cols].drop_duplicates(subset=["match_id"]).copy()
matches_raw["stadium_id"]    = matches_raw.apply(lambda r: stadium_lookup.get((r["stadium"], r["city"])), axis=1)
matches_raw["stage_id"]      = matches_raw["tournament_stage"].map(stage_lookup)
matches_raw["home_team_id"]  = matches_raw["team"].map(team_id_lookup)
matches_raw["away_team_id"]  = matches_raw["opponent_team"].map(team_id_lookup)

matches = matches_raw[[
    "match_id", "match_date", "stadium_id", "stage_id",
    "home_team_id", "away_team_id", "goals_team", "goals_opponent"
]].copy()
matches.columns = [
    "match_id", "match_date", "stadium_id", "stage_id",
    "home_team_id", "away_team_id", "goals_home_team", "goals_away_team"
]
matches.to_sql("dim_matches", engine, if_exists="append", index=False)
print(f"dim_matches: {len(matches)} rows inserted")

# ──────────────────────────────────────────────────────────────
# 6. POPULATE player_match_stats (Fact Table)
# ──────────────────────────────────────────────────────────────
fact_cols = [
    "player_id", "match_id", "team", "opponent_team", "match_result",
    "minutes_played", "goals", "assists", "shots", "shots_on_target",
    "expected_goals_xg", "expected_assists_xa", "key_passes", "offsides",
    "successful_passes", "total_passes", "pass_accuracy",
    "dribbles_attempted", "successful_dribbles", "crosses", "successful_crosses",
    "tackles", "interceptions", "clearances", "blocks",
    "aerial_duels_won", "aerial_duels_lost", "recoveries", "defensive_actions",
    "fouls_committed", "fouls_suffered", "yellow_cards", "red_cards",
    "saves", "save_percentage", "punches", "clean_sheet",
    "goals_conceded", "penalty_saves",
    "distance_covered_km", "sprint_distance_km", "top_speed_kmh",
    "accelerations", "decelerations", "stamina_score",
    "player_rating", "performance_score",
    "offensive_contribution", "defensive_contribution",
    "possession_impact", "pressure_resistance",
    "creativity_score", "consistency_score", "clutch_performance_score"
]
facts = df[fact_cols].copy()
facts["team_id"]          = facts["team"].map(team_id_lookup)
facts["opponent_team_id"] = facts["opponent_team"].map(team_id_lookup)
facts = facts.drop(columns=["team", "opponent_team"])

facts.to_sql("player_match_stats", engine, if_exists="append",
             index=False, chunksize=1000, method="multi")
print(f"player_match_stats: {len(facts):,} rows inserted")
print("Data import COMPLETE!")
===============================================================
*/

-- ============================================================
-- DATA IMPORT VERIFICATION QUERIES
-- Run these AFTER the Python import script is complete
-- ============================================================

-- Table row counts
SELECT 'dim_tournament_stages' AS table_name, COUNT(*) AS row_count FROM dim_tournament_stages
UNION ALL
SELECT 'dim_stadiums',        COUNT(*) FROM dim_stadiums
UNION ALL
SELECT 'dim_teams',           COUNT(*) FROM dim_teams
UNION ALL
SELECT 'dim_players',         COUNT(*) FROM dim_players
UNION ALL
SELECT 'dim_matches',         COUNT(*) FROM dim_matches
UNION ALL
SELECT 'player_match_stats',  COUNT(*) FROM player_match_stats;

-- Sample data check
SELECT * FROM dim_players    LIMIT 5;
SELECT * FROM dim_matches    LIMIT 5;
SELECT * FROM player_match_stats LIMIT 5;

-- Referential integrity check
SELECT COUNT(*) AS orphan_stats
FROM player_match_stats s
WHERE NOT EXISTS (SELECT 1 FROM dim_players p WHERE p.player_id = s.player_id);

SELECT COUNT(*) AS orphan_matches
FROM player_match_stats s
WHERE NOT EXISTS (SELECT 1 FROM dim_matches m WHERE m.match_id = s.match_id);
