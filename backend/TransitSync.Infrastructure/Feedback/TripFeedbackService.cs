using Microsoft.EntityFrameworkCore;
using TransitSync.Application.Feedback;
using TransitSync.Domain.Feedback;
using TransitSync.Infrastructure.Persistence;

namespace TransitSync.Infrastructure.Feedback;

public sealed class TripFeedbackService(TransitSyncDbContext dbContext) : ITripFeedbackService
{
    public async Task<FeedbackSubmitResult> SubmitAsync(
        SubmitTripFeedbackCommand command,
        CancellationToken cancellationToken = default)
    {
        var existing = await dbContext.PassengerFeedback.AsNoTracking()
            .SingleOrDefaultAsync(x => x.Id == command.Id, cancellationToken);
        if (existing is not null)
        {
            return Matches(existing, command)
                ? FeedbackSubmitResult.AlreadySubmitted
                : FeedbackSubmitResult.ConflictingDuplicate;
        }

        var stationIds = new[] { command.FromStationId, command.ToStationId, command.StationId }
            .Distinct(StringComparer.Ordinal).ToArray();
        var stationCount = await dbContext.Stations.AsNoTracking()
            .Where(x => stationIds.Contains(x.Id)).CountAsync(cancellationToken);
        if (stationCount != stationIds.Length ||
            (command.LineId is not null &&
             !await dbContext.TransitLines.AsNoTracking().AnyAsync(x => x.Id == command.LineId, cancellationToken)))
        {
            return FeedbackSubmitResult.UnknownNetworkReference;
        }

        dbContext.PassengerFeedback.Add(new PassengerFeedback
        {
            Id = command.Id,
            TripId = command.TripId,
            FromStationId = command.FromStationId,
            ToStationId = command.ToStationId,
            StationId = command.StationId,
            RegionId = command.RegionId,
            LineId = command.LineId,
            Rating = command.Rating,
            DriverFeedback = command.DriverFeedback,
            Issue = command.Issue,
            Note = command.Note,
            ReportedAt = command.CreatedAt,
            SubmittedAt = DateTimeOffset.UtcNow,
            ConsentVersion = command.ConsentVersion,
            SourceId = "passenger-app",
            IsEstimated = false,
            IsSynthetic = false
        });
        await dbContext.SaveChangesAsync(cancellationToken);
        return FeedbackSubmitResult.Created;
    }

    private static bool Matches(PassengerFeedback existing, SubmitTripFeedbackCommand command) =>
        existing.TripId == command.TripId &&
        existing.FromStationId == command.FromStationId &&
        existing.ToStationId == command.ToStationId &&
        existing.StationId == command.StationId &&
        existing.RegionId == command.RegionId &&
        existing.LineId == command.LineId &&
        existing.Rating == command.Rating &&
        existing.DriverFeedback == command.DriverFeedback &&
        existing.Issue == command.Issue &&
        existing.Note == command.Note &&
        existing.ReportedAt == command.CreatedAt &&
        existing.ConsentVersion == command.ConsentVersion;
}
