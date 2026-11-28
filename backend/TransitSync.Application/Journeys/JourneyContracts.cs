using System.Text.Json.Serialization;

namespace TransitSync.Application.Journeys;

public sealed class TripSearchRequest
{
    public required string FromStationId { get; init; }
    public required string ToStationId { get; init; }
    public string? Time { get; init; }
    public string? Date { get; init; }
    public IReadOnlyList<string>? Modes { get; init; }
}

public sealed class TripSearchResponse
{
    [JsonPropertyName("trips")]
    public IReadOnlyList<TripResponse> Trips { get; init; } = [];
}

public sealed class TripResponse
{
    [JsonPropertyName("id")]
    public required string Id { get; init; }

    [JsonPropertyName("departure")]
    public required string Departure { get; init; }

    [JsonPropertyName("totalMinutes")]
    public int TotalMinutes { get; init; }

    [JsonPropertyName("waitMinutes")]
    public int WaitMinutes { get; init; }

    [JsonPropertyName("transfers")]
    public int Transfers { get; init; }

    [JsonPropertyName("crowdLevel")]
    public required string CrowdLevel { get; init; }

    [JsonPropertyName("crowdSource")]
    public required string CrowdSource { get; init; }

    [JsonPropertyName("crowdConfidence")]
    public double? CrowdConfidence { get; init; }

    [JsonPropertyName("isLive")]
    public bool IsLive { get; init; }

    [JsonPropertyName("isEstimated")]
    public bool IsEstimated { get; init; }

    [JsonPropertyName("is_synthetic")]
    public bool IsSynthetic { get; init; }

    [JsonPropertyName("source_id")]
    public required string SourceId { get; init; }

    [JsonPropertyName("source")]
    public required string Source { get; init; }

    [JsonPropertyName("legs")]
    public required IReadOnlyList<TripLegResponse> Legs { get; init; }
}

public sealed class TripLegResponse
{
    [JsonPropertyName("mode")]
    public required string Mode { get; init; }

    [JsonPropertyName("line")]
    public required string Line { get; init; }

    [JsonPropertyName("from")]
    public required LocalizedTripStation From { get; init; }

    [JsonPropertyName("to")]
    public required LocalizedTripStation To { get; init; }

    [JsonPropertyName("minutes")]
    public int Minutes { get; init; }

    [JsonPropertyName("source_id")]
    public required string SourceId { get; init; }

    [JsonPropertyName("is_estimated")]
    public bool IsEstimated { get; init; }

    [JsonPropertyName("is_synthetic")]
    public bool IsSynthetic { get; init; }

    [JsonPropertyName("geometry")]
    public IReadOnlyList<double[]>? Geometry { get; init; }
}

public sealed class LocalizedTripStation
{
    [JsonPropertyName("en")]
    public required string En { get; init; }

    [JsonPropertyName("ar")]
    public required string Ar { get; init; }
}

public interface IJourneySearchService
{
    Task<TripSearchResponse> SearchAsync(TripSearchRequest request, CancellationToken cancellationToken = default);

    Task<TripResponse?> GetTripAsync(string tripId, CancellationToken cancellationToken = default);
}

public sealed class NoScheduleJourneySearchService : IJourneySearchService
{
    public Task<TripSearchResponse> SearchAsync(TripSearchRequest request, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(request);
        return Task.FromResult(new TripSearchResponse());
    }

    public Task<TripResponse?> GetTripAsync(string tripId, CancellationToken cancellationToken = default)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(tripId);
        return Task.FromResult<TripResponse?>(null);
    }
}
