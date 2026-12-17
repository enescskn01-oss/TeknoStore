using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;
using TeknoStore.Web.ViewModels;

namespace TeknoStore.Web.Areas.Admin.Controllers;

public class ProductsController : AdminControllerBase
{
    private readonly IProductService _products;
    private readonly ICategoryService _categories;
    private readonly IImageStorage _images;

    public ProductsController(IProductService products, ICategoryService categories, IImageStorage images)
    {
        _products = products;
        _categories = categories;
        _images = images;
    }

    public async Task<IActionResult> Index(string? search, int? categoryId, int page = 1)
    {
        ViewData["Categories"] = await _categories.GetAllAsync();
        return View(await _products.SearchAsync(new ProductFilter
        { Search = search, CategoryId = categoryId, Page = page, PageSize = 20, IncludeInactive = true }));
    }

    public async Task<IActionResult> Create() =>
        View("Form", new ProductFormViewModel { Categories = await _categories.GetAllAsync() });

    public async Task<IActionResult> Edit(int id)
    {
        var p = await _products.GetAsync(id);
        if (p == null) return NotFound();
        return View("Form", new ProductFormViewModel
        {
            Id = p.Id, Name = p.Name, Brand = p.Brand, Description = p.Description, Price = p.Price,
            Stock = p.Stock, OldPrice = p.OldPrice, Specs = p.Specs, CategoryId = p.CategoryId, IsActive = p.IsActive, IsFeatured = p.IsFeatured,
            Categories = await _categories.GetAllAsync()
        });
    }

    [HttpPost]
    public async Task<IActionResult> Save(ProductFormViewModel model)
    {
        string? imageUrl = null;
        if (model.Image != null && ModelState.IsValid)
        {
            await using var stream = model.Image.OpenReadStream();
            imageUrl = await _images.SaveAsync(stream, model.Image.FileName);
            if (imageUrl == null)
                ModelState.AddModelError("", "Yalnızca 2 MB altı jpg, png veya webp yükleyebilirsiniz.");
        }

        if (ModelState.IsValid)
        {
            var product = new Product
            {
                Id = model.Id, Name = model.Name, Brand = model.Brand, Description = model.Description,
                Price = model.Price, OldPrice = model.OldPrice, Specs = model.Specs ?? "", Stock = model.Stock, CategoryId = model.CategoryId,
                IsActive = model.IsActive, IsFeatured = model.IsFeatured,
                ImageUrl = imageUrl
            };
            var result = model.Id == 0 ? await _products.CreateAsync(product) : await _products.UpdateAsync(product);
            if (result.Success)
            {
                Notify(result);
                return RedirectToAction(nameof(Index));
            }
            ModelState.AddModelError("", result.Message);
        }

        model.Categories = await _categories.GetAllAsync();
        return View("Form", model);
    }

    [HttpPost]
    public async Task<IActionResult> Delete(int id)
    {
        Notify(await _products.DeleteAsync(id));
        return RedirectToAction(nameof(Index));
    }
}
