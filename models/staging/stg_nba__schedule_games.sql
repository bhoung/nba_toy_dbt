with source as (

    select *
    from read_json_auto('data/raw/scheduleLeagueV2_2025-04-24.json')

),

date_groups as (

    select
        meta,
        leagueSchedule,
        unnest(leagueSchedule.gameDates) as date_group
    from source

),

games as (

    select
        meta,
        leagueSchedule,
        unnest(date_group.games) as game
    from date_groups

),

flattened as (

    select
        trim(leagueSchedule.leagueId) as league_id,
        trim(leagueSchedule.seasonYear) as season_year,
        trim(game.gameId) as game_id,
        trim(game.gameCode) as game_code,
        game.gameSequence as game_sequence,
        game.gameStatus as game_status,
        trim(game.gameStatusText) as game_status_text,
        cast(game.gameDateUTC as date) as game_date_utc,
        game.gameDateTimeUTC as game_datetime_utc,
        game.gameDateTimeEst as game_datetime_eastern_source,
        trim(game.day) as day_name,
        game.weekNumber as week_number,
        nullif(trim(game.weekName), '') as week_name,
        cast(lower(game.ifNecessary) as boolean) as is_if_necessary,
        nullif(trim(game.seriesGameNumber), '') as series_game_number,
        nullif(trim(game.gameLabel), '') as game_label,
        nullif(trim(game.gameSubLabel), '') as game_sub_label,
        nullif(trim(game.gameSubtype), '') as game_subtype,
        nullif(trim(game.seriesText), '') as series_text,
        nullif(trim(game.arenaName), '') as arena_name,
        nullif(trim(game.arenaCity), '') as arena_city,
        nullif(trim(game.arenaState), '') as arena_state,
        nullif(trim(game.postponedStatus), '') as postponed_status,
        game.isNeutral as is_neutral,
        cast(game.homeTeam.teamId as varchar) as home_team_id,
        trim(game.homeTeam.teamTricode) as home_team_abbreviation,
        trim(game.homeTeam.teamName) as home_team_name,
        trim(game.homeTeam.teamCity) as home_team_city,
        game.homeTeam.score as home_team_score,
        game.homeTeam.wins as home_team_wins,
        game.homeTeam.losses as home_team_losses,
        game.homeTeam.seed as home_team_seed,
        cast(game.awayTeam.teamId as varchar) as away_team_id,
        trim(game.awayTeam.teamTricode) as away_team_abbreviation,
        trim(game.awayTeam.teamName) as away_team_name,
        trim(game.awayTeam.teamCity) as away_team_city,
        game.awayTeam.score as away_team_score,
        game.awayTeam.wins as away_team_wins,
        game.awayTeam.losses as away_team_losses,
        game.awayTeam.seed as away_team_seed,
        meta.time as source_extracted_at
    from games

)

select * from flattened
