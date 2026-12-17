using System.ComponentModel.DataAnnotations;
using TeknoStore.Core.Entities;

namespace TeknoStore.API;

public record ProductDto(int Id, string Name, string Brand, string Description, decimal Price, int Stock,
    int CategoryId, string? Category, bool IsActive, bool IsFeatured, decimal? OldPrice, string Specs, string? ImageUrl,
    double RatingAverage, int RatingCount, int SoldCount)
{
    public static ProductDto From(Product p) =>
        new(p.Id, p.Name, p.Brand, p.Description, p.Price, p.Stock, p.CategoryId, p.Category?.Name, p.IsActive,
            p.IsFeatured, p.OldPrice, p.Specs, p.ImageUrl, p.RatingAverage, p.RatingCount, p.SoldCount);
}

public class ProductInput
{
    [Required, StringLength(250)] public string Name { get; set; } = "";
    [Required, StringLength(60)] public string Brand { get; set; } = "";
    [StringLength(2000)] public string Description { get; set; } = "";
    [Range(0.01, 10_000_000)] public decimal Price { get; set; }
    [Range(0, 100000)] public int Stock { get; set; }
    public int CategoryId { get; set; }
    [Range(0.01, 10_000_000)] public decimal? OldPrice { get; set; }
    [StringLength(2000)] public string Specs { get; set; } = "";
    public bool IsActive { get; set; } = true;
    public bool IsFeatured { get; set; }

    public Product ToEntity(int id = 0) => new()
    {
        Id = id, OldPrice = OldPrice, Specs = Specs, Name = Name, Brand = Brand, Description = Description,
        Price = Price, Stock = Stock, CategoryId = CategoryId, IsActive = IsActive, IsFeatured = IsFeatured
    };
}

public record CategoryDto(int Id, string Name, string? Description, int SortOrder);

public class CategoryInput
{
    [Required, StringLength(60)] public string Name { get; set; } = "";
    [StringLength(300)] public string? Description { get; set; }
    [Range(0, 999)] public int SortOrder { get; set; }
}

public record OrderItemDto(int ProductId, string ProductName, decimal UnitPrice, int Quantity);

public record OrderDto(int Id, DateTime CreatedAt, OrderStatus Status, string FullName, string Phone, string City,
    string Address, decimal Total, decimal Discount, string? CouponCode, string CardLast4, string PaymentReference,
    List<OrderItemDto> Items)
{
    public static OrderDto From(Order o) =>
        new(o.Id, o.CreatedAt, o.Status, o.FullName, o.Phone, o.City, o.Address, o.Total, o.Discount, o.CouponCode,
            o.CardLast4, o.PaymentReference,
            o.Items.Select(i => new OrderItemDto(i.ProductId, i.ProductName, i.UnitPrice, i.Quantity)).ToList());
}

public record ReviewDto(int Id, int ProductId, string UserName, int Rating, string Comment, DateTime CreatedAt)
{
    public static ReviewDto From(Review r) => new(r.Id, r.ProductId, r.UserName, r.Rating, r.Comment, r.CreatedAt);
}

public record CouponDto(int Id, string Code, int Percent, decimal MinTotal, DateTime ExpiresAt, bool IsActive)
{
    public static CouponDto From(Coupon c) => new(c.Id, c.Code, c.Percent, c.MinTotal, c.ExpiresAt, c.IsActive);
}

public class CouponInput
{
    [Required, StringLength(20, MinimumLength = 3)] public string Code { get; set; } = "";
    [Range(1, 90)] public int Percent { get; set; } = 10;
    [Range(0, 10_000_000)] public decimal MinTotal { get; set; }
    public DateTime ExpiresAt { get; set; } = DateTime.Today.AddMonths(3);
    public bool IsActive { get; set; } = true;

    public Coupon ToEntity(int id = 0) => new()
    { Id = id, Code = Code, Percent = Percent, MinTotal = MinTotal, ExpiresAt = ExpiresAt, IsActive = IsActive };
}
