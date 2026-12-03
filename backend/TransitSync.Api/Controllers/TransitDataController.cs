using Microsoft.AspNetCore.Mvc;
using TransitSync.Application.TransitData;

namespace TransitSync.Api.Controllers;

[ApiController]
public sealed class TransitDataController(ITransitCatalogQueryService transitCatalogQueryService) : ControllerBase
{
    [HttpGet("/api/v1/transit-data")]
    [Produces("application/json")]
    public async Task<IActionResult> GetDataset(CancellationToken cancellationToken)
    {
        var outcome = await transitCatalogQueryService.GetDatasetAsync(cancellationToken);
        if (!outcome.IsAvailable)
        {
            return StatusCode(StatusCodes.Status503ServiceUnavailable, new
            {
                error = new { code = "transit_data_unavailable", message = "The transit dataset has not been imported." }
            });
        }

        return Ok(outcome.Document);
    }

    [HttpGet("/api/stations")]
    [HttpGet("/api/v1/stations")]
    [Produces("application/json")]
    public async Task<IActionResult> GetStations(CancellationToken cancellationToken) =>
        Ok(await transitCatalogQueryService.GetStationsAsync(cancellationToken));
}
