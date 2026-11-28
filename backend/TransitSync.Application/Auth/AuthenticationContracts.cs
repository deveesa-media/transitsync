using System.Security.Claims;

namespace TransitSync.Application.Auth;

public sealed record LoginAccount(string Id, string Email);

public sealed record IssuedAccessToken(string Value, DateTimeOffset ExpiresAtUtc);

public sealed record LoginOutcome(bool Succeeded, string? AccessToken, DateTimeOffset? ExpiresAtUtc)
{
    public static LoginOutcome InvalidCredentials { get; } = new(false, null, null);
}

public sealed record CurrentUserInfo(string? Id, string? Email, IReadOnlyList<string> Roles);

public interface IUserLoginStore
{
    Task<LoginAccount?> FindByEmailAsync(string email);
    Task<bool> IsLockedOutAsync(LoginAccount account);
    Task<bool> CheckPasswordAsync(LoginAccount account, string password);
    Task RecordFailedLoginAsync(LoginAccount account);
    Task ResetFailedLoginCountAsync(LoginAccount account);
    Task<IReadOnlyList<string>> GetRolesAsync(LoginAccount account);
}

public interface IAccessTokenIssuer
{
    IssuedAccessToken Create(string userId, string email, IEnumerable<string> roles);
}

public interface IAuthenticationService
{
    Task<LoginOutcome> LoginAsync(string email, string password, CancellationToken cancellationToken = default);
    CurrentUserInfo GetCurrentUser(ClaimsPrincipal principal);
}
