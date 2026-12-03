using System.Text.RegularExpressions;

namespace TransitSync.Application.TransitData;

public static class TransitDataValidation
{
    private static readonly HashSet<string> AllowedSources = ["official", "open_data", "osm"];
    private static readonly HashSet<string> AllowedTypes =
    ["metro", "train", "monorail", "electric_train", "brt", "tram", "bus", "microbus", "ferry"];
    private static readonly HashSet<string> AllowedDays = ["mon", "tue", "wed", "thu", "fri", "sat", "sun"];

    public static IReadOnlyList<string> Validate(TransitDataDocument document)
    {
        ArgumentNullException.ThrowIfNull(document);
        var errors = new List<string>();

        AddDuplicateErrors(document.Stations.Select(x => x.Id), "station", errors);
        AddDuplicateErrors(document.Lines.Select(x => x.Id), "line", errors);
        AddDuplicateErrors(document.Routes.Select(x => x.Id), "route", errors);
        AddDuplicateErrors(document.Meta.Sources.Select(x => x.Id), "source", errors);

        if (document.Meta.Counts.Stations != document.Stations.Count ||
            document.Meta.Counts.Lines != document.Lines.Count ||
            document.Meta.Counts.Routes != document.Routes.Count ||
            document.Meta.Counts.Stations < 0 || document.Meta.Counts.Lines < 0 || document.Meta.Counts.Routes < 0)
        {
            errors.Add("meta.counts must match the station, line, and route arrays.");
        }

        var stationIds = document.Stations.Select(x => x.Id).ToHashSet(StringComparer.Ordinal);
        var lineIds = document.Lines.Select(x => x.Id).ToHashSet(StringComparer.Ordinal);
        var sourceIds = document.Meta.Sources.Select(x => x.Id).ToHashSet(StringComparer.Ordinal);
        var sourceById = document.Meta.Sources.ToDictionary(x => x.Id, StringComparer.Ordinal);

        foreach (var source in document.Meta.Sources)
        {
            if (!AllowedSources.Contains(source.Type))
            {
                errors.Add($"Source '{source.Id}' uses unsupported type '{source.Type}'.");
            }
        }

        foreach (var station in document.Stations)
        {
            if (!Regex.IsMatch(station.Id, "^[a-z0-9][a-z0-9_.-]*$", RegexOptions.CultureInvariant))
            {
                errors.Add($"Station '{station.Id}' has an invalid canonical StationId.");
            }

            if (!HasUsableName(station.NameAr, station.NameEn))
            {
                errors.Add($"Station '{station.Id}' must have an Arabic or English name.");
            }

            if (station.Country != "EG")
            {
                errors.Add($"Station '{station.Id}' is outside the supported EG country scope.");
            }

            if (!IsValidCoordinate(station.Latitude, -90, 90) || !IsValidCoordinate(station.Longitude, -180, 180))
            {
                errors.Add($"Station '{station.Id}' has invalid WGS84 coordinates.");
            }

            if (station.Types.Count == 0 || station.Types.Any(type => !AllowedTypes.Contains(type)))
            {
                errors.Add($"Station '{station.Id}' has no transport type or an unsupported type.");
            }

            ValidateSource(station.Source, station.SourceRef, sourceIds, sourceById, $"station '{station.Id}'", errors);
        }

        foreach (var line in document.Lines)
        {
            if (!HasUsableName(line.NameAr, line.NameEn))
            {
                errors.Add($"Line '{line.Id}' must have an Arabic or English name.");
            }

            if (!AllowedTypes.Contains(line.TransportType))
            {
                errors.Add($"Line '{line.Id}' has unsupported transport type '{line.TransportType}'.");
            }

            if (line.StationIds.Count < 2 || line.StationIds.Any(id => !stationIds.Contains(id)))
            {
                errors.Add($"Line '{line.Id}' must reference at least two existing stations.");
            }

            if (line.Shape is not null && line.Shape.Any(point => point.Length != 2 ||
                    !IsValidCoordinate(point[0], -90, 90) || !IsValidCoordinate(point[1], -180, 180)))
            {
                errors.Add($"Line '{line.Id}' contains an invalid shape coordinate.");
            }

            ValidateSource(line.Source, line.SourceRef, sourceIds, sourceById, $"line '{line.Id}'", errors);
        }

        foreach (var route in document.Routes)
        {
            if (!stationIds.Contains(route.FromStationId) || !stationIds.Contains(route.ToStationId))
            {
                errors.Add($"Route '{route.Id}' references a missing station.");
            }

            if (route.LineId is not null && !lineIds.Contains(route.LineId))
            {
                errors.Add($"Route '{route.Id}' references a missing line.");
            }

            if (!AllowedTypes.Contains(route.TransportType) || !IsValidGtfsTime(route.Departure) || !IsValidGtfsTime(route.Arrival))
            {
                errors.Add($"Route '{route.Id}' has an invalid transport type or service time.");
            }

            if (route.HeadwayMinutes is <= 0 || route.ServiceDays?.Any(day => !AllowedDays.Contains(day)) == true)
            {
                errors.Add($"Route '{route.Id}' has invalid headway or service days.");
            }

            ValidateSource(route.Source, route.SourceRef, sourceIds, sourceById, $"route '{route.Id}'", errors);
        }

        return errors;
    }

    private static void AddDuplicateErrors(IEnumerable<string> ids, string kind, ICollection<string> errors)
    {
        foreach (var duplicate in ids.GroupBy(x => x, StringComparer.Ordinal).Where(group => group.Count() > 1))
        {
            errors.Add($"Duplicate {kind} id '{duplicate.Key}'.");
        }
    }

    private static void ValidateSource(
        string source,
        string? sourceRef,
        ISet<string> sourceIds,
        IReadOnlyDictionary<string, TransitSourceRecord> sourceById,
        string record,
        ICollection<string> errors)
    {
        if (!AllowedSources.Contains(source))
        {
            errors.Add($"The {record} uses unsupported source '{source}'.");
        }

        if (sourceRef is not null)
        {
            var sourceId = sourceRef.Split(':', 2)[0];
            if (!sourceIds.Contains(sourceId))
            {
                errors.Add($"The {record} references unknown source id '{sourceId}'.");
            }
            else if (!string.Equals(sourceById[sourceId].Type, source, StringComparison.Ordinal))
            {
                errors.Add($"The {record} source type does not match source metadata '{sourceId}'.");
            }
        }
        else if (!sourceById.Values.Any(value => string.Equals(value.Type, source, StringComparison.Ordinal)))
        {
            errors.Add($"No source metadata exists for source type '{source}'.");
        }
    }

    private static bool HasUsableName(string nameAr, string nameEn) =>
        !string.IsNullOrWhiteSpace(nameAr) || !string.IsNullOrWhiteSpace(nameEn);

    private static bool IsValidCoordinate(double value, double min, double max) =>
        double.IsFinite(value) && value >= min && value <= max;

    private static bool IsValidGtfsTime(string value) =>
        Regex.IsMatch(value, "^(?:[0-3]?\\d|4[0-7]):[0-5]\\d$", RegexOptions.CultureInvariant);
}
