using System.Globalization;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.Service;

public class DashboardService : IDashboardService
{
    private readonly IUnitOfWork _uow;
    public DashboardService(IUnitOfWork uow) => _uow = uow;

    public async Task<DashboardStats> GetStatsAsync()
    {
        var orders = await _uow.Repository<Order>().ListAsync(
            orderBy: q => q.OrderByDescending(o => o.CreatedAt), includes: o => o.Items);
        var products = await _uow.Repository<Product>().ListAsync();
        var categories = await _uow.Repository<Category>().ListAsync();
        var sales = orders.Where(o => o.Status != OrderStatus.IptalEdildi).ToList();
        var since = DateTime.Today.AddDays(-29);
        var turkish = CultureInfo.GetCultureInfo("tr-TR");

        var daily = Enumerable.Range(0, 30).Select(i => since.AddDays(i))
            .Select(day => new ChartPoint(day.ToString("d MMM", turkish),
                sales.Where(o => o.CreatedAt.Date == day).Sum(o => o.Total)))
            .ToList();

        var categoryOf = products.ToDictionary(p => p.Id, p => p.CategoryId);
        var names = categories.ToDictionary(c => c.Id, c => c.Name);
        var byCategory = sales.SelectMany(o => o.Items)
            .Where(i => categoryOf.ContainsKey(i.ProductId))
            .GroupBy(i => names[categoryOf[i.ProductId]])
            .Select(g => new ChartPoint(g.Key, g.Sum(i => i.UnitPrice * i.Quantity)))
            .OrderByDescending(p => p.Value).Take(8).ToList();

        var statuses = Enum.GetValues<OrderStatus>()
            .Select(s => new ChartPoint(s.ToString(), orders.Count(o => o.Status == s))).ToList();

        var active = products.Where(p => p.IsActive).ToList();
        return new DashboardStats(
            products.Count, categories.Count, orders.Count,
            await _uow.Repository<Review>().CountAsync(),
            sales.Sum(o => o.Total), daily.Sum(d => d.Value), active.Count(p => p.Stock < 5),
            daily, byCategory, statuses,
            active.OrderByDescending(p => p.SoldCount).Take(6).ToList(),
            active.Where(p => p.Stock < 5).OrderBy(p => p.Stock).Take(6).ToList(),
            orders.Take(8).ToList());
    }
}
