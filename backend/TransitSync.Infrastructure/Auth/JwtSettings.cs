using System.Security.Cryptography;
using System.Text;
using Microsoft.Extensions.Configuration;

namespace TransitSync.Infrastructure.Auth;

public sealed class JwtSettings
{
    public required string Issuer { get; init; }
    public required string Audience { get; init; }
    public required string SigningKey { get; init; }
    public int LifetimeMinutes { get; init; } = 30;

    public static JwtSettings FromConfiguration(IConfiguration configuration, bool isDevelopment)
    {
        var signingKey = configuration["Authentication:Jwt:SigningKey"];
        if (string.IsNullOrWhiteSpace(signingKey))
        {
            if (!isDevelopment)
            {
                throw new InvalidOperationException("Authentication:Jwt:SigningKey must be configured outside Development.");
            }

            signingKey = Convert.ToBase64String(RandomNumberGenerator.GetBytes(64));
        }

        if (Encoding.UTF8.GetByteCount(signingKey) < 32)
        {
            throw new InvalidOperationException("Authentication:Jwt:SigningKey must be at least 32 bytes.");
        }

        var settings = new JwtSettings
        {
            Issuer = configuration["Authentication:Jwt:Issuer"] ?? "transitsync-api",
            Audience = configuration["Authentication:Jwt:Audience"] ?? "transitsync-clients",
            SigningKey = signingKey,
            LifetimeMinutes = int.TryParse(configuration["Authentication:Jwt:LifetimeMinutes"], out var minutes)
                ? minutes
                : 30
        };

        if (settings.LifetimeMinutes is < 5 or > 120)
        {
            throw new InvalidOperationException("Authentication:Jwt:LifetimeMinutes must be between 5 and 120.");
        }

        return settings;
    }
}
