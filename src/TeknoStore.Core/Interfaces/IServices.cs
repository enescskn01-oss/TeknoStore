using TeknoStore.Core.Entities;
using TeknoStore.Core.Models;

namespace TeknoStore.Core.Interfaces;

public interface IProductService
{
    Task<PagedResult<Product>> SearchAsync(ProductFilter filter);
    Task<List<Product>> GetFeaturedAsync(int count);
    Task<List<Product>> GetDealsAsync(int count);
    Task<List<Product>> GetBestSellersAsync(int count);
    Task<List<Product>> GetNewestAsync(int count);
    Task<List<Product>> GetRelatedAsync(Product product, int count);
    Task<Product?> GetAsync(int id);
    Task<List<string>> GetBrandsAsync(int? categoryId = null);
    Task<OperationResult> CreateAsync(Product product);
    Task<OperationResult> UpdateAsync(Product product);
    Task<OperationResult> DeleteAsync(int id);
}

public interface ICategoryService
{
    Task<List<Category>> GetAllAsync();
    Task<Category?> GetAsync(int id);
    Task<OperationResult> CreateAsync(Category category);
    Task<OperationResult> UpdateAsync(Category category);
    Task<OperationResult> DeleteAsync(int id);
}

public interface ICartStore
{
    List<CartLine> Load();
    void Save(List<CartLine> lines);
    string? CouponCode { get; set; }
}

public interface ICartService
{
    Task<CartSummary> GetAsync();
    Task<OperationResult> AddAsync(int productId, int quantity);
    Task<OperationResult> SetQuantityAsync(int productId, int quantity);
    void Remove(int productId);
    Task<OperationResult> ApplyCouponAsync(string? code);
    void RemoveCoupon();
    void Clear();
}

public interface IImageStorage
{

    Task<string?> SaveAsync(Stream content, string fileName);
}

public interface IDashboardService
{
    Task<DashboardStats> GetStatsAsync();
}

public interface IPaymentService
{
    Task<PaymentResult> ChargeAsync(PaymentRequest request);
}

public interface IOrderService
{
    Task<OperationResult<int>> PlaceOrderAsync(string userId, ShippingInfo shipping, PaymentRequest payment);
    Task<List<Order>> GetForUserAsync(string userId);
    Task<List<Order>> GetAllAsync();

    Task<PagedResult<Order>> GetPagedAsync(string? userId, OrderStatus? status, int page, int pageSize);
    Task<Order?> GetAsync(int id);
    Task<OperationResult> UpdateStatusAsync(int id, OrderStatus status);
}

public interface IReviewService
{
    Task<List<Review>> GetForProductAsync(int productId);
    Task<List<Review>> GetLatestAsync(int count);
    Task<PagedResult<Review>> GetPagedAsync(int? productId, int page, int pageSize);
    Task<Review?> GetMineAsync(int productId, string userId);
    Task<OperationResult> SaveAsync(int productId, string userId, string userName, int rating, string comment);
    Task<OperationResult> DeleteAsync(int id);
}

public interface IFavoriteService
{
    Task<List<Product>> GetAsync(string userId);
    Task<PagedResult<Product>> GetPagedAsync(string userId, int page, int pageSize);
    Task<HashSet<int>> GetIdsAsync(string userId);

    Task<bool> ToggleAsync(string userId, int productId);
}

public interface ICouponService
{
    Task<List<Coupon>> GetAllAsync();
    Task<Coupon?> GetAsync(int id);
    Task<OperationResult> SaveAsync(Coupon coupon);
    Task<OperationResult> DeleteAsync(int id);
    Task<OperationResult<Coupon>> ValidateAsync(string code, decimal total);
}
