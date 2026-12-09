--vw_season_batting:
--------------------
CREATE OR REPLACE VIEW vw_season_batting AS
SELECT 
g.season_year, p.player_id, p.first_name, p.last_name, 
p.primary_position, p.bats, p.throws,

--batting stat calculations:
COALESCE(t.team_abv, 'FA') AS team_abv, 
COUNT(DISTINCT pgs.game_id) AS games_played, 
SUM(pgs.at_bats) AS at_bats, 
SUM(pgs.hits) AS hits, 
SUM(pgs.hits - pgs.doubles - pgs.triples - pgs.home_runs) AS singles, 
SUM(pgs.doubles) AS doubles, 
SUM(pgs.triples) AS triples, 
SUM(pgs.home_runs) AS home_runs, 
SUM(pgs.rbi) AS rbi, 
SUM(pgs.runs_scored) AS runs_scored, 
SUM(pgs.walks) AS walks, 
SUM(pgs.batting_strikeouts) AS strikeouts,

--batting average
ROUND(SUM(pgs.hits)::DECIMAL / NULLIF(SUM(pgs.at_bats), 0), 3) AS batting_avg,

--on-base-percentage
ROUND(SUM(pgs.hits + pgs.walks)::DECIMAL / NULLIF(SUM(pgs.at_bats + pgs.walks), 0), 3) AS obp,
ROUND(SUM((pgs.hits - pgs.doubles - pgs.triples - pgs.home_runs) + (2 * pgs.doubles) 

--slugging percentage
+ (3 * pgs.triples) + (4 * pgs.home_runs))::DECIMAL / NULLIF(SUM(pgs.at_bats), 0), 3) AS slg,

--ops
ROUND((SUM(pgs.hits + pgs.walks)::DECIMAL / NULLIF(SUM(pgs.at_bats + pgs.walks), 0)) 
+ (SUM((pgs.hits - pgs.doubles - pgs.triples - pgs.home_runs) + (2 * pgs.doubles) 
+ (3 * pgs.triples) + (4 * pgs.home_runs))::DECIMAL / NULLIF(SUM(pgs.at_bats), 0)), 3) AS ops,

--season OPS
RANK() OVER (PARTITION BY g.season_year 
ORDER BY (SUM(pgs.hits + pgs.walks)::DECIMAL / NULLIF(SUM(pgs.at_bats + pgs.walks), 0)) 
+ (SUM((pgs.hits - pgs.doubles - pgs.triples - pgs.home_runs) + (2 * pgs.doubles) 
+ (3 * pgs.triples) + (4 * pgs.home_runs))::DECIMAL / NULLIF(SUM(pgs.at_bats), 0)) DESC) AS season_ops_rank

--join and group stats:
FROM player_game_stats pgs
JOIN players p ON pgs.player_id = p.player_id
JOIN games g ON pgs.game_id = g.game_id
LEFT JOIN teams t ON p.team_id = t.team_id
WHERE pgs.at_bats > 0
GROUP BY 
g.season_year, p.player_id, 
p.first_name, p.last_name, 
p.primary_position, p.bats, p.throws, t.team_abv;


--vw_season_pitching:
---------------------
CREATE OR REPLACE VIEW vw_season_pitching AS
SELECT 
g.season_year, p.player_id, p.first_name, p.last_name, 
p.primary_position, p.throws, 

--pitching stat calculations:
COALESCE(t.team_abv, 'FA') AS team_abv, 
COUNT(DISTINCT pgs.game_id) AS games_pitched, 
SUM(pgs.outs_recorded) AS outs_recorded, 
ROUND(SUM(pgs.outs_recorded)::DECIMAL / 3.0, 2) AS innings_pitched, 
SUM(pgs.hits_allowed) AS hits_allowed, 
SUM(pgs.walks_allowed) AS walks_allowed, 
SUM(pgs.runs_allowed) AS runs_allowed, 
SUM(pgs.earned_runs) AS earned_runs, 
SUM(pgs.pitching_strikeouts) AS strikeouts, 
COUNT(*) FILTER (WHERE pgs.saved_game = TRUE) AS saves,

--earned run average
ROUND((SUM(pgs.earned_runs) * 9.0) / NULLIF(SUM(pgs.outs_recorded)::DECIMAL / 3.0, 0), 2) AS era,
--walks/hits/innings-pitched
ROUND(SUM(pgs.walks_allowed + pgs.hits_allowed)::DECIMAL / NULLIF(SUM(pgs.outs_recorded)::DECIMAL / 3.0, 0), 2) AS whip,

--season ERA
RANK() OVER (PARTITION BY g.season_year ORDER BY (SUM(pgs.earned_runs) * 9.0) / NULLIF(SUM(pgs.outs_recorded)::DECIMAL / 3.0, 0) ASC) AS season_era_rank

--join and group stats:
FROM player_game_stats pgs
JOIN players p ON pgs.player_id = p.player_id
JOIN games g ON pgs.game_id = g.game_id
LEFT JOIN teams t ON p.team_id = t.team_id
WHERE pgs.outs_recorded > 0
GROUP BY 
g.season_year, p.player_id, 
p.first_name, p.last_name, 
p.primary_position, p.throws, t.team_abv;


--vw_season_fielding:
---------------------
CREATE OR REPLACE VIEW vw_season_fielding AS
SELECT 
g.season_year, p.player_id, p.first_name, p.last_name, 
p.primary_position, p.throws, 

--fielding stat calculations:
COALESCE(t.team_abv, 'FA') AS team_abv, 
COUNT(DISTINCT pgs.game_id) AS games_fielded, 
SUM(pgs.putouts) AS putouts, 
SUM(pgs.assists) AS assists, 
SUM(pgs.errors) AS errors, 
SUM(pgs.putouts + pgs.assists + pgs.errors) AS total_chances,

--fielding percent
ROUND(SUM(pgs.putouts + pgs.assists)::DECIMAL / NULLIF(SUM(pgs.putouts + pgs.assists + pgs.errors), 0), 3) AS fielding_pct,
--season fielding rank
RANK() OVER (PARTITION BY g.season_year 
ORDER BY SUM(pgs.putouts + pgs.assists)::DECIMAL / NULLIF(SUM(pgs.putouts + pgs.assists + pgs.errors), 0) DESC) AS season_fielding_rank

--join and group stats:
FROM player_game_stats pgs
JOIN players p ON pgs.player_id = p.player_id
JOIN games g ON pgs.game_id = g.game_id
LEFT JOIN teams t ON p.team_id = t.team_id
WHERE (pgs.putouts + pgs.assists + pgs.errors) > 0
GROUP BY 
g.season_year, p.player_id, 
p.first_name, p.last_name, 
p.primary_position, p.throws, t.team_abv;


--vw_career_batting:
--------------------
CREATE OR REPLACE VIEW vw_career_batting AS
SELECT
COUNT(DISTINCT g.season_year) AS seasons_played,
p.player_id, p.first_name, p.last_name, 
p.primary_position, p.bats, p.throws,

--batting stat calculations:
COALESCE(t.team_abv, 'FA') AS team_abv, 
COUNT(DISTINCT pgs.game_id) AS games_played, 
SUM(pgs.at_bats) AS at_bats, 
SUM(pgs.hits) AS hits, 
SUM(pgs.hits - pgs.doubles - pgs.triples - pgs.home_runs) AS singles, 
SUM(pgs.doubles) AS doubles, 
SUM(pgs.triples) AS triples, 
SUM(pgs.home_runs) AS home_runs, 
SUM(pgs.rbi) AS rbi, 
SUM(pgs.runs_scored) AS runs_scored, 
SUM(pgs.walks) AS walks, 
SUM(pgs.batting_strikeouts) AS strikeouts,

--batting average
ROUND(SUM(pgs.hits)::DECIMAL / NULLIF(SUM(pgs.at_bats), 0), 3) AS batting_avg,
--on-base-percentage
ROUND(SUM(pgs.hits + pgs.walks)::DECIMAL / NULLIF(SUM(pgs.at_bats + pgs.walks), 0), 3) AS obp,
--slugging percentage
ROUND(SUM((pgs.hits - pgs.doubles - pgs.triples - pgs.home_runs) + (2 * pgs.doubles) 
+ (3 * pgs.triples) + (4 * pgs.home_runs))::DECIMAL / NULLIF(SUM(pgs.at_bats), 0), 3) AS slg,
--OPS
ROUND((SUM(pgs.hits + pgs.walks)::DECIMAL / NULLIF(SUM(pgs.at_bats + pgs.walks), 0)) 
+ (SUM((pgs.hits - pgs.doubles - pgs.triples - pgs.home_runs) + (2 * pgs.doubles) 
+ (3 * pgs.triples) + (4 * pgs.home_runs))::DECIMAL / NULLIF(SUM(pgs.at_bats), 0)), 3) AS ops,
--career OPS
RANK() OVER (ORDER BY (SUM(pgs.hits + pgs.walks)::DECIMAL / NULLIF(SUM(pgs.at_bats + pgs.walks), 0)) 
+ (SUM((pgs.hits - pgs.doubles - pgs.triples - pgs.home_runs) + (2 * pgs.doubles) 
+ (3 * pgs.triples) + (4 * pgs.home_runs))::DECIMAL / NULLIF(SUM(pgs.at_bats), 0)) DESC) AS career_ops_rank

--join and group stats:
FROM player_game_stats pgs
JOIN players p ON pgs.player_id = p.player_id
JOIN games g ON pgs.game_id = g.game_id
LEFT JOIN teams t ON p.team_id = t.team_id
WHERE pgs.at_bats > 0
GROUP BY 
p.player_id, 
p.first_name, p.last_name, 
p.primary_position, p.bats, p.throws, t.team_abv;


--vw_career_pitching:
---------------------
CREATE OR REPLACE VIEW vw_career_pitching AS
SELECT 
p.player_id, p.first_name, p.last_name, 
p.primary_position, p.throws, 

--pitching stat calculations:
COALESCE(t.team_abv, 'FA') AS team_abv, 
COUNT(DISTINCT pgs.game_id) AS games_pitched, 
SUM(pgs.outs_recorded) AS outs_recorded, 
ROUND(SUM(pgs.outs_recorded)::DECIMAL / 3.0, 2) AS innings_pitched, 
SUM(pgs.hits_allowed) AS hits_allowed, 
SUM(pgs.walks_allowed) AS walks_allowed, 
SUM(pgs.runs_allowed) AS runs_allowed, 
SUM(pgs.earned_runs) AS earned_runs, 
SUM(pgs.pitching_strikeouts) AS strikeouts, 
COUNT(*) FILTER (WHERE pgs.saved_game = TRUE) AS saves,

--earned run average
ROUND((SUM(pgs.earned_runs) * 9.0) / NULLIF(SUM(pgs.outs_recorded)::DECIMAL / 3.0, 0), 2) AS era,
--walks/hits/innings-pitched
ROUND(SUM(pgs.walks_allowed + pgs.hits_allowed)::DECIMAL / NULLIF(SUM(pgs.outs_recorded)::DECIMAL / 3.0, 0), 2) AS whip,
--career ERA
RANK() OVER (ORDER BY (SUM(pgs.earned_runs) * 9.0) / NULLIF(SUM(pgs.outs_recorded)::DECIMAL / 3.0, 0) ASC) AS career_era_rank

--join and group stats:
FROM player_game_stats pgs
JOIN players p ON pgs.player_id = p.player_id
JOIN games g ON pgs.game_id = g.game_id
LEFT JOIN teams t ON p.team_id = t.team_id
WHERE pgs.outs_recorded > 0
GROUP BY 
p.player_id, 
p.first_name, p.last_name, 
p.primary_position, p.throws, t.team_abv;