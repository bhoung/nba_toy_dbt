select game_id
from {{ ref('stg_nba__team_games') }}
group by 1
having count(*) != 2
    or count(*) filter (where game_result = 'W') != 1
    or count(*) filter (where game_result = 'L') != 1
