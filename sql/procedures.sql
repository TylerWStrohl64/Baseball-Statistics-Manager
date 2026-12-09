--sp_assign_player:
-------------------
CREATE OR REPLACE PROCEDURE sp_assign_player(p_player_id INT, p_to_team_id INT)
LANGUAGE plpgsql
AS $$

DECLARE v_current_team_id INT;

BEGIN

SELECT team_id 
INTO v_current_team_id 
FROM players 
WHERE player_id = p_player_id;

IF NOT FOUND THEN RAISE EXCEPTION 'Player ID % does not exist.', p_player_id; END IF;

--cannot assign a player already on a team without releasing or trading.
IF v_current_team_id IS NOT NULL THEN 
RAISE EXCEPTION 'Player ID % is already assigned to Team ID %. Release or trade first.', 
p_player_id, v_current_team_id; END IF;

IF NOT EXISTS 
(SELECT 1 FROM teams WHERE team_id = p_to_team_id) 
THEN RAISE EXCEPTION 'Target Team ID % does not exist.', p_to_team_id; END IF;

--player is set to active.
UPDATE players 
SET team_id = p_to_team_id, roster_status = 'ACTIVE', 
updated_at = CURRENT_TIMESTAMP 
WHERE player_id = p_player_id;

--trigger assign action.
INSERT INTO roster_audit_log (player_id, from_team_id, to_team_id, transaction_group_id, action_type) 
VALUES (p_player_id, NULL, p_to_team_id, gen_random_uuid(), 'ASSIGN');

END; $$;


--sp_release_player:
--------------------
CREATE OR REPLACE PROCEDURE sp_release_player(p_player_id INT)
LANGUAGE plpgsql
AS $$

DECLARE v_current_team_id INT;

BEGIN

SELECT team_id 
INTO v_current_team_id 
FROM players 
WHERE player_id = p_player_id;

IF NOT FOUND THEN RAISE EXCEPTION 'Player ID % does not exist.', p_player_id; END IF;
IF v_current_team_id IS NULL THEN RAISE EXCEPTION 'Player ID % is already a Free Agent.', p_player_id; END IF;

--player is released to free agency.
UPDATE players SET team_id = NULL, roster_status = 'FREE_AGENT', updated_at = CURRENT_TIMESTAMP WHERE player_id = p_player_id;

--trigger release action.
INSERT INTO roster_audit_log (player_id, from_team_id, to_team_id, transaction_group_id, action_type) 
VALUES (p_player_id, v_current_team_id, NULL, gen_random_uuid(), 'RELEASE');

END; $$;


--sp_execute_trade:
-------------------
CREATE OR REPLACE PROCEDURE sp_execute_trade(p_player_a_id INT, p_player_b_id INT)
LANGUAGE plpgsql
AS $$

DECLARE v_team_a_id INT; v_team_b_id INT; v_tx_group_id UUID := gen_random_uuid();

BEGIN

IF p_player_a_id = p_player_b_id THEN RAISE EXCEPTION 'Cannot trade a player for themselves.'; END IF;

--grab first player's team:
SELECT team_id INTO v_team_a_id FROM players WHERE player_id = p_player_a_id;
IF NOT FOUND THEN RAISE EXCEPTION 'Player A (ID %) does not exist.', p_player_a_id; END IF;
--grab second player's team:
SELECT team_id INTO v_team_b_id FROM players WHERE player_id = p_player_b_id;
IF NOT FOUND THEN RAISE EXCEPTION 'Player B (ID %) does not exist.', p_player_b_id; END IF;

IF v_team_a_id IS NULL OR v_team_b_id IS NULL 
THEN RAISE EXCEPTION 'Both players must be assigned to a team to execute a trade.'; END IF;

IF v_team_a_id = v_team_b_id 
THEN RAISE EXCEPTION 'Both players are already on Team ID %.', v_team_a_id; END IF;

--update teams & audit:

UPDATE players 
SET team_id = v_team_b_id, updated_at = CURRENT_TIMESTAMP 
WHERE player_id = p_player_a_id;

UPDATE players 
SET team_id = v_team_a_id, updated_at = CURRENT_TIMESTAMP 
WHERE player_id = p_player_b_id;

INSERT INTO roster_audit_log (player_id, from_team_id, to_team_id, transaction_group_id, action_type) 
VALUES (p_player_a_id, v_team_a_id, v_team_b_id, v_tx_group_id, 'TRADE');

INSERT INTO roster_audit_log (player_id, from_team_id, to_team_id, transaction_group_id, action_type) 
VALUES (p_player_b_id, v_team_b_id, v_team_a_id, v_tx_group_id, 'TRADE');

END; $$;


--**********************
--        ROLES:
--**********************

DO $$ BEGIN

--commissioner:
IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'db_commissioner') 
THEN CREATE ROLE db_commissioner NOLOGIN; 
END IF;

--gm:
IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'db_gm') 
THEN CREATE ROLE db_gm NOLOGIN; 
END IF;

--analyst:
IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'db_analyst') 
THEN CREATE ROLE db_analyst NOLOGIN; 
END IF;

END $$;


--Grants & Revokes:
-------------------

--commissioner:
GRANT USAGE ON SCHEMA public TO db_commissioner;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO db_commissioner;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO db_commissioner;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA public TO db_commissioner;

--gm:
GRANT USAGE ON SCHEMA public TO db_gm;
GRANT SELECT ON teams, players, games, vw_season_batting, vw_season_pitching, vw_season_fielding, vw_career_batting, vw_career_pitching TO db_gm;
GRANT EXECUTE ON PROCEDURE sp_assign_player(INT, INT), sp_release_player(INT), sp_execute_trade(INT, INT) TO db_gm;
REVOKE INSERT, UPDATE, DELETE ON player_game_stats, roster_audit_log, etl_quarantine_log FROM db_gm;

--analyst:
GRANT USAGE ON SCHEMA public TO db_analyst;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM db_analyst;
GRANT SELECT ON vw_season_batting, vw_season_pitching, vw_season_fielding, vw_career_batting, vw_career_pitching TO db_analyst;