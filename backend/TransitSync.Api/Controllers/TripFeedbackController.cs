using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using TransitSync.Application.Feedback;

namespace TransitSync.Api.Controllers;

[ApiController]
[Route("api/v1/trips/{tripId}/feedback")]
public sealed class TripFeedbackController(ITripFeedbackApplicationService feedbackService) : ControllerBase
{
    [HttpPost]
    [EnableRateLimiting("feedback")]
    [Produces("application/json")]
    public async Task<IActionResult> Submit(
        string tripId,
        TripFeedbackRequest request,
        CancellationToken cancellationToken)
    {
        var result = await feedbackService.SubmitAsync(new SubmitTripFeedbackCommand
        {
            Id = request.Id,
            TripId = tripId,
            FromStationId = request.FromStationId,
            ToStationId = request.ToStationId,
            StationId = request.StationId,
            RegionId = request.RegionId,
            LineId = request.LineId,
            Rating = request.Rating,
            DriverFeedback = request.DriverFeedback,
            Issue = request.Issue,
            Note = request.Note,
            CreatedAt = request.CreatedAt!.Value,
            ConsentVersion = request.ConsentVersion
        }, cancellationToken);

        return result switch
        {
            FeedbackSubmitResult.InvalidTripId => BadRequest(Error("invalid_trip_id", "tripId must be between 1 and 200 characters.")),
            FeedbackSubmitResult.InvalidFeedbackType => BadRequest(Error("invalid_feedback_type", "The driver_feedback or issue value is not supported.")),
            FeedbackSubmitResult.Created => StatusCode(StatusCodes.Status201Created, new { id = request.Id, accepted = true }),
            FeedbackSubmitResult.AlreadySubmitted => Ok(new { id = request.Id, accepted = true }),
            FeedbackSubmitResult.ConflictingDuplicate => Conflict(Error("feedback_id_conflict", "This feedback ID was already used for a different report.")),
            FeedbackSubmitResult.UnknownNetworkReference => NotFound(Error("network_reference_not_found", "A station or line ID does not exist.")),
            _ => StatusCode(StatusCodes.Status500InternalServerError, Error("feedback_failed", "The report could not be saved."))
        };
    }

    private static object Error(string code, string message) => new { error = new { code, message } };
}

public sealed class TripFeedbackRequest
{
    [Required]
    [StringLength(120, MinimumLength = 1)]
    [JsonPropertyName("id")]
    public required string Id { get; init; }

    [Required]
    [JsonPropertyName("from_station_id")]
    public required string FromStationId { get; init; }

    [Required]
    [JsonPropertyName("to_station_id")]
    public required string ToStationId { get; init; }

    [Required]
    [JsonPropertyName("station_id")]
    public required string StationId { get; init; }

    [Required]
    [JsonPropertyName("region_id")]
    public required string RegionId { get; init; }

    [JsonPropertyName("line_id")]
    public string? LineId { get; init; }

    [Range(1, 5)]
    [JsonPropertyName("rating")]
    public int Rating { get; init; }

    [Required]
    [JsonPropertyName("driver_feedback")]
    public required string DriverFeedback { get; init; }

    [Required]
    [JsonPropertyName("issue")]
    public required string Issue { get; init; }

    [StringLength(2000)]
    [JsonPropertyName("note")]
    public string? Note { get; init; }

    [Required]
    [JsonPropertyName("created_at")]
    public DateTimeOffset? CreatedAt { get; init; }

    [Required]
    [StringLength(80, MinimumLength = 1)]
    [JsonPropertyName("consent_version")]
    public required string ConsentVersion { get; init; }
}
