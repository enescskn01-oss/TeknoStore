using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;
using TeknoStore.Web.ViewModels;

namespace TeknoStore.Web.Controllers;

[Authorize]
public class CheckoutController : BaseController
{
    private readonly ICartService _cart;
    private readonly IOrderService _orders;
    private readonly UserManager<ApplicationUser> _users;

    public CheckoutController(ICartService cart, IOrderService orders, UserManager<ApplicationUser> users)
    {
        _cart = cart;
        _orders = orders;
        _users = users;
    }

    public async Task<IActionResult> Index()
    {
        var cart = await _cart.GetAsync();
        if (cart.Items.Count == 0) return RedirectToAction("Index", "Cart");
        var user = await _users.GetUserAsync(User);
        return View(new CheckoutViewModel { Cart = cart, FullName = user?.FullName ?? "" });
    }

    [HttpPost]
    public async Task<IActionResult> Index(CheckoutViewModel model)
    {
        if (ModelState.IsValid)
        {
            var result = await _orders.PlaceOrderAsync(
                _users.GetUserId(User)!,
                new ShippingInfo(model.FullName, model.Phone, model.City, model.Address),
                new PaymentRequest(model.CardHolder, model.CardNumber, model.ExpiryMonth, model.ExpiryYear, model.Cvv));

            if (result.Success)
            {
                Notify(true, result.Message);
                return RedirectToAction("Details", "Orders", new { id = result.Data });
            }
            ModelState.AddModelError("", result.Message);
        }

        model.Cart = await _cart.GetAsync();
        return View(model);
    }
}
