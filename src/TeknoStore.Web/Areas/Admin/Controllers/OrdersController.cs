using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.Web.Areas.Admin.Controllers;

public class OrdersController : AdminControllerBase
{
    private readonly IOrderService _orders;
    public OrdersController(IOrderService orders) => _orders = orders;

    public async Task<IActionResult> Index(OrderStatus? status, int page = 1)
    {
        ViewData["Status"] = status;
        return View(await _orders.GetPagedAsync(null, status, page, 20));
    }

    public async Task<IActionResult> Details(int id)
    {
        var order = await _orders.GetAsync(id);
        return order == null ? NotFound() : View(order);
    }

    [HttpPost]
    public async Task<IActionResult> UpdateStatus(int id, OrderStatus status)
    {
        Notify(await _orders.UpdateStatusAsync(id, status));
        return RedirectToAction(nameof(Details), new { id });
    }
}
