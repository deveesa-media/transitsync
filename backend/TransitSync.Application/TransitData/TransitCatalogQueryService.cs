namespace TransitSync.Application.TransitData;

public sealed record TransitCatalogQueryOutcome(bool IsAvailable, TransitDataDocument? Document);

public interface ITransitCatalogQueryService
{
    Task<TransitCatalogQueryOutcome> GetDatasetAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<StationListItem>> GetStationsAsync(CancellationToken cancellationToken = default);
}

public sealed class TransitCatalogQueryService(ITransitDataService transitDataService) : ITransitCatalogQueryService
{
    public async Task<TransitCatalogQueryOutcome> GetDatasetAsync(CancellationToken cancellationToken = default)
    {
        var document = await transitDataService.GetDatasetAsync(cancellationToken);
        return new TransitCatalogQueryOutcome(document is not null, document);
    }

    public Task<IReadOnlyList<StationListItem>> GetStationsAsync(CancellationToken cancellationToken = default) =>
        transitDataService.GetStationsAsync(cancellationToken);
}
