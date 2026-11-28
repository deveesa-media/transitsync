using TransitSync.Application.TransitData;

namespace TransitSync.Tests;

public sealed class TransitDataValidationTests
{
    [Fact]
    public void Count_mismatch_is_reported_before_import()
    {
        var original = TransitDataJson.Deserialize(File.ReadAllText(
            Path.Combine(AppContext.BaseDirectory, "data", "transit_data.json")));
        var invalid = new TransitDataDocument
        {
            Meta = new TransitDataMeta
            {
                SchemaVersion = original.Meta.SchemaVersion,
                DatasetId = original.Meta.DatasetId,
                GeneratedAt = original.Meta.GeneratedAt,
                Generator = original.Meta.Generator,
                Sources = original.Meta.Sources,
                Counts = new TransitDataCounts
                {
                    Stations = original.Meta.Counts.Stations - 1,
                    Lines = original.Meta.Counts.Lines,
                    Routes = original.Meta.Counts.Routes
                }
            },
            Stations = original.Stations,
            Lines = original.Lines,
            Routes = original.Routes
        };

        Assert.Contains(TransitDataValidation.Validate(invalid), error => error.Contains("meta.counts", StringComparison.Ordinal));
    }
}
