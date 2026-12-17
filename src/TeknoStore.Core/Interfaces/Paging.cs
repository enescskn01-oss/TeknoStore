using System.Linq.Expressions;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Models;

namespace TeknoStore.Core.Interfaces;

public static class Paging
{
    public static async Task<PagedResult<T>> PageAsync<T>(this IRepository<T> repository, int page, int pageSize,
        Expression<Func<T, bool>>? filter, Func<IQueryable<T>, IOrderedQueryable<T>> orderBy,
        params Expression<Func<T, object?>>[] includes) where T : BaseEntity
    {
        var total = await repository.CountAsync(filter);
        var lastPage = Math.Max(1, (int)Math.Ceiling(total / (double)pageSize));
        page = Math.Clamp(page, 1, lastPage);
        var items = await repository.ListAsync(filter, orderBy, (page - 1) * pageSize, pageSize, includes);
        return new PagedResult<T>(items, total, page, pageSize);
    }
}
