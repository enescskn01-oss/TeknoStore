using System.Linq.Expressions;
using Microsoft.EntityFrameworkCore;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.Data;

public class Repository<T> : IRepository<T> where T : BaseEntity
{
    private readonly DbSet<T> _set;
    public Repository(AppDbContext context) => _set = context.Set<T>();

    public Task<T?> GetByIdAsync(int id, params Expression<Func<T, object?>>[] includes) =>
        Include(_set, includes).FirstOrDefaultAsync(e => e.Id == id);

    public Task<List<T>> ListAsync(
        Expression<Func<T, bool>>? filter = null,
        Func<IQueryable<T>, IOrderedQueryable<T>>? orderBy = null,
        int? skip = null,
        int? take = null,
        params Expression<Func<T, object?>>[] includes)
    {
        IQueryable<T> query = Include(_set, includes);
        if (filter != null) query = query.Where(filter);
        if (orderBy != null) query = orderBy(query);
        if (skip != null) query = query.Skip(skip.Value);
        if (take != null) query = query.Take(take.Value);
        return query.ToListAsync();
    }

    public Task<int> CountAsync(Expression<Func<T, bool>>? filter = null) =>
        filter == null ? _set.CountAsync() : _set.CountAsync(filter);

    public Task<bool> AnyAsync(Expression<Func<T, bool>> filter) => _set.AnyAsync(filter);

    public async Task AddAsync(T entity) => await _set.AddAsync(entity);

    public void Update(T entity) => _set.Update(entity);

    public void Remove(T entity) => _set.Remove(entity);

    private static IQueryable<T> Include(IQueryable<T> query, Expression<Func<T, object?>>[] includes) =>
        includes.Aggregate(query, (current, include) => current.Include(include));
}
