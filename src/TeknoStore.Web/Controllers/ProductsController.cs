using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;
using TeknoStore.Web.ViewModels;

namespace TeknoStore.Web.Controllers;

public class ProductsController : BaseController
{
    private readonly IProductService _products;
    private readonly ICategoryService _categories;
    private readonly IReviewService _reviews;
    private readonly UserManager<ApplicationUser> _users;

    public ProductsController(IProductService products, ICategoryService categories,
        IReviewService reviews, UserManager<ApplicationUser> users)
    {
        _products = products;
        _categories = categories;
        _reviews = reviews;
        _users = users;
    }

    public async Task<IActionResult> Index([FromQuery] ProductFilter filter)
    {
        ModelState.Clear();
        filter.IncludeInactive = false;
        filter.PageSize = 12;
        var result = await _products.SearchAsync(filter);
        return View(new ProductListViewModel(result, filter,
            await _categories.GetAllAsync(), await _products.GetBrandsAsync(filter.CategoryId)));
    }

    public async Task<IActionResult> Details(int id, int yorumSayfa = 1)
    {
        var product = await _products.GetAsync(id);
        if (product == null || !product.IsActive) return NotFound();
        var reviews = await _reviews.GetPagedAsync(id, yorumSayfa, 5);
        var userId = _users.GetUserId(User);
        return View(new ProductDetailViewModel(product, reviews,
            await _products.GetRelatedAsync(product, 5), userId == null ? null : await _reviews.GetMineAsync(id, userId)));
    }

    [Authorize, HttpPost]
    public async Task<IActionResult> Review(int id, int rating, string comment)
    {
        var user = await _users.GetUserAsync(User);
        if (user == null) return Challenge();
        Notify(await _reviews.SaveAsync(id, user.Id, user.FullName, rating, comment));
        return RedirectToAction(nameof(Details), null, new { id }, "yorumlar");
    }
}
