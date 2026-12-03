using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using TransitSync.Application.Identity;
using TransitSync.Infrastructure.Persistence;

namespace TransitSync.Infrastructure.Identity;

public sealed class IdentityAdminAccountStore(
    TransitSyncDbContext dbContext,
    UserManager<TransitSyncUser> userManager,
    RoleManager<IdentityRole> roleManager) : IAdminAccountStore
{
    public Task ApplyMigrationsAsync(CancellationToken cancellationToken = default) =>
        dbContext.Database.MigrateAsync(cancellationToken);

    public Task<bool> AdminRoleExistsAsync() => roleManager.RoleExistsAsync(TransitSyncRoles.Admin);

    public async Task<AdminAccountOperation> CreateAdminRoleAsync() =>
        ToOperation(await roleManager.CreateAsync(new IdentityRole(TransitSyncRoles.Admin)));

    public async Task<AdminAccount?> FindByEmailAsync(string email)
    {
        var user = await userManager.FindByEmailAsync(email);
        return user is null ? null : ToAdminAccount(user);
    }

    public async Task<AdminUserCreationOperation> CreateUserAsync(string email, string password)
    {
        var user = new TransitSyncUser { UserName = email, Email = email, EmailConfirmed = true };
        var result = await userManager.CreateAsync(user, password);
        return result.Succeeded
            ? new AdminUserCreationOperation(ToAdminAccount(user), [])
            : new AdminUserCreationOperation(null, result.Errors.Select(error => error.Description).ToArray());
    }

    public async Task<bool> IsAdminAsync(string userId)
    {
        var user = await userManager.FindByIdAsync(userId);
        return user is not null && await userManager.IsInRoleAsync(user, TransitSyncRoles.Admin);
    }

    public async Task<AdminAccountOperation> AddToAdminRoleAsync(string userId)
    {
        var user = await userManager.FindByIdAsync(userId);
        if (user is null)
        {
            return new AdminAccountOperation(false, ["The bootstrap account no longer exists."]);
        }

        return ToOperation(await userManager.AddToRoleAsync(user, TransitSyncRoles.Admin));
    }

    private static AdminAccount ToAdminAccount(TransitSyncUser user) =>
        new(user.Id, user.Email ?? string.Empty);

    private static AdminAccountOperation ToOperation(IdentityResult result) =>
        new(result.Succeeded, result.Errors.Select(error => error.Description).ToArray());
}
