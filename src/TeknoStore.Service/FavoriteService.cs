using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.Service;

public class FavoriteService : IFavoriteService
{
    private readonly IUnitOfWork _uow;
    public FavoriteService(IUnitOfWork uow) => _uow = uow;

    private IRepository<Favorite> Favorites => _uow.Repository<Favorite>();

    public async Task<List<Product>> GetAsync(string userId)
    {
        var ids = (await GetIdsAsync(userId)).ToList();
        return await _uow.Repository<Product>().ListAsync(p => ids.Contains(p.Id) && p.IsActive,
            q => q.OrderBy(p => p.Name), includes: p => p.Category);
    }

    public async Task<PagedResult<Product>> GetPagedAsync(string userId, int page, int pageSize)
    {
        var ids = (await GetIdsAsync(userId)).ToList();
        return await _uow.Repository<Product>().PageAsync(page, pageSize, p => ids.Contains(p.Id) && p.IsActive,
            q => q.OrderBy(p => p.Name).ThenBy(p => p.Id), p => p.Category);
    }

    public async Task<HashSet<int>> GetIdsAsync(string userId) =>
        (await Favorites.ListAsync(f => f.UserId == userId)).Select(f => f.ProductId).ToHashSet();

    public async Task<bool> ToggleAsync(string userId, int productId)
    {
        var existing = (await Favorites.ListAsync(f => f.UserId == userId && f.ProductId == productId)).FirstOrDefault();
        if (existing != null)
        {
            Favorites.Remove(existing);
            await _uow.SaveChangesAsync();
            return false;
        }
        if (!await _uow.Repository<Product>().AnyAsync(p => p.Id == productId)) return false;
        await Favorites.AddAsync(new Favorite { UserId = userId, ProductId = productId });
        await _uow.SaveChangesAsync();
        return true;
    }
}
