using System.Text.Json.Serialization;

namespace TransitSync.Application.TransitData;

public sealed class TransitDataDocument
{
    [JsonPropertyName("meta")]
    public required TransitDataMeta Meta { get; init; }

    [JsonPropertyName("stations")]
    public required IReadOnlyList<TransitStationRecord> Stations { get; init; }

    [JsonPropertyName("lines")]
    public required IReadOnlyList<TransitLineRecord> Lines { get; init; }

    [JsonPropertyName("routes")]
    public required IReadOnlyList<TransitRouteRecord> Routes { get; init; }
}

public sealed class TransitDataMeta
{
    [JsonPropertyName("schema_version")]
    public required string SchemaVersion { get; init; }

    [JsonPropertyName("dataset_id")]
    public required string DatasetId { get; init; }

    [JsonPropertyName("generated_at")]
    public required string GeneratedAt { get; init; }

    [JsonPropertyName("generator")]
    public string? Generator { get; init; }

    [JsonPropertyName("sources")]
    public required IReadOnlyList<TransitSourceRecord> Sources { get; init; }

    [JsonPropertyName("counts")]
    public required TransitDataCounts Counts { get; init; }
}

public sealed class TransitSourceRecord
{
    [JsonPropertyName("id")]
    public required string Id { get; init; }

    [JsonPropertyName("name")]
    public required string Name { get; init; }

    [JsonPropertyName("publisher")]
    public required string Publisher { get; init; }

    [JsonPropertyName("url")]
    public required string Url { get; init; }

    [JsonPropertyName("license")]
    public required string License { get; init; }

    [JsonPropertyName("type")]
    public required string Type { get; init; }

    [JsonPropertyName("retrieved_at")]
    public required string RetrievedAt { get; init; }

    [JsonPropertyName("notes")]
    public string? Notes { get; init; }
}

public sealed class TransitDataCounts
{
    [JsonPropertyName("stations")]
    public int Stations { get; init; }

    [JsonPropertyName("lines")]
    public int Lines { get; init; }

    [JsonPropertyName("routes")]
    public int Routes { get; init; }
}

public sealed class TransitStationRecord
{
    [JsonPropertyName("id")]
    public required string Id { get; init; }

    [JsonPropertyName("name_ar")]
    public required string NameAr { get; init; }

    [JsonPropertyName("name_en")]
    public required string NameEn { get; init; }

    [JsonPropertyName("city")]
    public required string City { get; init; }

    [JsonPropertyName("country")]
    public required string Country { get; init; }

    [JsonPropertyName("lat")]
    public double Latitude { get; init; }

    [JsonPropertyName("lng")]
    public double Longitude { get; init; }

    [JsonPropertyName("types")]
    public required IReadOnlyList<string> Types { get; init; }

    [JsonPropertyName("source")]
    public required string Source { get; init; }

    [JsonPropertyName("source_ref")]
    public string? SourceRef { get; init; }

    [JsonPropertyName("lit")]
    public bool? IsLit { get; init; }
}

public sealed class TransitLineRecord
{
    [JsonPropertyName("id")]
    public required string Id { get; init; }

    [JsonPropertyName("code")]
    public string? Code { get; init; }

    [JsonPropertyName("name_ar")]
    public required string NameAr { get; init; }

    [JsonPropertyName("name_en")]
    public required string NameEn { get; init; }

    [JsonPropertyName("transport_type")]
    public required string TransportType { get; init; }

    [JsonPropertyName("company")]
    public required string Company { get; init; }

    [JsonPropertyName("city")]
    public required string City { get; init; }

    [JsonPropertyName("country")]
    public required string Country { get; init; }

    [JsonPropertyName("station_ids")]
    public required IReadOnlyList<string> StationIds { get; init; }

    [JsonPropertyName("shape")]
    public IReadOnlyList<double[]>? Shape { get; init; }

    [JsonPropertyName("source")]
    public required string Source { get; init; }

    [JsonPropertyName("source_ref")]
    public string? SourceRef { get; init; }

    [JsonPropertyName("notes")]
    public string? Notes { get; init; }
}

public sealed class TransitRouteRecord
{
    [JsonPropertyName("id")]
    public required string Id { get; init; }

    [JsonPropertyName("line_id")]
    public string? LineId { get; init; }

    [JsonPropertyName("from_station_id")]
    public required string FromStationId { get; init; }

    [JsonPropertyName("to_station_id")]
    public required string ToStationId { get; init; }

    [JsonPropertyName("transport_type")]
    public required string TransportType { get; init; }

    [JsonPropertyName("company")]
    public required string Company { get; init; }

    [JsonPropertyName("departure")]
    public required string Departure { get; init; }

    [JsonPropertyName("arrival")]
    public required string Arrival { get; init; }

    [JsonPropertyName("headway_min")]
    public int? HeadwayMinutes { get; init; }

    [JsonPropertyName("service_days")]
    public IReadOnlyList<string>? ServiceDays { get; init; }

    [JsonPropertyName("source")]
    public required string Source { get; init; }

    [JsonPropertyName("source_ref")]
    public string? SourceRef { get; init; }
}
