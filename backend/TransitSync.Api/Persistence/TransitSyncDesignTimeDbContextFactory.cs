using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;
using Microsoft.Extensions.Configuration;
using TransitSync.Infrastructure.Persistence;

namespace TransitSync.Api.Persistence;

public sealed class TransitSyncDesignTimeDbContextFactory : IDesignTimeDbContextFactory<TransitSyncDbContext>
{
    public TransitSyncDbContext CreateDbContext(string[] args)
    {
        var apiProjectDirectory = Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "..", "..", ".."));
        var environmentName = Environment.GetEnvironmentVariable("ASPNETCORE_ENVIRONMENT")
            ?? Environment.GetEnvironmentVariable("DOTNET_ENVIRONMENT")
            ?? "Development";
        var configuration = new ConfigurationBuilder()
            .SetBasePath(apiProjectDirectory)
            .AddJsonFile("appsettings.json", optional: true)
            .AddJsonFile($"appsettings.{environmentName}.json", optional: true)
            .AddUserSecrets<TransitSyncDesignTimeDbContextFactory>(optional: true)
            .AddEnvironmentVariables()
            .Build();
        var connectionString = configuration.GetConnectionString("TransitSync");
        if (string.IsNullOrWhiteSpace(connectionString))
        {
            throw new InvalidOperationException(
                "ConnectionStrings:TransitSync must be configured in API User Secrets or an environment variable before running EF migrations.");
        }

        var options = new DbContextOptionsBuilder<TransitSyncDbContext>()
            .UseSqlServer(connectionString, sql =>
                sql.MigrationsAssembly(typeof(TransitSyncDbContext).Assembly.GetName().Name))
            .Options;
        return new TransitSyncDbContext(options);
    }
}
