namespace TransitSync.Application.TransitData;

public interface ITransitDataService
{
    Task<TransitDataDocument?> GetDatasetAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<StationListItem>> GetStationsAsync(CancellationToken cancellationToken = default);

    Task<bool> StationExistsAsync(string stationId, CancellationToken cancellationToken = default);

    Task ImportAsync(TransitDataDocument document, CancellationToken cancellationToken = default);
}

public sealed class StationListItem
{
    public required string Id { get; init; }
    public required LocalizedName Name { get; init; }
}

public sealed class LocalizedName
{
    public required string En { get; init; }
    public required string Ar { get; init; }
}

public sealed class TransitDataImportException(IReadOnlyList<string> validationErrors)
    : InvalidOperationException(string.Join(" ", validationErrors))
{
    public IReadOnlyList<string> ValidationErrors { get; } = validationErrors;
}
