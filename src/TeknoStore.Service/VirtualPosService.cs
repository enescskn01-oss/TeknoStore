using TeknoStore.Core.Interfaces;
using TeknoStore.Core.Models;

namespace TeknoStore.Service;

public class VirtualPosService : IPaymentService
{
    private const string ApprovedCard = "4242424242424242";

    public Task<PaymentResult> ChargeAsync(PaymentRequest r)
    {
        var number = new string((r.CardNumber ?? "").Where(c => !char.IsWhiteSpace(c)).ToArray());

        if (number != ApprovedCard)
            return Fail("Ödeme onaylanmadı. Lütfen kart bilgilerinizi kontrol edin.");

        var now = DateTime.Now;
        if (r.ExpiryMonth is < 1 or > 12 || r.ExpiryYear < now.Year ||
            (r.ExpiryYear == now.Year && r.ExpiryMonth < now.Month))
            return Fail("Kartın son kullanma tarihi geçersiz.");

        if (r.Cvv is null || r.Cvv.Length != 3 || !r.Cvv.All(char.IsDigit))
            return Fail("CVV 3 haneli olmalıdır.");

        var reference = "TRX-" + Guid.NewGuid().ToString("N")[..10].ToUpperInvariant();
        return Task.FromResult(new PaymentResult(true, "Ödeme onaylandı.", reference));
    }

    private static Task<PaymentResult> Fail(string message) =>
        Task.FromResult(new PaymentResult(false, message, ""));
}
