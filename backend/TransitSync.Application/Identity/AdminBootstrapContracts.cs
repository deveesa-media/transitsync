namespace TransitSync.Application.Identity;

public sealed record AdminAccount(string Id, string Email);

public sealed record AdminAccountOperation(bool Succeeded, IReadOnlyList<string> Errors)
{
    public static AdminAccountOperation Success { get; } = new(true, []);
}

public sealed record AdminUserCreationOperation(AdminAccount? Account, IReadOnlyList<string> Errors);

public sealed record AdminBootstrapResult(bool Succeeded, IReadOnlyList<string> Errors)
{
    public static AdminBootstrapResult Success { get; } = new(true, []);
    public static AdminBootstrapResult Failure(params string[] errors) => new(false, errors);
}

public interface IAdminAccountStore
{
    Task ApplyMigrationsAsync(CancellationToken cancellationToken = default);
    Task<bool> AdminRoleExistsAsync();
    Task<AdminAccountOperation> CreateAdminRoleAsync();
    Task<AdminAccount?> FindByEmailAsync(string email);
    Task<AdminUserCreationOperation> CreateUserAsync(string email, string password);
    Task<bool> IsAdminAsync(string userId);
    Task<AdminAccountOperation> AddToAdminRoleAsync(string userId);
}

public interface IAdminBootstrapService
{
    Task<AdminBootstrapResult> EnsureAdminAsync(
        string email,
        string password,
        CancellationToken cancellationToken = default);
}
