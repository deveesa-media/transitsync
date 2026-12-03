using System.Text.Json;
using System.Text.Json.Nodes;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using TransitSync.Application.TransitData;
using TransitSync.Infrastructure.Persistence;
using TransitSync.Infrastructure.TransitData;

namespace TransitSync.Tests;

public sealed class TransitDataContractTests
{
    [Fact]
    public void Canonical_dataset_parses_and_passes_contract_validation()
    {
        var sourceJson = ReadCanonicalJson();
        var document = TransitDataJson.Deserialize(sourceJson);

        Assert.Empty(TransitDataValidation.Validate(document));
        Assert.Equal(3210, document.Meta.Counts.Stations);
        Assert.Equal(8, document.Meta.Counts.Lines);
        Assert.Empty(document.Routes);
    }

    [Fact]
    public void Dataset_serializer_keeps_the_four_root_keys_and_omits_optional_null_fields()
    {
        var document = TransitDataJson.Deserialize(ReadCanonicalJson());
        using var json = JsonDocument.Parse(TransitDataJson.Serialize(document));
        var keys = json.RootElement.EnumerateObject().Select(property => property.Name).Order().ToArray();

        Assert.Equal(new[] { "lines", "meta", "routes", "stations" }, keys);
        Assert.False(json.RootElement.GetProperty("stations")[0].TryGetProperty("source_ref", out var sourceRef) && sourceRef.ValueKind == JsonValueKind.Null);
    }

    [Fact]
    public void Strict_deserializer_rejects_unknown_contract_fields()
    {
        const string json = """
            {"meta":{"schema_version":"1.0.0","dataset_id":"x","generated_at":"2026-01-01T00:00:00Z","sources":[],"counts":{"stations":0,"lines":0,"routes":0}},"stations":[],"lines":[],"routes":[],"unexpected":true}
            """;

        Assert.Throws<JsonException>(() => TransitDataJson.Deserialize(json));
    }

    [Fact]
    public async Task Sql_import_and_read_preserve_the_contract_data()
    {
        var sourceJson = ReadCanonicalJson();
        var document = TransitDataJson.Deserialize(sourceJson);
        await using var connection = new SqliteConnection("Data Source=:memory:");
        await connection.OpenAsync();
        var options = new DbContextOptionsBuilder<TransitSyncDbContext>().UseSqlite(connection).Options;
        await using var dbContext = new TransitSyncDbContext(options);
        await dbContext.Database.EnsureCreatedAsync();

        var service = new TransitDatasetService(dbContext);
        await service.ImportAsync(document);
        var result = await service.GetDatasetAsync();

        Assert.NotNull(result);
        var expectedNode = JsonNode.Parse(sourceJson);
        var actualNode = JsonNode.Parse(TransitDataJson.Serialize(result));
        Assert.True(JsonNode.DeepEquals(expectedNode, actualNode), FindFirstDifference(expectedNode, actualNode, "$"));
    }

    private static string ReadCanonicalJson() =>
        File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "data", "transit_data.json"));

    private static string FindFirstDifference(JsonNode? expected, JsonNode? actual, string path)
    {
        if (expected is JsonObject expectedObject && actual is JsonObject actualObject)
        {
            foreach (var key in expectedObject.Select(property => property.Key).Union(actualObject.Select(property => property.Key)))
            {
                if (!expectedObject.ContainsKey(key) || !actualObject.ContainsKey(key))
                {
                    return $"Difference at {path}.{key}: property is missing.";
                }

                var difference = FindFirstDifference(expectedObject[key], actualObject[key], $"{path}.{key}");
                if (!string.IsNullOrEmpty(difference))
                {
                    return difference;
                }
            }

            return string.Empty;
        }

        if (expected is JsonArray expectedArray && actual is JsonArray actualArray)
        {
            if (expectedArray.Count != actualArray.Count)
            {
                return $"Difference at {path}: array length {expectedArray.Count} != {actualArray.Count}.";
            }

            for (var index = 0; index < expectedArray.Count; index++)
            {
                var difference = FindFirstDifference(expectedArray[index], actualArray[index], $"{path}[{index}]");
                if (!string.IsNullOrEmpty(difference))
                {
                    return difference;
                }
            }

            return string.Empty;
        }

        return JsonNode.DeepEquals(expected, actual)
            ? string.Empty
            : $"Difference at {path}: expected {expected?.ToJsonString() ?? "null"}, actual {actual?.ToJsonString() ?? "null"}.";
    }
}
