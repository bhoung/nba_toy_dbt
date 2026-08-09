with source as (

    select *
    from read_csv_auto(
        'data/raw/player_games_2425.csv',
        header = true,
        all_varchar = true
    )

),

renamed as (

    select
        trim(SEASON_YEAR) as season_year,
        trim(PLAYER_ID) as player_id,
        trim(PLAYER_NAME) as player_name,
        trim(TEAM_ID) as team_id,
        trim(TEAM_ABBREVIATION) as team_abbreviation,
        trim(TEAM_NAME) as team_name,
        trim(GAME_ID) as game_id,
        cast(GAME_DATE as date) as game_date,
        trim(MATCHUP) as matchup,
        trim(WL) as game_result,
        cast(MIN as double) as minutes_played,
        cast(split_part(MIN_SEC, ':', 1) as integer) * 60
            + cast(split_part(MIN_SEC, ':', 2) as integer) as seconds_played,
        cast(FGM as integer) as field_goals_made,
        cast(FGA as integer) as field_goals_attempted,
        cast(FG_PCT as double) as field_goal_percentage,
        cast(FG3M as integer) as three_pointers_made,
        cast(FG3A as integer) as three_pointers_attempted,
        cast(FG3_PCT as double) as three_point_percentage,
        cast(FTM as integer) as free_throws_made,
        cast(FTA as integer) as free_throws_attempted,
        cast(FT_PCT as double) as free_throw_percentage,
        cast(OREB as integer) as offensive_rebounds,
        cast(DREB as integer) as defensive_rebounds,
        cast(REB as integer) as rebounds,
        cast(AST as integer) as assists,
        cast(TOV as integer) as turnovers,
        cast(STL as integer) as steals,
        cast(BLK as integer) as blocks,
        cast(BLKA as integer) as blocked_attempts,
        cast(PF as integer) as personal_fouls,
        cast(PFD as integer) as personal_fouls_drawn,
        cast(PTS as integer) as points,
        cast(PLUS_MINUS as integer) as plus_minus,
        cast(NBA_FANTASY_PTS as double) as nba_fantasy_points,
        cast(DD2 as boolean) as is_double_double,
        cast(TD3 as boolean) as is_triple_double,
        cast(AVAILABLE_FLAG as boolean) as is_available
    from source

)

select * from renamed
