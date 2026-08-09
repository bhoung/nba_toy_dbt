select *
from {{ ref('stg_nba__schedule_games') }}
where home_team_id = away_team_id
   or game_datetime_utc is null
   or (
       game_status = 3
       and (home_team_score is null or away_team_score is null)
   )
