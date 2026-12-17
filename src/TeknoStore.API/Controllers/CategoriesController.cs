using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.API.Controllers;

[ApiController]
[Route("api/categories")]
public class CategoriesController : ControllerBase
{
    private readonly ICategoryService _categories;
    public CategoriesController(ICategoryService categories) => _categories = categories;

    [HttpGet]
    public async Task<IEnumerable<CategoryDto>> List() =>
        (await _categories.GetAllAsync()).Select(c => new CategoryDto(c.Id, c.Name, c.Description, c.SortOrder));

    [HttpGet("{id:int}")]
    public async Task<ActionResult<CategoryDto>> Get(int id)
    {
        var c = await _categories.GetAsync(id);
        if (c == null) return NotFound();
        return new CategoryDto(c.Id, c.Name, c.Description, c.SortOrder);
    }

    [ApiKey, HttpPost]
    public async Task<IActionResult> Create(CategoryInput input)
    {
        var category = new Category { Name = input.Name.Trim(), Description = input.Description, SortOrder = input.SortOrder };
        var result = await _categories.CreateAsync(category);
        if (!result.Success) return BadRequest(new { result.Message });
        return CreatedAtAction(nameof(Get), new { id = category.Id },
            new CategoryDto(category.Id, category.Name, category.Description, category.SortOrder));
    }

    [ApiKey, HttpPut("{id:int}")]
    public async Task<IActionResult> Update(int id, CategoryInput input)
    {
        if (await _categories.GetAsync(id) == null) return NotFound();
        var result = await _categories.UpdateAsync(
            new Category { Id = id, Name = input.Name.Trim(), Description = input.Description, SortOrder = input.SortOrder });
        return result.Success ? NoContent() : BadRequest(new { result.Message });
    }

    [ApiKey, HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        if (await _categories.GetAsync(id) == null) return NotFound();
        var result = await _categories.DeleteAsync(id);
        return result.Success ? Ok(new { result.Message }) : BadRequest(new { result.Message });
    }
}
