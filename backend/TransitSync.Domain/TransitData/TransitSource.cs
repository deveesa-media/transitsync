namespace TransitSync.Domain.TransitData;

public sealed class TransitSource
{
    public required string Id { get; set; }
    public required string Name { get; set; }
    public required string Publisher { get; set; }
    public required string Url { get; set; }
    public required string License { get; set; }
    public required string Type { get; set; }
    public required string RetrievedAt { get; set; }
    public string? Notes { get; set; }
    public int RecordOrder { get; set; }
    public bool IsDatasetSource { get; set; }
}
