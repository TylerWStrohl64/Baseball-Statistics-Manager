# Baseball-Statistics-Manager
A baseball statistics manager created using C# &amp; SQL.

Created by Tyler W. Strohl

Email: strohlty@gmail.com

LinkedIn: linkedin.com/in/tyler-strohl-8a0916258/

**Version 1** Finalized: 12/08/26

About
-----
This program serves as an automated data integration (ETL) pipeline and relational data warehouse built with C# (.NET 8) and PostgreSQL.

It separates raw event storage (individual game box scores &amp; roster moves) inside PostgreSQL from automated ingestion, validation, and reporting in C#.

Capabilities
------------

- **Ingests & Validates Incoming Box Scores** by reading raw .csv game data. ```EtlService.cs``` class checks rules in C# (such as hits not exceeding at-bats &amp; enforcing non-negative stats), and loads clean records into player_game_stats SQL table.

- **Quarantines Invalid Data W/ Proper Error-Handling**. ```EtlService.cs``` catches malformed rows, duplicate game entries, or invalid player IDs. Then, it logs the exact raw line &amp; failure reason into a quarantine table ```etl_quarantine_log``` while allowing valid rows to finish processing.

- **Executes Audited Roster Transactions** by calling PL/pgSQL stored procedures from ```RosterService.cs``` (sp_assign_player, sp_release_player, sp_execute_trade). The procedures allow the authenticated user to sign free agents, release players, or execute multi-player trades. Moves are automatically recorded under a shared UUID transaction ID in roster_audit_log.

- **Calculates Live Leaderboards & Export Reports**. ```ReportService.cs``` queries PostgreSQL analytical views (vw_season_batting, vw_career_batting, vw_career_pitching) that dynamically compute AVG, OBP, SLG, OPS, ERA, WHIP, and RANK() standings. Additionally, it prints formatted leaderboards to the terminal, and exports outbound CSV reports (career_batting_report.csv).

- **Enforces Role-Based Security (RBAC)**.
  Separates database permissions across three roles:
  - db_commissioner for full admin/ETL
  - db_gm for roster procedures
  - db_analyst for read-only reporting views).


Usage
-----

**1.** Initialize the Database.

Run the SQL scripts in ```/sql``` against PostgreSQL using psql to build fantasy_baseball_dw and load initial league data.

**2.** Configure Connection.

Inside ```src/BaseballStatsManager/MainRunner.cs``` change the username & password identifiers in the connection string to match local PostgreSQL authentication (setup first if not setup).

**3.** Run ETL Pipeline.

Navigate to ```src/BaseballStatsManager``` and run:

```dotnet run```

Console app automatically ingests ```sample_data/box_scores_1.csv```, executes the configured roster transaction, prints the updated career batting and pitching leaderboards to the terminal, and exports ```sample_data/career_batting_report.csv```.


Future Additions
----------------

This program may receive **updates** in the future, in which case this **README** file will be updated alongside.
