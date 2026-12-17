using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.API.Controllers;

[ApiController]
[Route("api/products")]
public class ProductsController : ControllerBase
{
    private readonly IProductService _products;
    public ProductsController(IProductService products) => _products = products;

    [HttpGet]
    public async Task<ActionResult<object>> List([FromQuery] ProductFilter filter)
    {
        filter.IncludeInactive = false;
        var result = await _products.SearchAsync(filter);
        return new
        {
            result.TotalCount,
            result.Page,
            result.PageSize,
            Items = result.Items.Select(ProductDto.From)
        };
    }

    [HttpGet("deals")]
    public async Task<IEnumerable<ProductDto>> Deals(int count = 10) =>
        (await _products.GetDealsAsync(Limit(count))).Select(ProductDto.From);

    [HttpGet("best-sellers")]
    public async Task<IEnumerable<ProductDto>> BestSellers(int count = 10) =>
        (await _products.GetBestSellersAsync(Limit(count))).Select(ProductDto.From);

    [HttpGet("newest")]
    public async Task<IEnumerable<ProductDto>> Newest(int count = 10) =>
        (await _products.GetNewestAsync(Limit(count))).Select(ProductDto.From);

    [HttpGet("featured")]
    public async Task<IEnumerable<ProductDto>> Featured(int count = 10) =>
        (await _products.GetFeaturedAsync(Limit(count))).Select(ProductDto.From);

    [HttpGet("brands")]
    public Task<List<string>> Brands(int? categoryId) => _products.GetBrandsAsync(categoryId);

    [HttpGet("{id:int}/related")]
    public async Task<ActionResult<IEnumerable<ProductDto>>> Related(int id, int count = 5)
    {
        var product = await _products.GetAsync(id);
        if (product == null) return NotFound();
        return Ok((await _products.GetRelatedAsync(product, Limit(count))).Select(ProductDto.From));
    }

    [ApiKey, HttpPost("{id:int}/image")]
    public async Task<IActionResult> UploadImage(int id, IFormFile file, [FromServices] IImageStorage images)
    {
        var p = await _products.GetAsync(id);
        if (p == null) return NotFound();
        await using var stream = file.OpenReadStream();
        var url = await images.SaveAsync(stream, file.FileName);
        if (url == null) return BadRequest(new { message = "Yalnızca 2 MB altı jpg, png veya webp yüklenebilir." });

        var result = await _products.UpdateAsync(new Product
        {
            Id = p.Id, Name = p.Name, Brand = p.Brand, Description = p.Description, Specs = p.Specs, Price = p.Price,
            OldPrice = p.OldPrice, Stock = p.Stock, CategoryId = p.CategoryId, IsActive = p.IsActive,
            IsFeatured = p.IsFeatured, ImageUrl = url
        });
        return result.Success ? Ok(new { imageUrl = url }) : BadRequest(new { result.Message });
    }

    private static int Limit(int count) => Math.Clamp(count, 1, 50);

    [HttpGet("{id:int}")]
    public async Task<ActionResult<ProductDto>> Get(int id)
    {
        var product = await _products.GetAsync(id);
        return product == null || !product.IsActive ? NotFound() : ProductDto.From(product);
    }

    [ApiKey, HttpPost]
    public async Task<IActionResult> Create(ProductInput input)
    {
        var product = input.ToEntity();
        var result = await _products.CreateAsync(product);
        if (!result.Success) return BadRequest(new { result.Message });
        return CreatedAtAction(nameof(Get), new { id = product.Id }, ProductDto.From(product));
    }

    [ApiKey, HttpPut("{id:int}")]
    public async Task<IActionResult> Update(int id, ProductInput input)
    {
        if (await _products.GetAsync(id) == null) return NotFound();
        var result = await _products.UpdateAsync(input.ToEntity(id));
        return result.Success ? NoContent() : BadRequest(new { result.Message });
    }

    [ApiKey, HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        if (await _products.GetAsync(id) == null) return NotFound();
        var result = await _products.DeleteAsync(id);
        return Ok(new { result.Message });
    }
}
