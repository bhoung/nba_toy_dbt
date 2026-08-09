select team_id, game_id
from {{ ref('stg_nba__team_games') }}
group by 1, 2
having count(*) > 1
