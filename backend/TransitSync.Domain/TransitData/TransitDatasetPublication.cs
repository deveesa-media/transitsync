namespace TransitSync.Domain.TransitData;

public sealed class TransitDatasetPublication
{
    public const int CurrentPublicationId = 1;

    public int Id { get; set; } = CurrentPublicationId;
    public required string SchemaVersion { get; set; }
    public required string DatasetId { get; set; }
    public required string GeneratedAt { get; set; }
    public string? Generator { get; set; }
}
