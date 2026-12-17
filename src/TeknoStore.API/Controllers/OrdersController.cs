using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.API.Controllers;

public record CheckoutInput([Required, StringLength(100)] string FullName, [Required, StringLength(20)] string Phone,
    [Required, StringLength(50)] string City, [Required, StringLength(400)] string Address,
    [Required] string CardHolder, [Required] string CardNumber, int ExpiryMonth, int ExpiryYear, [Required] string Cvv);

[ApiController]
[Route("api/orders")]
public class OrdersController : ControllerBase
{
    private readonly IOrderService _orders;
    private readonly UserManager<ApplicationUser> _users;

    public OrdersController(IOrderService orders, UserManager<ApplicationUser> users)
    {
        _orders = orders;
        _users = users;
    }

    [Authorize, HttpPost]
    public async Task<IActionResult> Create(CheckoutInput i)
    {
        var result = await _orders.PlaceOrderAsync(_users.GetUserId(User)!,
            new ShippingInfo(i.FullName, i.Phone, i.City, i.Address),
            new PaymentRequest(i.CardHolder, i.CardNumber, i.ExpiryMonth, i.ExpiryYear, i.Cvv));
        return result.Success
            ? Ok(new { orderId = result.Data, result.Message })
            : BadRequest(new { result.Message });
    }

    [Authorize, HttpGet("mine")]
    public async Task<IEnumerable<OrderDto>> Mine() =>
        (await _orders.GetForUserAsync(_users.GetUserId(User)!)).Select(OrderDto.From);

    [ApiKey, HttpGet]
    public async Task<IActionResult> List(OrderStatus? status, int page = 1, int pageSize = 20)
    {
        var result = await _orders.GetPagedAsync(null, status, page, Math.Clamp(pageSize, 1, 100));
        return Ok(new { result.TotalCount, result.TotalPages, result.Page, items = result.Items.Select(OrderDto.From) });
    }

    [ApiKey, HttpGet("{id:int}")]
    public async Task<ActionResult<OrderDto>> Get(int id)
    {
        var order = await _orders.GetAsync(id);
        return order == null ? NotFound() : OrderDto.From(order);
    }

    [ApiKey, HttpPut("{id:int}/status")]
    public async Task<IActionResult> UpdateStatus(int id, OrderStatus status)
    {
        var result = await _orders.UpdateStatusAsync(id, status);
        return result.Success ? Ok(new { result.Message }) : BadRequest(new { result.Message });
    }
}
