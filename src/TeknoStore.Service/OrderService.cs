using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.Service;

public class OrderService : IOrderService
{
    private readonly IUnitOfWork _uow;
    private readonly ICartService _cart;
    private readonly IPaymentService _payment;

    public OrderService(IUnitOfWork uow, ICartService cart, IPaymentService payment)
    {
        _uow = uow;
        _cart = cart;
        _payment = payment;
    }

    private IRepository<Order> Orders => _uow.Repository<Order>();

    public async Task<OperationResult<int>> PlaceOrderAsync(string userId, ShippingInfo shipping, PaymentRequest payment)
    {
        var cart = await _cart.GetAsync();
        if (cart.Items.Count == 0) return Fail("Sepetiniz boş.");

        var order = new Order
        {
            UserId = userId,
            FullName = shipping.FullName,
            Phone = shipping.Phone,
            City = shipping.City,
            Address = shipping.Address,
            Total = cart.Total,
            Discount = cart.Discount,
            CouponCode = cart.CouponCode
        };

        var products = _uow.Repository<Product>();
        foreach (var item in cart.Items)
        {
            var product = await products.GetByIdAsync(item.ProductId);
            if (product == null || product.Stock < item.Quantity)
                return Fail($"'{item.Name}' için yeterli stok yok.");

            product.Stock -= item.Quantity;
            product.SoldCount += item.Quantity;
            products.Update(product);
            order.Items.Add(new OrderItem
            {
                ProductId = product.Id,
                ProductName = product.Name,
                UnitPrice = item.UnitPrice,
                Quantity = item.Quantity
            });
        }

        var result = await _payment.ChargeAsync(payment with { Amount = cart.Total });
        if (!result.Success) return Fail(result.Message);

        var digits = new string(payment.CardNumber.Where(char.IsDigit).ToArray());
        order.CardLast4 = digits[^4..];
        order.PaymentReference = result.Reference;

        await Orders.AddAsync(order);
        try
        {
            await _uow.SaveChangesAsync();
        }
        catch (ConcurrencyException)
        {
            return Fail("Stok az önce değişti. Lütfen sepetinizi kontrol edip tekrar deneyin.");
        }

        _cart.Clear();
        return new OperationResult<int>(true, "Siparişiniz alındı.", order.Id);
    }

    public Task<List<Order>> GetForUserAsync(string userId) =>
        Orders.ListAsync(o => o.UserId == userId, q => q.OrderByDescending(o => o.CreatedAt), includes: o => o.Items);

    public Task<List<Order>> GetAllAsync() =>
        Orders.ListAsync(orderBy: q => q.OrderByDescending(o => o.CreatedAt), includes: o => o.Items);

    public Task<PagedResult<Order>> GetPagedAsync(string? userId, OrderStatus? status, int page, int pageSize) =>
        Orders.PageAsync(page, pageSize,
            o => (userId == null || o.UserId == userId) && (status == null || o.Status == status),
            q => q.OrderByDescending(o => o.CreatedAt).ThenByDescending(o => o.Id), o => o.Items);

    public Task<Order?> GetAsync(int id) => Orders.GetByIdAsync(id, o => o.Items);

    public async Task<OperationResult> UpdateStatusAsync(int id, OrderStatus status)
    {
        if (!Enum.IsDefined(status)) return OperationResult.Fail("Geçersiz durum.");
        var order = await Orders.GetByIdAsync(id, o => o.Items);
        if (order == null) return OperationResult.Fail("Sipariş bulunamadı.");
        if (order.Status == OrderStatus.IptalEdildi)
            return OperationResult.Fail("İptal edilen siparişin durumu değiştirilemez.");

        if (status == OrderStatus.IptalEdildi)
        {
            var products = _uow.Repository<Product>();
            foreach (var item in order.Items)
            {
                var product = await products.GetByIdAsync(item.ProductId);
                if (product == null) continue;
                product.Stock += item.Quantity;
                product.SoldCount = Math.Max(0, product.SoldCount - item.Quantity);
                products.Update(product);
            }
        }

        order.Status = status;
        await _uow.SaveChangesAsync();
        return OperationResult.Ok("Sipariş durumu güncellendi.");
    }

    private static OperationResult<int> Fail(string message) => new(false, message, 0);
}
