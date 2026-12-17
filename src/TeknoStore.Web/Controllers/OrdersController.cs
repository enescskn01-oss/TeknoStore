using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.Web.Controllers;

[Authorize]
public class OrdersController : BaseController
{
    private readonly IOrderService _orders;
    private readonly UserManager<ApplicationUser> _users;

    public OrdersController(IOrderService orders, UserManager<ApplicationUser> users)
    {
        _orders = orders;
        _users = users;
    }

    public async Task<IActionResult> Index(int page = 1) =>
        View(await _orders.GetPagedAsync(_users.GetUserId(User)!, null, page, 10));

    public async Task<IActionResult> Details(int id)
    {
        var order = await _orders.GetAsync(id);

        if (order == null || order.UserId != _users.GetUserId(User)) return NotFound();
        return View(order);
    }
}
