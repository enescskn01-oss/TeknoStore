using System.Linq.Expressions;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.Service;

public class ProductService : IProductService
{
    private readonly IUnitOfWork _uow;
    public ProductService(IUnitOfWork uow) => _uow = uow;

    private IRepository<Product> Products => _uow.Repository<Product>();

    public async Task<PagedResult<Product>> SearchAsync(ProductFilter f)
    {
        var search = string.IsNullOrWhiteSpace(f.Search) ? null : f.Search.Trim();
        var brand = string.IsNullOrWhiteSpace(f.Brand) ? null : f.Brand;

        Expression<Func<Product, bool>> filter = p =>
            (f.IncludeInactive || p.IsActive) &&
            (search == null || p.Name.Contains(search) || p.Brand.Contains(search) || p.Category!.Name.Contains(search)) &&
            (f.CategoryId == null || p.CategoryId == f.CategoryId) &&
            (brand == null || p.Brand == brand) &&
            (f.MinPrice == null || p.Price >= f.MinPrice) &&
            (f.MaxPrice == null || p.Price <= f.MaxPrice) &&
            (!f.InStockOnly || p.Stock > 0) &&
            (!f.OnSaleOnly || p.OldPrice > p.Price) &&
            (f.MinRating == null || p.RatingAverage >= f.MinRating);

        var pageSize = Math.Clamp(f.PageSize, 1, 100);
        var total = await Products.CountAsync(filter);
        var lastPage = Math.Max(1, (int)Math.Ceiling(total / (double)pageSize));
        var page = Math.Clamp(f.Page, 1, lastPage);

        Func<IQueryable<Product>, IOrderedQueryable<Product>> order = f.Sort switch
        {
            "ucuz" => q => q.OrderBy(p => p.Price).ThenBy(p => p.Id),
            "pahali" => q => q.OrderByDescending(p => p.Price).ThenBy(p => p.Id),
            "ad" => q => q.OrderBy(p => p.Name).ThenBy(p => p.Id),
            "cok-satan" => q => q.OrderByDescending(p => p.SoldCount).ThenBy(p => p.Id),
            "puan" => q => q.OrderByDescending(p => p.RatingAverage).ThenByDescending(p => p.RatingCount),
            _ => q => q.OrderByDescending(p => p.CreatedAt).ThenByDescending(p => p.Id)
        };

        var items = await Products.ListAsync(filter, order, (page - 1) * pageSize, pageSize, p => p.Category);
        return new PagedResult<Product>(items, total, page, pageSize);
    }

    public Task<List<Product>> GetFeaturedAsync(int count) =>
        Products.ListAsync(p => p.IsActive && p.IsFeatured, q => q.OrderByDescending(p => p.Id), take: count,
            includes: p => p.Category);

    public Task<List<Product>> GetDealsAsync(int count) =>
        Products.ListAsync(p => p.IsActive && p.Stock > 0 && p.OldPrice > p.Price,
            q => q.OrderByDescending(p => (p.OldPrice!.Value - p.Price) / p.OldPrice!.Value), take: count,
            includes: p => p.Category);

    public Task<List<Product>> GetBestSellersAsync(int count) =>
        Products.ListAsync(p => p.IsActive && p.Stock > 0, q => q.OrderByDescending(p => p.SoldCount), take: count,
            includes: p => p.Category);

    public Task<List<Product>> GetNewestAsync(int count) =>
        Products.ListAsync(p => p.IsActive && p.Stock > 0, q => q.OrderByDescending(p => p.CreatedAt), take: count,
            includes: p => p.Category);

    public Task<List<Product>> GetRelatedAsync(Product product, int count) =>
        Products.ListAsync(p => p.IsActive && p.CategoryId == product.CategoryId && p.Id != product.Id,
            q => q.OrderByDescending(p => p.SoldCount), take: count, includes: p => p.Category);

    public Task<Product?> GetAsync(int id) => Products.GetByIdAsync(id, p => p.Category);

    public async Task<List<string>> GetBrandsAsync(int? categoryId = null)
    {
        var all = await Products.ListAsync(p => p.IsActive && (categoryId == null || p.CategoryId == categoryId));
        return all.Select(p => p.Brand).Distinct().OrderBy(b => b).ToList();
    }

    public async Task<OperationResult> CreateAsync(Product product)
    {
        var check = await ValidateAsync(product);
        if (!check.Success) return check;
        await Products.AddAsync(product);
        await _uow.SaveChangesAsync();
        return OperationResult.Ok("Ürün eklendi.");
    }

    public async Task<OperationResult> UpdateAsync(Product product)
    {
        var check = await ValidateAsync(product);
        if (!check.Success) return check;

        var existing = await Products.GetByIdAsync(product.Id);
        if (existing == null) return OperationResult.Fail("Ürün bulunamadı.");

        existing.Name = product.Name;
        existing.Brand = product.Brand;
        existing.Description = product.Description;
        existing.Price = product.Price;
        existing.OldPrice = product.OldPrice;
        existing.Specs = product.Specs;
        existing.Stock = product.Stock;
        existing.CategoryId = product.CategoryId;
        existing.IsActive = product.IsActive;
        existing.IsFeatured = product.IsFeatured;
        if (!string.IsNullOrWhiteSpace(product.ImageUrl)) existing.ImageUrl = product.ImageUrl;

        Products.Update(existing);
        await _uow.SaveChangesAsync();
        return OperationResult.Ok("Ürün güncellendi.");
    }

    public async Task<OperationResult> DeleteAsync(int id)
    {
        var product = await Products.GetByIdAsync(id);
        if (product == null) return OperationResult.Fail("Ürün bulunamadı.");

        if (await _uow.Repository<OrderItem>().AnyAsync(i => i.ProductId == id))
        {
            product.IsActive = false;
            Products.Update(product);
            await _uow.SaveChangesAsync();
            return OperationResult.Ok("Ürün siparişlerde kullanıldığı için silinmedi, satıştan kaldırıldı.");
        }

        Products.Remove(product);
        await _uow.SaveChangesAsync();
        return OperationResult.Ok("Ürün silindi.");
    }

    private async Task<OperationResult> ValidateAsync(Product p)
    {
        if (string.IsNullOrWhiteSpace(p.Name)) return OperationResult.Fail("Ürün adı zorunludur.");
        if (p.Price <= 0) return OperationResult.Fail("Fiyat sıfırdan büyük olmalıdır.");
        if (p.OldPrice != null && p.OldPrice <= p.Price) return OperationResult.Fail("Eski fiyat, satış fiyatından büyük olmalıdır.");
        if (p.Stock < 0) return OperationResult.Fail("Stok negatif olamaz.");
        if (!await _uow.Repository<Category>().AnyAsync(c => c.Id == p.CategoryId))
            return OperationResult.Fail("Seçilen kategori bulunamadı.");
        return OperationResult.Ok();
    }
}
