using Microsoft.EntityFrameworkCore;
using TransitSync.Application.TransitData;
using TransitSync.Domain.Demand;
using TransitSync.Domain.TransitData;
using TransitSync.Infrastructure.Persistence;

namespace TransitSync.Infrastructure.TransitData;

public sealed class TransitDatasetService(TransitSyncDbContext dbContext) : ITransitDataService
{
    public async Task<TransitDataDocument?> GetDatasetAsync(CancellationToken cancellationToken = default)
    {
        var publication = await dbContext.DatasetPublications.AsNoTracking()
            .SingleOrDefaultAsync(x => x.Id == TransitDatasetPublication.CurrentPublicationId, cancellationToken);
        if (publication is null)
        {
            return null;
        }

        var sources = await dbContext.Sources.AsNoTracking().Where(x => x.IsDatasetSource)
            .OrderBy(x => x.RecordOrder).ToListAsync(cancellationToken);
        var stations = await dbContext.Stations.AsNoTracking().OrderBy(x => x.RecordOrder).ToListAsync(cancellationToken);
        var stationTypes = await dbContext.StationTransportTypes.AsNoTracking()
            .OrderBy(x => x.StationId).ThenBy(x => x.RecordOrder).ToListAsync(cancellationToken);
        var lines = await dbContext.TransitLines.AsNoTracking().OrderBy(x => x.RecordOrder).ToListAsync(cancellationToken);
        var lineStops = await dbContext.LineStops.AsNoTracking()
            .OrderBy(x => x.LineId).ThenBy(x => x.StopSequence).ToListAsync(cancellationToken);
        var lineShape = await dbContext.LineShapePoints.AsNoTracking()
            .OrderBy(x => x.LineId).ThenBy(x => x.PointSequence).ToListAsync(cancellationToken);
        var routes = await dbContext.TransitRoutes.AsNoTracking().OrderBy(x => x.RecordOrder).ToListAsync(cancellationToken);
        var routeDays = await dbContext.TransitRouteServiceDays.AsNoTracking()
            .OrderBy(x => x.RouteId).ThenBy(x => x.RecordOrder).ToListAsync(cancellationToken);

        var sourceById = sources.ToDictionary(x => x.Id, StringComparer.Ordinal);
        var modesByStation = stationTypes.GroupBy(x => x.StationId)
            .ToDictionary(group => group.Key, group => (IReadOnlyList<string>)group.Select(x => x.Type).ToArray(), StringComparer.Ordinal);
        var stopsByLine = lineStops.GroupBy(x => x.LineId)
            .ToDictionary(group => group.Key, group => (IReadOnlyList<string>)group.Select(x => x.StationId).ToArray(), StringComparer.Ordinal);
        var shapeByLine = lineShape.GroupBy(x => x.LineId)
            .ToDictionary(group => group.Key, group => (IReadOnlyList<double[]>)group
                .Select(x => new[] { x.Latitude, x.Longitude }).ToArray(), StringComparer.Ordinal);
        var daysByRoute = routeDays.GroupBy(x => x.RouteId)
            .ToDictionary(group => group.Key, group => (IReadOnlyList<string>)group.Select(x => x.Day).ToArray(), StringComparer.Ordinal);

        return new TransitDataDocument
        {
            Meta = new TransitDataMeta
            {
                SchemaVersion = publication.SchemaVersion,
                DatasetId = publication.DatasetId,
                GeneratedAt = publication.GeneratedAt,
                Generator = publication.Generator,
                Sources = sources.Select(x => new TransitSourceRecord
                {
                    Id = x.Id,
                    Name = x.Name,
                    Publisher = x.Publisher,
                    Url = x.Url,
                    License = x.License,
                    Type = x.Type,
                    RetrievedAt = x.RetrievedAt,
                    Notes = x.Notes
                }).ToArray(),
                Counts = new TransitDataCounts
                {
                    Stations = stations.Count,
                    Lines = lines.Count,
                    Routes = routes.Count
                }
            },
            Stations = stations.Select(x => new TransitStationRecord
            {
                Id = x.Id,
                NameAr = x.NameAr,
                NameEn = x.NameEn,
                City = x.City,
                Country = x.Country,
                Latitude = x.Latitude,
                Longitude = x.Longitude,
                Types = modesByStation.GetValueOrDefault(x.Id, []),
                Source = sourceById[x.SourceId].Type,
                SourceRef = x.SourceRef,
                IsLit = x.IsLit
            }).ToArray(),
            Lines = lines.Select(x => new TransitLineRecord
            {
                Id = x.Id,
                Code = x.Code,
                NameAr = x.NameAr,
                NameEn = x.NameEn,
                TransportType = x.TransportType,
                Company = x.Company,
                City = x.City,
                Country = x.Country,
                StationIds = stopsByLine.GetValueOrDefault(x.Id, []),
                Shape = shapeByLine.GetValueOrDefault(x.Id),
                Source = sourceById[x.SourceId].Type,
                SourceRef = x.SourceRef,
                Notes = x.Notes
            }).ToArray(),
            Routes = routes.Select(x => new TransitRouteRecord
            {
                Id = x.Id,
                LineId = x.LineId,
                FromStationId = x.FromStationId,
                ToStationId = x.ToStationId,
                TransportType = x.TransportType,
                Company = x.Company,
                Departure = x.Departure,
                Arrival = x.Arrival,
                HeadwayMinutes = x.HeadwayMinutes,
                ServiceDays = daysByRoute.GetValueOrDefault(x.Id),
                Source = sourceById[x.SourceId].Type,
                SourceRef = x.SourceRef
            }).ToArray()
        };
    }

    public async Task<IReadOnlyList<StationListItem>> GetStationsAsync(CancellationToken cancellationToken = default) =>
        await dbContext.Stations.AsNoTracking().OrderBy(x => x.RecordOrder)
            .Select(x => new StationListItem
            {
                Id = x.Id,
                Name = new LocalizedName { En = x.NameEn, Ar = x.NameAr }
            }).ToListAsync(cancellationToken);

    public Task<bool> StationExistsAsync(string stationId, CancellationToken cancellationToken = default) =>
        dbContext.Stations.AsNoTracking().AnyAsync(x => x.Id == stationId, cancellationToken);

    public async Task ImportAsync(TransitDataDocument document, CancellationToken cancellationToken = default)
    {
        var errors = TransitDataValidation.Validate(document);
        if (errors.Count > 0)
        {
            throw new TransitDataImportException(errors);
        }

        await using var transaction = await dbContext.Database.BeginTransactionAsync(cancellationToken);
        if (await dbContext.DatasetPublications.AnyAsync(cancellationToken))
        {
            var current = await GetDatasetAsync(cancellationToken);
            if (current is not null && string.Equals(TransitDataJson.Serialize(current), TransitDataJson.Serialize(document), StringComparison.Ordinal))
            {
                return;
            }

            if (await HasDownstreamDataAsync(cancellationToken))
            {
                throw new InvalidOperationException(
                    "The transit catalog cannot be replaced while schedules, fares, transfers, or demand data reference it.");
            }

            await DeleteCurrentCatalogAsync(cancellationToken);
        }

        var sources = document.Meta.Sources.Select((source, index) => new TransitSource
        {
            Id = source.Id,
            Name = source.Name,
            Publisher = source.Publisher,
            Url = source.Url,
            License = source.License,
            Type = source.Type,
            RetrievedAt = source.RetrievedAt,
            Notes = source.Notes,
            RecordOrder = index,
            IsDatasetSource = true
        }).ToArray();
        var sourceById = sources.ToDictionary(x => x.Id, StringComparer.Ordinal);
        var sourceByType = sources.GroupBy(x => x.Type, StringComparer.Ordinal)
            .ToDictionary(group => group.Key, group => group.First().Id, StringComparer.Ordinal);

        var stations = document.Stations.Select((station, index) => new Station
        {
            Id = station.Id,
            NameAr = station.NameAr,
            NameEn = station.NameEn,
            City = station.City,
            Country = station.Country,
            Latitude = station.Latitude,
            Longitude = station.Longitude,
            IsLit = station.IsLit,
            SourceId = ResolveSourceId(station.Source, station.SourceRef, sourceById, sourceByType),
            SourceRef = station.SourceRef,
            IsEstimated = false,
            IsSynthetic = false,
            RecordOrder = index
        }).ToArray();
        var stationTypes = document.Stations.SelectMany(station => station.Types.Select((type, index) => new StationTransportType
        {
            StationId = station.Id,
            Type = type,
            SourceId = ResolveSourceId(station.Source, station.SourceRef, sourceById, sourceByType),
            IsEstimated = false,
            IsSynthetic = false,
            RecordOrder = index
        })).ToArray();
        var lines = document.Lines.Select((line, index) => new TransitLine
        {
            Id = line.Id,
            Code = line.Code,
            NameAr = line.NameAr,
            NameEn = line.NameEn,
            TransportType = line.TransportType,
            Company = line.Company,
            City = line.City,
            Country = line.Country,
            SourceId = ResolveSourceId(line.Source, line.SourceRef, sourceById, sourceByType),
            SourceRef = line.SourceRef,
            Notes = line.Notes,
            IsEstimated = false,
            IsSynthetic = false,
            RecordOrder = index
        }).ToArray();
        var lineStops = document.Lines.SelectMany(line => line.StationIds.Select((stationId, index) => new LineStop
        {
            LineId = line.Id,
            StationId = stationId,
            StopSequence = index,
            SourceId = ResolveSourceId(line.Source, line.SourceRef, sourceById, sourceByType),
            IsEstimated = false,
            IsSynthetic = false
        })).ToArray();
        var lineShapePoints = document.Lines.SelectMany(line => (line.Shape ?? []).Select((point, index) => new LineShapePoint
        {
            LineId = line.Id,
            PointSequence = index,
            Latitude = point[0],
            Longitude = point[1],
            SourceId = ResolveSourceId(line.Source, line.SourceRef, sourceById, sourceByType),
            IsEstimated = false,
            IsSynthetic = false
        })).ToArray();
        var routes = document.Routes.Select((route, index) => new TransitRoute
        {
            Id = route.Id,
            LineId = route.LineId,
            FromStationId = route.FromStationId,
            ToStationId = route.ToStationId,
            TransportType = route.TransportType,
            Company = route.Company,
            Departure = route.Departure,
            Arrival = route.Arrival,
            HeadwayMinutes = route.HeadwayMinutes,
            SourceId = ResolveSourceId(route.Source, route.SourceRef, sourceById, sourceByType),
            SourceRef = route.SourceRef,
            IsEstimated = false,
            IsSynthetic = false,
            RecordOrder = index
        }).ToArray();
        var routeServiceDays = document.Routes.SelectMany(route => (route.ServiceDays ?? []).Select((day, index) => new TransitRouteServiceDay
        {
            RouteId = route.Id,
            Day = day,
            RecordOrder = index
        })).ToArray();

        dbContext.Sources.AddRange(sources);
        dbContext.Stations.AddRange(stations);
        dbContext.StationTransportTypes.AddRange(stationTypes);
        dbContext.TransitLines.AddRange(lines);
        dbContext.LineStops.AddRange(lineStops);
        dbContext.LineShapePoints.AddRange(lineShapePoints);
        dbContext.TransitRoutes.AddRange(routes);
        dbContext.TransitRouteServiceDays.AddRange(routeServiceDays);
        dbContext.DatasetPublications.Add(new TransitDatasetPublication
        {
            SchemaVersion = document.Meta.SchemaVersion,
            DatasetId = document.Meta.DatasetId,
            GeneratedAt = document.Meta.GeneratedAt,
            Generator = document.Meta.Generator
        });

        await dbContext.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
    }

    private async Task<bool> HasDownstreamDataAsync(CancellationToken cancellationToken) =>
        await dbContext.StationExternalIds.AnyAsync(cancellationToken) ||
        await dbContext.TransitLineExternalIds.AnyAsync(cancellationToken) ||
        await dbContext.ServiceCalendars.AnyAsync(cancellationToken) ||
        await dbContext.CalendarExceptions.AnyAsync(cancellationToken) ||
        await dbContext.ScheduledTrips.AnyAsync(cancellationToken) ||
        await dbContext.ScheduledStops.AnyAsync(cancellationToken) ||
        await dbContext.Transfers.AnyAsync(cancellationToken) ||
        await dbContext.FareProducts.AnyAsync(cancellationToken) ||
        await dbContext.FareRules.AnyAsync(cancellationToken) ||
        await dbContext.DemandObservations.AnyAsync(cancellationToken) ||
        await dbContext.ForecastRuns.AnyAsync(cancellationToken) ||
        await dbContext.DemandPredictions.AnyAsync(cancellationToken) ||
        await dbContext.PassengerFeedback.AnyAsync(cancellationToken);

    private async Task DeleteCurrentCatalogAsync(CancellationToken cancellationToken)
    {
        await dbContext.TransitRouteServiceDays.ExecuteDeleteAsync(cancellationToken);
        await dbContext.TransitRoutes.ExecuteDeleteAsync(cancellationToken);
        await dbContext.LineShapePoints.ExecuteDeleteAsync(cancellationToken);
        await dbContext.LineStops.ExecuteDeleteAsync(cancellationToken);
        await dbContext.StationTransportTypes.ExecuteDeleteAsync(cancellationToken);
        await dbContext.StationExternalIds.ExecuteDeleteAsync(cancellationToken);
        await dbContext.TransitLineExternalIds.ExecuteDeleteAsync(cancellationToken);
        await dbContext.TransitLines.ExecuteDeleteAsync(cancellationToken);
        await dbContext.Stations.ExecuteDeleteAsync(cancellationToken);
        await dbContext.Sources.Where(x => x.IsDatasetSource).ExecuteDeleteAsync(cancellationToken);
        await dbContext.DatasetPublications.ExecuteDeleteAsync(cancellationToken);
    }

    private static string ResolveSourceId(
        string sourceType,
        string? sourceRef,
        IReadOnlyDictionary<string, TransitSource> sources,
        IReadOnlyDictionary<string, string> sourceIdsByType)
    {
        if (sourceRef is not null)
        {
            return sourceRef.Split(':', 2)[0];
        }

        return sourceIdsByType.TryGetValue(sourceType, out var sourceId)
            ? sourceId
            : throw new InvalidOperationException($"No source metadata row exists for source type '{sourceType}'.");
    }
}
