# NBA Analytics

Small analytics engineering project for NBA game and player data.

## Architecture

NBA API
   ↓
Python ingestion
   ↓
Raw data
   ↓
DuckDB
   ↓
dbt
   ├── staging
   ├── intermediate
   └── marts
   ↓
Analysis

Development environment: Nix + direnv
Warehouse: DuckDB
Transformation: dbt
Orchestration: GitHub Actions

## Design principles

- Ingestion retrieves data; it does not contain transformation logic.
- dbt owns transformation and analytical modelling.
- Staging models standardise source data.
- Intermediate models contain reusable transformation logic.
- Marts represent analysis-ready entities and facts.
- The same Nix environment is used locally and in CI.

## Running locally

```bash
direnv allow
dbt build --profiles-dir .
```

Python dependencies are declared in `pyproject.toml` and fully pinned in
`uv.lock`. Entering the Nix shell runs a frozen uv sync, so activation cannot
silently change locked package versions.

To intentionally update the lock after changing `pyproject.toml`:

```bash
nix develop --command uv lock
```

## Project structure

```
nba_toy_dbt/
├── flake.nix
├── flake.lock
├── .envrc
├── .gitignore
├── dbt_project.yml
├── profiles.yml
│
├── ingestion/
│   ├── games.py          
│   ├── player_games.py   
│   └── schedule.py       
│
├── data/
│   └── raw/
│       ├── team_games_2024_25.csv
│       ├── player_games_2024_25.csv
│       └── schedule.json
│
├── models/
│   ├── staging/
│   │   ├── stg_team_games.sql
│   │   ├── stg_player_games.sql
│   │   └── stg_schedule.sql
│   ├── intermediate/
│   └── marts/
│
└── tests/
```
