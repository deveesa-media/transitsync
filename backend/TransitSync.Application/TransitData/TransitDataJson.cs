using System.Text.Json;
using System.Text.Json.Serialization;

namespace TransitSync.Application.TransitData;

public static class TransitDataJson
{
    public static JsonSerializerOptions Options { get; } = new(JsonSerializerDefaults.Web)
    {
        PropertyNameCaseInsensitive = false,
        UnmappedMemberHandling = JsonUnmappedMemberHandling.Disallow,
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
        WriteIndented = false
    };

    public static TransitDataDocument Deserialize(string json)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(json);
        return JsonSerializer.Deserialize<TransitDataDocument>(json, Options)
            ?? throw new JsonException("Transit data document cannot be null.");
    }

    public static string Serialize(TransitDataDocument document) =>
        JsonSerializer.Serialize(document, Options);
}
