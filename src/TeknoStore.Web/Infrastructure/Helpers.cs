using System.Globalization;
using Microsoft.AspNetCore.Identity;
using TeknoStore.Core.Entities;

namespace TeknoStore.Web.Infrastructure;

public static class Format
{
    private static readonly CultureInfo Turkish = CultureInfo.GetCultureInfo("tr-TR");

    public static string Money(decimal value) => value.ToString("N2", Turkish) + " ₺";

    public static string Short(decimal value) =>
        value >= 1_000_000 ? (value / 1_000_000).ToString("N1", Turkish) + " Mn ₺"
        : value >= 1000 ? (value / 1000).ToString("N0", Turkish) + " B ₺" : value.ToString("N0", Turkish) + " ₺";

    public static string Date(DateTime value) => value.ToString("d MMMM yyyy", Turkish);

    public static string StatusClass(OrderStatus status) => status switch
    {
        OrderStatus.Hazirlaniyor => "text-bg-warning",
        OrderStatus.Kargoda => "text-bg-info",
        OrderStatus.TeslimEdildi => "text-bg-success",
        _ => "text-bg-secondary"
    };

    public static string Status(OrderStatus status) => status switch
    {
        OrderStatus.Hazirlaniyor => "Hazırlanıyor",
        OrderStatus.Kargoda => "Kargoda",
        OrderStatus.TeslimEdildi => "Teslim edildi",
        _ => "İptal edildi"
    };
}

public class TurkishIdentityErrorDescriber : IdentityErrorDescriber
{
    private static IdentityError E(string code, string text) => new() { Code = code, Description = text };

    public override IdentityError DuplicateEmail(string email) => E(nameof(DuplicateEmail), "Bu e-posta adresi zaten kayıtlı.");
    public override IdentityError DuplicateUserName(string userName) => E(nameof(DuplicateUserName), "Bu e-posta adresi zaten kayıtlı.");
    public override IdentityError PasswordMismatch() => E(nameof(PasswordMismatch), "Mevcut şifre hatalı.");
    public override IdentityError PasswordTooShort(int length) => E(nameof(PasswordTooShort), $"Şifre en az {length} karakter olmalıdır.");
    public override IdentityError PasswordRequiresDigit() => E(nameof(PasswordRequiresDigit), "Şifrede en az bir rakam olmalıdır.");
    public override IdentityError PasswordRequiresLower() => E(nameof(PasswordRequiresLower), "Şifrede en az bir küçük harf olmalıdır.");
    public override IdentityError PasswordRequiresUpper() => E(nameof(PasswordRequiresUpper), "Şifrede en az bir büyük harf olmalıdır.");
}

public static class Icon
{
    private static readonly Dictionary<string, string> Paths = new()
    {
        ["cart"] = "M3 4h2l2.4 11.2a1 1 0 001 .8h8.9a1 1 0 001-.8L20 8H6M9 20h.01M17 20h.01",
        ["heart"] = "M12 20s-7.5-4.6-9.2-9.3C1.7 7.5 3.8 4.5 7 4.5c2 0 3.6 1.1 5 3 1.4-1.9 3-3 5-3 3.200 0 5.300 3 4.200 6.200C19.500 15.400 12 20 12 20z",
        ["user"] = "M12 12a4 4 0 100-8 4 4 0 000 8zM4 21c0-4 3.6-6 8-6s8 2 8 6",
        ["search"] = "M11 19a8 8 0 100-16 8 8 0 000 16zM21 21l-4.3-4.3",
        ["truck"] = "M3 7h11v9H3zM14 10h4l3 3v3h-7M7 19a1.5 1.5 0 100-3 1.5 1.5 0 000 3zM18 19a1.5 1.5 0 100-3 1.5 1.5 0 000 3z",
        ["shield"] = "M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6zM9 12l2 2 4-4",
        ["refresh"] = "M4 12a8 8 0 0114-5l2 2M20 4v5h-5M20 12a8 8 0 01-14 5l-2-2M4 20v-5h5",
        ["card"] = "M3 6h18v12H3zM3 10h18M7 15h4",
        ["grid"] = "M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z",
        ["trash"] = "M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13",
        ["chart"] = "M4 20V10M10 20V4M16 20v-7M22 20H2",
        ["box"] = "M3 7l9-4 9 4v10l-9 4-9-4zM3 7l9 4 9-4M12 11v10",
        ["tag"] = "M3 12V3h9l9 9-9 9zM7.5 7.5h.01",
        ["star"] = "M12 3l2.8 5.7 6.2.9-4.5 4.4 1.1 6.2-5.6-3-5.6 3 1.1-6.2L3 9.600l6.2-.9z",
        ["users"] = "M9 11a4 4 0 100-8 4 4 0 000 8zM2 21c0-4 3-6 7-6s7 2 7 6M16 3.5a4 4 0 010 7.500M18 15c2.500.6 4 2.500 4 6",
        ["home"] = "M3 11l9-8 9 8M5 10v10h14V10"
    };

    public static Microsoft.AspNetCore.Html.HtmlString Draw(string name, int size = 20) => new(
        $"<svg width=\"{size}\" height=\"{size}\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\"><path d=\"{Paths.GetValueOrDefault(name, "")}\"/></svg>");
}
