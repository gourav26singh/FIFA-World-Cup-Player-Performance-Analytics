# FIFA World Cup 2026 — Data Dictionary

All 75 columns in `clean_fifa_world_cup_2026.csv` documented below.

---

## Player Profile (12 columns)

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `player_id` | VARCHAR(10) | Unique player identifier | P00055 |
| `player_name` | VARCHAR | Full player name | Memphis Zerrouki |
| `age` | INT | Player age in years | 27 |
| `nationality` | VARCHAR | Player's nationality | Netherlands |
| `team` | VARCHAR | Team at tournament | Netherlands |
| `jersey_number` | INT | Shirt number (1–99) | 10 |
| `position` | VARCHAR | Playing position | Forward |
| `height_cm` | INT | Height in centimetres | 182 |
| `weight_kg` | INT | Weight in kilograms | 76 |
| `preferred_foot` | VARCHAR | Dominant foot | Right |
| `club_name` | VARCHAR | Club team name | Ajax |
| `market_value_eur` | INT | Transfer market value (EUR) | 45000000 |

---

## Match Context (9 columns)

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `match_id` | VARCHAR(10) | Unique match identifier | M00001 |
| `match_date` | DATE | Date of the match | 2026-06-11 |
| `stadium` | VARCHAR | Venue name | Lusail Stadium |
| `city` | VARCHAR | Host city | Lusail |
| `opponent_team` | VARCHAR | Opposition team name | Germany |
| `tournament_stage` | VARCHAR | Stage of tournament | Group Stage |
| `match_result` | CHAR(1) | Result for the player's team | W / D / L |
| `goals_team` | INT | Goals scored by player's team | 3 |
| `goals_opponent` | INT | Goals scored by opponent | 1 |

---

## Attacking Statistics (9 columns)

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `goals` | INT | Goals scored in this match | 2 |
| `assists` | INT | Assists provided | 1 |
| `shots` | INT | Total shots attempted | 5 |
| `shots_on_target` | INT | Shots hitting the frame | 3 |
| `expected_goals_xg` | FLOAT | xG — probability-weighted shot quality | 0.84 |
| `expected_assists_xa` | FLOAT | xA — probability-weighted chance creation | 0.32 |
| `key_passes` | INT | Passes leading to a shot | 4 |
| `offsides` | INT | Times caught offside | 1 |
| `dribbles_attempted` | INT | Number of dribble attempts | 7 |

---

## Passing Statistics (6 columns)

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `successful_passes` | INT | Completed passes | 42 |
| `total_passes` | INT | All passes attempted | 50 |
| `pass_accuracy` | FLOAT | Ratio of successful / total passes (0–1) | 0.84 |
| `successful_dribbles` | INT | Completed dribbles | 5 |
| `crosses` | INT | Crosses attempted | 3 |
| `successful_crosses` | INT | Accurate crosses | 2 |

---

## Defensive Statistics (10 columns)

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `tackles` | INT | Tackles made | 4 |
| `interceptions` | INT | Passes intercepted | 2 |
| `clearances` | INT | Ball cleared from danger zone | 1 |
| `blocks` | INT | Shots / crosses blocked | 1 |
| `aerial_duels_won` | INT | Headers won | 3 |
| `aerial_duels_lost` | INT | Headers lost | 2 |
| `recoveries` | INT | Loose balls won | 6 |
| `defensive_actions` | INT | Total defensive acts | 14 |
| `fouls_committed` | INT | Fouls given away | 2 |
| `fouls_suffered` | INT | Fouls won | 3 |

---

## Discipline (4 columns)

| Column | Type | Description | Values |
|--------|------|-------------|--------|
| `yellow_cards` | INT | Yellow cards received | 0, 1, 2 |
| `red_cards` | INT | Red cards received | 0, 1 |
| `fouls_committed` | INT | See Defensive section | — |
| `fouls_suffered` | INT | See Defensive section | — |

---

## Goalkeeper Statistics (6 columns)

> These columns are populated for ALL players but are meaningful only for Goalkeepers.

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `saves` | INT | Saves made | 5 |
| `save_percentage` | FLOAT | Save rate (0–1) | 0.83 |
| `punches` | INT | Ball punched clear | 1 |
| `clean_sheet` | INT | 1 if no goals conceded, 0 otherwise | 1 |
| `goals_conceded` | INT | Goals allowed | 0 |
| `penalty_saves` | INT | Penalties saved | 1 |

---

## Physical Performance (7 columns)

| Column | Type | Description | Typical Range |
|--------|------|-------------|--------------|
| `distance_covered_km` | FLOAT | Total distance run in match (km) | 8.0 – 13.5 |
| `sprint_distance_km` | FLOAT | High-speed running distance (km) | 0.5 – 3.0 |
| `top_speed_kmh` | FLOAT | Fastest recorded speed (km/h) | 26 – 37 |
| `accelerations` | INT | Number of acceleration bursts | 15 – 60 |
| `decelerations` | INT | Number of deceleration events | 15 – 60 |
| `stamina_score` | FLOAT | Composite endurance score (0–100) | 60 – 100 |
| `minutes_played` | INT | Minutes on the pitch | 0 – 120 |

---

## Composite Performance Scores (9 columns)

> These are derived/modelled scores calculated from underlying match statistics.

| Column | Type | Description | Range |
|--------|------|-------------|-------|
| `player_rating` | FLOAT | Match rating (similar to WhoScored/Sofascore) | 1.0 – 10.0 |
| `performance_score` | FLOAT | Overall match performance index | 0 – 100 |
| `offensive_contribution` | FLOAT | Weighted attacking output score | 0 – 100 |
| `defensive_contribution` | FLOAT | Weighted defensive output score | 0 – 100 |
| `possession_impact` | FLOAT | Passing and ball retention score | 0 – 100 |
| `pressure_resistance` | FLOAT | Performance quality under high press | 0 – 100 |
| `creativity_score` | FLOAT | Chance creation and vision metric | 0 – 100 |
| `consistency_score` | FLOAT | Performance stability across matches | 0 – 100 |
| `clutch_performance_score` | FLOAT | Uplift in big/pressure moments | 0 – 100 |

---

## Tournament Summary Columns (5 columns)

> Denormalized tournament-aggregate columns at the player level.

| Column | Type | Description |
|--------|------|-------------|
| `total_goals_tournament` | INT | Total goals in the tournament |
| `total_assists_tournament` | INT | Total assists in the tournament |
| `total_minutes_tournament` | INT | Total minutes played |
| `player_of_match_awards` | INT | Number of POTM awards won |
| `tournament_rating` | FLOAT | Overall tournament rating (avg across matches) |

---

## Categorical Value Reference

| Column | Valid Values |
|--------|-------------|
| `position` | Goalkeeper, Defender, Midfielder, Forward |
| `match_result` | W (Win), D (Draw), L (Loss) |
| `preferred_foot` | Left, Right |
| `tournament_stage` | Group Stage, Round of 32, Round of 16, Quarter Finals, Semi Finals, Third Place Match, Final |

---

*FIFA World Cup 2026 Player Performance Analytics — Data Dictionary v1.0*
