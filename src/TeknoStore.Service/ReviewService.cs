using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.Service;

public class ReviewService : IReviewService
{
    private readonly IUnitOfWork _uow;
    public ReviewService(IUnitOfWork uow) => _uow = uow;

    private IRepository<Review> Reviews => _uow.Repository<Review>();

    public Task<List<Review>> GetForProductAsync(int productId) =>
        Reviews.ListAsync(r => r.ProductId == productId, q => q.OrderByDescending(r => r.CreatedAt));

    public Task<List<Review>> GetLatestAsync(int count) =>
        Reviews.ListAsync(orderBy: q => q.OrderByDescending(r => r.CreatedAt), take: count, includes: r => r.Product);

    public Task<PagedResult<Review>> GetPagedAsync(int? productId, int page, int pageSize) =>
        Reviews.PageAsync(page, pageSize, r => productId == null || r.ProductId == productId,
            q => q.OrderByDescending(r => r.CreatedAt).ThenByDescending(r => r.Id), r => r.Product);

    public async Task<Review?> GetMineAsync(int productId, string userId) =>
        (await Reviews.ListAsync(r => r.ProductId == productId && r.UserId == userId, take: 1)).FirstOrDefault();

    public async Task<OperationResult> SaveAsync(int productId, string userId, string userName, int rating, string comment)
    {
        if (rating is < 1 or > 5) return OperationResult.Fail("Puan 1 ile 5 arasında olmalıdır.");
        comment = (comment ?? "").Trim();
        if (comment.Length is < 3 or > 500) return OperationResult.Fail("Yorum 3 ile 500 karakter arasında olmalıdır.");
        if (await _uow.Repository<Product>().GetByIdAsync(productId) == null)
            return OperationResult.Fail("Ürün bulunamadı.");

        var mine = (await Reviews.ListAsync(r => r.ProductId == productId && r.UserId == userId)).FirstOrDefault();
        if (mine == null)
            await Reviews.AddAsync(new Review
            { ProductId = productId, UserId = userId, UserName = userName, Rating = rating, Comment = comment });
        else
        {
            mine.Rating = rating;
            mine.Comment = comment;
            mine.CreatedAt = DateTime.Now;
            Reviews.Update(mine);
        }
        await _uow.SaveChangesAsync();
        await RecalculateAsync(productId);
        return OperationResult.Ok("Yorumunuz kaydedildi.");
    }

    public async Task<OperationResult> DeleteAsync(int id)
    {
        var review = await Reviews.GetByIdAsync(id);
        if (review == null) return OperationResult.Fail("Yorum bulunamadı.");
        Reviews.Remove(review);
        await _uow.SaveChangesAsync();
        await RecalculateAsync(review.ProductId);
        return OperationResult.Ok("Yorum silindi.");
    }

    private async Task RecalculateAsync(int productId)
    {
        var product = await _uow.Repository<Product>().GetByIdAsync(productId);
        if (product == null) return;
        var all = await Reviews.ListAsync(r => r.ProductId == productId);
        product.RatingCount = all.Count;
        product.RatingAverage = all.Count == 0 ? 0 : Math.Round(all.Average(r => r.Rating), 1);
        await _uow.SaveChangesAsync();
    }
}
