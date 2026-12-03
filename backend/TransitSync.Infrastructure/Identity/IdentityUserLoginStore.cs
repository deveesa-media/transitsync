using Microsoft.AspNetCore.Identity;
using TransitSync.Application.Auth;

namespace TransitSync.Infrastructure.Identity;

public sealed class IdentityUserLoginStore(UserManager<TransitSyncUser> userManager) : IUserLoginStore
{
    public async Task<LoginAccount?> FindByEmailAsync(string email)
    {
        var user = await userManager.FindByEmailAsync(email);
        return user is null ? null : ToAccount(user);
    }

    public async Task<bool> IsLockedOutAsync(LoginAccount account)
    {
        var user = await userManager.FindByIdAsync(account.Id);
        return user is null || await userManager.IsLockedOutAsync(user);
    }

    public async Task<bool> CheckPasswordAsync(LoginAccount account, string password)
    {
        var user = await userManager.FindByIdAsync(account.Id);
        return user is not null && await userManager.CheckPasswordAsync(user, password);
    }

    public async Task RecordFailedLoginAsync(LoginAccount account)
    {
        var user = await userManager.FindByIdAsync(account.Id);
        if (user is not null)
        {
            await userManager.AccessFailedAsync(user);
        }
    }

    public async Task ResetFailedLoginCountAsync(LoginAccount account)
    {
        var user = await userManager.FindByIdAsync(account.Id);
        if (user is not null)
        {
            await userManager.ResetAccessFailedCountAsync(user);
        }
    }

    public async Task<IReadOnlyList<string>> GetRolesAsync(LoginAccount account)
    {
        var user = await userManager.FindByIdAsync(account.Id);
        return user is null ? [] : (await userManager.GetRolesAsync(user)).ToArray();
    }

    private static LoginAccount ToAccount(TransitSyncUser user) =>
        new(user.Id, user.Email ?? string.Empty);
}
