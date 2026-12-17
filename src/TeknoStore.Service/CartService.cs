using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.Service;

public class CartService : ICartService
{
    private readonly ICartStore _store;
    private readonly IUnitOfWork _uow;

    private readonly ICouponService _coupons;

    public CartService(ICartStore store, IUnitOfWork uow, ICouponService coupons)
    {
        _coupons = coupons;
        _store = store;
        _uow = uow;
    }

    public async Task<CartSummary> GetAsync()
    {
        var lines = _store.Load();
        if (lines.Count == 0) return new CartSummary(new List<CartItem>());

        var ids = lines.Select(l => l.ProductId).ToList();
        var products = await _uow.Repository<Product>().ListAsync(p => ids.Contains(p.Id) && p.IsActive);

        var items = new List<CartItem>();
        foreach (var line in lines)
        {
            var p = products.FirstOrDefault(x => x.Id == line.ProductId);
            if (p != null)
                items.Add(new CartItem(p.Id, p.Name, p.ImageUrl, p.Price, line.Quantity, p.Stock));
        }
        var subTotal = items.Sum(i => i.LineTotal);
        if (_store.CouponCode is { } code)
        {
            var check = await _coupons.ValidateAsync(code, subTotal);
            if (check.Success)
                return new CartSummary(items, check.Data!.Code, Math.Round(subTotal * check.Data.Percent / 100m, 2));
        }
        return new CartSummary(items);
    }

    public async Task<OperationResult> ApplyCouponAsync(string? code)
    {
        if (string.IsNullOrWhiteSpace(code)) return OperationResult.Fail("Kupon kodu girin.");
        var cart = await GetAsync();
        var check = await _coupons.ValidateAsync(code, cart.SubTotal);
        if (!check.Success) return OperationResult.Fail(check.Message);
        _store.CouponCode = check.Data!.Code;
        return OperationResult.Ok($"%{check.Data.Percent} indirim uygulandı.");
    }

    public void RemoveCoupon() => _store.CouponCode = null;

    public async Task<OperationResult> AddAsync(int productId, int quantity)
    {
        var current = _store.Load().FirstOrDefault(l => l.ProductId == productId)?.Quantity ?? 0;
        return await SetQuantityAsync(productId, current + Math.Max(1, quantity));
    }

    public async Task<OperationResult> SetQuantityAsync(int productId, int quantity)
    {
        if (quantity <= 0)
        {
            Remove(productId);
            return OperationResult.Ok("Ürün sepetten çıkarıldı.");
        }

        var product = await _uow.Repository<Product>().GetByIdAsync(productId);
        if (product == null || !product.IsActive) return OperationResult.Fail("Ürün satışta değil.");
        if (quantity > product.Stock) return OperationResult.Fail($"Stokta yalnızca {product.Stock} adet var.");

        var lines = _store.Load();
        var line = lines.FirstOrDefault(l => l.ProductId == productId);
        if (line == null) lines.Add(new CartLine { ProductId = productId, Quantity = quantity });
        else line.Quantity = quantity;
        _store.Save(lines);
        return OperationResult.Ok("Sepet güncellendi.");
    }

    public void Remove(int productId)
    {
        var lines = _store.Load();
        lines.RemoveAll(l => l.ProductId == productId);
        _store.Save(lines);
    }

    public void Clear()
    {
        _store.Save(new List<CartLine>());
        _store.CouponCode = null;
    }
}
