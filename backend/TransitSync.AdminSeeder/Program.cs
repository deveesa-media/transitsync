using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using TransitSync.Application.Identity;
using TransitSync.Infrastructure;
using TransitSync.Infrastructure.Identity;
using TransitSync.Infrastructure.Persistence;

var connectionString = Environment.GetEnvironmentVariable("ConnectionStrings__TransitSync");
var email = Environment.GetEnvironmentVariable("TRANSITSYNC_BOOTSTRAP_ADMIN_EMAIL")?.Trim();
var password = Environment.GetEnvironmentVariable("TRANSITSYNC_BOOTSTRAP_ADMIN_PASSWORD");

if (string.IsNullOrWhiteSpace(connectionString) || string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(password))
{
    Console.Error.WriteLine("Set ConnectionStrings__TransitSync, TRANSITSYNC_BOOTSTRAP_ADMIN_EMAIL, and TRANSITSYNC_BOOTSTRAP_ADMIN_PASSWORD.");
    return 2;
}

var serviceCollection = new ServiceCollection();
serviceCollection.AddLogging();
serviceCollection.AddDbContext<TransitSyncDbContext>(options => options.UseSqlServer(connectionString));
serviceCollection.AddTransitSyncIdentity();
serviceCollection.AddScoped<IAdminAccountStore, IdentityAdminAccountStore>();
serviceCollection.AddScoped<IAdminBootstrapService, AdminBootstrapService>();
await using var serviceProvider = serviceCollection.BuildServiceProvider();
await using var scope = serviceProvider.CreateAsyncScope();

var result = await scope.ServiceProvider.GetRequiredService<IAdminBootstrapService>()
    .EnsureAdminAsync(email, password);
if (!result.Succeeded)
{
    Console.Error.WriteLine(string.Join("; ", result.Errors));
    return 1;
}

Console.WriteLine($"Admin role is ready for {email}.");
return 0;
