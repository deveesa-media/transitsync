namespace TransitSync.Domain.TransitData;

public sealed class Station
{
    public required string Id { get; set; }
    public required string NameAr { get; set; }
    public required string NameEn { get; set; }
    public required string City { get; set; }
    public required string Country { get; set; }
    public double Latitude { get; set; }
    public double Longitude { get; set; }
    public bool? IsLit { get; set; }
    public required string SourceId { get; set; }
    public string? SourceRef { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
    public int RecordOrder { get; set; }
}
