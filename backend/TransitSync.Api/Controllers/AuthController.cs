using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using TransitSync.Application.Auth;

namespace TransitSync.Api.Controllers;

[ApiController]
[Route("api/v1/auth")]
public sealed class AuthController(IAuthenticationService authenticationService) : ControllerBase
{
    [HttpPost("login")]
    [EnableRateLimiting("auth-login")]
    [Produces("application/json")]
    public async Task<IActionResult> Login(LoginRequest request, CancellationToken cancellationToken)
    {
        var outcome = await authenticationService.LoginAsync(request.Email, request.Password, cancellationToken);
        if (!outcome.Succeeded)
        {
            return Unauthorized(InvalidCredentials());
        }

        return Ok(new LoginResponse
        {
            AccessToken = outcome.AccessToken!,
            ExpiresAtUtc = outcome.ExpiresAtUtc!.Value
        });
    }

    [Authorize]
    [HttpGet("me")]
    public IActionResult GetCurrentUser() => Ok(authenticationService.GetCurrentUser(User));

    private static object InvalidCredentials() => new
    {
        error = new { code = "invalid_credentials", message = "Email or password is incorrect." }
    };
}

public sealed class LoginRequest
{
    [Required]
    [EmailAddress]
    [JsonPropertyName("email")]
    public required string Email { get; init; }

    [Required]
    [JsonPropertyName("password")]
    public required string Password { get; init; }
}

public sealed class LoginResponse
{
    [JsonPropertyName("access_token")]
    public required string AccessToken { get; init; }

    [JsonPropertyName("token_type")]
    public string TokenType { get; init; } = "Bearer";

    [JsonPropertyName("expires_at_utc")]
    public DateTimeOffset ExpiresAtUtc { get; init; }
}
