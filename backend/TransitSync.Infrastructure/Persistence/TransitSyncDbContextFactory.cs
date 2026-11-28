using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace TransitSync.Infrastructure.Persistence;

public sealed class TransitSyncDbContextFactory : IDesignTimeDbContextFactory<TransitSyncDbContext>
{
    public TransitSyncDbContext CreateDbContext(string[] args)
    {
        var connectionString = Environment.GetEnvironmentVariable("ConnectionStrings__TransitSync")
            ?? "Server=(localdb)\\mssqllocaldb;Database=TransitSync;Trusted_Connection=True;TrustServerCertificate=True;";
        var options = new DbContextOptionsBuilder<TransitSyncDbContext>()
            .UseSqlServer(connectionString)
            .Options;
        return new TransitSyncDbContext(options);
    }
}
