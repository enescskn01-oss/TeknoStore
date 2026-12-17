using System.Linq.Expressions;
using TeknoStore.Core.Entities;

namespace TeknoStore.Core.Interfaces;

public interface IRepository<T> where T : BaseEntity
{
    Task<T?> GetByIdAsync(int id, params Expression<Func<T, object?>>[] includes);

    Task<List<T>> ListAsync(
        Expression<Func<T, bool>>? filter = null,
        Func<IQueryable<T>, IOrderedQueryable<T>>? orderBy = null,
        int? skip = null,
        int? take = null,
        params Expression<Func<T, object?>>[] includes);

    Task<int> CountAsync(Expression<Func<T, bool>>? filter = null);
    Task<bool> AnyAsync(Expression<Func<T, bool>> filter);
    Task AddAsync(T entity);
    void Update(T entity);
    void Remove(T entity);
}

public interface IUnitOfWork
{
    IRepository<T> Repository<T>() where T : BaseEntity;
    Task<int> SaveChangesAsync();
}

public class ConcurrencyException : Exception
{
    public ConcurrencyException(Exception inner) : base("Kayıt başka bir işlem tarafından değiştirildi.", inner) { }
}
