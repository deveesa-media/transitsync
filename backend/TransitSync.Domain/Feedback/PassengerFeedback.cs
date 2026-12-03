namespace TransitSync.Domain.Feedback;

public sealed class PassengerFeedback
{
    public required string Id { get; set; }
    public required string TripId { get; set; }
    public required string FromStationId { get; set; }
    public required string ToStationId { get; set; }
    public required string StationId { get; set; }
    public required string RegionId { get; set; }
    public string? LineId { get; set; }
    public int Rating { get; set; }
    public required string DriverFeedback { get; set; }
    public required string Issue { get; set; }
    public string? Note { get; set; }
    public DateTimeOffset ReportedAt { get; set; }
    public DateTimeOffset SubmittedAt { get; set; }
    public required string ConsentVersion { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}
