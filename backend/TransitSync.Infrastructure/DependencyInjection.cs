using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Identity;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using TransitSync.Application.Auth;
using TransitSync.Application.Identity;
using TransitSync.Application.TransitData;
using TransitSync.Application.Feedback;
using TransitSync.Infrastructure.Persistence;
using TransitSync.Infrastructure.TransitData;
using TransitSync.Infrastructure.Feedback;
using TransitSync.Infrastructure.Identity;
using TransitSync.Infrastructure.Auth;

namespace TransitSync.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddTransitSyncInfrastructure(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString("TransitSync");
        if (string.IsNullOrWhiteSpace(connectionString))
        {
            throw new InvalidOperationException(
                "ConnectionStrings:TransitSync is required. Set the ConnectionStrings__TransitSync environment variable.");
        }

        SqlConnectionStringBuilder sqlConnectionString;
        try
        {
            sqlConnectionString = new SqlConnectionStringBuilder(connectionString);
        }
        catch (ArgumentException)
        {
            throw new InvalidOperationException(
                "ConnectionStrings:TransitSync is malformed. Use a SQL Server connection string made of semicolon-separated key=value pairs.");
        }

        if (string.IsNullOrWhiteSpace(sqlConnectionString.DataSource) ||
            string.IsNullOrWhiteSpace(sqlConnectionString.InitialCatalog))
        {
            throw new InvalidOperationException(
                "ConnectionStrings:TransitSync must include both a SQL Server name and a database name.");
        }

        services.AddDbContext<TransitSyncDbContext>(options =>
            options.UseSqlServer(connectionString, sql =>
                sql.MigrationsAssembly(typeof(TransitSyncDbContext).Assembly.GetName().Name)));
        services.AddTransitSyncIdentity();
        services.AddScoped<IUserLoginStore, IdentityUserLoginStore>();
        services.AddScoped<IAdminAccountStore, IdentityAdminAccountStore>();
        services.AddSingleton<IAccessTokenIssuer, JwtAccessTokenIssuer>();
        services.AddScoped<ITransitDataService, TransitDatasetService>();
        services.AddScoped<ITripFeedbackService, TripFeedbackService>();
        return services;
    }

    public static IServiceCollection AddTransitSyncIdentity(this IServiceCollection services)
    {
        services.AddIdentityCore<TransitSyncUser>(options =>
            {
                options.Password.RequiredLength = 12;
                options.Password.RequiredUniqueChars = 3;
                options.Password.RequireDigit = true;
                options.Password.RequireLowercase = true;
                options.Password.RequireUppercase = true;
                options.Password.RequireNonAlphanumeric = false;
                options.Lockout.AllowedForNewUsers = true;
                options.Lockout.MaxFailedAccessAttempts = 5;
                options.Lockout.DefaultLockoutTimeSpan = TimeSpan.FromMinutes(15);
                options.User.RequireUniqueEmail = true;
            })
            .AddRoles<IdentityRole>()
            .AddEntityFrameworkStores<TransitSyncDbContext>();
        return services;
    }
}
