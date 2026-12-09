using Npgsql;
using Dapper;
using System.Threading.Tasks;

//Handle Roster Procedures as defined in "sql/procedures.sql"
public class RosterService
{
    public static async Task AssignPlayerAsync(NpgsqlConnection connection, int playerId, int toTeamId)
    {
        try
        {
            await connection.ExecuteAsync("CALL sp_assign_player(@playerId, @toTeamId);", new { playerId, toTeamId });
            Console.WriteLine($"Assigned Player {playerId} to Team {toTeamId}.");
        }
        catch (PostgresException pgEx)
        {
            Console.WriteLine($"Assign failed: {pgEx.MessageText}");
        }
    }

    public static async Task ReleasePlayerAsync(NpgsqlConnection connection, int playerId)
    {
        try
        {
            await connection.ExecuteAsync("CALL sp_release_player(@playerId);", new { playerId });
            Console.WriteLine($"Released Player {playerId} to Free Agency.");
        }
        catch (PostgresException pgEx)
        {
            Console.WriteLine($"Release failed: {pgEx.MessageText}");
        }
    }

    public static async Task ExecuteTradeAsync(NpgsqlConnection connection, int playerAId, int playerBId)
    {
        try
        {
            await connection.ExecuteAsync("CALL sp_execute_trade(@playerAId, @playerBId);", new { playerAId, playerBId });
            Console.WriteLine($"Executed atomic trade between Player {playerAId} and Player {playerBId}.");
        }
        catch (PostgresException pgEx)
        {
            Console.WriteLine($"Trade failed: {pgEx.MessageText}");
        }
    }
}
