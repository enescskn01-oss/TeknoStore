using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.API.Controllers;

public record CouponCheckInput([Required] string Code, decimal Total);

[ApiController]
[Route("api/coupons")]
public class CouponsController : ControllerBase
{
    private readonly ICouponService _coupons;
    public CouponsController(ICouponService coupons) => _coupons = coupons;

    [ApiKey, HttpGet]
    public async Task<IEnumerable<CouponDto>> List() => (await _coupons.GetAllAsync()).Select(CouponDto.From);

    [ApiKey, HttpGet("{id:int}")]
    public async Task<ActionResult<CouponDto>> Get(int id)
    {
        var c = await _coupons.GetAsync(id);
        return c == null ? NotFound() : CouponDto.From(c);
    }

    [HttpPost("validate")]
    public async Task<IActionResult> Validate(CouponCheckInput input)
    {
        var result = await _coupons.ValidateAsync(input.Code, input.Total);
        return result.Success
            ? Ok(new { result.Message, result.Data!.Percent })
            : BadRequest(new { result.Message });
    }

    [ApiKey, HttpPost]
    public async Task<IActionResult> Create(CouponInput input)
    {
        var coupon = input.ToEntity();
        var result = await _coupons.SaveAsync(coupon);
        if (!result.Success) return BadRequest(new { result.Message });
        return CreatedAtAction(nameof(Get), new { id = coupon.Id }, CouponDto.From(coupon));
    }

    [ApiKey, HttpPut("{id:int}")]
    public async Task<IActionResult> Update(int id, CouponInput input)
    {
        if (await _coupons.GetAsync(id) == null) return NotFound();
        var result = await _coupons.SaveAsync(input.ToEntity(id));
        return result.Success ? NoContent() : BadRequest(new { result.Message });
    }

    [ApiKey, HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        var result = await _coupons.DeleteAsync(id);
        return result.Success ? Ok(new { result.Message }) : NotFound(new { result.Message });
    }
}
