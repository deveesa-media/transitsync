namespace TransitSync.Application.Feedback;

public sealed class SubmitTripFeedbackCommand
{
    public required string Id { get; init; }
    public required string TripId { get; init; }
    public required string FromStationId { get; init; }
    public required string ToStationId { get; init; }
    public required string StationId { get; init; }
    public required string RegionId { get; init; }
    public string? LineId { get; init; }
    public int Rating { get; init; }
    public required string DriverFeedback { get; init; }
    public required string Issue { get; init; }
    public string? Note { get; init; }
    public DateTimeOffset CreatedAt { get; init; }
    public required string ConsentVersion { get; init; }
}

public enum FeedbackSubmitResult
{
    Created,
    AlreadySubmitted,
    ConflictingDuplicate,
    UnknownNetworkReference,
    InvalidTripId,
    InvalidFeedbackType
}

public interface ITripFeedbackService
{
    Task<FeedbackSubmitResult> SubmitAsync(SubmitTripFeedbackCommand command, CancellationToken cancellationToken = default);
}
