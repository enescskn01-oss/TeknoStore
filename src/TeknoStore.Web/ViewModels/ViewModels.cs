using System.ComponentModel.DataAnnotations;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Models;

namespace TeknoStore.Web.ViewModels;

public record CategoryTile(Category Category, string? ImageUrl, int Count);

public record HomeViewModel(List<CategoryTile> Categories, List<Product> Hero, List<Product> Deals,
    List<Product> BestSellers, List<Product> Newest, List<Product> Featured, List<string> Brands);

public record ProductDetailViewModel(Product Product, PagedResult<Review> Reviews, List<Product> Related, Review? MyReview);

public record PagerModel(int Page, int TotalPages, string Param = "page", string Fragment = "");

public record ProductListViewModel(PagedResult<Product> Result, ProductFilter Filter, List<Category> Categories, List<string> Brands);

public class RegisterViewModel
{
    [Display(Name = "Ad Soyad"), Required(ErrorMessage = "Ad soyad zorunludur."), StringLength(100)]
    public string FullName { get; set; } = "";

    [Display(Name = "E-posta"), Required(ErrorMessage = "E-posta zorunludur."), EmailAddress(ErrorMessage = "Geçerli bir e-posta girin.")]
    public string Email { get; set; } = "";

    [Display(Name = "Şifre"), Required(ErrorMessage = "Şifre zorunludur."), DataType(DataType.Password)]
    public string Password { get; set; } = "";

    [Display(Name = "Şifre (tekrar)"), Required(ErrorMessage = "Şifreyi tekrar girin."), DataType(DataType.Password), Compare(nameof(Password), ErrorMessage = "Şifreler eşleşmiyor.")]
    public string ConfirmPassword { get; set; } = "";
}

public class LoginViewModel
{
    [Display(Name = "E-posta"), Required(ErrorMessage = "E-posta zorunludur."), EmailAddress(ErrorMessage = "Geçerli bir e-posta girin.")]
    public string Email { get; set; } = "";

    [Display(Name = "Şifre"), Required(ErrorMessage = "Şifre zorunludur."), DataType(DataType.Password)]
    public string Password { get; set; } = "";

    [Display(Name = "Beni hatırla")]
    public bool RememberMe { get; set; }
}

public class ProfileViewModel
{
    public string Email { get; set; } = "";

    [Display(Name = "Ad Soyad"), Required(ErrorMessage = "Ad soyad zorunludur."), StringLength(100)]
    public string FullName { get; set; } = "";
}

public class ChangePasswordViewModel
{
    [Display(Name = "Mevcut şifre"), Required(ErrorMessage = "Mevcut şifrenizi girin."), DataType(DataType.Password)]
    public string CurrentPassword { get; set; } = "";

    [Display(Name = "Yeni şifre"), Required(ErrorMessage = "Yeni şifreyi girin."), DataType(DataType.Password)]
    public string NewPassword { get; set; } = "";

    [Display(Name = "Yeni şifre (tekrar)"), DataType(DataType.Password), Compare(nameof(NewPassword), ErrorMessage = "Şifreler eşleşmiyor.")]
    public string ConfirmPassword { get; set; } = "";
}

public class CheckoutViewModel
{
    [Display(Name = "Ad Soyad"), Required(ErrorMessage = "Ad soyad zorunludur."), StringLength(100)]
    public string FullName { get; set; } = "";

    [Display(Name = "Telefon"), Required(ErrorMessage = "Telefon zorunludur."), RegularExpression(@"^[0-9 ()+]{10,20}$", ErrorMessage = "Geçerli bir telefon girin.")]
    public string Phone { get; set; } = "";

    [Display(Name = "Şehir"), Required(ErrorMessage = "Şehir zorunludur."), StringLength(50)]
    public string City { get; set; } = "";

    [Display(Name = "Adres"), Required(ErrorMessage = "Adres zorunludur."), StringLength(400)]
    public string Address { get; set; } = "";

    [Display(Name = "Kart üzerindeki isim"), Required(ErrorMessage = "Kart sahibini girin.")]
    public string CardHolder { get; set; } = "";

    [Display(Name = "Kart numarası"), Required(ErrorMessage = "Kart numarasını girin.")]
    public string CardNumber { get; set; } = "";

    [Display(Name = "Ay"), Range(1, 12, ErrorMessage = "Ay 1-12 arasında olmalı.")]
    public int ExpiryMonth { get; set; } = 12;

    [Display(Name = "Yıl"), Range(2000, 2100, ErrorMessage = "Geçerli bir yıl girin.")]
    public int ExpiryYear { get; set; } = DateTime.Now.Year + 2;

    [Display(Name = "CVV"), Required(ErrorMessage = "CVV zorunludur.")]
    public string Cvv { get; set; } = "";

    public CartSummary? Cart { get; set; }
}

public class ProductFormViewModel
{
    public int Id { get; set; }

    [Display(Name = "Ürün adı"), Required(ErrorMessage = "Ürün adı zorunludur."), StringLength(250)]
    public string Name { get; set; } = "";

    [Display(Name = "Marka"), Required(ErrorMessage = "Marka zorunludur."), StringLength(60)]
    public string Brand { get; set; } = "";

    [Display(Name = "Açıklama"), Required(ErrorMessage = "Açıklama zorunludur."), StringLength(2000)]
    public string Description { get; set; } = "";

    [Display(Name = "Fiyat (₺)"), Range(0.01, 10_000_000, ErrorMessage = "Geçerli bir fiyat girin.")]
    public decimal Price { get; set; }

    [Display(Name = "İndirim öncesi fiyat (isteğe bağlı)"), Range(0.01, 10_000_000, ErrorMessage = "Geçerli bir fiyat girin.")]
    public decimal? OldPrice { get; set; }

    [Display(Name = "Teknik özellikler (her satır: Özellik: Değer)"), StringLength(2000)]
    public string? Specs { get; set; }

    [Display(Name = "Stok"), Range(0, 100000, ErrorMessage = "Stok 0 veya daha büyük olmalı.")]
    public int Stock { get; set; }

    [Display(Name = "Kategori")]
    public int CategoryId { get; set; }

    [Display(Name = "Vitrinde göster")]
    public bool IsFeatured { get; set; }

    [Display(Name = "Satışta")]
    public bool IsActive { get; set; } = true;

    [Display(Name = "Görsel (jpg, png, webp; en fazla 2 MB)")]
    public IFormFile? Image { get; set; }

    public List<Category> Categories { get; set; } = new();
}

public class CategoryFormViewModel
{
    [Display(Name = "Sıra"), Range(0, 999)]
    public int SortOrder { get; set; }

    public int Id { get; set; }

    [Display(Name = "Kategori adı"), Required(ErrorMessage = "Kategori adı zorunludur."), StringLength(60)]
    public string Name { get; set; } = "";

    [Display(Name = "Açıklama"), StringLength(300)]
    public string? Description { get; set; }
}

public record UserRow(string Id, string Email, string FullName, string Roles, bool IsAdmin, bool IsSelf);

public record AccountSummary(int OrderCount, int FavoriteCount);

public class CouponFormViewModel
{
    public int Id { get; set; }

    [Display(Name = "Kod"), Required(ErrorMessage = "Kod zorunludur."), StringLength(20)]
    public string Code { get; set; } = "";

    [Display(Name = "İndirim (%)"), Range(1, 90, ErrorMessage = "1-90 arası olmalı.")]
    public int Percent { get; set; } = 10;

    [Display(Name = "En az sepet tutarı (₺)"), Range(0, 10_000_000)]
    public decimal MinTotal { get; set; }

    [Display(Name = "Son kullanma tarihi"), DataType(DataType.Date)]
    public DateTime ExpiresAt { get; set; } = DateTime.Today.AddMonths(3);

    [Display(Name = "Aktif")]
    public bool IsActive { get; set; } = true;
}
