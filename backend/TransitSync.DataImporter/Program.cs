using Microsoft.EntityFrameworkCore;
using TransitSync.Application.TransitData;
using TransitSync.Infrastructure.Persistence;
using TransitSync.Infrastructure.TransitData;

if (args.Length != 1 || string.IsNullOrWhiteSpace(args[0]))
{
    Console.Error.WriteLine("Usage: TransitSync.DataImporter <path-to-transit_data.json>");
    return 2;
}

var connectionString = Environment.GetEnvironmentVariable("ConnectionStrings__TransitSync");
if (string.IsNullOrWhiteSpace(connectionString))
{
    Console.Error.WriteLine("Set ConnectionStrings__TransitSync before importing data.");
    return 2;
}

if (!File.Exists(args[0]))
{
    Console.Error.WriteLine($"Transit data file not found: {args[0]}");
    return 2;
}

var sourceJson = await File.ReadAllTextAsync(args[0]);
var document = TransitDataJson.Deserialize(sourceJson);
var options = new DbContextOptionsBuilder<TransitSyncDbContext>()
    .UseSqlServer(connectionString)
    .Options;

await using var dbContext = new TransitSyncDbContext(options);
await dbContext.Database.MigrateAsync();
var importService = new TransitDatasetService(dbContext);
await importService.ImportAsync(document);
Console.WriteLine($"Imported {document.Meta.Counts.Stations} stations, {document.Meta.Counts.Lines} lines, and {document.Meta.Counts.Routes} routes.");
return 0;
