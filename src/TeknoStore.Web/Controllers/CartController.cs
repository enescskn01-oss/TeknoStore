using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.Web.Controllers;

public class CartController : BaseController
{
    private readonly ICartService _cart;
    public CartController(ICartService cart) => _cart = cart;

    public async Task<IActionResult> Index() => View(await _cart.GetAsync());

    [HttpPost]
    public async Task<IActionResult> Add(int productId, int quantity = 1, bool buyNow = false)
    {
        var result = await _cart.AddAsync(productId, quantity);
        Notify(result.Success, result.Success ? "Ürün sepete eklendi." : result.Message);
        if (result.Success && buyNow) return RedirectToAction("Index", "Checkout");
        return RedirectToAction(nameof(Index));
    }

    [HttpPost]
    public async Task<IActionResult> Update(int productId, int quantity)
    {
        Notify(await _cart.SetQuantityAsync(productId, quantity));
        return RedirectToAction(nameof(Index));
    }

    [HttpPost]
    public IActionResult Remove(int productId)
    {
        _cart.Remove(productId);
        Notify(true, "Ürün sepetten çıkarıldı.");
        return RedirectToAction(nameof(Index));
    }

    [HttpPost]
    public async Task<IActionResult> Coupon(string? code)
    {
        Notify(await _cart.ApplyCouponAsync(code));
        return RedirectToAction(nameof(Index));
    }

    [HttpPost]
    public IActionResult RemoveCoupon()
    {
        _cart.RemoveCoupon();
        return RedirectToAction(nameof(Index));
    }
}
