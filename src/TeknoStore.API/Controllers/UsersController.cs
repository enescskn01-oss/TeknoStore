using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;

namespace TeknoStore.API.Controllers;

[ApiController]
[ApiKey]
[Route("api/users")]
public class UsersController : ControllerBase
{
    private readonly UserManager<ApplicationUser> _users;
    public UsersController(UserManager<ApplicationUser> users) => _users = users;

    [HttpGet]
    public async Task<IActionResult> List()
    {
        var rows = new List<object>();
        foreach (var u in _users.Users.OrderBy(u => u.Email).ToList())
            rows.Add(new { u.Id, u.Email, u.FullName, u.RegisteredAt, roles = await _users.GetRolesAsync(u) });
        return Ok(rows);
    }

    [HttpPost("{id}/toggle-admin")]
    public async Task<IActionResult> ToggleAdmin(string id)
    {
        var user = await _users.FindByIdAsync(id);
        if (user == null) return NotFound();

        var isAdmin = await _users.IsInRoleAsync(user, Roles.Admin);
        if (isAdmin && (await _users.GetUsersInRoleAsync(Roles.Admin)).Count == 1)
            return BadRequest(new { message = "Son yöneticinin yetkisi kaldırılamaz." });

        var result = isAdmin
            ? await _users.RemoveFromRoleAsync(user, Roles.Admin)
            : await _users.AddToRoleAsync(user, Roles.Admin);
        if (!result.Succeeded) return BadRequest(new { message = "Yetki güncellenemedi." });
        await _users.UpdateSecurityStampAsync(user);
        return Ok(new { isAdmin = !isAdmin });
    }
}
