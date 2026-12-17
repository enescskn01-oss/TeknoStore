using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;
using TeknoStore.Web.ViewModels;

namespace TeknoStore.Web.Controllers;

public class HomeController : BaseController
{
    private readonly IProductService _products;
    private readonly ICategoryService _categories;

    public HomeController(IProductService products, ICategoryService categories)
    {
        _products = products;
        _categories = categories;
    }

    public async Task<IActionResult> Index()
    {
        var tiles = new List<CategoryTile>();
        var hero = new List<Core.Entities.Product>();
        foreach (var category in await _categories.GetAllAsync())
        {
            var top = await _products.SearchAsync(new ProductFilter { CategoryId = category.Id, Sort = "pahali", PageSize = 1 });
            var first = top.Items.FirstOrDefault();
            tiles.Add(new CategoryTile(category, first?.ImageUrl, top.TotalCount));
            if (first != null && category.SortOrder < 3) hero.Add(first);
        }

        return View(new HomeViewModel(tiles, hero,
            await _products.GetDealsAsync(10),
            await _products.GetBestSellersAsync(10),
            await _products.GetNewestAsync(10),
            await _products.GetFeaturedAsync(10),
            await _products.GetBrandsAsync()));
    }

    public IActionResult Error() => View();

    public IActionResult Status(int code) => View(code);
}
