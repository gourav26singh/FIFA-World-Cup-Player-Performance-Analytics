"""
============================================================
FIFA WORLD CUP 2026 PLAYER PERFORMANCE ANALYTICS
Phase 5 - SQL Project
File: scripts/load_data_to_mysql.py
Purpose: Python ETL Script to load cleaned CSV into MySQL
============================================================

PREREQUISITES:
  pip install pymysql sqlalchemy pandas

USAGE:
  1. Set DB_PASSWORD below to your MySQL root password
  2. Run: python load_data_to_mysql.py
============================================================
"""

import pandas as pd
from sqlalchemy import create_engine, text
import sys
import time
import os

# ─────────────────────────────────────────────────────────────
# DATABASE CONNECTION SETTINGS
# ─────────────────────────────────────────────────────────────
DB_USER     = "root"
DB_PASSWORD = "Root"          # <-- Your MySQL password here
DB_HOST     = "localhost"
DB_PORT     = 3306
DB_NAME     = "fifa_world_cup_2026"

# Data path (auto-resolved relative to script location)
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_PATH  = os.path.join(SCRIPT_DIR, "..", "data", "processed",
                          "clean_fifa_world_cup_2026.csv")


# ─────────────────────────────────────────────────────────────
# UTILITIES
# ─────────────────────────────────────────────────────────────
def log(msg):
    """Timestamped logger - safe for Windows terminals."""
    safe_msg = msg.encode("ascii", errors="replace").decode("ascii")
    print(f"[{time.strftime('%H:%M:%S')}] {safe_msg}")


def get_engine(db_name=None):
    """
    Create SQLAlchemy engine.
    db_name=None  -> connects to MySQL server root (no DB selected).
    db_name=<str> -> connects to that specific database.
    """
    if db_name:
        url = (f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}"
               f"@{DB_HOST}:{DB_PORT}/{db_name}?charset=utf8mb4")
    else:
        url = (f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}"
               f"@{DB_HOST}:{DB_PORT}/?charset=utf8mb4")
    return create_engine(url, pool_pre_ping=True)


# ─────────────────────────────────────────────────────────────
# STEP 0 - SETUP: Verify credentials + create database
# ─────────────────────────────────────────────────────────────
def setup_database():
    log("Testing MySQL connection (no database)...")

    # Connect to MySQL root WITHOUT specifying a database
    root_engine = get_engine(db_name=None)

    try:
        with root_engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        log("[OK] Credentials verified successfully")
    except Exception as e:
        log("[FAIL] Cannot connect to MySQL. Check DB_USER and DB_PASSWORD.")
        log(f"       Error: {e}")
        sys.exit(1)

    # Create the target database
    log(f"Creating database '{DB_NAME}' (if not exists)...")
    with root_engine.connect() as conn:
        conn.execute(text(
            f"CREATE DATABASE IF NOT EXISTS `{DB_NAME}` "
            "CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
        ))
        conn.commit()
    root_engine.dispose()
    log(f"[OK] Database '{DB_NAME}' is ready")

    # Now connect directly to the target database
    db_engine = get_engine(db_name=DB_NAME)
    with db_engine.connect() as conn:
        conn.execute(text("SELECT 1"))
    log(f"[OK] Connected to '{DB_NAME}'")
    return db_engine


# ─────────────────────────────────────────────────────────────
# STEP 1 - DROP existing tables (for clean re-runs)
# ─────────────────────────────────────────────────────────────
def drop_tables(engine):
    log("Dropping existing tables (clean re-run)...")
    drop_order = [
        "player_match_stats",
        "dim_players",
        "dim_matches",
        "dim_stadiums",
        "dim_teams",
        "dim_tournament_stages"
    ]
    with engine.connect() as conn:
        conn.execute(text("SET FOREIGN_KEY_CHECKS = 0"))
        for tbl in drop_order:
            conn.execute(text(f"DROP TABLE IF EXISTS `{tbl}`"))
        conn.execute(text("SET FOREIGN_KEY_CHECKS = 1"))
        conn.commit()
    log("[OK] Old tables dropped")


# ─────────────────────────────────────────────────────────────
# STEP 2 - CREATE TABLES
# ─────────────────────────────────────────────────────────────
def create_tables(engine):
    log("Creating schema tables...")
    with engine.connect() as conn:

        conn.execute(text("""
            CREATE TABLE dim_tournament_stages (
                stage_id    INT         AUTO_INCREMENT PRIMARY KEY,
                stage_name  VARCHAR(50) NOT NULL UNIQUE,
                stage_order INT         NOT NULL,
                is_knockout TINYINT(1)  NOT NULL DEFAULT 0
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
        """))

        conn.execute(text("""
            CREATE TABLE dim_stadiums (
                stadium_id   INT          AUTO_INCREMENT PRIMARY KEY,
                stadium_name VARCHAR(150) NOT NULL,
                city         VARCHAR(100) NOT NULL,
                UNIQUE KEY uq_stad_city (stadium_name, city)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
        """))

        conn.execute(text("""
            CREATE TABLE dim_teams (
                team_id     INT          AUTO_INCREMENT PRIMARY KEY,
                team_name   VARCHAR(100) NOT NULL UNIQUE,
                nationality VARCHAR(100) NOT NULL
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
        """))

        conn.execute(text("""
            CREATE TABLE dim_players (
                player_id                VARCHAR(10)  PRIMARY KEY,
                player_name              VARCHAR(150) NOT NULL,
                age                      TINYINT UNSIGNED NOT NULL,
                nationality              VARCHAR(100) NOT NULL,
                team_id                  INT          NOT NULL,
                jersey_number            TINYINT UNSIGNED NOT NULL,
                position                 VARCHAR(20)  NOT NULL,
                height_cm                SMALLINT     NOT NULL,
                weight_kg                SMALLINT     NOT NULL,
                preferred_foot           VARCHAR(10)  NOT NULL,
                club_name                VARCHAR(150),
                market_value_eur         BIGINT       NOT NULL DEFAULT 0,
                total_goals_tournament   INT          NOT NULL DEFAULT 0,
                total_assists_tournament INT          NOT NULL DEFAULT 0,
                total_minutes_tournament INT          NOT NULL DEFAULT 0,
                player_of_match_awards   INT          NOT NULL DEFAULT 0,
                tournament_rating        DECIMAL(4,2),
                CONSTRAINT fk_pl_team FOREIGN KEY (team_id) REFERENCES dim_teams(team_id)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
        """))

        conn.execute(text("""
            CREATE TABLE dim_matches (
                match_id        VARCHAR(10) PRIMARY KEY,
                match_date      DATE        NOT NULL,
                stadium_id      INT         NOT NULL,
                stage_id        INT         NOT NULL,
                home_team_id    INT         NOT NULL,
                away_team_id    INT         NOT NULL,
                goals_home_team TINYINT     NOT NULL DEFAULT 0,
                goals_away_team TINYINT     NOT NULL DEFAULT 0,
                CONSTRAINT fk_m_stad  FOREIGN KEY (stadium_id)   REFERENCES dim_stadiums(stadium_id),
                CONSTRAINT fk_m_stage FOREIGN KEY (stage_id)     REFERENCES dim_tournament_stages(stage_id),
                CONSTRAINT fk_m_home  FOREIGN KEY (home_team_id) REFERENCES dim_teams(team_id),
                CONSTRAINT fk_m_away  FOREIGN KEY (away_team_id) REFERENCES dim_teams(team_id)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
        """))

        conn.execute(text("""
            CREATE TABLE player_match_stats (
                stat_id                  BIGINT       AUTO_INCREMENT PRIMARY KEY,
                player_id                VARCHAR(10)  NOT NULL,
                match_id                 VARCHAR(10)  NOT NULL,
                team_id                  INT          NOT NULL,
                opponent_team_id         INT          NOT NULL,
                match_result             CHAR(1)      NOT NULL,
                minutes_played           SMALLINT     NOT NULL DEFAULT 0,
                goals                    TINYINT      NOT NULL DEFAULT 0,
                assists                  TINYINT      NOT NULL DEFAULT 0,
                shots                    TINYINT      NOT NULL DEFAULT 0,
                shots_on_target          TINYINT      NOT NULL DEFAULT 0,
                expected_goals_xg        DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                expected_assists_xa      DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                key_passes               TINYINT      NOT NULL DEFAULT 0,
                offsides                 TINYINT      NOT NULL DEFAULT 0,
                successful_passes        SMALLINT     NOT NULL DEFAULT 0,
                total_passes             SMALLINT     NOT NULL DEFAULT 0,
                pass_accuracy            DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                dribbles_attempted       TINYINT      NOT NULL DEFAULT 0,
                successful_dribbles      TINYINT      NOT NULL DEFAULT 0,
                crosses                  TINYINT      NOT NULL DEFAULT 0,
                successful_crosses       TINYINT      NOT NULL DEFAULT 0,
                tackles                  TINYINT      NOT NULL DEFAULT 0,
                interceptions            TINYINT      NOT NULL DEFAULT 0,
                clearances               TINYINT      NOT NULL DEFAULT 0,
                blocks                   TINYINT      NOT NULL DEFAULT 0,
                aerial_duels_won         TINYINT      NOT NULL DEFAULT 0,
                aerial_duels_lost        TINYINT      NOT NULL DEFAULT 0,
                recoveries               TINYINT      NOT NULL DEFAULT 0,
                defensive_actions        TINYINT      NOT NULL DEFAULT 0,
                fouls_committed          TINYINT      NOT NULL DEFAULT 0,
                fouls_suffered           TINYINT      NOT NULL DEFAULT 0,
                yellow_cards             TINYINT      NOT NULL DEFAULT 0,
                red_cards                TINYINT      NOT NULL DEFAULT 0,
                saves                    TINYINT      NOT NULL DEFAULT 0,
                save_percentage          DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                punches                  TINYINT      NOT NULL DEFAULT 0,
                clean_sheet              TINYINT      NOT NULL DEFAULT 0,
                goals_conceded           TINYINT      NOT NULL DEFAULT 0,
                penalty_saves            TINYINT      NOT NULL DEFAULT 0,
                distance_covered_km      DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                sprint_distance_km       DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                top_speed_kmh            DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                accelerations            SMALLINT     NOT NULL DEFAULT 0,
                decelerations            SMALLINT     NOT NULL DEFAULT 0,
                stamina_score            DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                player_rating            DECIMAL(4,2) NOT NULL DEFAULT 0.00,
                performance_score        DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                offensive_contribution   DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                defensive_contribution   DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                possession_impact        DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                pressure_resistance      DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                creativity_score         DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                consistency_score        DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                clutch_performance_score DECIMAL(5,2) NOT NULL DEFAULT 0.00,
                UNIQUE KEY uq_pl_match (player_id, match_id),
                CONSTRAINT fk_s_player   FOREIGN KEY (player_id)        REFERENCES dim_players(player_id),
                CONSTRAINT fk_s_match    FOREIGN KEY (match_id)         REFERENCES dim_matches(match_id),
                CONSTRAINT fk_s_team     FOREIGN KEY (team_id)          REFERENCES dim_teams(team_id),
                CONSTRAINT fk_s_opponent FOREIGN KEY (opponent_team_id) REFERENCES dim_teams(team_id)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
        """))

        conn.commit()
    log("[OK] All 6 tables created")


# ─────────────────────────────────────────────────────────────
# STEP 3 - SEED tournament stages reference data
# ─────────────────────────────────────────────────────────────
def seed_stages(engine):
    log("Seeding dim_tournament_stages...")
    stages = [
        ("Group Stage",       1, 0),
        ("Round of 32",       2, 1),
        ("Round of 16",       3, 1),
        ("Quarter Finals",    4, 1),
        ("Semi Finals",       5, 1),
        ("Third Place Match", 6, 1),
        ("Final",             7, 1),
    ]
    with engine.connect() as conn:
        conn.execute(text(
            "INSERT INTO dim_tournament_stages (stage_name, stage_order, is_knockout) "
            "VALUES (:n, :o, :k)"
        ), [{"n": s[0], "o": s[1], "k": s[2]} for s in stages])
        conn.commit()
    log("[OK] dim_tournament_stages: 7 rows seeded")


# ─────────────────────────────────────────────────────────────
# STEP 4 - LOAD CSV
# ─────────────────────────────────────────────────────────────
def load_csv():
    log(f"Loading CSV: {DATA_PATH}")
    df = pd.read_csv(DATA_PATH)
    log(f"[OK] Loaded {len(df):,} rows x {len(df.columns)} columns")
    return df


# ─────────────────────────────────────────────────────────────
# STEP 5 - dim_stadiums
# ─────────────────────────────────────────────────────────────
def load_stadiums(df, engine):
    log("Loading dim_stadiums...")
    stadiums = (df[["stadium", "city"]]
                .drop_duplicates()
                .reset_index(drop=True)
                .rename(columns={"stadium": "stadium_name"}))
    stadiums.to_sql("dim_stadiums", engine, if_exists="append", index=False)
    log(f"[OK] dim_stadiums: {len(stadiums)} rows")

    with engine.connect() as conn:
        res = pd.read_sql("SELECT stadium_id, stadium_name, city FROM dim_stadiums", conn)
    return {(r["stadium_name"], r["city"]): r["stadium_id"] for _, r in res.iterrows()}


# ─────────────────────────────────────────────────────────────
# STEP 6 - dim_teams
# ─────────────────────────────────────────────────────────────
def load_teams(df, engine):
    log("Loading dim_teams...")
    teams = (df[["team", "nationality"]]
             .drop_duplicates(subset=["team"])
             .reset_index(drop=True)
             .rename(columns={"team": "team_name"}))
    teams.to_sql("dim_teams", engine, if_exists="append", index=False)
    log(f"[OK] dim_teams: {len(teams)} rows")

    with engine.connect() as conn:
        res = pd.read_sql("SELECT team_id, team_name FROM dim_teams", conn)
    return dict(zip(res["team_name"], res["team_id"]))


# ─────────────────────────────────────────────────────────────
# STEP 7 - dim_players
# ─────────────────────────────────────────────────────────────
def load_players(df, engine, team_lookup):
    log("Loading dim_players...")
    cols = [
        "player_id", "player_name", "age", "nationality", "team",
        "jersey_number", "position", "height_cm", "weight_kg",
        "preferred_foot", "club_name", "market_value_eur",
        "total_goals_tournament", "total_assists_tournament",
        "total_minutes_tournament", "player_of_match_awards", "tournament_rating"
    ]
    pl = df[cols].drop_duplicates(subset=["player_id"]).copy()
    pl["team_id"] = pl["team"].map(team_lookup)
    pl = pl.drop(columns=["team"])
    pl.to_sql("dim_players", engine, if_exists="append", index=False)
    log(f"[OK] dim_players: {len(pl)} rows")


# ─────────────────────────────────────────────────────────────
# STEP 8 - dim_matches
# ─────────────────────────────────────────────────────────────
def load_matches(df, engine, team_lookup, stadium_lookup):
    log("Loading dim_matches...")
    with engine.connect() as conn:
        stage_df = pd.read_sql(
            "SELECT stage_id, stage_name FROM dim_tournament_stages", conn)
    stage_lookup = dict(zip(stage_df["stage_name"], stage_df["stage_id"]))

    cols = ["match_id", "match_date", "stadium", "city", "team",
            "opponent_team", "tournament_stage", "goals_team", "goals_opponent"]
    raw = df[cols].drop_duplicates(subset=["match_id"]).copy()

    raw["stadium_id"]   = raw.apply(
        lambda r: stadium_lookup.get((r["stadium"], r["city"])), axis=1)
    raw["stage_id"]     = raw["tournament_stage"].map(stage_lookup)
    raw["home_team_id"] = raw["team"].map(team_lookup)
    raw["away_team_id"] = raw["opponent_team"].map(team_lookup)

    m = raw[["match_id", "match_date", "stadium_id", "stage_id",
             "home_team_id", "away_team_id", "goals_team", "goals_opponent"]].copy()
    m.columns = ["match_id", "match_date", "stadium_id", "stage_id",
                 "home_team_id", "away_team_id", "goals_home_team", "goals_away_team"]
    m.to_sql("dim_matches", engine, if_exists="append", index=False)
    log(f"[OK] dim_matches: {len(m)} rows")


# ─────────────────────────────────────────────────────────────
# STEP 9 - player_match_stats (Fact Table)
# ─────────────────────────────────────────────────────────────
def load_fact(df, engine, team_lookup):
    log("Loading player_match_stats (54,600 rows)...")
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
    facts["team_id"]          = facts["team"].map(team_lookup)
    facts["opponent_team_id"] = facts["opponent_team"].map(team_lookup)
    facts = facts.drop(columns=["team", "opponent_team"])

    chunk  = 2000
    total  = len(facts)
    for start in range(0, total, chunk):
        batch = facts.iloc[start: start + chunk]
        batch.to_sql("player_match_stats", engine,
                     if_exists="append", index=False, method="multi")
        done = min(start + chunk, total)
        if (start // chunk) % 5 == 4 or done == total:
            log(f"  Progress: {done:,} / {total:,} ({done*100//total}%)")

    log(f"[OK] player_match_stats: {total:,} rows inserted")


# ─────────────────────────────────────────────────────────────
# STEP 10 - VERIFY
# ─────────────────────────────────────────────────────────────
def verify(engine):
    print()
    log("Verification:")
    tables = ["dim_tournament_stages", "dim_stadiums", "dim_teams",
              "dim_players", "dim_matches", "player_match_stats"]
    with engine.connect() as conn:
        for tbl in tables:
            n = conn.execute(text(f"SELECT COUNT(*) FROM `{tbl}`")).scalar()
            status = "[OK]" if n > 0 else "[!!]"
            print(f"    {status}  {tbl:<30}  {n:>8,} rows")
    print()
    log("ALL DATA LOADED SUCCESSFULLY!")


# ─────────────────────────────────────────────────────────────
# MAIN
# ─────────────────────────────────────────────────────────────
if __name__ == "__main__":
    print("=" * 60)
    print("FIFA WORLD CUP 2026 -- MySQL Data Loader")
    print("=" * 60)
    t0 = time.time()

    try:
        engine = setup_database()    # Connect + create DB
        drop_tables(engine)          # Clean slate
        create_tables(engine)        # Create all tables
        seed_stages(engine)          # Seed reference data

        df = load_csv()              # Load CSV

        stadium_lk = load_stadiums(df, engine)
        team_lk    = load_teams(df, engine)
        load_players(df, engine, team_lk)
        load_matches(df, engine, team_lk, stadium_lk)
        load_fact(df, engine, team_lk)

        verify(engine)

        print(f"  Total time: {time.time() - t0:.1f}s")
        print("=" * 60)

    except Exception as e:
        print(f"\nERROR: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
