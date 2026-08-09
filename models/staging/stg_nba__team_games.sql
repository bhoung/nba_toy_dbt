with source as (

    select *
    from read_csv_auto(
        'data/raw/team_games_2425.csv',
        header = true,
        all_varchar = true
    )

),

renamed as (

    select
        trim(SEASON_ID) as season_id,
        trim(TEAM_ID) as team_id,
        trim(TEAM_ABBREVIATION) as team_abbreviation,
        trim(TEAM_NAME) as team_name,
        trim(GAME_ID) as game_id,
        cast(GAME_DATE as date) as game_date,
        trim(MATCHUP) as matchup,
        trim(WL) as game_result,
        cast(MIN as integer) as minutes_played,
        cast(PTS as integer) as points,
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
        cast(STL as integer) as steals,
        cast(BLK as integer) as blocks,
        cast(TOV as integer) as turnovers,
        cast(PF as integer) as personal_fouls,
        cast(PLUS_MINUS as double) as plus_minus
    from source

)

select * from renamed
