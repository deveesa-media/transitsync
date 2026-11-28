namespace TransitSync.Domain.Demand;

public sealed class DemandObservation
{
    public long Id { get; set; }
    public required string LineId { get; set; }
    public string? StationId { get; set; }
    public DateTimeOffset ObservedAt { get; set; }
    public int IntervalMinutes { get; set; }
    public int Count { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}

public sealed class ForecastRun
{
    public required string Id { get; set; }
    public required string ModelName { get; set; }
    public required string ModelVersion { get; set; }
    public DateTimeOffset TrainingCutoff { get; set; }
    public DateTimeOffset GeneratedAt { get; set; }
    public double? MeanAbsoluteError { get; set; }
    public double? RootMeanSquaredError { get; set; }
    public double? WeightedAbsolutePercentageError { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}

public sealed class DemandPrediction
{
    public long Id { get; set; }
    public required string ForecastRunId { get; set; }
    public required string LineId { get; set; }
    public DateTimeOffset TargetStart { get; set; }
    public int IntervalMinutes { get; set; } = 60;
    public int PredictedCount { get; set; }
    public required string CrowdLabel { get; set; }
    public double? Confidence { get; set; }
    public required string SourceId { get; set; }
    public bool IsEstimated { get; set; }
    public bool IsSynthetic { get; set; }
}
