using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.API.Controllers;

public record CartItemInput(int ProductId, [Range(1, 100)] int Quantity = 1);

public record CouponCodeInput([Required] string Code);

[ApiController]
[Route("api/cart")]
public class CartController : ControllerBase
{
    private readonly ICartService _cart;
    public CartController(ICartService cart) => _cart = cart;

    [HttpGet]
    public Task<CartSummary> Get() => _cart.GetAsync();

    [HttpPost("items")]
    public async Task<IActionResult> Add(CartItemInput input) =>
        Result(await _cart.AddAsync(input.ProductId, input.Quantity));

    [HttpPut("items/{productId:int}")]
    public async Task<IActionResult> SetQuantity(int productId, [Range(0, 100)] int quantity) =>
        Result(await _cart.SetQuantityAsync(productId, quantity));

    [HttpDelete("items/{productId:int}")]
    public IActionResult Remove(int productId)
    {
        _cart.Remove(productId);
        return NoContent();
    }

    [HttpDelete]
    public IActionResult Clear()
    {
        _cart.Clear();
        return NoContent();
    }

    [HttpPost("coupon")]
    public async Task<IActionResult> ApplyCoupon(CouponCodeInput input) =>
        Result(await _cart.ApplyCouponAsync(input.Code));

    [HttpDelete("coupon")]
    public IActionResult RemoveCoupon()
    {
        _cart.RemoveCoupon();
        return NoContent();
    }

    private IActionResult Result(OperationResult result) =>
        result.Success ? Ok(new { result.Message }) : BadRequest(new { result.Message });
}
