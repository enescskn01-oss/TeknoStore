using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.Web.Areas.Admin.Controllers;

public class DashboardController : AdminControllerBase
{
    private readonly IDashboardService _dashboard;
    public DashboardController(IDashboardService dashboard) => _dashboard = dashboard;

    public async Task<IActionResult> Index() => View(await _dashboard.GetStatsAsync());
}
