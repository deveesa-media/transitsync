namespace TransitSync.Domain.TransitData;

public sealed class TransitRoute
{
    public required string Id { get; set; }
    public string? LineId { get; set; }
    public required string FromStationId { get; set; }
    public required string ToStationId { get; set; }
    public required string TransportType { get; set; }
    public required string Company { get; set; }
    public required string Departure { get; set; }
    public required string Arrival { get; set; }
    public int? HeadwayMinutes { get; set; }
    public required string SourceId { get; set; }
    public string? SourceRef { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
    public int RecordOrder { get; set; }
}

public sealed class TransitRouteServiceDay
{
    public required string RouteId { get; set; }
    public required string Day { get; set; }
    public int RecordOrder { get; set; }
}
