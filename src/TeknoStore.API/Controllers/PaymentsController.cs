using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.API.Controllers;

[ApiController]
[Route("api/payments")]
public class PaymentsController : ControllerBase
{
    private readonly IPaymentService _payment;
    public PaymentsController(IPaymentService payment) => _payment = payment;

    [HttpPost("verify")]
    public async Task<IActionResult> Verify(PaymentRequest request)
    {
        var result = await _payment.ChargeAsync(request);
        return result.Success ? Ok(result) : BadRequest(result);
    }
}
