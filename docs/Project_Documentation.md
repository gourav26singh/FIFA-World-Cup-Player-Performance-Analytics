# FIFA World Cup 2026 — Player Performance Analytics
## Complete Project Documentation

**Version:** 1.0 | **Status:** Complete | **Date:** August 2026

---

## Table of Contents
1. [Project Overview](#project-overview)
2. [Project Structure](#project-structure)
3. [Dataset Description](#dataset-description)
4. [Technology Stack](#technology-stack)
5. [Phase-by-Phase Documentation](#phases)
6. [How to Reproduce](#how-to-reproduce)
7. [Key Results](#key-results)

---

## 1. Project Overview

| Field | Detail |
|-------|--------|
| **Project Name** | FIFA World Cup 2026 Player Performance Analytics |
| **Domain** | Sports Analytics / Data Science |
| **Duration** | August 2026 |
| **Data Source** | Synthetic tournament dataset (54,600 records) |
| **Tools Used** | Python, MySQL 8.0, Power BI Desktop |
| **Team Size** | 1 (Individual Project) |

### Business Problem
The FIFA World Cup 2026 (first 48-team edition) generates massive amounts of player performance data. Coaches, scouts, analysts, and broadcasters need actionable insights from this data to make informed decisions about player selection, tactical planning, transfer valuations, and tournament analysis.

### Objectives
1. Build a production-quality data pipeline from raw data → clean data → SQL database → dashboard
2. Identify the tournament's top performers across all positions and metrics
3. Derive actionable insights for coaching staff, scouts, and analysts
4. Demonstrate end-to-end data analytics skills across Python, SQL, and Power BI

---

## 2. Project Structure

```
FIFA-World-Cup-Player-Performance-Analytics/
│
├── data/
│   ├── raw/                          # Original dataset
│   └── processed/
│       └── clean_fifa_world_cup_2026.csv   # Cleaned dataset (54,600 rows)
│
├── notebooks/
│   ├── 01_data_understanding.ipynb   # Phase 1: Dataset Analysis
│   ├── 02_data_cleaning.ipynb        # Phase 3: Data Cleaning
│   └── 03_EDA.ipynb                  # Phase 4: EDA (128 cells)
│
├── sql/
│   ├── 01_database_setup.sql         # Database creation
│   ├── 02_create_tables.sql          # Star schema (6 tables)
│   ├── 03_data_import.sql            # Import guide
│   ├── 04_queries.sql                # 40 business queries (1,503 lines)
│   └── 05_views.sql                  # 10 reusable views
│
├── powerbi/
│   ├── FIFA_WC_Theme.json            # Dark professional theme
│   ├── DAX_Measures.dax              # 60+ DAX measures
│   ├── FIFA_World_Cup_Analytics.pbix # Power BI dashboard file
│   └── data/                         # 10 optimized CSV exports
│
├── scripts/
│   ├── config.py                     # Project configuration
│   ├── append_eda_cells.py           # EDA notebook automation
│   ├── load_data_to_mysql.py         # MySQL ETL pipeline
│   └── powerbi_data_prep.py          # Power BI CSV export
│
├── src/
│   └── cleaning.py                   # Data cleaning module
│
├── reports/
│   └── Business_Insights_Report.md  # Phase 7 insights
│
├── docs/
│   ├── Data_Dictionary.md            # Column definitions
│   ├── SQL_Documentation.md          # SQL query guide
│   ├── PowerBI_Documentation.md      # Dashboard build guide
│   └── Project_Documentation.md      # This file
│
├── outputs/                          # Chart outputs from EDA
├── requirements.txt                  # Python dependencies
└── README.md                         # GitHub README
```

---

## 3. Dataset Description

### Source
Synthetic FIFA World Cup 2026 player performance dataset, generated to simulate realistic tournament statistics for all 48 participating nations.

### Scale
| Metric | Value |
|--------|-------|
| Total Records | 54,600 |
| Unique Players | 1,248 |
| Unique Teams | 48 |
| Unique Matches | 1,050 |
| Unique Stadiums | 16 |
| Columns | 75 |

### Column Categories
| Category | Columns | Examples |
|----------|---------|---------|
| Player Profile | 12 | player_id, name, age, position, nationality |
| Match Context | 8 | match_id, date, stage, result, opponent |
| Attacking Stats | 9 | goals, assists, shots, xG, key_passes |
| Passing Stats | 6 | total_passes, successful_passes, pass_accuracy |
| Defensive Stats | 10 | tackles, interceptions, clearances, blocks |
| Discipline | 4 | yellow_cards, red_cards, fouls_committed |
| Goalkeeper Stats | 6 | saves, clean_sheet, goals_conceded |
| Physical Stats | 7 | distance_km, sprint_km, top_speed, stamina |
| Performance Scores | 9 | player_rating, performance_score, creativity |
| Tournament Totals | 5 | total_goals_tournament, tournament_rating |

---

## 4. Technology Stack

| Tool | Version | Purpose |
|------|---------|---------|
| Python | 3.12 | Data cleaning, EDA, ETL |
| Pandas | 2.x | Data manipulation |
| Matplotlib | 3.x | Visualization |
| Seaborn | 0.13.x | Statistical plots |
| MySQL | 8.0.44 | Relational database |
| SQLAlchemy | 2.x | Python-MySQL connector |
| PyMySQL | 1.x | MySQL driver |
| Power BI Desktop | Latest | Dashboard & visualization |
| Jupyter Notebook | 7.x | Interactive analysis |

---

## 5. Phase-by-Phase Documentation

### Phase 1 — Dataset Analysis ✅
- Analyzed all 75 columns
- Identified data types, missing values, duplicates
- Documented relationships between tables
- Created Data Dictionary

### Phase 2 — Business Understanding ✅
- Defined business problem and stakeholders
- Set KPIs: goals, ratings, efficiency metrics
- Identified 20+ business questions to answer

### Phase 3 — Data Cleaning ✅
**Key cleaning steps:**
- Handled missing values (imputation strategies by column type)
- Removed duplicate player-match records
- Corrected data type conversions (dates, floats, integers)
- Standardized categorical values (positions, stages, foot preference)
- Outlier detection and treatment for physical metrics
- Feature engineering: age_group, height_group, goal_contributions, xG_delta
- Export: `clean_fifa_world_cup_2026.csv` (54,600 rows × 75 columns)

### Phase 4 — Exploratory Data Analysis ✅
**128-cell Jupyter Notebook covering:**

**Univariate Analysis:**
- Position distribution, age distribution, height/weight distributions
- Market value distribution, distance/speed/stamina distributions
- Player rating and all composite score distributions

**Bivariate Analysis:**
- Age vs Player Rating (scatter + age group bars)
- Position vs Goals (total + per-match)
- Height vs Aerial Duels Won
- Offensive vs Defensive Contribution (player classification)

**Correlation Analysis:**
- 22-metric correlation heatmap
- Top correlations with player_rating identified

**Player Analysis:**
- Top 15 by rating, goals, assists

**Team Analysis:**
- Goals/assists by team, average rating, W/D/L distribution

**Position Analysis:**
- 9-panel multi-metric position comparison

**Country Analysis:**
- Player count, rating, goals, assists by nationality

**Goals Analysis:**
- xG vs actual comparison, goals by stage

**Discipline Analysis:**
- Yellow/red cards by position and stage

**Physical Analysis:**
- Distance, speed, stamina by position and match result

### Phase 5 — SQL Project ✅

**Database:** `fifa_world_cup_2026` (MySQL 8.0)
**Schema:** Star Schema with 6 tables

**Tables:**

| Table | Type | Rows |
|-------|------|------|
| dim_tournament_stages | Dimension | 7 |
| dim_stadiums | Dimension | 16 |
| dim_teams | Dimension | 48 |
| dim_players | Dimension | 1,248 |
| dim_matches | Dimension | 1,050 |
| player_match_stats | Fact | 54,600 |

**Queries (04_queries.sql — 1,503 lines):**
- Section 1: Basic SELECT/WHERE (Q1–Q4)
- Section 2: GROUP BY / HAVING (Q5–Q10)
- Section 3: JOINs (Q11–Q14)
- Section 4: Subqueries / Correlated Subqueries (Q15–Q18)
- Section 5: CTEs (Q19–Q21)
- Section 6: Window Functions — ROW_NUMBER, RANK, DENSE_RANK, NTILE, PERCENT_RANK, LAG, LEAD, Running Totals (Q22–Q26)
- Section 7: CASE Statements (Q27–Q30)
- Section 8: Advanced Analytics (Q31–Q40)

**Views (05_views.sql):**
1. vw_player_tournament_summary
2. vw_team_performance_summary
3. vw_top_scorers
4. vw_top_assisters
5. vw_goalkeeper_stats
6. vw_discipline_summary
7. vw_physical_performance
8. vw_match_summary
9. vw_mvp_leaderboard
10. vw_position_benchmarks

### Phase 6 — Power BI Dashboard ✅

**10 CSV data files exported** via `scripts/powerbi_data_prep.py`
**60+ DAX measures** documented in `powerbi/DAX_Measures.dax`
**Professional dark theme** applied via `powerbi/FIFA_WC_Theme.json`

**8 Dashboard Pages:**
1. Executive Summary — KPIs + tournament overview charts
2. Player Performance — Individual deep-dive with filters
3. Top Scorers & Assisters — Leaderboards + xG analysis
4. Team Performance — Standings + W/D/L analysis
5. Position Analysis — Multi-metric position benchmarks
6. Physical Performance — Distance, speed, stamina
7. Discipline Report — Cards, fouls, risk flags
8. MVP Leaderboard — Composite scoring

### Phase 7 — Business Insights ✅
- Complete insights report (10 sections)
- 20+ actionable recommendations
- Stakeholder-ready executive summary
- This project documentation

---

## 6. How to Reproduce

### Prerequisites
```bash
pip install pandas matplotlib seaborn sqlalchemy pymysql jupyter
```

### Step 1: Data Cleaning
```bash
# Open and run all cells in:
notebooks/02_data_cleaning.ipynb
```

### Step 2: EDA
```bash
# Open and run all cells in:
notebooks/03_EDA.ipynb
```

### Step 3: MySQL Setup
```bash
# 1. Start MySQL Server 8.0
# 2. Run the ETL script:
python scripts/load_data_to_mysql.py
# (Update DB_PASSWORD in the script first)
```

### Step 4: SQL Analysis
```sql
-- In MySQL Workbench, run in order:
sql/01_database_setup.sql
sql/02_create_tables.sql   -- (auto-handled by ETL script)
sql/04_queries.sql
sql/05_views.sql
```

### Step 5: Power BI
```bash
# 1. Export Power BI CSVs:
python scripts/powerbi_data_prep.py

# 2. Open Power BI Desktop
# 3. Apply theme: powerbi/FIFA_WC_Theme.json
# 4. Import all CSVs from powerbi/data/
# 5. Add DAX measures from: powerbi/DAX_Measures.dax
# 6. Build 8 pages per: docs/PowerBI_Documentation.md
```

---

## 7. Key Results

### Tournament Records
| Record | Player | Team | Value |
|--------|--------|------|-------|
| Top Scorer | Memphis Zerrouki | Netherlands | 24 goals |
| Top Assister | Yassine El Yamiq | Morocco | 13 assists |
| Most Contributions | Memphis Zerrouki | Netherlands | 33 (G+A) |
| Best xG Over | Memphis Zerrouki | Netherlands | +20.78 |
| Fastest Player | Matthijs Timber | Netherlands | 37.0 km/h |
| Most Distance | Almoez Al-Attiyah | Qatar | 377.60 km |
| Most Saves | Nicolo Immobile | Italy | 87 saves |
| Most Clean Sheets | Cyle Buchanan | Canada | 8 |
| Most POTM Awards | Yacine Aouar | Algeria | 4 |

### Project Statistics
| Metric | Value |
|--------|-------|
| Total Lines of Code (Python) | 2,000+ |
| Total Lines of SQL | 2,500+ |
| EDA Notebook Cells | 128 |
| SQL Queries | 40 |
| SQL Views | 10 |
| Power BI DAX Measures | 60+ |
| Power BI Dashboard Pages | 8 |
| CSV Exports for Power BI | 10 |
| Total Documentation | 5 markdown files |

---

*FIFA World Cup 2026 Player Performance Analytics | Complete Project Documentation*
