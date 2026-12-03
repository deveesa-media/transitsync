using Microsoft.AspNetCore.Identity;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using TransitSync.Infrastructure;
using TransitSync.Infrastructure.Identity;
using TransitSync.Infrastructure.Persistence;

namespace TransitSync.Tests;

public sealed class IdentityStoreTests
{
    [Fact]
    public async Task Identity_stores_hashed_passwords_and_admin_role_in_the_database()
    {
        await using var connection = new SqliteConnection("Data Source=:memory:");
        await connection.OpenAsync();
        var services = new ServiceCollection();
        services.AddLogging();
        services.AddDbContext<TransitSyncDbContext>(options => options.UseSqlite(connection));
        services.AddTransitSyncIdentity();
        await using var provider = services.BuildServiceProvider();
        await using var scope = provider.CreateAsyncScope();
        var dbContext = scope.ServiceProvider.GetRequiredService<TransitSyncDbContext>();
        await dbContext.Database.EnsureCreatedAsync();

        var roles = scope.ServiceProvider.GetRequiredService<RoleManager<IdentityRole>>();
        var users = scope.ServiceProvider.GetRequiredService<UserManager<TransitSyncUser>>();
        Assert.True((await roles.CreateAsync(new IdentityRole(TransitSyncRoles.Admin))).Succeeded);
        var user = new TransitSyncUser { UserName = "admin@example.test", Email = "admin@example.test" };
        Assert.True((await users.CreateAsync(user, "TestPassword12345")).Succeeded);
        Assert.True((await users.AddToRoleAsync(user, TransitSyncRoles.Admin)).Succeeded);

        var stored = await users.FindByEmailAsync("admin@example.test");
        Assert.NotNull(stored);
        Assert.NotEqual("TestPassword12345", stored.PasswordHash);
        Assert.True(await users.CheckPasswordAsync(stored, "TestPassword12345"));
        Assert.Equal([TransitSyncRoles.Admin], await users.GetRolesAsync(stored));
    }
}
