using System.Text.Json;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.Web.Infrastructure;

public class SessionCartStore : ICartStore
{
    private const string Key = "cart";
    private readonly IHttpContextAccessor _accessor;
    public SessionCartStore(IHttpContextAccessor accessor) => _accessor = accessor;

    private ISession Session => _accessor.HttpContext!.Session;

    public List<CartLine> Load()
    {
        var json = Session.GetString(Key);
        return json == null ? new() : JsonSerializer.Deserialize<List<CartLine>>(json) ?? new();
    }

    public void Save(List<CartLine> lines) => Session.SetString(Key, JsonSerializer.Serialize(lines));

    public string? CouponCode
    {
        get => Session.GetString("coupon");
        set
        {
            if (value == null) Session.Remove("coupon");
            else Session.SetString("coupon", value);
        }
    }
}
