--Teams Data:
-------------
INSERT INTO teams (team_abv, city, team_name, league_name, division_name)
VALUES ('GAL', 'Galar', 'Dragons', 'Premier', 'North'),
('KAL', 'Kalos', 'Sparks', 'Premier', 'South'),
('KAN', 'Kanto', 'Titans', 'Master', 'East'),
('SIN', 'Sinnoh', 'Frost', 'Master', 'West');

--Players Data:
---------------
INSERT INTO players (team_id, first_name, last_name, primary_position, bats, throws, roster_status)
VALUES (1, 'Leon', 'Wyndon', '1B', 'R', 'R', 'ACTIVE'),
(1, 'Raihan', 'Hammerlocke', 'P', 'L', 'R', 'ACTIVE'),
(1, 'Marnie', 'Spikemuth', 'SS', 'L', 'R', 'ACTIVE'),
(2, 'Clemont', 'Lumiose', '2B', 'R', 'R', 'ACTIVE'),
(2, 'Serena', 'Vaniville', 'CF', 'L', 'L', 'ACTIVE'),
(3, 'Brock', 'Pewter', 'C', 'R', 'R', 'ACTIVE'),
(3, 'Gary', 'Oak', 'RF', 'L', 'R', 'ACTIVE'),
(4, 'Cynthia', 'Celestic', '3B', 'S', 'R', 'ACTIVE'),
(4, 'Candice', 'Snowpoint', 'P', 'R', 'R', 'ACTIVE'),
(NULL, 'Ash', 'Ketchum', 'LF', 'R', 'R', 'FREE_AGENT'),
(NULL, 'Lance', 'Wataru', 'P', 'R', 'R', 'FREE_AGENT');

--Games Data:
-------------
INSERT INTO games (home_team_id, away_team_id, season_year, game_date, home_score, away_score)
VALUES (1, 2, 2025, '2025-07-04', 5, 3),
(3, 4, 2025, '2025-07-05', 4, 6),
(1, 3, 2026, '2026-04-01', 7, 4),
(2, 4, 2026, '2026-08-25', 2, 1);

--Player Game Stats Data:
--------------------------
INSERT INTO player_game_stats 
(game_id, player_id, position_played, 
at_bats, hits, doubles, triples, home_runs, 
rbi, runs_scored, batting_strikeouts, walks, 
outs_recorded, hits_allowed, pitching_strikeouts, 
walks_allowed, runs_allowed, earned_runs, 
saved_game, putouts, assists, errors
)
VALUES 
(1, 1, '1B', 4, 2, 1, 0, 1, 3, 2, 1, 1, 0, 0, 0, 0, 0, 0, FALSE, 9, 1, 0), --Leon Wyndon 2025-07-04
(3, 1, '1B', 5, 3, 0, 1, 1, 4, 2, 0, 0, 0, 0, 0, 0, 0, 0, FALSE, 8, 0, 1), --Leon Wyndon 2026-04-01
(3, 3, 'SS', 4, 2, 1, 0, 0, 1, 2, 1, 1, 0, 0, 0, 0, 0, 0, FALSE, 2, 4, 0), --Marnie Spikemuth 2026-04-01
(1, 2, 'P', 0, 0, 0, 0, 0, 0, 0, 0, 0, 21, 5, 8, 2, 3, 3, FALSE, 0, 2, 0), --Raihan Hammerlocke 2025-07-04
(4, 9, 'P', 0, 0, 0, 0, 0, 0, 0, 0, 0, 24, 3, 11, 1, 1, 1, TRUE, 1, 1, 0), --Candice Snowpoint 2026-08-25
(1, 5, 'CF', 4, 1, 0, 0, 1, 2, 1, 2, 0, 0, 0, 0, 0, 0, 0, FALSE, 3, 0, 0), --Serena Vaniville 2025-07-04
(2, 7, 'RF', 4, 2, 0, 0, 2, 3, 2, 1, 1, 0, 0, 0, 0, 0, 0, FALSE, 4, 0, 0), --Gary Oak 2025-07-05
(2, 8, '3B', 5, 3, 2, 0, 0, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, FALSE, 1, 3, 1); --Cynthia Celestic 2025-07-05