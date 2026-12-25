# FIFA World Cup 2026 — Power BI Dashboard
## Phase 6 Complete Build Guide

---

## Overview

| Item | Detail |
|------|--------|
| **Tool** | Microsoft Power BI Desktop |
| **Theme File** | `powerbi/FIFA_WC_Theme.json` |
| **DAX File** | `powerbi/DAX_Measures.dax` |
| **Data Folder** | `powerbi/data/` (10 CSV files) |
| **Total Pages** | 8 dashboard pages |
| **Total Rows** | 54,600 player match records |

---

## Dashboard Pages

| # | Page | Purpose |
|---|------|---------|
| 1 | **Executive Summary** | KPI overview, tournament highlights |
| 2 | **Player Performance** | Individual player deep-dive |
| 3 | **Top Scorers & Assisters** | Goals, xG, assists leaderboard |
| 4 | **Team Performance** | Team standings, W/D/L, goals |
| 5 | **Position Analysis** | Position-wise metric benchmarks |
| 6 | **Physical Performance** | Distance, speed, stamina |
| 7 | **Discipline Report** | Cards, fouls, risk flags |
| 8 | **MVP Leaderboard** | Composite MVP scoring |

---

## STEP 1 — Setup Power BI

### 1.1 Apply the Dark Theme
1. Open **Power BI Desktop**
2. Go to **View → Themes → Browse for themes**
3. Select: `powerbi/FIFA_WC_Theme.json`
4. Click **Apply**

### 1.2 Import All 10 CSV Files
1. Click **Home → Get Data → Text/CSV**
2. Import each file from `powerbi/data/` one by one:

| File | Use As |
|------|--------|
| `01_fact_player_match.csv` | Main Fact Table |
| `02_dim_players.csv` | Player Dimension |
| `03_dim_teams.csv` | Team Dimension |
| `04_dim_matches.csv` | Match Dimension |
| `05_dim_tournament_stages.csv` | Stage Reference |
| `06_agg_player_summary.csv` | Player Summary |
| `07_agg_team_summary.csv` | Team Summary |
| `08_agg_position_benchmarks.csv` | Position Benchmarks |
| `09_agg_stage_goals.csv` | Stage Goals |
| `10_agg_top_scorers.csv` | Top Scorers |

### 1.3 Create Relationships (Model View)
Go to **Model View** and create these relationships:

| From Table | Column | → | To Table | Column |
|-----------|--------|---|----------|--------|
| `01_fact_player_match` | player_id | → | `02_dim_players` | player_id |
| `01_fact_player_match` | match_id | → | `04_dim_matches` | match_id |
| `01_fact_player_match` | team | → | `03_dim_teams` | team_name |
| `01_fact_player_match` | tournament_stage | → | `05_dim_tournament_stages` | stage_name |
| `06_agg_player_summary` | player_id | → | `02_dim_players` | player_id |
| `07_agg_team_summary` | team | → | `03_dim_teams` | team_name |

> [!TIP]
> Set all relationships as **Many-to-One** with **Single** filter direction.

### 1.4 Add All DAX Measures
1. Select any table (recommended: create a blank table named `_Measures`)
2. Go to **Modeling → New Measure**
3. Copy-paste each measure from `powerbi/DAX_Measures.dax`

---

## STEP 2 — Page 1: Executive Summary

**Purpose:** High-level KPI cards giving instant tournament overview.

### Layout Design
```
┌─────────────────────────────────────────────────────┐
│  🏆 FIFA WORLD CUP 2026 — Player Performance        │
│     Analytics Dashboard                              │
├────────┬────────┬────────┬────────┬────────┬────────┤
│ TEAMS  │ PLYERS │ MATCHS │ GOALS  │ASSISTS │AVG RTG │
│  48    │ 1,248  │ 1,050  │ ####   │  ###   │  X.XX  │
├───────────────────────┬─────────────────────────────┤
│  Goals by Stage       │  Top 5 Teams (Points)       │
│  (Bar Chart)          │  (Horizontal Bar)           │
├───────────────────────┼─────────────────────────────┤
│  Win Rate by Team     │  Goals by Position          │
│  (Map / Bar)          │  (Donut Chart)              │
└───────────────────────┴─────────────────────────────┘
```

### Visuals to Add

**KPI Cards (top row):**
| Card | Measure | Format |
|------|---------|--------|
| Total Teams | `Total Teams` | Bold number |
| Total Players | `Total Players` | Bold number |
| Total Matches | `Total Matches` | Bold number |
| Total Goals | `Total Goals` | Bold number |
| Total Assists | `Total Assists` | Bold number |
| Avg Player Rating | `Avg Player Rating` | 2 decimal |

**Charts:**
1. **Clustered Bar** — Goals by Tournament Stage (`09_agg_stage_goals`)
   - Axis: `stage_name` | Values: `total_goals`, `goals_per_match`
   - Sort by: `stage_order`

2. **Horizontal Bar** — Top 10 Teams by Points (`07_agg_team_summary`)
   - Axis: `team` | Values: `points`, `goals_scored`

3. **Donut Chart** — Goals by Position (`06_agg_player_summary`)
   - Legend: `position` | Values: `total_goals`

4. **Multi-Row Card** — Tournament Records:
   - Top Scorer | Most Assists | Most Clean Sheets | Fastest Player

**Slicers:**
- Tournament Stage (dropdown)
- Position (tile buttons)

---

## STEP 3 — Page 2: Player Performance

**Purpose:** Deep-dive into individual player statistics.

### Layout
```
┌──────────────────────────────────────────────────────┐
│  PLAYER PERFORMANCE DEEP-DIVE                        │
├──── SLICERS ─────────────────────────────────────────┤
│  [Team ▼]  [Position ▼]  [Tournament Stage ▼]       │
├────────┬─────────────────────────────────────────────┤
│ Player │ Rating │ Goals │ Assists │ Contribution %   │
│ Cards  │                                             │
├────────┴─────────────────────────────────────────────┤
│  Scatter: Offensive vs Defensive Contribution        │
├──────────────────┬───────────────────────────────────┤
│  Radar Chart     │  Table: Top 25 Players by Rating  │
│  (Player Profile)│                                   │
└──────────────────┴───────────────────────────────────┘
```

### Visuals

1. **Matrix / Table** — Player stats
   - Rows: `player_name`, `team`, `position`
   - Values: `avg_player_rating`, `total_goals`, `total_assists`, `goal_contributions`, `avg_pass_accuracy`, `avg_offensive`, `avg_defensive`
   - Source: `06_agg_player_summary`

2. **Scatter Chart** — Offensive vs Defensive Contribution
   - X: `avg_offensive` | Y: `avg_defensive`
   - Size: `total_goals` | Color: `position`
   - Tooltip: player_name, team

3. **KPI Cards** (selected player context):
   - Avg Rating | Goals | Assists | Matches Played | Distance (km)

4. **Slicer Panel:**
   - Team (search box)
   - Position (buttons: GK / DEF / MID / FWD)
   - Age Group (tile)
   - Preferred Foot (toggle)

---

## STEP 4 — Page 3: Top Scorers & Assisters

**Purpose:** Goals leaderboard with xG analysis.

### Visuals

1. **Ranked Bar Chart** — Top 15 Goal Scorers
   - Source: `10_agg_top_scorers`
   - Bars: `total_goals` | Color by: `position`
   - Data labels: show goal count

2. **Grouped Bar** — Actual Goals vs xG (Top 15)
   - Source: `10_agg_top_scorers`
   - Group: `player_name`
   - Series: `total_goals` (red), `total_xg` (grey)

3. **Table** — Full Scorers Leaderboard
   - Columns: Rank | Player | Team | Goals | Assists | xG | xG +/- | Shots | Conv%
   - Source: `06_agg_player_summary`
   - Conditional formatting on `total_goals`

4. **Bar Chart** — Top 15 Assisters
   - Source: `06_agg_player_summary`
   - Bars: `total_assists` | Sort: descending

5. **KPI Cards:**
   - Tournament Top Scorer (TOPN 1 by goals)
   - Most Assists
   - Highest xG
   - Best Conversion Rate

---

## STEP 5 — Page 4: Team Performance

**Purpose:** Team standings, goals, form analysis.

### Visuals

1. **Table** — Team Standings
   - Columns: Rank | Team | P | W | D | L | GF | GA | GD | Pts | Win%
   - Source: `07_agg_team_summary`
   - Color rows: Win (green), Draw (amber), Loss (red)

2. **Stacked Bar** — W/D/L by Team (Top 20)
   - Source: `07_agg_team_summary`
   - Series: `wins` (green), `draws` (yellow), `losses` (red)

3. **Clustered Bar** — Goals Scored by Team (Top 15)
   - Bars: `goals_scored`, `total_assists`
   - Sort: by goals descending

4. **Scatter** — Goals vs Win Rate
   - X: `win_rate_pct` | Y: `goals_scored`
   - Size: `points` | Tooltip: team name

5. **Multi-row Cards** — Team KPIs:
   - Most Goals | Highest Win Rate | Most Disciplined | Best Avg Rating

6. **Slicers:**
   - Team (search)
   - Min Wins filter (slider)

---

## STEP 6 — Page 5: Position Analysis

**Purpose:** How metrics differ across GK / DEF / MID / FWD.

### Visuals

1. **Clustered Bar (9 charts)** — One per metric by position:
   - Goals per match | Assists per match | Tackles
   - Interceptions | Pass Accuracy | Player Rating
   - Offensive Contribution | Defensive Contribution | Distance (km)
   - Source: `08_agg_position_benchmarks`

2. **Radar / Spider Chart** — Position profile comparison
   - Axes: Goals, Assists, Tackles, Pass Acc, Rating, Distance, Offensive, Defensive
   - One line per position

3. **Donut Charts (4)** — Share of totals by position:
   - Goals | Assists | Yellow Cards | Distance

4. **Table** — Position benchmark stats:
   - Position | Avg Goals | Avg Rating | Avg Tackle | Avg Pass Acc | Avg Defensive

---

## STEP 7 — Page 6: Physical Performance

**Purpose:** Distance, speed, stamina — athletic metrics.

### Visuals

1. **Bar Chart** — Total Distance by Team (Top 15)
   - Source: `07_agg_team_summary`

2. **Scatter** — Top Speed vs Stamina Score
   - X: `avg_top_speed` | Y: `avg_stamina`
   - Size: `total_distance_km` | Color: `position`

3. **Table** — Top 15 Players by Distance Covered
   - Player | Team | Position | Total km | Avg km/match | Max Speed | Stamina

4. **Bar** — Avg Distance per Position
   - Source: `08_agg_position_benchmarks`

5. **KPI Cards:**
   - Fastest Player (MAX top_speed)
   - Most Distance in Tournament
   - Avg Distance Per Match

---

## STEP 8 — Page 7: Discipline Report

**Purpose:** Cards, fouls, suspension risk flags.

### Visuals

1. **Bar** — Yellow Cards by Position
2. **Bar** — Red Cards by Team (Top 15)
3. **Stacked Bar** — Yellow + Red by Stage
4. **Table** — High Risk Players (discipline_risk = "High Risk")
   - Player | Team | Position | Yellow | Red | Fouls | Risk Flag
   - Conditional color: Red = High Risk, Amber = Medium
5. **Donut** — Fouls by Position
6. **KPI Cards:**
   - Total Cards | Total Fouls | Red Card Players | Most Carded Team

---

## STEP 9 — Page 8: MVP Leaderboard

**Purpose:** Composite MVP scoring — best all-around player.

### Visuals

1. **Ranked Bar** — Top 15 MVP Score
   - Source: `06_agg_player_summary`
   - Bar: `mvp_score` | Color: `player_classification`

2. **Scatter** — MVP Score vs Avg Rating
   - X: `avg_player_rating` | Y: `mvp_score`
   - Size: `goal_contributions`

3. **Table** — Full MVP Leaderboard
   - Rank | Player | Team | Position | Goals | Assists | Rating | Perf Score | Consistency | Clutch | MVP Score
   - Top row highlighted in gold

4. **KPI Cards:**
   - Tournament MVP (TOPN 1 by MVP Score)
   - Best Consistency | Best Clutch | Most POTM Awards

5. **Player Profile Card** (selected player):
   - Photo placeholder + key stats + radar chart

---

## Color Reference

| Color | Hex | Usage |
|-------|-----|-------|
| FIFA Red | `#C8102E` | Headers, highlights, accent bars |
| Dark Blue | `#003087` | Cards, backgrounds |
| Gold | `#FFD700` | MVP highlights, top performers |
| Green | `#00843D` | Wins, positive metrics |
| Amber | `#FF9F1C` | Draws, medium risk |
| Red | `#E63946` | Losses, high risk |
| Background Dark | `#0A0E1A` | Page background |
| Card Background | `#111827` | Visual backgrounds |
| Text White | `#FFFFFF` | All titles and labels |
| Text Grey | `#9CA3AF` | Axis labels, subtitles |

---

## Professional Formatting Tips

> [!TIP]
> Apply these to every visual for a premium look:

1. **Remove default borders** — use custom card borders with FIFA Red
2. **Zero gridlines** — turn off major/minor gridlines on all axes
3. **Rounded corners** — set visual border radius to 8px
4. **Shadow** — enable drop shadow on all KPI cards
5. **Consistent padding** — 16px inner padding on all visuals
6. **Title formatting** — 14pt Segoe UI, white, left-aligned
7. **Data labels** — show on all bars, 9pt, white
8. **Tooltip pages** — create custom tooltips for player details
9. **Bookmark navigator** — add page navigation buttons at the top

---

## Navigation Bar (All Pages)

Add a vertical or horizontal navigation strip at the top/left with:
- 🏠 Home (Executive Summary)
- 👤 Players
- ⚽ Goals
- 🛡️ Teams
- 📍 Positions
- 🏃 Physical
- 🟨 Discipline
- 🏆 MVP

Use **Bookmarks + Buttons** to create the navigation.

---

## Final Checklist Before Publishing

- [ ] All pages have a consistent header with the FIFA logo area
- [ ] All slicers are synced across relevant pages
- [ ] Drill-through from team → player works
- [ ] Mobile layout configured for at least Page 1
- [ ] All measures give correct numbers (spot-check 5 players)
- [ ] Tooltips configured on all scatter charts
- [ ] Report exported to PDF for portfolio

---

*Generated by FIFA World Cup 2026 Player Performance Analytics Project — Phase 6*
