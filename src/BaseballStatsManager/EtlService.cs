using Npgsql;
using Dapper;
using System.Threading.Tasks;

public class EtlService
{
    public static async Task IngestBoxScoresAsync (NpgsqlConnection connection, string filePath)
    {
        //extract csv file.
        string fileName = Path.GetFileName(filePath);
        string[] lines = await File.ReadAllLinesAsync(filePath);

        int loaded = 0;
        int quarantined = 0;

        foreach (string line in lines.Skip(1)) //skip header line.
        {
            if (string.IsNullOrWhiteSpace(line))
                continue;
        
            try
            {
                string[] cols = line.Split(',');

                //check # of stats:
                if (cols.Length != 22)
                {
                    await QuarantineRowAsync (connection, fileName, line, $"Invalid csv column length. Expected: 22. Received: {cols.Length}"); 
                    quarantined++; 
                    continue; 
                }

                //grab stat variables:
                int gameId = int.Parse(cols[0].Trim());
                int playerId = int.Parse(cols[1].Trim());
                string position = cols[2].Trim();
                int atBats = int.Parse(cols[3].Trim());
                int hits = int.Parse(cols[4].Trim());
                int doubles = int.Parse(cols[5].Trim());
                int triples = int.Parse(cols[6].Trim());
                int home_runs = int.Parse(cols[7].Trim());
                int rbi = int.Parse(cols[8].Trim());
                int runs_scored = int.Parse(cols[9].Trim());
                int batting_strikeouts = int.Parse(cols[10].Trim());
                int walks = int.Parse(cols[11].Trim());
                int outs_recorded = int.Parse(cols[12].Trim());
                int hits_allowed = int.Parse(cols[13].Trim());
                int pitching_strikeouts = int.Parse(cols[14].Trim());
                int walks_allowed = int.Parse(cols[15].Trim());
                int runs_allowed = int.Parse(cols[16].Trim());
                int earned_runs = int.Parse(cols[17].Trim());
                bool saved_game = bool.Parse(cols[18].Trim());
                int putouts = int.Parse(cols[19].Trim());
                int assists = int.Parse(cols[20].Trim());
                int errors = int.Parse(cols[21].Trim());

                int [] numericStats = 
                {atBats, hits, doubles, triples, 
                home_runs, rbi, runs_scored, batting_strikeouts, 
                walks, outs_recorded, hits_allowed, pitching_strikeouts,
                walks_allowed, runs_allowed, earned_runs, putouts,
                assists, errors};

                //check for negative numeric stats:
                if (numericStats.Any(s => s < 0)) 
                { 
                    await QuarantineRowAsync (connection, fileName, line, "Negative stat values are not allowed"); 
                    quarantined++; 
                    continue; 
                }
                //remaining guardrail checks:
                if (hits > atBats)
                {
                    await QuarantineRowAsync (connection, fileName, line, "Hits cannot exceed At-Bats"); 
                    quarantined++; 
                    continue;
                }
                if ((doubles + triples + home_runs) > hits)
                {
                    await QuarantineRowAsync (connection, fileName, line, "Extra-Base Hits cannot exceed total Hits"); 
                    quarantined++; 
                    continue;
                }
                if (earned_runs > runs_allowed)
                {
                    await QuarantineRowAsync (connection, fileName, line, "Earned Runs cannot exceed Runs Allowed"); 
                    quarantined++; 
                    continue;
                }

                await connection.ExecuteAsync
                ("INSERT INTO player_game_stats (game_id, player_id, position_played, at_bats, hits, doubles, triples, home_runs, rbi, runs_scored, batting_strikeouts, walks, outs_recorded, hits_allowed, pitching_strikeouts, walks_allowed, runs_allowed, earned_runs, saved_game, putouts, assists, errors) VALUES (@gameId, @playerId, @position, @atBats, @hits, @doubles, @triples, @home_runs, @rbi, @runs_scored, @batting_strikeouts, @walks, @outs_recorded, @hits_allowed, @pitching_strikeouts, @walks_allowed, @runs_allowed, @earned_runs, @saved_game, @putouts, @assists, @errors);", new { gameId, playerId, position, atBats, hits, doubles, triples, home_runs, rbi, runs_scored, batting_strikeouts, walks, outs_recorded, hits_allowed, pitching_strikeouts, walks_allowed, runs_allowed, earned_runs, saved_game, putouts, assists, errors });

                loaded++;
            }
            //hit either of these catch blocks on invalid line:
            catch (PostgresException pgEx) 
            { 
                await QuarantineRowAsync(connection, fileName, line, pgEx.MessageText); 
                quarantined++; 
            }
            catch (Exception ex) 
            { 
                await QuarantineRowAsync(connection, fileName, line, ex.Message); 
                quarantined++; 
            }
        }

        Console.WriteLine($"ETL Complete ({fileName}): {loaded} rows loaded, {quarantined} rows quarantined.");
    }

    private static async Task QuarantineRowAsync(NpgsqlConnection connection, string fileName, string line, string reason)
    {
        await connection.ExecuteAsync
        ("INSERT INTO etl_quarantine_log (record_file_name, raw_record, error_reason) VALUES (@fileName, @line, @reason);", new { fileName, line, reason });
    }
}