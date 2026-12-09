DROP TABLE IF EXISTS etl_quarantine_log, roster_audit_log, player_game_stats, games, players, teams CASCADE;

CREATE TABLE teams
(
    --SERIAL IDs auto-generated.
    team_id SERIAL primary key,
    team_abv VARCHAR(3) NOT NULL UNIQUE,
    city VARCHAR(100) NOT NULL,
    team_name VARCHAR(100) NOT NULL,
    league_name VARCHAR(100),
    division_name VARCHAR(100),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (city, team_name)
);

CREATE TABLE players
(
    player_id SERIAL primary key,
    --team_id for players set to INT; to satisfy NULL constraint for FREE_AGENT players.
    team_id INT REFERENCES teams(team_id) ON DELETE SET NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    primary_position VARCHAR(2) NOT NULL CHECK (primary_position IN ('C', '1B', '2B', '3B', 'SS', 'LF', 'CF', 'RF', 'P', 'DH')),
    bats CHAR(1) NOT NULL CHECK (bats IN ('L', 'R', 'S')),
    throws CHAR(1) NOT NULL CHECK (throws IN ('L', 'R', 'S')),
    roster_status VARCHAR(20) NOT NULL DEFAULT 'FREE_AGENT' CHECK (roster_status IN ('FREE_AGENT', 'ACTIVE', 'DISABLED LIST', 'SUSPENDED')),
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE games
(
    game_id SERIAL primary key,
    home_team_id INT NOT NULL REFERENCES teams(team_id),
    away_team_id INT NOT NULL REFERENCES teams(team_id),
    season_year INT NOT NULL,
    game_date DATE NOT NULL,
    home_score INT NOT NULL CHECK (home_score >= 0),
    away_score INT NOT NULL CHECK (away_score >= 0),
    CHECK (home_team_id <> away_team_id)
);

CREATE TABLE player_game_stats
(
    stat_id SERIAL primary key,
    game_id INT NOT NULL REFERENCES games(game_id) ON DELETE CASCADE,
    player_id INT NOT NULL REFERENCES players(player_id) ON DELETE CASCADE,
    position_played VARCHAR(2) NOT NULL CHECK (position_played IN ('C', '1B', '2B', '3B', 'SS', 'LF', 'CF', 'RF', 'P', 'DH')),

    --batting_stats
    at_bats INT NOT NULL DEFAULT 0 CHECK (at_bats >= 0),
    hits INT NOT NULL DEFAULT 0 CHECK (hits >= 0),
    doubles INT NOT NULL DEFAULT 0 CHECK (doubles >= 0),
    triples INT NOT NULL DEFAULT 0 CHECK (triples >= 0),
    home_runs INT NOT NULL DEFAULT 0 CHECK (home_runs >= 0),
    rbi INT NOT NULL DEFAULT 0 CHECK (rbi >= 0),
    runs_scored INT NOT NULL DEFAULT 0 CHECK (runs_scored >= 0),
    batting_strikeouts INT NOT NULL DEFAULT 0 CHECK (batting_strikeouts >= 0),
    walks INT NOT NULL DEFAULT 0 CHECK (walks >= 0),

    --pitching_stats
    outs_recorded INT NOT NULL DEFAULT 0 CHECK (outs_recorded >= 0),
    hits_allowed INT NOT NULL DEFAULT 0 CHECK (hits_allowed >= 0),
    pitching_strikeouts INT NOT NULL DEFAULT 0 CHECK (pitching_strikeouts >= 0),
    walks_allowed INT NOT NULL DEFAULT 0 CHECK (walks_allowed >= 0),
    runs_allowed INT NOT NULL DEFAULT 0 CHECK (runs_allowed >= 0),
    earned_runs INT NOT NULL DEFAULT 0 CHECK (earned_runs >= 0),
    saved_game BOOLEAN NOT NULL DEFAULT FALSE,

    --fielding_stats
    putouts INT NOT NULL DEFAULT 0 CHECK (putouts >= 0),
    assists INT NOT NULL DEFAULT 0 CHECK (assists >= 0),
    errors INT NOT NULL DEFAULT 0 CHECK (errors >= 0),

    UNIQUE(game_id, player_id),
    CHECK (hits <= at_bats),
    CHECK ((doubles + triples + home_runs) <= hits),
    CHECK (earned_runs <= runs_allowed)
);

CREATE TABLE roster_audit_log
(
    audit_id SERIAL primary key,
    player_id INT NOT NULL REFERENCES players(player_id),
    --team_id = null if player's roster_status was or will be 'FREE AGENT'
    from_team_id INT NULL REFERENCES teams(team_id),
    to_team_id INT NULL REFERENCES teams(team_id),
    transaction_group_id UUID NOT NULL,
    action_type VARCHAR (20) NOT NULL CHECK (action_type IN ('ASSIGN', 'RELEASE', 'TRADE')),
    executed_by VARCHAR (100) NOT NULL DEFAULT CURRENT_USER,
    executed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP 
);

CREATE TABLE etl_quarantine_log
(
    quarantine_id SERIAL primary key,
    record_file_name VARCHAR(255) NOT NULL,
    raw_record TEXT NOT NULL,
    error_reason VARCHAR(255) NOT NULL,
    logged_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);