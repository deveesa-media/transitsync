namespace TransitSync.Domain.TransitData;

public sealed class LineShapePoint
{
    public required string LineId { get; set; }
    public int PointSequence { get; set; }
    public double Latitude { get; set; }
    public double Longitude { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}
