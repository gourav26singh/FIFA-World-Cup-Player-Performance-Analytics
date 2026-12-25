"""
============================================================
FIFA WORLD CUP 2026 PLAYER PERFORMANCE ANALYTICS
Phase 6 - Power BI Dashboard
File: scripts/powerbi_data_prep.py
Purpose: Export optimized CSV tables for Power BI import
============================================================
This script creates:
  powerbi/data/
    01_fact_player_match.csv        - Main fact table
    02_dim_players.csv              - Player dimension
    03_dim_teams.csv                - Team dimension
    04_dim_matches.csv              - Match dimension
    05_dim_tournament_stages.csv    - Stage reference
    06_agg_player_summary.csv       - Pre-aggregated player stats
    07_agg_team_summary.csv         - Pre-aggregated team stats
    08_agg_position_benchmarks.csv  - Position averages
    09_agg_stage_goals.csv          - Goals by stage
    10_agg_top_scorers.csv          - Top 25 scorers
============================================================
"""

import pandas as pd
import numpy as np
import os

# ─────────────────────────────────────────────────────────────
# PATHS
# ─────────────────────────────────────────────────────────────
BASE_DIR   = r"d:\FIFA-World-Cup-Player-Performance-Analytics"
DATA_PATH  = os.path.join(BASE_DIR, "data", "processed",
                          "clean_fifa_world_cup_2026.csv")
OUT_DIR    = os.path.join(BASE_DIR, "powerbi", "data")

os.makedirs(OUT_DIR, exist_ok=True)

def log(msg): print(f"  >> {msg}")


# ─────────────────────────────────────────────────────────────
# LOAD
# ─────────────────────────────────────────────────────────────
print("=" * 60)
print("FIFA WC 2026 - Power BI Data Export")
print("=" * 60)

df = pd.read_csv(DATA_PATH)
log(f"Loaded {len(df):,} rows x {len(df.columns)} columns")

# Stage ordering reference
STAGE_ORDER = {
    "Group Stage": 1, "Round of 32": 2, "Round of 16": 3,
    "Quarter Finals": 4, "Semi Finals": 5,
    "Third Place Match": 6, "Final": 7
}
KNOCKOUT_STAGES = {"Round of 32", "Round of 16", "Quarter Finals",
                   "Semi Finals", "Third Place Match", "Final"}

df["stage_order"]  = df["tournament_stage"].map(STAGE_ORDER)
df["is_knockout"]  = df["tournament_stage"].isin(KNOCKOUT_STAGES).astype(int)

# ─────────────────────────────────────────────────────────────
# TABLE 01 - FACT: Player Match Stats (main fact table)
# ─────────────────────────────────────────────────────────────
fact_cols = [
    "player_id", "match_id", "team", "opponent_team",
    "tournament_stage", "stage_order", "is_knockout", "match_result",
    "minutes_played", "goals", "assists", "shots", "shots_on_target",
    "expected_goals_xg", "expected_assists_xa", "key_passes",
    "successful_passes", "total_passes", "pass_accuracy",
    "dribbles_attempted", "successful_dribbles",
    "tackles", "interceptions", "clearances", "blocks",
    "aerial_duels_won", "aerial_duels_lost",
    "recoveries", "defensive_actions",
    "fouls_committed", "fouls_suffered",
    "yellow_cards", "red_cards", "offsides",
    "saves", "clean_sheet", "goals_conceded", "penalty_saves",
    "distance_covered_km", "sprint_distance_km", "top_speed_kmh",
    "accelerations", "stamina_score",
    "player_rating", "performance_score",
    "offensive_contribution", "defensive_contribution",
    "possession_impact", "creativity_score",
    "consistency_score", "clutch_performance_score"
]
fact = df[fact_cols].copy()
path = os.path.join(OUT_DIR, "01_fact_player_match.csv")
fact.to_csv(path, index=False)
log(f"01_fact_player_match.csv         {len(fact):>7,} rows")

# ─────────────────────────────────────────────────────────────
# TABLE 02 - DIM: Players
# ─────────────────────────────────────────────────────────────
player_cols = [
    "player_id", "player_name", "age", "nationality", "team",
    "jersey_number", "position", "height_cm", "weight_kg",
    "preferred_foot", "club_name", "market_value_eur",
    "total_goals_tournament", "total_assists_tournament",
    "total_minutes_tournament", "player_of_match_awards", "tournament_rating"
]
dim_players = df[player_cols].drop_duplicates("player_id").copy()

# Add age group label
def age_group(age):
    if age <= 21:   return "Under 21"
    elif age <= 25: return "22-25"
    elif age <= 29: return "26-29"
    elif age <= 33: return "30-33"
    else:           return "34+"

dim_players["age_group"]            = dim_players["age"].apply(age_group)
dim_players["market_value_millions"] = (dim_players["market_value_eur"] / 1_000_000).round(2)

# Height group
def height_group(h):
    if h < 170:    return "< 170cm"
    elif h < 180:  return "170-179cm"
    elif h < 185:  return "180-184cm"
    elif h < 190:  return "185-189cm"
    else:          return "190cm+"
dim_players["height_group"] = dim_players["height_cm"].apply(height_group)

path = os.path.join(OUT_DIR, "02_dim_players.csv")
dim_players.to_csv(path, index=False)
log(f"02_dim_players.csv               {len(dim_players):>7,} rows")

# ─────────────────────────────────────────────────────────────
# TABLE 03 - DIM: Teams
# ─────────────────────────────────────────────────────────────
dim_teams = (df[["team", "nationality"]]
             .drop_duplicates("team")
             .rename(columns={"team": "team_name"})
             .sort_values("team_name")
             .reset_index(drop=True))
path = os.path.join(OUT_DIR, "03_dim_teams.csv")
dim_teams.to_csv(path, index=False)
log(f"03_dim_teams.csv                 {len(dim_teams):>7,} rows")

# ─────────────────────────────────────────────────────────────
# TABLE 04 - DIM: Matches
# ─────────────────────────────────────────────────────────────
match_cols = [
    "match_id", "match_date", "stadium", "city",
    "team", "opponent_team", "tournament_stage",
    "stage_order", "is_knockout",
    "goals_team", "goals_opponent", "match_result"
]
dim_matches = df[match_cols].drop_duplicates("match_id").copy()
dim_matches["total_goals_in_match"] = dim_matches["goals_team"] + dim_matches["goals_opponent"]
dim_matches["match_date"] = pd.to_datetime(dim_matches["match_date"])
path = os.path.join(OUT_DIR, "04_dim_matches.csv")
dim_matches.to_csv(path, index=False)
log(f"04_dim_matches.csv               {len(dim_matches):>7,} rows")

# ─────────────────────────────────────────────────────────────
# TABLE 05 - DIM: Tournament Stages
# ─────────────────────────────────────────────────────────────
stages_data = [
    ("Group Stage",       1, 0),
    ("Round of 32",       2, 1),
    ("Round of 16",       3, 1),
    ("Quarter Finals",    4, 1),
    ("Semi Finals",       5, 1),
    ("Third Place Match", 6, 1),
    ("Final",             7, 1),
]
dim_stages = pd.DataFrame(stages_data,
    columns=["stage_name", "stage_order", "is_knockout"])
path = os.path.join(OUT_DIR, "05_dim_tournament_stages.csv")
dim_stages.to_csv(path, index=False)
log(f"05_dim_tournament_stages.csv     {len(dim_stages):>7,} rows")

# ─────────────────────────────────────────────────────────────
# TABLE 06 - AGG: Player Tournament Summary
# ─────────────────────────────────────────────────────────────
agg_player = df.groupby(["player_id", "player_name", "team",
                          "position", "nationality", "age"]).agg(
    matches_played       = ("match_id", "count"),
    total_goals          = ("goals", "sum"),
    total_assists        = ("assists", "sum"),
    total_shots          = ("shots", "sum"),
    shots_on_target      = ("shots_on_target", "sum"),
    total_xg             = ("expected_goals_xg", "sum"),
    total_xa             = ("expected_assists_xa", "sum"),
    total_key_passes     = ("key_passes", "sum"),
    total_passes         = ("total_passes", "sum"),
    successful_passes    = ("successful_passes", "sum"),
    avg_pass_accuracy    = ("pass_accuracy", "mean"),
    total_tackles        = ("tackles", "sum"),
    total_interceptions  = ("interceptions", "sum"),
    total_clearances     = ("clearances", "sum"),
    total_blocks         = ("blocks", "sum"),
    aerial_won           = ("aerial_duels_won", "sum"),
    total_yellow_cards   = ("yellow_cards", "sum"),
    total_red_cards      = ("red_cards", "sum"),
    total_fouls          = ("fouls_committed", "sum"),
    total_saves          = ("saves", "sum"),
    clean_sheets         = ("clean_sheet", "sum"),
    total_distance_km    = ("distance_covered_km", "sum"),
    max_speed_kmh        = ("top_speed_kmh", "max"),
    avg_stamina          = ("stamina_score", "mean"),
    avg_player_rating    = ("player_rating", "mean"),
    avg_perf_score       = ("performance_score", "mean"),
    avg_offensive        = ("offensive_contribution", "mean"),
    avg_defensive        = ("defensive_contribution", "mean"),
    avg_creativity       = ("creativity_score", "mean"),
    avg_consistency      = ("consistency_score", "mean"),
    avg_clutch           = ("clutch_performance_score", "mean"),
    total_minutes        = ("minutes_played", "sum"),
).reset_index()

# Re-apply age_group label (lost in groupby)
agg_player["age_group"] = agg_player["age"].apply(age_group)

agg_player["goal_contributions"]    = agg_player["total_goals"] + agg_player["total_assists"]
agg_player["xg_overperformance"]    = (agg_player["total_goals"] - agg_player["total_xg"]).round(2)
agg_player["shot_conversion_pct"]   = (
    agg_player["total_goals"] / agg_player["total_shots"].replace(0, np.nan) * 100
).round(2)
agg_player["goals_per_match"]       = (agg_player["total_goals"] / agg_player["matches_played"]).round(3)
agg_player["assists_per_match"]     = (agg_player["total_assists"] / agg_player["matches_played"]).round(3)
agg_player["avg_player_rating"]     = agg_player["avg_player_rating"].round(2)
agg_player["avg_perf_score"]        = agg_player["avg_perf_score"].round(2)
agg_player["avg_offensive"]         = agg_player["avg_offensive"].round(2)
agg_player["avg_defensive"]         = agg_player["avg_defensive"].round(2)
agg_player["avg_creativity"]        = agg_player["avg_creativity"].round(2)
agg_player["avg_consistency"]       = agg_player["avg_consistency"].round(2)
agg_player["avg_clutch"]            = agg_player["avg_clutch"].round(2)
agg_player["total_distance_km"]     = agg_player["total_distance_km"].round(2)

# MVP composite score
agg_player["mvp_score"] = (
    agg_player["avg_player_rating"] * 30 +
    agg_player["total_goals"] * 5 +
    agg_player["total_assists"] * 3 +
    agg_player["avg_perf_score"] * 20 +
    agg_player["avg_consistency"] * 10 +
    agg_player["avg_clutch"] * 15 -
    agg_player["total_yellow_cards"] * 2 -
    agg_player["total_red_cards"] * 10
).round(2)

# Player classification
def classify_player(row):
    o = row["avg_offensive"]
    d = row["avg_defensive"]
    if o >= 60 and d >= 60:    return "Complete Player"
    elif o >= 60:              return "Offensive Specialist"
    elif d >= 60:              return "Defensive Specialist"
    elif o >= 40 and d >= 40:  return "Balanced Contributor"
    else:                      return "Utility Player"
agg_player["player_classification"] = agg_player.apply(classify_player, axis=1)

# Discipline risk
def discipline_risk(row):
    if row["total_red_cards"] >= 1:     return "High Risk"
    elif row["total_yellow_cards"] >= 4: return "High Risk"
    elif row["total_yellow_cards"] == 3: return "Medium Risk"
    elif row["total_yellow_cards"] == 2: return "Low Risk"
    else:                                return "No Risk"
agg_player["discipline_risk"] = agg_player.apply(discipline_risk, axis=1)

path = os.path.join(OUT_DIR, "06_agg_player_summary.csv")
agg_player.to_csv(path, index=False)
log(f"06_agg_player_summary.csv        {len(agg_player):>7,} rows")

# ─────────────────────────────────────────────────────────────
# TABLE 07 - AGG: Team Tournament Summary
# ─────────────────────────────────────────────────────────────
agg_team = df.groupby("team").agg(
    total_matches       = ("match_id", pd.Series.nunique),
    wins                = ("match_result", lambda x: (x == "W").sum()),
    draws               = ("match_result", lambda x: (x == "D").sum()),
    losses              = ("match_result", lambda x: (x == "L").sum()),
    goals_scored        = ("goals", "sum"),
    total_assists       = ("assists", "sum"),
    total_shots         = ("shots", "sum"),
    shots_on_target     = ("shots_on_target", "sum"),
    total_xg            = ("expected_goals_xg", "sum"),
    total_passes        = ("total_passes", "sum"),
    avg_pass_accuracy   = ("pass_accuracy", "mean"),
    total_tackles       = ("tackles", "sum"),
    total_interceptions = ("interceptions", "sum"),
    total_yellow_cards  = ("yellow_cards", "sum"),
    total_red_cards     = ("red_cards", "sum"),
    total_fouls         = ("fouls_committed", "sum"),
    total_distance_km   = ("distance_covered_km", "sum"),
    avg_player_rating   = ("player_rating", "mean"),
    avg_perf_score      = ("performance_score", "mean"),
    avg_stamina         = ("stamina_score", "mean"),
).reset_index()

agg_team["points"]            = agg_team["wins"] * 3 + agg_team["draws"]
agg_team["win_rate_pct"]      = (agg_team["wins"] / agg_team["total_matches"] * 100).round(2)
agg_team["goals_per_match"]   = (agg_team["goals_scored"] / agg_team["total_matches"]).round(2)
agg_team["shot_conv_pct"]     = (agg_team["goals_scored"] / agg_team["total_shots"].replace(0, np.nan) * 100).round(2)
agg_team["avg_player_rating"] = agg_team["avg_player_rating"].round(2)
agg_team["avg_perf_score"]    = agg_team["avg_perf_score"].round(2)
agg_team["total_distance_km"] = agg_team["total_distance_km"].round(1)

# Merge nationality
nat = df[["team", "nationality"]].drop_duplicates("team")
agg_team = agg_team.merge(nat, on="team", how="left")

path = os.path.join(OUT_DIR, "07_agg_team_summary.csv")
agg_team.to_csv(path, index=False)
log(f"07_agg_team_summary.csv          {len(agg_team):>7,} rows")

# ─────────────────────────────────────────────────────────────
# TABLE 08 - AGG: Position Benchmarks
# ─────────────────────────────────────────────────────────────
agg_pos = df.groupby("position").agg(
    player_count            = ("player_id", pd.Series.nunique),
    avg_goals_per_match     = ("goals", "mean"),
    avg_assists_per_match   = ("assists", "mean"),
    avg_shots_per_match     = ("shots", "mean"),
    avg_tackles             = ("tackles", "mean"),
    avg_interceptions       = ("interceptions", "mean"),
    avg_clearances          = ("clearances", "mean"),
    avg_pass_accuracy       = ("pass_accuracy", "mean"),
    avg_distance_km         = ("distance_covered_km", "mean"),
    avg_player_rating       = ("player_rating", "mean"),
    avg_offensive           = ("offensive_contribution", "mean"),
    avg_defensive           = ("defensive_contribution", "mean"),
    avg_stamina             = ("stamina_score", "mean"),
    avg_creativity          = ("creativity_score", "mean"),
    avg_aerial_won          = ("aerial_duels_won", "mean"),
    avg_yellow_per_match    = ("yellow_cards", "mean"),
).reset_index().round(3)

path = os.path.join(OUT_DIR, "08_agg_position_benchmarks.csv")
agg_pos.to_csv(path, index=False)
log(f"08_agg_position_benchmarks.csv   {len(agg_pos):>7,} rows")

# ─────────────────────────────────────────────────────────────
# TABLE 09 - AGG: Goals by Stage
# ─────────────────────────────────────────────────────────────
agg_stage = df.groupby(["tournament_stage", "stage_order", "is_knockout"]).agg(
    total_matches   = ("match_id", pd.Series.nunique),
    total_goals     = ("goals", "sum"),
    total_assists   = ("assists", "sum"),
    total_yellow    = ("yellow_cards", "sum"),
    total_red       = ("red_cards", "sum"),
    avg_rating      = ("player_rating", "mean"),
).reset_index()
agg_stage["goals_per_match"]   = (agg_stage["total_goals"] / agg_stage["total_matches"]).round(2)
agg_stage["avg_rating"]        = agg_stage["avg_rating"].round(2)
agg_stage = agg_stage.sort_values("stage_order")
path = os.path.join(OUT_DIR, "09_agg_stage_goals.csv")
agg_stage.to_csv(path, index=False)
log(f"09_agg_stage_goals.csv           {len(agg_stage):>7,} rows")

# ─────────────────────────────────────────────────────────────
# TABLE 10 - AGG: Top 25 Scorers & Assisters
# ─────────────────────────────────────────────────────────────
top_scorers = (agg_player[agg_player["total_goals"] > 0]
               .sort_values("total_goals", ascending=False)
               .head(25)[[
                   "player_name", "team", "position", "nationality",
                   "total_goals", "total_assists", "goal_contributions",
                   "total_xg", "xg_overperformance", "shot_conversion_pct",
                   "avg_player_rating", "matches_played"
               ]].reset_index(drop=True))
top_scorers["goal_rank"] = top_scorers.index + 1

path = os.path.join(OUT_DIR, "10_agg_top_scorers.csv")
top_scorers.to_csv(path, index=False)
log(f"10_agg_top_scorers.csv           {len(top_scorers):>7,} rows")

# ─────────────────────────────────────────────────────────────
# SUMMARY
# ─────────────────────────────────────────────────────────────
print()
print("=" * 60)
print("Export COMPLETE! Files saved to:")
print(f"  {OUT_DIR}")
print()
files = os.listdir(OUT_DIR)
total_size = sum(os.path.getsize(os.path.join(OUT_DIR, f)) for f in files)
print(f"  {len(files)} files | {total_size / 1024:.1f} KB total")
print("=" * 60)
