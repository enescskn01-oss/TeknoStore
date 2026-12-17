using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.Service;

public class CouponService : ICouponService
{
    private readonly IUnitOfWork _uow;
    public CouponService(IUnitOfWork uow) => _uow = uow;

    private IRepository<Coupon> Coupons => _uow.Repository<Coupon>();

    public Task<List<Coupon>> GetAllAsync() => Coupons.ListAsync(orderBy: q => q.OrderBy(c => c.Code));

    public Task<Coupon?> GetAsync(int id) => Coupons.GetByIdAsync(id);

    public async Task<OperationResult> SaveAsync(Coupon coupon)
    {
        coupon.Code = (coupon.Code ?? "").Trim().ToUpperInvariant();
        if (coupon.Code.Length is < 3 or > 20) return OperationResult.Fail("Kod 3-20 karakter olmalıdır.");
        if (coupon.Percent is < 1 or > 90) return OperationResult.Fail("İndirim oranı 1-90 arasında olmalıdır.");
        if (await Coupons.AnyAsync(c => c.Code == coupon.Code && c.Id != coupon.Id))
            return OperationResult.Fail("Bu kod zaten kullanılıyor.");

        if (coupon.Id == 0) await Coupons.AddAsync(coupon);
        else
        {
            var existing = await Coupons.GetByIdAsync(coupon.Id);
            if (existing == null) return OperationResult.Fail("Kupon bulunamadı.");
            existing.Code = coupon.Code;
            existing.Percent = coupon.Percent;
            existing.MinTotal = coupon.MinTotal;
            existing.ExpiresAt = coupon.ExpiresAt;
            existing.IsActive = coupon.IsActive;
        }
        await _uow.SaveChangesAsync();
        return OperationResult.Ok("Kupon kaydedildi.");
    }

    public async Task<OperationResult> DeleteAsync(int id)
    {
        var coupon = await Coupons.GetByIdAsync(id);
        if (coupon == null) return OperationResult.Fail("Kupon bulunamadı.");
        Coupons.Remove(coupon);
        await _uow.SaveChangesAsync();
        return OperationResult.Ok("Kupon silindi.");
    }

    public async Task<OperationResult<Coupon>> ValidateAsync(string code, decimal total)
    {
        code = code.Trim().ToUpperInvariant();
        var coupon = (await Coupons.ListAsync(c => c.Code == code)).FirstOrDefault();
        if (coupon == null || !coupon.IsActive || coupon.ExpiresAt.Date < DateTime.Today)
            return new(false, "Kupon geçersiz veya süresi dolmuş.", null);
        if (total < coupon.MinTotal)
            return new(false, $"Bu kupon {coupon.MinTotal:N0} ₺ ve üzeri sepetlerde geçerlidir.", null);
        return new(true, "Kupon geçerli.", coupon);
    }
}
