using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.API.Controllers;

[ApiController]
[ApiKey]
[Route("api/dashboard")]
public class DashboardController : ControllerBase
{
    private readonly IDashboardService _dashboard;
    public DashboardController(IDashboardService dashboard) => _dashboard = dashboard;

    [HttpGet]
    public async Task<IActionResult> Get()
    {
        var s = await _dashboard.GetStatsAsync();
        return Ok(new
        {
            s.ProductCount, s.CategoryCount, s.OrderCount, reviewCount = s.CustomerReviewCount,
            s.Revenue, s.Last30Revenue, s.LowStockCount, s.DailySales, s.CategorySales, s.StatusCounts,
            topProducts = s.TopProducts.Select(p => new { p.Id, p.Name, p.SoldCount }),
            lowStock = s.LowStock.Select(p => new { p.Id, p.Name, p.Stock }),
            recentOrders = s.RecentOrders.Select(o => new { o.Id, o.FullName, o.Total, o.Status, o.CreatedAt })
        });
    }
}
