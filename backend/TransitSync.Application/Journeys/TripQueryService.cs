using System.Globalization;
using TransitSync.Application.TransitData;

namespace TransitSync.Application.Journeys;

public sealed class TripSearchQuery
{
    public required string FromStationId { get; init; }
    public required string ToStationId { get; init; }
    public string? Time { get; init; }
    public string? Date { get; init; }
    public string? Modes { get; init; }
}

public enum TripQueryError
{
    None,
    SameStation,
    InvalidTime,
    InvalidDate,
    InvalidModes,
    StationNotFound,
    TripNotFound
}

public sealed record TripSearchOutcome(TripQueryError Error, TripSearchResponse? Response);

public sealed record TripLookupOutcome(TripQueryError Error, TripResponse? Trip);

public interface ITripQueryService
{
    Task<TripSearchOutcome> SearchAsync(TripSearchQuery query, CancellationToken cancellationToken = default);
    Task<TripLookupOutcome> GetTripAsync(string tripId, CancellationToken cancellationToken = default);
}

public sealed class TripQueryService(
    ITransitDataService transitDataService,
    IJourneySearchService journeySearchService) : ITripQueryService
{
    private static readonly HashSet<string> AllowedModes =
    ["metro", "train", "monorail", "electric_train", "brt", "tram", "bus", "microbus", "ferry", "walk"];

    public async Task<TripSearchOutcome> SearchAsync(
        TripSearchQuery query,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(query);
        if (string.Equals(query.FromStationId, query.ToStationId, StringComparison.Ordinal))
        {
            return new TripSearchOutcome(TripQueryError.SameStation, null);
        }

        if (!string.IsNullOrWhiteSpace(query.Time) &&
            !TimeOnly.TryParseExact(query.Time, "HH:mm", CultureInfo.InvariantCulture, DateTimeStyles.None, out _))
        {
            return new TripSearchOutcome(TripQueryError.InvalidTime, null);
        }

        if (!string.IsNullOrWhiteSpace(query.Date) &&
            !DateOnly.TryParseExact(query.Date, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out _))
        {
            return new TripSearchOutcome(TripQueryError.InvalidDate, null);
        }

        var requestedModes = string.IsNullOrWhiteSpace(query.Modes)
            ? null
            : query.Modes.Split(',', StringSplitOptions.TrimEntries | StringSplitOptions.RemoveEmptyEntries);
        if (requestedModes is { Length: 0 } || requestedModes?.Any(mode => !AllowedModes.Contains(mode)) == true)
        {
            return new TripSearchOutcome(TripQueryError.InvalidModes, null);
        }

        if (!await transitDataService.StationExistsAsync(query.FromStationId, cancellationToken) ||
            !await transitDataService.StationExistsAsync(query.ToStationId, cancellationToken))
        {
            return new TripSearchOutcome(TripQueryError.StationNotFound, null);
        }

        var request = new TripSearchRequest
        {
            FromStationId = query.FromStationId,
            ToStationId = query.ToStationId,
            Time = query.Time,
            Date = query.Date,
            Modes = requestedModes
        };
        return new TripSearchOutcome(
            TripQueryError.None,
            await journeySearchService.SearchAsync(request, cancellationToken));
    }

    public async Task<TripLookupOutcome> GetTripAsync(string tripId, CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(tripId))
        {
            return new TripLookupOutcome(TripQueryError.TripNotFound, null);
        }

        var trip = await journeySearchService.GetTripAsync(tripId, cancellationToken);
        return trip is null
            ? new TripLookupOutcome(TripQueryError.TripNotFound, null)
            : new TripLookupOutcome(TripQueryError.None, trip);
    }
}
