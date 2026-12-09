using Npgsql;
using Dapper;
using System.Threading.Tasks;

//Handle Views as defined in "sql/views_and_functions.sql"
public class ReportService
{
    public static async Task PrintCareerBattingLeaderboardAsync(NpgsqlConnection connection)
    {
        //query career batting view:
        var rows = await connection.QueryAsync(
            "SELECT career_ops_rank, first_name, last_name, team_abv, games_played, batting_avg, obp, slg, ops FROM vw_career_batting ORDER BY career_ops_rank;"
        );

        Console.WriteLine("\n--- CAREER BATTING LEADERBOARD ---");
        Console.WriteLine($"{"Rank",-5} {"Player",-20} {"Team",-6} {"GP",-4} {"AVG",-7} {"OBP",-7} {"SLG",-7} {"OPS",-7}");

        foreach (var row in rows)
        {
            string fullName = $"{row.first_name} {row.last_name}";
            Console.WriteLine($"{row.career_ops_rank,-5} {fullName,-20} {row.team_abv,-6} {row.games_played,-4} {row.batting_avg,-7:F3} {row.obp,-7:F3} {row.slg,-7:F3} {row.ops,-7:F3}");
        }
    }

    public static async Task PrintCareerPitchingLeaderboardAsync(NpgsqlConnection connection)
    {
        //query career pitching view:
        var rows = await connection.QueryAsync(
            "SELECT career_era_rank, first_name, last_name, team_abv, games_pitched, innings_pitched, era, whip, saves FROM vw_career_pitching ORDER BY career_era_rank;"
        );

        Console.WriteLine("\n--- CAREER PITCHING LEADERBOARD ---");
        Console.WriteLine($"{"Rank",-5} {"Player",-20} {"Team",-6} {"GP",-4} {"IP",-6} {"ERA",-6} {"WHIP",-6} {"SV",-4}");

        foreach (var row in rows)
        {
            string fullName = $"{row.first_name} {row.last_name}";
            Console.WriteLine($"{row.career_era_rank,-5} {fullName,-20} {row.team_abv,-6} {row.games_pitched,-4} {row.innings_pitched,-6:F2} {row.era,-6:F2} {row.whip,-6:F2} {row.saves,-4}");
        }
    }

    public static async Task ExportCareerBattingCsvAsync(NpgsqlConnection connection, string outputPath)
    {
        //export view data to outbound csv report:
        var rows = await connection.QueryAsync(
            "SELECT career_ops_rank, first_name, last_name, team_abv, games_played, at_bats, hits, home_runs, rbi, batting_avg, obp, slg, ops FROM vw_career_batting ORDER BY career_ops_rank;"
        );

        var outputLines = new List<string>
        {
            "career_ops_rank,first_name,last_name,team_abv,games_played,at_bats,hits,home_runs,rbi,batting_avg,obp,slg,ops"
        };

        foreach (var row in rows)
        {
            outputLines.Add($"{row.career_ops_rank},{row.first_name},{row.last_name},{row.team_abv},{row.games_played},{row.at_bats},{row.hits},{row.home_runs},{row.rbi},{row.batting_avg},{row.obp},{row.slg},{row.ops}");
        }

        await File.WriteAllLinesAsync(outputPath, outputLines);
        Console.WriteLine($"\nExported career batting report to {outputPath}");
    }
}
