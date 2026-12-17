using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.Web.Controllers;

[Authorize]
public class FavoritesController : BaseController
{
    private readonly IFavoriteService _favorites;
    private readonly UserManager<ApplicationUser> _users;

    public FavoritesController(IFavoriteService favorites, UserManager<ApplicationUser> users)
    {
        _favorites = favorites;
        _users = users;
    }

    public async Task<IActionResult> Index(int page = 1) =>
        View(await _favorites.GetPagedAsync(_users.GetUserId(User)!, page, 12));

    [HttpPost]
    public async Task<IActionResult> Toggle(int productId, string? returnUrl)
    {
        var added = await _favorites.ToggleAsync(_users.GetUserId(User)!, productId);
        Notify(true, added ? "Ürün favorilerinize eklendi." : "Ürün favorilerinizden çıkarıldı.");
        return Url.IsLocalUrl(returnUrl) ? LocalRedirect(returnUrl!) : RedirectToAction(nameof(Index));
    }
}
