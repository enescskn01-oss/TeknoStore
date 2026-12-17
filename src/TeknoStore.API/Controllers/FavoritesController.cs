using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.API.Controllers;

[ApiController]
[Authorize]
[Route("api/favorites")]
public class FavoritesController : ControllerBase
{
    private readonly IFavoriteService _favorites;
    private readonly UserManager<ApplicationUser> _users;

    public FavoritesController(IFavoriteService favorites, UserManager<ApplicationUser> users)
    {
        _favorites = favorites;
        _users = users;
    }

    [HttpGet]
    public async Task<IEnumerable<ProductDto>> List() =>
        (await _favorites.GetAsync(_users.GetUserId(User)!)).Select(ProductDto.From);

    [HttpPost("{productId:int}")]
    public async Task<IActionResult> Toggle(int productId)
    {
        var added = await _favorites.ToggleAsync(_users.GetUserId(User)!, productId);
        return Ok(new { isFavorite = added });
    }
}
