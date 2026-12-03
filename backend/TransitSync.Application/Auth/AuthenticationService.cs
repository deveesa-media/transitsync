using System.Security.Claims;

namespace TransitSync.Application.Auth;

public sealed class AuthenticationService(IUserLoginStore userStore, IAccessTokenIssuer tokenIssuer)
    : IAuthenticationService
{
    public async Task<LoginOutcome> LoginAsync(
        string email,
        string password,
        CancellationToken cancellationToken = default)
    {
        cancellationToken.ThrowIfCancellationRequested();
        var account = await userStore.FindByEmailAsync(email.Trim());
        if (account is null || await userStore.IsLockedOutAsync(account))
        {
            return LoginOutcome.InvalidCredentials;
        }

        if (!await userStore.CheckPasswordAsync(account, password))
        {
            await userStore.RecordFailedLoginAsync(account);
            return LoginOutcome.InvalidCredentials;
        }

        await userStore.ResetFailedLoginCountAsync(account);
        var roles = await userStore.GetRolesAsync(account);
        var token = tokenIssuer.Create(account.Id, account.Email, roles);
        return new LoginOutcome(true, token.Value, token.ExpiresAtUtc);
    }

    public CurrentUserInfo GetCurrentUser(ClaimsPrincipal principal)
    {
        ArgumentNullException.ThrowIfNull(principal);
        return new CurrentUserInfo(
            principal.FindFirst("sub")?.Value,
            principal.FindFirst("email")?.Value,
            principal.FindAll(ClaimTypes.Role).Select(claim => claim.Value).ToArray());
    }
}
