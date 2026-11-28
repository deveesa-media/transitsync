namespace TransitSync.Domain.TransitData;

public sealed class StationTransportType
{
    public required string StationId { get; set; }
    public required string Type { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
    public int RecordOrder { get; set; }
}
