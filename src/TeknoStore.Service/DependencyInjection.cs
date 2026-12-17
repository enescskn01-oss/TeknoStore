using Microsoft.Extensions.DependencyInjection;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.Service;

public static class DependencyInjection
{

    public static IServiceCollection AddCatalogServices(this IServiceCollection services)
    {
        services.AddScoped<IProductService, ProductService>();
        services.AddScoped<ICategoryService, CategoryService>();
        services.AddScoped<IReviewService, ReviewService>();
        services.AddScoped<ICouponService, CouponService>();
        return services;
    }

    public static IServiceCollection AddShoppingServices(this IServiceCollection services)
    {
        services.AddScoped<ICartService, CartService>();
        services.AddScoped<IOrderService, OrderService>();
        services.AddScoped<IDashboardService, DashboardService>();
        services.AddScoped<IFavoriteService, FavoriteService>();
        services.AddScoped<IPaymentService, VirtualPosService>();
        return services;
    }
}
