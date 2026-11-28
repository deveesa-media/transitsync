using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using TransitSync.Application.Feedback;
using TransitSync.Application.TransitData;
using TransitSync.Infrastructure.Feedback;
using TransitSync.Infrastructure.Persistence;
using TransitSync.Infrastructure.TransitData;

namespace TransitSync.Tests;

public sealed class TripFeedbackServiceTests
{
    [Fact]
    public async Task Feedback_is_source_tagged_and_retries_are_idempotent()
    {
        await using var connection = new SqliteConnection("Data Source=:memory:");
        await connection.OpenAsync();
        var options = new DbContextOptionsBuilder<TransitSyncDbContext>().UseSqlite(connection).Options;
        await using var dbContext = new TransitSyncDbContext(options);
        await dbContext.Database.EnsureCreatedAsync();
        var dataset = TransitDataJson.Deserialize(File.ReadAllText(
            Path.Combine(AppContext.BaseDirectory, "data", "transit_data.json")));
        await new TransitDatasetService(dbContext).ImportAsync(dataset);
        var service = new TripFeedbackService(dbContext);
        var command = new SubmitTripFeedbackCommand
        {
            Id = "feedback-1",
            TripId = "offline-trip-1",
            FromStationId = "eg-metro-maadi",
            ToStationId = "eg-metro-sadat",
            StationId = "eg-metro-maadi",
            RegionId = "Cairo",
            LineId = "eg-metro-m1",
            Rating = 4,
            DriverFeedback = "good",
            Issue = "crowded",
            Note = "",
            CreatedAt = new DateTimeOffset(2026, 11, 28, 9, 30, 0, TimeSpan.Zero),
            ConsentVersion = "2026-01"
        };

        var result = await service.SubmitAsync(command);
        var retry = await service.SubmitAsync(command);
        var conflictingRetry = await service.SubmitAsync(new SubmitTripFeedbackCommand
        {
            Id = command.Id,
            TripId = command.TripId,
            FromStationId = command.FromStationId,
            ToStationId = command.ToStationId,
            StationId = command.StationId,
            RegionId = command.RegionId,
            LineId = command.LineId,
            Rating = 1,
            DriverFeedback = command.DriverFeedback,
            Issue = command.Issue,
            Note = command.Note,
            CreatedAt = command.CreatedAt,
            ConsentVersion = command.ConsentVersion
        });
        var stored = await dbContext.PassengerFeedback.SingleAsync();

        Assert.Equal(FeedbackSubmitResult.Created, result);
        Assert.Equal(FeedbackSubmitResult.AlreadySubmitted, retry);
        Assert.Equal(FeedbackSubmitResult.ConflictingDuplicate, conflictingRetry);
        Assert.Equal("passenger-app", stored.SourceId);
        Assert.False(stored.IsEstimated);
        Assert.False(stored.IsSynthetic);
    }
}
