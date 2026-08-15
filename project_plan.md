# NBA Analytics Platform --- Project Plan

## Objective

Build a small but credible NBA analytics platform using:

``` text
Nix + direnv
      ↓
Python ingestion
      ↓
DuckDB
      ↓
dbt
 ├─ staging
 ├─ intermediate
 ├─ marts
 └─ tests/docs
      ↓
GitHub Actions
```

Treat the project as **system design practice**, not simply a dbt
tutorial. At each phase, consider the constraints, architectural
choices, failure modes, and what would need to change at materially
larger scale.

## Phase 1 --- Reproducible Development Environment

**Goal:** Anyone can clone the repository and obtain the same local
toolchain.

**Stack:** Nix, direnv/nix-direnv, Python, DuckDB, dbt-duckdb.

**Deliverables:** `flake.nix`, `flake.lock`, `.envrc`, `.gitignore`,
`nix-direnv-setup.md`.

**Success criteria:** entering the repository activates the environment;
Python, DuckDB and dbt work; `dbt debug --profiles-dir .` passes; a
clean clone can reproduce the environment.

**System-design question:** What belongs in the reproducible project
environment versus global developer tooling?

**Status:** Mostly complete.

## Phase 2 --- Raw Data Ingestion

**Goal:** Establish a clean boundary between acquiring NBA data and
transforming it.

Initial sources:

``` text
NBA API
  ├── player game logs
  ├── team game logs
  └── schedule
```

Start with:

``` text
data/raw/
├── player_games_2425.csv
├── team_games_2425.csv
└── scheduleLeagueV2_2025-04-24.json
```

Then build:

``` text
ingestion/
├── player_games.py
├── team_games.py
└── schedule.py
```

**Design rule:** ingestion fetches and persists source data; it does not
contain analytical transformation logic.

**Success criteria:** reproducible fetches, idempotent reruns,
understandable failure state, historical backfills.

**System-design questions:** CSV/JSON versus direct DuckDB writes? Full
refresh versus incremental? How are already-ingested games identified?
What happens on partial API failure? How are seasons backfilled?

## Phase 3 --- Raw Storage in DuckDB

**Goal:** Establish DuckDB as the local analytical store.

Current database: `data/nba.duckdb`.

Potential logical schemas: `raw`, `staging`, `intermediate`, `marts`.

Initially dbt can read raw CSV/JSON directly. Later, ingestion can
populate `raw.*` DuckDB tables if that provides a cleaner persistence
boundary.

**Success criteria:** raw data is consistently queryable; source grains
are understood; reloads are deterministic; raw data remains close to
source representation.

**System-design question:** Where should persistent state live,
particularly when GitHub Actions uses ephemeral workers?

## Phase 4 --- dbt Staging

**Goal:** Convert source-shaped data into clean, typed relational models
without substantial analytical logic.

``` text
models/staging/
├── stg_nba__player_games.sql
├── stg_nba__team_games.sql
├── stg_nba__schedule_games.sql
└── _staging.yml
```

Expected grains:

``` text
stg_nba__player_games → one row per player × game
stg_nba__team_games   → one row per team × game
stg_nba__schedule_games → one row per game
```

**Responsibilities:** snake_case names, explicit types, standardised
identifiers, flatten source JSON, normalise obvious flags, preserve
source grain.

**Avoid:** analytical metrics, aggregations, complex business logic,
unnecessary cross-source joins.

**Tests:** key fields `not_null`; grain keys unique; categorical values
constrained; important source assumptions enforced.

**Success criteria:** `dbt build --profiles-dir .` passes and every
staging model has an explicit grain and contract.

**Status:** Current phase.

## Phase 5 --- Intermediate Modelling

**Goal:** Create reusable transformations where staging entities need to
be combined or interpreted.

Potential models:

``` text
models/intermediate/
├── int_games.sql
├── int_player_game_context.sql
└── int_team_game_context.sql
```

Possible responsibilities: canonical game context, opponent assignment,
player-to-game context, possession inputs, rest-day calculations,
reusable team/game context.

**Success criteria:** explicit grains; joins do not multiply rows
unexpectedly; logic is genuinely reusable.

**System-design question:** When should transformation logic be
centralised versus kept close to its consumer?

## Phase 6 --- Analytical Marts

**Goal:** Produce durable analytical entities rather than source-shaped
tables.

``` text
models/marts/
├── fct_games.sql
├── fct_player_games.sql
├── fct_team_games.sql
├── dim_players.sql
└── dim_teams.sql
```

Potential grains:

``` text
fct_games        → one row per NBA game
fct_player_games → one row per player appearance
fct_team_games   → one row per team-game
dim_players      → one row per player
dim_teams        → one row per team
```

Potential derived measures: home/away, win indicator, game margin,
rolling form, rest days, usage proxies, efficiency measures, opponent
context.

**Success criteria:** consumers can answer analytical questions without
understanding source API quirks.

## Phase 7 --- Data Quality and Contracts

**Goal:** Make incorrect data fail loudly.

Potential contracts:

``` text
player_id + game_id is unique
team_id + game_id is unique
game_id is unique in fct_games
points >= 0
minutes within sensible boundaries
win_loss in ('W', 'L')
home_team_id != away_team_id
completed game → exactly two team-game records
```

Add reconciliation tests where useful, such as schedule/game scores
matching team-game results.

**Success criteria:** important assumptions are executable tests rather
than undocumented expectations.

**System-design question:** Which assumptions are important enough to
enforce automatically?

## Phase 8 --- Incremental Processing and Idempotency

**Goal:** Implement repeatable updates without unnecessary full-season
rebuilds.

Potential ingestion pattern:

``` text
find latest successfully ingested game/date
           ↓
fetch newer data
           ↓
merge/upsert
```

Evaluate dbt incremental models only where they provide genuine value.

**Success criteria:** repeated runs are idempotent; running today's
pipeline twice produces the same state; historical backfills remain
possible.

**System-design question:** At what scale or latency requirement does
incremental processing justify its added state and complexity?

## Phase 9 --- Single Pipeline Entry Point

**Goal:** Provide one interface for running the complete pipeline.

Potential entry point: `scripts/run_pipeline.sh`.

``` bash
python ingestion/team_games.py
python ingestion/player_games.py
python ingestion/schedule.py
dbt build --profiles-dir .
```

Operational interface:

``` bash
./scripts/run_pipeline.sh
```

The same command should ultimately work locally and in automation.

**Design rule:** orchestration calls the pipeline; orchestration does
not contain the pipeline's business logic.

## Phase 10 --- GitHub Actions CI

**Goal:** Validate changes before they reach `main`.

``` text
checkout
   ↓
activate Nix environment
   ↓
dbt build
   ↓
tests
```

Potential checks: `dbt parse`, `dbt build`, Python lint/tests.

**Success criteria:** broken dbt models, tests, or Python code cannot
quietly land on `main`.

## Phase 11 --- Scheduled Pipeline

**Goal:** Run ingestion and transformation automatically.

``` text
GitHub Actions
      ↓
Nix environment
      ↓
ingestion
      ↓
dbt build
```

### Key architecture decision --- Where does state live?

GitHub Actions runners are ephemeral.

**Option A --- Rebuild everything:** `NBA API → raw → DuckDB → dbt`.
Simple and potentially adequate at NBA scale.

**Option B --- Persist raw source data externally:**
`NBA API → persistent/object storage → DuckDB/dbt`. Strong
recoverability and rebuildability.

**Option C --- Persist DuckDB:** restore `nba.duckdb`, update it, then
persist a replacement. Simple incremental state but requires deliberate
atomicity/corruption handling.

**Initial preference:** persistent raw source data is likely the
cleanest long-term boundary because downstream state can be rebuilt.

## Phase 12 --- Failure Handling and Recovery

**Goal:** Understand how the system behaves when things go wrong.

Deliberately test: NBA API timeout, malformed JSON, missing CSV column,
duplicate game, null player ID, schema change, dbt test failure,
interrupted GitHub Action.

Prefer:

``` text
fail loudly + preserve prior good state
```

over partial updates that silently leave incorrect state.

**Success criteria:** failure modes are understandable; partial runs do
not silently corrupt analytical state; failed runs can be retried;
historical data can be rebuilt.

## Phase 13 --- Observability

**Goal:** Make pipeline behaviour inspectable without unnecessary
infrastructure.

At minimum capture: pipeline start/end, source rows ingested, maximum
game date, dbt model/test status, failures.

GitHub Actions logs may initially be enough. Later consider:

``` text
pipeline_run_id
started_at
completed_at
source
rows_loaded
max_game_date
status
```

**System-design question:** What is the minimum observability required
to operate the system confidently?

## Phase 14 --- Analytical Product

**Goal:** Give the platform a reason to exist.

Build at least one real analytical use case, for example:

-   Which NBA players most outperform their recent rolling baseline?
-   How much does rest disadvantage affect team performance?
-   How does opponent strength affect apparent player form?
-   Which team/player metrics have useful predictive value?

**Success criteria:** the platform makes a useful analytical question
substantially easier to answer.

## Phase 15 --- Public Artefact

**Goal:** Make the finished project understandable and verifiable.

Keep the README functional:

``` text
README
├── problem
├── architecture
├── quick start
├── data model
└── example analysis
```

Optional blog post: **Building a tiny NBA analytics platform with Nix,
DuckDB, dbt and GitHub Actions**.

The repository proves the implementation exists; the post explains
architectural decisions, trade-offs, and lessons.

# Overall Roadmap

``` text
1. Reproducible environment              ✓ mostly done
              ↓
2. Raw source ingestion
              ↓
3. DuckDB storage
              ↓
4. dbt staging                           ← CURRENT
              ↓
5. Intermediate transformations
              ↓
6. Analytical marts
              ↓
7. Tests + data contracts
              ↓
8. Incremental/idempotent updates
              ↓
9. Single pipeline command
              ↓
10. CI
              ↓
11. Scheduled GitHub Actions
              ↓
12. Persistent state strategy
              ↓
13. Failure/recovery behaviour
              ↓
14. Observability
              ↓
15. Actual NBA analytical product
              ↓
16. Public repo + blog
```

## Working Method

For each meaningful design decision, ask:

1.  **Requirement** --- What does the system need to do?
2.  **Constraint** --- What limits the available choices?
3.  **Options** --- What are the plausible designs?
4.  **Decision** --- What are we choosing now?
5.  **Trade-off** --- What are we gaining and giving up?
6.  **Failure mode** --- How can this design fail?
7.  **Scale test** --- What would change with 100× the data, 20
    developers, or real downstream users?

The objective is not to prematurely build an enterprise-scale platform.
The objective is to understand why the simple design works now, where
its boundaries are, and how it would evolve under different constraints.
