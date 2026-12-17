namespace TeknoStore.Core.Models;

public record OperationResult(bool Success, string Message)
{
    public static OperationResult Ok(string message = "İşlem başarılı.") => new(true, message);
    public static OperationResult Fail(string message) => new(false, message);
}

public record OperationResult<T>(bool Success, string Message, T? Data);

public class ProductFilter
{
    public string? Search { get; set; }
    public int? CategoryId { get; set; }
    public string? Brand { get; set; }
    public decimal? MinPrice { get; set; }
    public decimal? MaxPrice { get; set; }
    public bool InStockOnly { get; set; }
    public bool OnSaleOnly { get; set; }
    public int? MinRating { get; set; }
    public bool IncludeInactive { get; set; }
    public string Sort { get; set; } = "yeni";
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 9;
}

public record PagedResult<T>(List<T> Items, int TotalCount, int Page, int PageSize)
{
    public int TotalPages => (int)Math.Ceiling(TotalCount / (double)PageSize);
}

public class CartLine
{
    public int ProductId { get; set; }
    public int Quantity { get; set; }
}

public record CartItem(int ProductId, string Name, string? ImageUrl, decimal UnitPrice, int Quantity, int Stock)
{
    public decimal LineTotal => UnitPrice * Quantity;
}

public record CartSummary(List<CartItem> Items, string? CouponCode = null, decimal Discount = 0)
{
    public decimal SubTotal => Items.Sum(i => i.LineTotal);
    public decimal Total => SubTotal - Discount;
    public int Count => Items.Sum(i => i.Quantity);
}

public record ShippingInfo(string FullName, string Phone, string City, string Address);

public record PaymentRequest(string CardHolder, string CardNumber, int ExpiryMonth, int ExpiryYear, string Cvv)
{
    public decimal Amount { get; init; }
}

public record PaymentResult(bool Success, string Message, string Reference);

public record ChartPoint(string Label, decimal Value);

public record DashboardStats(
    int ProductCount, int CategoryCount, int OrderCount, int CustomerReviewCount,
    decimal Revenue, decimal Last30Revenue, int LowStockCount,
    List<ChartPoint> DailySales, List<ChartPoint> CategorySales, List<ChartPoint> StatusCounts,
    List<Entities.Product> TopProducts, List<Entities.Product> LowStock, List<Entities.Order> RecentOrders);
