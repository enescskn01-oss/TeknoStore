using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Web.ViewModels;

namespace TeknoStore.Web.Areas.Admin.Controllers;

public class CategoriesController : AdminControllerBase
{
    private readonly ICategoryService _categories;
    public CategoriesController(ICategoryService categories) => _categories = categories;

    public async Task<IActionResult> Index() => View(await _categories.GetAllAsync());

    public IActionResult Create() => View("Form", new CategoryFormViewModel());

    public async Task<IActionResult> Edit(int id)
    {
        var c = await _categories.GetAsync(id);
        if (c == null) return NotFound();
        return View("Form", new CategoryFormViewModel { Id = c.Id, Name = c.Name, Description = c.Description, SortOrder = c.SortOrder });
    }

    [HttpPost]
    public async Task<IActionResult> Save(CategoryFormViewModel model)
    {
        if (ModelState.IsValid)
        {
            var category = new Category { Id = model.Id, Name = model.Name.Trim(), Description = model.Description, SortOrder = model.SortOrder };
            var result = model.Id == 0 ? await _categories.CreateAsync(category) : await _categories.UpdateAsync(category);
            if (result.Success)
            {
                Notify(result);
                return RedirectToAction(nameof(Index));
            }
            ModelState.AddModelError("", result.Message);
        }
        return View("Form", model);
    }

    [HttpPost]
    public async Task<IActionResult> Delete(int id)
    {
        Notify(await _categories.DeleteAsync(id));
        return RedirectToAction(nameof(Index));
    }
}
