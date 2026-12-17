using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;
using TeknoStore.Web.ViewModels;

namespace TeknoStore.Web.Areas.Admin.Controllers;

public class CouponsController : AdminControllerBase
{
    private readonly ICouponService _coupons;
    public CouponsController(ICouponService coupons) => _coupons = coupons;

    public async Task<IActionResult> Index() => View(await _coupons.GetAllAsync());

    public IActionResult Create() => View("Form", new CouponFormViewModel());

    public async Task<IActionResult> Edit(int id)
    {
        var c = await _coupons.GetAsync(id);
        if (c == null) return NotFound();
        return View("Form", new CouponFormViewModel
        { Id = c.Id, Code = c.Code, Percent = c.Percent, MinTotal = c.MinTotal, ExpiresAt = c.ExpiresAt, IsActive = c.IsActive });
    }

    [HttpPost]
    public async Task<IActionResult> Save(CouponFormViewModel model)
    {
        if (ModelState.IsValid)
        {
            var result = await _coupons.SaveAsync(new Coupon
            {
                Id = model.Id, Code = model.Code, Percent = model.Percent, MinTotal = model.MinTotal,
                ExpiresAt = model.ExpiresAt, IsActive = model.IsActive
            });
            if (result.Success)
            {
                Notify(result);
                return RedirectToAction(nameof(Index));
            }
            ModelState.AddModelError("", result.Message);
        }
        return View("Form", model);
    }

    [HttpPost]
    public async Task<IActionResult> Delete(int id)
    {
        Notify(await _coupons.DeleteAsync(id));
        return RedirectToAction(nameof(Index));
    }
}
