select *
from {{ ref('stg_nba__player_games') }}
where field_goals_made > field_goals_attempted
   or three_pointers_made > three_pointers_attempted
   or free_throws_made > free_throws_attempted
   or rebounds != offensive_rebounds + defensive_rebounds
   or seconds_played < 0
   or field_goal_percentage not between 0 and 1
   or three_point_percentage not between 0 and 1
   or free_throw_percentage not between 0 and 1
