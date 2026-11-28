namespace TransitSync.Domain.TransitData;

public sealed class LineStop
{
    public required string LineId { get; set; }
    public int StopSequence { get; set; }
    public required string StationId { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}
