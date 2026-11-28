namespace TransitSync.Domain.TransitData;

public sealed class TransitLine
{
    public required string Id { get; set; }
    public string? Code { get; set; }
    public required string NameAr { get; set; }
    public required string NameEn { get; set; }
    public required string TransportType { get; set; }
    public required string Company { get; set; }
    public required string City { get; set; }
    public required string Country { get; set; }
    public required string SourceId { get; set; }
    public string? SourceRef { get; set; }
    public string? Notes { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
    public int RecordOrder { get; set; }
}
