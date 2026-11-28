using Microsoft.AspNetCore.Mvc;
using TransitSync.Application.Journeys;

namespace TransitSync.Api.Controllers;

[ApiController]
[Route("api/v1/trips")]
public sealed class TripsController(ITripQueryService tripQueryService) : ControllerBase
{
    [HttpGet("search")]
    [Produces("application/json")]
    public async Task<IActionResult> Search(
        [FromQuery(Name = "from")] string from,
        [FromQuery(Name = "to")] string to,
        [FromQuery(Name = "time")] string? time,
        [FromQuery(Name = "date")] string? date,
        [FromQuery(Name = "modes")] string? modes,
        CancellationToken cancellationToken)
    {
        var outcome = await tripQueryService.SearchAsync(new TripSearchQuery
        {
            FromStationId = from,
            ToStationId = to,
            Time = time,
            Date = date,
            Modes = modes
        }, cancellationToken);

        return outcome.Error switch
        {
            TripQueryError.None => Ok(outcome.Response),
            TripQueryError.SameStation => BadRequest(Error("same_station", "Origin and destination must be different stations.")),
            TripQueryError.InvalidTime => BadRequest(Error("invalid_time", "time must use the HH:mm 24-hour format.")),
            TripQueryError.InvalidDate => BadRequest(Error("invalid_date", "date must use the YYYY-MM-DD format.")),
            TripQueryError.InvalidModes => BadRequest(Error("invalid_modes", "modes must contain supported transport mode names.")),
            TripQueryError.StationNotFound => NotFound(Error("station_not_found", "The origin or destination station does not exist.")),
            _ => StatusCode(StatusCodes.Status500InternalServerError, Error("trip_search_failed", "The trip search could not be completed."))
        };
    }

    [HttpGet("{tripId}")]
    [Produces("application/json")]
    public async Task<IActionResult> GetTrip(string tripId, CancellationToken cancellationToken)
    {
        var outcome = await tripQueryService.GetTripAsync(tripId, cancellationToken);
        return outcome.Error == TripQueryError.None
            ? Ok(outcome.Trip)
            : NotFound(Error("trip_not_found", "The requested trip does not exist."));
    }

    private static object Error(string code, string message) => new { error = new { code, message } };
}
