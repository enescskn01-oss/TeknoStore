using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.Service;

public class CategoryService : ICategoryService
{
    private readonly IUnitOfWork _uow;
    public CategoryService(IUnitOfWork uow) => _uow = uow;

    private IRepository<Category> Categories => _uow.Repository<Category>();

    public Task<List<Category>> GetAllAsync() =>
        Categories.ListAsync(orderBy: q => q.OrderBy(c => c.SortOrder).ThenBy(c => c.Name));

    public Task<Category?> GetAsync(int id) => Categories.GetByIdAsync(id);

    public async Task<OperationResult> CreateAsync(Category category)
    {
        if (string.IsNullOrWhiteSpace(category.Name)) return OperationResult.Fail("Kategori adı zorunludur.");
        if (await Categories.AnyAsync(c => c.Name == category.Name))
            return OperationResult.Fail("Bu isimde bir kategori zaten var.");
        await Categories.AddAsync(category);
        await _uow.SaveChangesAsync();
        return OperationResult.Ok("Kategori eklendi.");
    }

    public async Task<OperationResult> UpdateAsync(Category category)
    {
        if (string.IsNullOrWhiteSpace(category.Name)) return OperationResult.Fail("Kategori adı zorunludur.");
        var existing = await Categories.GetByIdAsync(category.Id);
        if (existing == null) return OperationResult.Fail("Kategori bulunamadı.");
        if (await Categories.AnyAsync(c => c.Name == category.Name && c.Id != category.Id))
            return OperationResult.Fail("Bu isimde bir kategori zaten var.");

        existing.Name = category.Name;
        existing.Description = category.Description;
        existing.SortOrder = category.SortOrder;
        Categories.Update(existing);
        await _uow.SaveChangesAsync();
        return OperationResult.Ok("Kategori güncellendi.");
    }

    public async Task<OperationResult> DeleteAsync(int id)
    {
        var category = await Categories.GetByIdAsync(id);
        if (category == null) return OperationResult.Fail("Kategori bulunamadı.");
        if (await _uow.Repository<Product>().AnyAsync(p => p.CategoryId == id))
            return OperationResult.Fail("Bu kategoride ürün var; önce ürünleri taşıyın veya silin.");
        Categories.Remove(category);
        await _uow.SaveChangesAsync();
        return OperationResult.Ok("Kategori silindi.");
    }
}
