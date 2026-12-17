using Microsoft.AspNetCore.Identity;

namespace TeknoStore.Core.Entities;

public abstract class BaseEntity
{
    public int Id { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.Now;
}

public class Category : BaseEntity
{
    public string Name { get; set; } = "";
    public string? Description { get; set; }
    public int SortOrder { get; set; }
    public ICollection<Product> Products { get; set; } = new List<Product>();
}

public class Product : BaseEntity
{
    public string Name { get; set; } = "";
    public string Brand { get; set; } = "";
    public string Description { get; set; } = "";

    public string Specs { get; set; } = "";
    public decimal Price { get; set; }

    public decimal? OldPrice { get; set; }
    public int Stock { get; set; }
    public string? ImageUrl { get; set; }
    public bool IsFeatured { get; set; }
    public bool IsActive { get; set; } = true;
    public double RatingAverage { get; set; }
    public int RatingCount { get; set; }
    public int SoldCount { get; set; }
    public int CategoryId { get; set; }
    public Category? Category { get; set; }

    public int DiscountPercent =>
        OldPrice is > 0 && OldPrice > Price ? (int)Math.Round((1 - Price / OldPrice.Value) * 100) : 0;
}

public class Review : BaseEntity
{
    public int ProductId { get; set; }
    public Product? Product { get; set; }
    public string UserId { get; set; } = "";
    public string UserName { get; set; } = "";
    public int Rating { get; set; }
    public string Comment { get; set; } = "";
}

public class Favorite : BaseEntity
{
    public string UserId { get; set; } = "";
    public int ProductId { get; set; }
    public Product? Product { get; set; }
}

public class Coupon : BaseEntity
{
    public string Code { get; set; } = "";
    public int Percent { get; set; }
    public decimal MinTotal { get; set; }
    public DateTime ExpiresAt { get; set; }
    public bool IsActive { get; set; } = true;
}

public enum OrderStatus { Hazirlaniyor = 0, Kargoda = 1, TeslimEdildi = 2, IptalEdildi = 3 }

public class Order : BaseEntity
{
    public string UserId { get; set; } = "";
    public string FullName { get; set; } = "";
    public string Phone { get; set; } = "";
    public string City { get; set; } = "";
    public string Address { get; set; } = "";
    public decimal Total { get; set; }
    public decimal Discount { get; set; }
    public string? CouponCode { get; set; }
    public OrderStatus Status { get; set; } = OrderStatus.Hazirlaniyor;
    public string CardLast4 { get; set; } = "";
    public string PaymentReference { get; set; } = "";
    public ICollection<OrderItem> Items { get; set; } = new List<OrderItem>();
}

public class OrderItem : BaseEntity
{
    public int OrderId { get; set; }
    public Order? Order { get; set; }
    public int ProductId { get; set; }
    public Product? Product { get; set; }
    public string ProductName { get; set; } = "";
    public decimal UnitPrice { get; set; }
    public int Quantity { get; set; }
}

public class ApplicationUser : IdentityUser
{
    public string FullName { get; set; } = "";
    public DateTime RegisteredAt { get; set; } = DateTime.Now;
}

public static class Roles
{
    public const string Admin = "Admin";
    public const string Customer = "Musteri";
}
