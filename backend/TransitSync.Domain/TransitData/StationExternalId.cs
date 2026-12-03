namespace TransitSync.Domain.TransitData;

public sealed class StationExternalId
{
    public required string Namespace { get; set; }
    public required string ExternalId { get; set; }
    public required string StationId { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}

public sealed class TransitLineExternalId
{
    public required string Namespace { get; set; }
    public required string ExternalId { get; set; }
    public required string LineId { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}
