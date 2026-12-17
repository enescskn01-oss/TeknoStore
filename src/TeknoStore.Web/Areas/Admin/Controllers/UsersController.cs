using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Models;
using TeknoStore.Web.ViewModels;

namespace TeknoStore.Web.Areas.Admin.Controllers;

public class UsersController : AdminControllerBase
{
    private readonly UserManager<ApplicationUser> _users;
    public UsersController(UserManager<ApplicationUser> users) => _users = users;

    public async Task<IActionResult> Index(int page = 1)
    {
        const int size = 15;
        var total = _users.Users.Count();
        page = Math.Clamp(page, 1, Math.Max(1, (int)Math.Ceiling(total / (double)size)));

        var me = _users.GetUserId(User);
        var rows = new List<UserRow>();
        foreach (var u in _users.Users.OrderBy(u => u.Email).Skip((page - 1) * size).Take(size).ToList())
        {
            var roles = await _users.GetRolesAsync(u);
            rows.Add(new UserRow(u.Id, u.Email ?? "", u.FullName, string.Join(", ", roles),
                roles.Contains(Roles.Admin), u.Id == me));
        }
        return View(new PagedResult<UserRow>(rows, total, page, size));
    }

    [HttpPost]
    public async Task<IActionResult> ToggleAdmin(string id)
    {
        var user = await _users.FindByIdAsync(id);
        if (user == null) return NotFound();
        if (user.Id == _users.GetUserId(User))
        {
            Notify(false, "Kendi yönetici yetkinizi değiştiremezsiniz.");
            return RedirectToAction(nameof(Index));
        }

        var isAdmin = await _users.IsInRoleAsync(user, Roles.Admin);
        var result = isAdmin
            ? await _users.RemoveFromRoleAsync(user, Roles.Admin)
            : await _users.AddToRoleAsync(user, Roles.Admin);
        await _users.UpdateSecurityStampAsync(user);
        Notify(result.Succeeded, result.Succeeded ? "Üye yetkisi güncellendi." : "Yetki güncellenemedi.");
        return RedirectToAction(nameof(Index));
    }
}
