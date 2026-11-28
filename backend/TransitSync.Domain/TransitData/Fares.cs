namespace TransitSync.Domain.TransitData;

public sealed class FareProduct
{
    public required string Id { get; set; }
    public required string Name { get; set; }
    public required string CurrencyCode { get; set; }
    public decimal Amount { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}

public sealed class FareRule
{
    public long Id { get; set; }
    public required string FareProductId { get; set; }
    public string? LineId { get; set; }
    public string? OriginZone { get; set; }
    public string? DestinationZone { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}
