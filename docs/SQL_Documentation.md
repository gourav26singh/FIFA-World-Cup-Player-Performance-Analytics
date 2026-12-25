# FIFA World Cup 2026 — SQL Documentation

---

## Database Overview

| Item | Detail |
|------|--------|
| **Database Name** | `fifa_world_cup_2026` |
| **Engine** | MySQL 8.0.44 |
| **Schema Type** | Star Schema |
| **Total Tables** | 6 (1 Fact + 5 Dimensions) |
| **Total Records** | 54,600 (fact table) |
| **SQL Files** | 5 |
| **Queries** | 40 |
| **Views** | 10 |

---

## Star Schema Diagram

```
                ┌─────────────────────┐
                │  dim_tournament_    │
                │     stages          │
                │  stage_id (PK)      │
                │  stage_name         │
                │  stage_order        │
                │  is_knockout        │
                └──────────┬──────────┘
                           │
┌─────────────┐   ┌────────┴────────────────────┐   ┌─────────────┐
│ dim_stadiums│   │       dim_matches            │   │  dim_teams  │
│ stadium_id  ├──►│  match_id (PK)              │◄──┤  team_id    │
│ stadium_name│   │  match_date                 │   │  team_name  │
│ city        │   │  stadium_id (FK)            │   │  nationality│
└─────────────┘   │  stage_id (FK)              │   └──────┬──────┘
                  │  home_team_id (FK)          │          │
                  │  away_team_id (FK)          │          │
                  └────────────┬────────────────┘          │
                               │                           │
                  ┌────────────▼────────────────┐          │
                  │    player_match_stats        │          │
                  │      (FACT TABLE)            │          │
                  │  stat_id (PK)               │          │
                  │  player_id (FK) ────────────┼───────┐  │
                  │  match_id (FK)              │       │  │
                  │  team_id (FK) ──────────────┼───────┼──┘
                  │  opponent_team_id (FK)      │       │
                  │  [55 stat columns]          │       │
                  └─────────────────────────────┘       │
                                                        │
                                           ┌────────────▼──────────┐
                                           │      dim_players       │
                                           │  player_id (PK)        │
                                           │  player_name           │
                                           │  age, position         │
                                           │  team_id (FK)          │
                                           │  [10 more columns]     │
                                           └────────────────────────┘
```

---

## SQL Files Reference

| File | Purpose | Lines |
|------|---------|-------|
| `01_database_setup.sql` | Create database | ~30 |
| `02_create_tables.sql` | All 6 tables + constraints + indexes | ~244 |
| `03_data_import.sql` | Import guide + verification queries | ~200 |
| `04_queries.sql` | 40 business queries | 1,503 |
| `05_views.sql` | 10 reusable views | ~423 |

---

## Table Reference

### dim_tournament_stages

| Column | Type | Description |
|--------|------|-------------|
| stage_id | INT PK | Auto-increment |
| stage_name | VARCHAR(50) | Stage label |
| stage_order | INT | 1 (Group) → 7 (Final) |
| is_knockout | BOOLEAN | TRUE for knockout stages |

### dim_stadiums

| Column | Type | Description |
|--------|------|-------------|
| stadium_id | INT PK | Auto-increment |
| stadium_name | VARCHAR(150) | Venue name |
| city | VARCHAR(100) | Host city |

### dim_teams

| Column | Type | Description |
|--------|------|-------------|
| team_id | INT PK | Auto-increment |
| team_name | VARCHAR(100) | National team name |
| nationality | VARCHAR(100) | Country |

### dim_players

| Column | Type | Description |
|--------|------|-------------|
| player_id | VARCHAR(10) PK | e.g. P00055 |
| player_name | VARCHAR(150) | Full name |
| age | TINYINT | Player age |
| nationality | VARCHAR(100) | Country |
| team_id | INT FK | → dim_teams |
| jersey_number | TINYINT | Shirt number |
| position | VARCHAR(20) | GK/DEF/MID/FWD |
| height_cm | SMALLINT | Height |
| weight_kg | SMALLINT | Weight |
| preferred_foot | VARCHAR(10) | Left / Right |
| club_name | VARCHAR(150) | Club |
| market_value_eur | BIGINT | EUR value |
| total_goals_tournament | INT | Season total |
| total_assists_tournament | INT | Season total |
| total_minutes_tournament | INT | Season total |
| player_of_match_awards | INT | POTM count |
| tournament_rating | DECIMAL(4,2) | Avg rating |

### dim_matches

| Column | Type | Description |
|--------|------|-------------|
| match_id | VARCHAR(10) PK | e.g. M00001 |
| match_date | DATE | Match date |
| stadium_id | INT FK | → dim_stadiums |
| stage_id | INT FK | → dim_tournament_stages |
| home_team_id | INT FK | → dim_teams |
| away_team_id | INT FK | → dim_teams |
| goals_home_team | TINYINT | Goals by home team |
| goals_away_team | TINYINT | Goals by away team |

### player_match_stats (Fact)

55 columns covering: match result, attacking, passing, defensive, discipline, goalkeeper, physical, and composite performance stats. See `02_create_tables.sql` for full schema.

---

## Query Index — 04_queries.sql

### Section 1: Basic SELECT / WHERE / ORDER BY
| Q# | Business Question |
|----|-------------------|
| Q1 | List all players with team, position, market value |
| Q2 | Young Forwards under 23 |
| Q3 | Players with Player of the Match awards |
| Q4 | Matches in Semi Finals and Final |

### Section 2: GROUP BY / HAVING / Aggregates
| Q# | Business Question |
|----|-------------------|
| Q5 | Goals, assists, rating, discipline by position |
| Q6 | Top 10 goal-scoring teams |
| Q7 | Teams with >5 yellow cards (HAVING) |
| Q8 | Avg player rating by nationality (min 3 players) |
| Q9 | Goals by tournament stage |
| Q10 | Top 10 scorers with xG comparison |

### Section 3: JOINs
| Q# | Business Question |
|----|-------------------|
| Q11 | Match details with home/away team names |
| Q12 | Players who played in the Final |
| Q13 | Goalkeeper performance summary |
| Q14 | Defensive workload by position and team |

### Section 4: Subqueries
| Q# | Business Question |
|----|-------------------|
| Q15 | Players with above-average player rating |
| Q16 | Top scorer from each team (derived table) |
| Q17 | Players scoring more than team average |
| Q18 | Teams with at least one red-carded player (EXISTS) |

### Section 5: CTEs
| Q# | Business Question |
|----|-------------------|
| Q19 | Player tournament summary (single CTE) |
| Q20 | Team win rate + goal difference (chained CTEs) |
| Q21 | xG overperformers — elite finishers |

### Section 6: Window Functions
| Q# | Window Function | Business Question |
|----|----------------|-------------------|
| Q22 | RANK / DENSE_RANK / ROW_NUMBER | Goals within each position |
| Q23 | SUM OVER (running total) | Cumulative goals by stage |
| Q24 | NTILE / PERCENT_RANK | Rating percentile by position |
| Q25 | LAG / LEAD | Match-by-match goal trend |
| Q26 | RANK | Overall tournament top 10 |

### Section 7: CASE Statements
| Q# | Business Question |
|----|-------------------|
| Q27 | Age group + performance tier classification |
| Q28 | Player tactical classification (Offensive / Defensive / Balanced) |
| Q29 | Discipline risk flags |
| Q30 | Stadium scoring environment categories |

### Section 8: Advanced Analytics
| Q# | Business Question |
|----|-------------------|
| Q31 | Last 3 matches form vs overall (Hot / Poor / Consistent) |
| Q32 | Value-for-money players (rating per €M) |
| Q33 | Head-to-head team comparison |
| Q34 | Passing accuracy tiers by team |
| Q35 | Physical endurance leaders |
| Q36 | Clutch performers in knockout stage |
| Q37 | Top assist providers + creativity metrics |
| Q38 | Team consistency — STDDEV of ratings |
| Q39 | Goals by position × stage (PIVOT simulation) |
| Q40 | Tournament MVP composite score ranking |

---

## Views Reference — 05_views.sql

| View Name | Purpose | Source Tables |
|-----------|---------|---------------|
| `vw_player_tournament_summary` | Complete player stats | fact + dim_players + dim_teams |
| `vw_team_performance_summary` | Team W/D/L + goals + metrics | fact + dim_teams |
| `vw_top_scorers` | Ranked scorers with xG | fact + dim_players + dim_teams |
| `vw_top_assisters` | Ranked assisters with xA + creativity | fact + dim_players + dim_teams |
| `vw_goalkeeper_stats` | GK-specific metrics | fact + dim_players + dim_teams |
| `vw_discipline_summary` | Cards + fouls + risk flag | fact + dim_players + dim_teams |
| `vw_physical_performance` | Distance + speed + stamina | fact + dim_players + dim_teams |
| `vw_match_summary` | Scorelines + match outcomes | dim_matches + dim_teams + dim_stadiums |
| `vw_mvp_leaderboard` | Composite MVP scoring | fact + dim_players + dim_teams |
| `vw_position_benchmarks` | Avg stats per position | fact + dim_players |

---

## Running the SQL Project

### Option A: Python ETL (Recommended)
```bash
# Update DB_PASSWORD in the script
python scripts/load_data_to_mysql.py
```

### Option B: Manual MySQL
```sql
-- Run in MySQL Workbench in this order:
SOURCE sql/01_database_setup.sql;
SOURCE sql/02_create_tables.sql;
-- Then import data via scripts/load_data_to_mysql.py
SOURCE sql/04_queries.sql;
SOURCE sql/05_views.sql;
```

### Verify Import
```sql
SELECT 'dim_tournament_stages' AS tbl, COUNT(*) AS rows FROM dim_tournament_stages
UNION ALL SELECT 'dim_stadiums',       COUNT(*) FROM dim_stadiums
UNION ALL SELECT 'dim_teams',          COUNT(*) FROM dim_teams
UNION ALL SELECT 'dim_players',        COUNT(*) FROM dim_players
UNION ALL SELECT 'dim_matches',        COUNT(*) FROM dim_matches
UNION ALL SELECT 'player_match_stats', COUNT(*) FROM player_match_stats;
```

Expected output:
```
dim_tournament_stages     7
dim_stadiums             16
dim_teams                48
dim_players           1,248
dim_matches           1,050
player_match_stats   54,600
```

---

*FIFA World Cup 2026 Player Performance Analytics — SQL Documentation v1.0*
