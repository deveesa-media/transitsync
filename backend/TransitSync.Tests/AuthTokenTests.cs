using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.IdentityModel.Tokens;
using TransitSync.Infrastructure.Auth;
using TransitSync.Infrastructure.Identity;

namespace TransitSync.Tests;

public sealed class AuthTokenTests
{
    [Fact]
    public void Issued_token_contains_user_and_role_claims_and_validates_with_configured_key()
    {
        var settings = new JwtSettings
        {
            Issuer = "transitsync-test",
            Audience = "transitsync-test-clients",
            SigningKey = "test-only-signing-key-with-at-least-32-bytes",
            LifetimeMinutes = 30
        };
        var issued = new JwtAccessTokenIssuer(settings).Create("user-123", "admin@example.test", [TransitSyncRoles.Admin]);
        var validation = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = settings.Issuer,
            ValidateAudience = true,
            ValidAudience = settings.Audience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(settings.SigningKey)),
            ValidateLifetime = true,
            ClockSkew = TimeSpan.FromSeconds(30),
            RoleClaimType = ClaimTypes.Role
        };

        var handler = new JwtSecurityTokenHandler { MapInboundClaims = false };
        var principal = handler.ValidateToken(issued.Value, validation, out _);

        Assert.Equal("user-123", principal.FindFirstValue(JwtRegisteredClaimNames.Sub));
        Assert.Equal("admin@example.test", principal.FindFirstValue(JwtRegisteredClaimNames.Email));
        Assert.True(principal.IsInRole(TransitSyncRoles.Admin));
        Assert.True(issued.ExpiresAtUtc > DateTimeOffset.UtcNow);
    }
}
