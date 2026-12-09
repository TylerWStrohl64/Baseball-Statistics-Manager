using Npgsql;
using Dapper;

DefaultTypeMap.MatchNamesWithUnderscores = true;

string conString = "Host=localhost;Port=5432;Database=fantasy_baseball_dw;Username=<username>;Password=<password>";
await using var connection = new NpgsqlConnection(conString);

int playerCount = await connection.ExecuteScalarAsync<int>("SELECT COUNT(*) FROM players;");
Console.WriteLine($"Connected! Found {playerCount} players in fantasy_baseball_dw.");


//test sample data:
//-----------------
await EtlService.IngestBoxScoresAsync(connection, "../../sample_data/box_scores_1.csv");

//sign free agent "Ash Ketchum" to Galar Dragons:
await RosterService.AssignPlayerAsync(connection, 10, 1);

//print leaderboards & export:
await ReportService.PrintCareerBattingLeaderboardAsync(connection);
await ReportService.PrintCareerPitchingLeaderboardAsync(connection);
await ReportService.ExportCareerBattingCsvAsync(connection, "../../sample_data/career_batting_report.csv");