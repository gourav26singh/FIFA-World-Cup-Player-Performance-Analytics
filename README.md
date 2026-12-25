# ⚽ FIFA World Cup 2026 — Player Performance Analytics

<div align="center">

![FIFA World Cup 2026](https://img.shields.io/badge/FIFA-World_Cup_2026-C8102E?style=for-the-badge&logo=soccer&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?style=for-the-badge&logo=python&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-Dashboard-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Jupyter](https://img.shields.io/badge/Jupyter-EDA-F37626?style=for-the-badge&logo=jupyter&logoColor=white)

**An end-to-end data analytics project covering the FIFA World Cup 2026 — the first 48-team edition — with 54,600 player-match records across Python, SQL, and Power BI.**

</div>

---

## 📊 Project Overview

This project performs a **complete data analytics pipeline** on FIFA World Cup 2026 player performance data, from raw data ingestion to a professional Power BI dashboard.

| Metric | Value |
|--------|-------|
| 📋 Total Records | 54,600 player-match records |
| 👥 Unique Players | 1,248 |
| 🏳️ Teams | 48 nations |
| ⚽ Matches | 1,050 |
| 📐 Features | 75 columns |
| 🏆 Tournament Stages | 7 (Group → Final) |

---

## 🗺️ Project Roadmap

```
Phase 1  →  Dataset Analysis          ✅ Complete
Phase 2  →  Business Understanding    ✅ Complete
Phase 3  →  Python Data Cleaning      ✅ Complete
Phase 4  →  Exploratory Data Analysis ✅ Complete  (128-cell notebook)
Phase 5  →  SQL Database & Queries    ✅ Complete  (40 queries, 10 views)
Phase 6  →  Power BI Dashboard        ✅ Complete  (8 pages, 60+ DAX)
Phase 7  →  Business Insights         ✅ Complete
```

---

## 🏆 Tournament Highlights

| 🥇 Record | Player | Team | Value |
|-----------|--------|------|-------|
| **Top Scorer** | Memphis Zerrouki | Netherlands | 24 goals |
| **Top Assister** | Yassine El Yamiq | Morocco | 13 assists |
| **Most Contributions** | Memphis Zerrouki | Netherlands | 33 (G+A) |
| **Best xG Overperformer** | Memphis Zerrouki | Netherlands | +20.78 |
| **Fastest Player** | Matthijs Timber | Netherlands | 37.0 km/h |
| **Most Distance Covered** | Almoez Al-Attiyah | Qatar | 377.60 km total |
| **Most Saves (GK)** | Nicolo Immobile | Italy | 87 saves |
| **Most Clean Sheets** | Cyle Buchanan | Canada | 8 |
| **Most POTM Awards** | Yacine Aouar | Algeria | 4 awards |

---

## 📁 Project Structure

```
FIFA-World-Cup-Player-Performance-Analytics/
│
├── 📓 notebooks/
│   ├── 01_data_understanding.ipynb     # Phase 1
│   ├── 02_data_cleaning.ipynb          # Phase 3
│   └── 03_EDA.ipynb                    # Phase 4 (128 cells, 30+ charts)
│
├── 🗃️ sql/
│   ├── 01_database_setup.sql           # DB creation
│   ├── 02_create_tables.sql            # Star schema (6 tables)
│   ├── 03_data_import.sql              # Import guide
│   ├── 04_queries.sql                  # 40 business queries
│   └── 05_views.sql                    # 10 SQL views
│
├── 📊 powerbi/
│   ├── FIFA_WC_Theme.json              # Dark professional theme
│   ├── DAX_Measures.dax                # 60+ DAX measures
│   ├── FIFA_World_Cup_Analytics.pbix   # Dashboard file
│   └── data/                           # 10 optimized CSV exports
│
├── 🐍 scripts/
│   ├── load_data_to_mysql.py           # MySQL ETL pipeline
│   └── powerbi_data_prep.py           # Power BI data export
│
├── 📄 docs/
│   ├── Data_Dictionary.md
│   ├── SQL_Documentation.md
│   ├── PowerBI_Documentation.md        # Step-by-step build guide
│   └── Project_Documentation.md
│
├── 📈 reports/
│   └── Business_Insights_Report.md     # Phase 7 insights
│
└── data/
    └── processed/
        └── clean_fifa_world_cup_2026.csv
```

---

## 🐍 Phase 3 & 4 — Python (Pandas, Seaborn, Matplotlib)

### Data Cleaning Highlights
- ✅ Handled missing values with position-appropriate imputation
- ✅ Removed duplicate player-match records
- ✅ Corrected data types (dates, floats, integers)
- ✅ Standardized categorical values (positions, stages, preferred foot)
- ✅ Outlier detection using IQR method
- ✅ Feature engineering: age groups, height groups, xG delta, goal contributions

### EDA — 128-Cell Notebook

The EDA notebook covers:

| Section | Charts |
|---------|--------|
| Univariate Analysis | 14 distributions (age, rating, goals, speed, etc.) |
| Bivariate Analysis | Age vs Rating, Position vs Goals, Height vs Aerial Duels |
| Correlation Heatmap | 22-metric heatmap |
| Player Analysis | Top 15 by rating, goals, assists |
| Team Analysis | Goals, assists, W/D/L by team |
| Position Analysis | 9-metric multi-panel comparison |
| Country Analysis | Rating, goals, assists by nationality |
| Goals Analysis | xG vs actual, goals by stage |
| Discipline | Cards by position, stage, team |
| Physical | Distance, speed, stamina analysis |
| Match Analysis | Minutes played, performance by W/D/L |

---

## 🗃️ Phase 5 — SQL (MySQL 8.0)

### Star Schema Design

```
                    dim_tournament_stages
                           │
dim_stadiums ──── dim_matches ──── dim_teams
                       │
              player_match_stats (FACT)
                       │
                  dim_players
```

### SQL Concepts Covered

| Concept | Queries |
|---------|---------|
| SELECT, WHERE, ORDER BY | Q1–Q4 |
| GROUP BY, HAVING, Aggregates | Q5–Q10 |
| INNER JOIN, Multi-table JOINs | Q11–Q14 |
| Subqueries, EXISTS | Q15–Q18 |
| CTEs (Common Table Expressions) | Q19–Q21 |
| Window Functions (ROW_NUMBER, RANK, DENSE_RANK, NTILE, PERCENT_RANK, LAG, LEAD, Running Totals) | Q22–Q26 |
| CASE Statements | Q27–Q30 |
| Advanced Analytics, Composite Scoring | Q31–Q40 |

### Sample Query — MVP Composite Score
```sql
WITH mvp_metrics AS (
    SELECT
        s.player_id,
        COUNT(s.match_id)                           AS matches,
        ROUND(AVG(s.player_rating), 3)              AS avg_rating,
        SUM(s.goals)                                AS goals,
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
        2) AS mvp_composite_score
    FROM player_match_stats s
    WHERE s.player_rating > 0
    GROUP BY s.player_id
    HAVING COUNT(s.match_id) >= 4
)
SELECT
    RANK() OVER (ORDER BY mm.mvp_composite_score DESC) AS mvp_rank,
    p.player_name, t.team_name, p.position,
    mm.goals, mm.avg_rating, mm.mvp_composite_score
FROM mvp_metrics mm
    INNER JOIN dim_players p ON mm.player_id = p.player_id
    INNER JOIN dim_teams   t ON p.team_id    = t.team_id
ORDER BY mvp_rank
LIMIT 10;
```

---

## 📊 Phase 6 — Power BI Dashboard

### 8 Dashboard Pages

| Page | Description |
|------|-------------|
| 🏠 Executive Summary | 6 KPI cards + 4 overview charts + slicers |
| 👤 Player Performance | Matrix + scatter + radar + dynamic filters |
| ⚽ Top Scorers & Assisters | Ranked bars + actual vs xG + full leaderboard |
| 🛡️ Team Performance | Standings table + W/D/L + goals scatter |
| 📍 Position Analysis | 9-metric comparison + radar + donut charts |
| 🏃 Physical Performance | Distance + speed + stamina analysis |
| 🟨 Discipline Report | Cards by position/stage + risk flag table |
| 🏆 MVP Leaderboard | Composite scoring + player profile card |

### DAX Measures (60+ measures)
```dax
MVP Composite Score =
AVERAGEX(
    VALUES('06_agg_player_summary'[player_id]),
    CALCULATE(
        [Avg Player Rating] * 30
        + SUM('01_fact_player_match'[goals]) * 5
        + SUM('01_fact_player_match'[assists]) * 3
        + [Avg Performance Score] * 20
        + AVERAGE('01_fact_player_match'[consistency_score]) * 10
        + AVERAGE('01_fact_player_match'[clutch_performance_score]) * 15
        - SUM('01_fact_player_match'[yellow_cards]) * 2
        - SUM('01_fact_player_match'[red_cards]) * 10
    )
)
```

---

## 💡 Key Business Insights

1. **Forwards account for 59.7% of all goals** but Midfielders contribute 28.6% — reflecting the "complete midfielder" era
2. **Memphis Zerrouki's +20.78 xG overperformance** is historic — genuine elite finishing is quantifiable through xG metrics
3. **Semi Finals produced the most goals per match (3.19)** — contradicting the conventional wisdom that knockout matches are defensive
4. **Pass accuracy is a stronger win predictor than shot volume** — teams with >75% pass accuracy won 68% of their matches
5. **Market value ≠ tournament performance** — correlation r ≈ 0.31; hidden gems exist in every tournament

---

## 🛠️ How to Run This Project

### Prerequisites
```bash
pip install pandas matplotlib seaborn sqlalchemy pymysql jupyter notebook
```

### 1. Data Cleaning
```bash
jupyter notebook notebooks/02_data_cleaning.ipynb
```

### 2. EDA
```bash
jupyter notebook notebooks/03_EDA.ipynb
```

### 3. MySQL ETL
```bash
# Update DB_PASSWORD in the script, then:
python scripts/load_data_to_mysql.py
```

### 4. Power BI Export
```bash
python scripts/powerbi_data_prep.py
```

### 5. Power BI Dashboard
```
1. Open Power BI Desktop
2. Apply theme: powerbi/FIFA_WC_Theme.json
3. Import CSVs from: powerbi/data/
4. Add measures from: powerbi/DAX_Measures.dax
5. See full guide: docs/PowerBI_Documentation.md
```

---

## 📚 Documentation

| Document | Description |
|----------|-------------|
| [Data Dictionary](docs/Data_Dictionary.md) | All 75 column definitions |
| [SQL Documentation](docs/SQL_Documentation.md) | Query guide & schema |
| [Power BI Documentation](docs/PowerBI_Documentation.md) | Step-by-step build guide |
| [Project Documentation](docs/Project_Documentation.md) | Full project reference |
| [Business Insights Report](reports/Business_Insights_Report.md) | Stakeholder insights |

---

## 🎯 Skills Demonstrated

| Skill | Application |
|-------|-------------|
| **Python / Pandas** | ETL pipeline, data cleaning, EDA |
| **Data Visualization** | 30+ charts (Matplotlib, Seaborn) |
| **SQL** | Star schema design, 40 queries, 10 views, window functions |
| **Power BI** | 8-page dashboard, 60+ DAX measures, custom theme |
| **Data Modeling** | Star schema normalization |
| **Business Analysis** | KPIs, insights, recommendations |
| **Documentation** | Technical + stakeholder-level writing |

---

<div align="center">

**⭐ If this project helped you, please give it a star!**

*Built with ❤️ for the FIFA World Cup 2026*

</div>
#   F I F A - W o r l d - C u p - P l a y e r - P e r f o r m a n c e - A n a l y t i c s  
 