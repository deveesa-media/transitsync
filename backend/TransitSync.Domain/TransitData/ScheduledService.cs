namespace TransitSync.Domain.TransitData;

public sealed class ServiceCalendar
{
    public required string Id { get; set; }
    public DateOnly StartDate { get; set; }
    public DateOnly EndDate { get; set; }
    public bool Monday { get; set; }
    public bool Tuesday { get; set; }
    public bool Wednesday { get; set; }
    public bool Thursday { get; set; }
    public bool Friday { get; set; }
    public bool Saturday { get; set; }
    public bool Sunday { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}

public sealed class CalendarException
{
    public required string ServiceId { get; set; }
    public DateOnly ServiceDate { get; set; }
    public required string ExceptionType { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}

public sealed class ScheduledTrip
{
    public required string Id { get; set; }
    public required string LineId { get; set; }
    public required string ServiceId { get; set; }
    public string? HeadSign { get; set; }
    public string? Direction { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}

public sealed class ScheduledStop
{
    public required string TripId { get; set; }
    public int StopSequence { get; set; }
    public required string StationId { get; set; }
    public string? ArrivalTime { get; set; }
    public string? DepartureTime { get; set; }
    public string? StopHeadsign { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}

public sealed class Transfer
{
    public long Id { get; set; }
    public required string FromStationId { get; set; }
    public required string ToStationId { get; set; }
    public int MinimumTransferSeconds { get; set; }
    public double? WalkingDistanceMeters { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}
