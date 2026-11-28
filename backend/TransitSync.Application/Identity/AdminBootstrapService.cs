namespace TransitSync.Application.Identity;

public sealed class AdminBootstrapService(IAdminAccountStore accountStore) : IAdminBootstrapService
{
    public async Task<AdminBootstrapResult> EnsureAdminAsync(
        string email,
        string password,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(email))
        {
            return AdminBootstrapResult.Failure("Bootstrap admin email is required.");
        }

        await accountStore.ApplyMigrationsAsync(cancellationToken);

        if (!await accountStore.AdminRoleExistsAsync())
        {
            var roleResult = await accountStore.CreateAdminRoleAsync();
            if (!roleResult.Succeeded)
            {
                return new AdminBootstrapResult(false, roleResult.Errors);
            }
        }

        var normalizedEmail = email.Trim();
        var account = await accountStore.FindByEmailAsync(normalizedEmail);
        if (account is null)
        {
            if (string.IsNullOrWhiteSpace(password))
            {
                return AdminBootstrapResult.Failure("Bootstrap admin password is required to create a new account.");
            }

            var createResult = await accountStore.CreateUserAsync(normalizedEmail, password);
            if (createResult.Account is null)
            {
                return new AdminBootstrapResult(false, createResult.Errors);
            }

            account = createResult.Account;
        }

        if (!await accountStore.IsAdminAsync(account.Id))
        {
            var roleResult = await accountStore.AddToAdminRoleAsync(account.Id);
            if (!roleResult.Succeeded)
            {
                return new AdminBootstrapResult(false, roleResult.Errors);
            }
        }

        return AdminBootstrapResult.Success;
    }
}
