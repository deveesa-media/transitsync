using System.IdentityModel.Tokens.Jwt;
using System.Security.Cryptography;
using System.Security.Claims;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Mvc;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi;
using TransitSync.Application.Auth;
using TransitSync.Application.Feedback;
using TransitSync.Application.Identity;
using TransitSync.Application.Journeys;
using TransitSync.Application.TransitData;
using TransitSync.Api.Infrastructure;
using TransitSync.Infrastructure;
using TransitSync.Infrastructure.Auth;
using TransitSync.Api.Swagger;

var builder = WebApplication.CreateBuilder(args);
var allowedOrigins = builder.Configuration.GetSection("Cors:AllowedOrigins").Get<string[]>() ?? [];

builder.Services.AddControllers()
    .AddJsonOptions(options =>
    {
        options.JsonSerializerOptions.DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull;
    });
builder.Services.Configure<ApiBehaviorOptions>(options =>
{
    options.InvalidModelStateResponseFactory = _ => new BadRequestObjectResult(new
    {
        error = new { code = "validation_error", message = "The request is invalid." }
    });
});
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
    options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Name = "Authorization",
        In = ParameterLocation.Header,
        Type = SecuritySchemeType.Http,
        Scheme = JwtBearerDefaults.AuthenticationScheme,
        BearerFormat = "JWT",
        Description = "Paste the access_token from /api/v1/auth/login without the 'Bearer ' prefix."
    });
    options.OperationFilter<AuthorizeOperationFilter>();
});
var jwtSettings = JwtSettings.FromConfiguration(builder.Configuration, builder.Environment.IsDevelopment());
builder.Services.AddSingleton(jwtSettings);
builder.Services.AddTransitSyncInfrastructure(builder.Configuration);
builder.Services.AddScoped<IJourneySearchService, NoScheduleJourneySearchService>();
builder.Services.AddScoped<IAuthenticationService, AuthenticationService>();
builder.Services.AddScoped<ITripQueryService, TripQueryService>();
builder.Services.AddScoped<ITripFeedbackApplicationService, TripFeedbackApplicationService>();
builder.Services.AddScoped<IAdminBootstrapService, AdminBootstrapService>();
builder.Services.AddScoped<ITransitCatalogQueryService, TransitCatalogQueryService>();
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.MapInboundClaims = false;
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = jwtSettings.Issuer,
            ValidateAudience = true,
            ValidAudience = jwtSettings.Audience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSettings.SigningKey)),
            ValidateLifetime = true,
            ClockSkew = TimeSpan.FromSeconds(30),
            RoleClaimType = ClaimTypes.Role,
            NameClaimType = JwtRegisteredClaimNames.Email
        };
        options.Events = new JwtBearerEvents
        {
            OnChallenge = async context =>
            {
                context.HandleResponse();
                context.Response.StatusCode = StatusCodes.Status401Unauthorized;
                await context.Response.WriteAsJsonAsync(new
                {
                    error = new { code = "unauthorized", message = "A valid bearer token is required." }
                });
            },
            OnForbidden = async context =>
            {
                context.Response.StatusCode = StatusCodes.Status403Forbidden;
                await context.Response.WriteAsJsonAsync(new
                {
                    error = new { code = "forbidden", message = "The account does not have permission for this operation." }
                });
            }
        };
    });
builder.Services.AddAuthorization();
builder.Services.AddCors(options => options.AddPolicy("TransitSyncClients", policy =>
{
    if (allowedOrigins.Length == 0)
    {
        policy.SetIsOriginAllowed(_ => false);
        return;
    }

    policy.WithOrigins(allowedOrigins)
        .AllowAnyHeader()
        .AllowAnyMethod();
}));
builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    options.OnRejected = async (context, cancellationToken) =>
    {
        context.HttpContext.Response.ContentType = "application/json; charset=utf-8";
        await context.HttpContext.Response.WriteAsJsonAsync(new
        {
            error = new { code = "rate_limited", message = "Too many requests. Try again shortly." }
        }, cancellationToken);
    };
    options.AddPolicy("auth-login", context => RateLimitPartition.GetFixedWindowLimiter(
        context.Connection.RemoteIpAddress?.ToString() ?? "unknown-client",
        _ => new FixedWindowRateLimiterOptions
        {
            PermitLimit = 10,
            Window = TimeSpan.FromMinutes(1),
            QueueLimit = 0,
            AutoReplenishment = true
        }));
    options.AddPolicy("feedback", context => RateLimitPartition.GetFixedWindowLimiter(
        FeedbackPartitionKey(context),
        _ => new FixedWindowRateLimiterOptions
        {
            PermitLimit = 20,
            Window = TimeSpan.FromHours(1),
            QueueLimit = 0,
            AutoReplenishment = true
        }));
});

var app = builder.Build();
if (app.Environment.IsDevelopment())
{
    var bootstrapEmail = builder.Configuration["BootstrapAdmin:Email"];
    var bootstrapPassword = builder.Configuration["BootstrapAdmin:Password"];
    if (!string.IsNullOrWhiteSpace(bootstrapEmail) && !string.IsNullOrWhiteSpace(bootstrapPassword))
    {
        await using var scope = app.Services.CreateAsyncScope();
        var result = await scope.ServiceProvider.GetRequiredService<IAdminBootstrapService>()
            .EnsureAdminAsync(bootstrapEmail, bootstrapPassword);
        if (result.Succeeded)
        {
            app.Logger.LogInformation("Development bootstrap admin is ready for {Email}.", bootstrapEmail);
        }
        else
        {
            app.Logger.LogWarning("Development bootstrap admin was not created: {Errors}", string.Join("; ", result.Errors));
        }
    }
    else if (!string.IsNullOrWhiteSpace(bootstrapEmail) || !string.IsNullOrWhiteSpace(bootstrapPassword))
    {
        app.Logger.LogWarning("Set both BootstrapAdmin:Email and BootstrapAdmin:Password in User Secrets to create the development admin account.");
    }
}

app.UseMiddleware<ApiExceptionMiddleware>();
app.UseCors("TransitSyncClients");
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.MapControllers();
app.Run();

static string FeedbackPartitionKey(HttpContext context)
{
    var deviceId = context.Request.Headers["X-Device-Id"].ToString();
    if (!string.IsNullOrWhiteSpace(deviceId))
    {
        var digest = SHA256.HashData(Encoding.UTF8.GetBytes(deviceId));
        return Convert.ToHexString(digest);
    }

    return context.Connection.RemoteIpAddress?.ToString() ?? "unknown-client";
}

public partial class Program { }
