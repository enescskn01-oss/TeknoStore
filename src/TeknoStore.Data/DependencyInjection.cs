using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.Data;

public static class DependencyInjection
{
    public static IServiceCollection AddDataLayer(this IServiceCollection services, IConfiguration config)
    {
        services.AddDbContext<AppDbContext>(o =>
            o.UseSqlServer(config.GetConnectionString("Default")));
        services.AddScoped<IUnitOfWork, UnitOfWork>();
        return services;
    }

    public static IdentityBuilder AddDataStores(this IdentityBuilder builder) =>
        builder.AddEntityFrameworkStores<AppDbContext>();

    public static async Task InitializeDatabaseAsync(this IServiceProvider provider)
    {
        using var scope = provider.CreateScope();
        var sp = scope.ServiceProvider;
        var context = sp.GetRequiredService<AppDbContext>();
        await context.Database.MigrateAsync();
        await SeedData.RunAsync(context,
            sp.GetRequiredService<UserManager<ApplicationUser>>(),
            sp.GetRequiredService<RoleManager<IdentityRole>>(),
            sp.GetRequiredService<IConfiguration>());
    }
}
