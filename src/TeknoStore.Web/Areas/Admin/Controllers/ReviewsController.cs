using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.Web.Areas.Admin.Controllers;

public class ReviewsController : AdminControllerBase
{
    private readonly IReviewService _reviews;
    public ReviewsController(IReviewService reviews) => _reviews = reviews;

    public async Task<IActionResult> Index(int page = 1) => View(await _reviews.GetPagedAsync(null, page, 20));

    [HttpPost]
    public async Task<IActionResult> Delete(int id, int page = 1)
    {
        Notify(await _reviews.DeleteAsync(id));
        return RedirectToAction(nameof(Index), new { page });
    }
}
