select player_id, game_id
from {{ ref('stg_nba__player_games') }}
group by 1, 2
having count(*) > 1
