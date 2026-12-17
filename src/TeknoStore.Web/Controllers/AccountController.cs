using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Web.ViewModels;

namespace TeknoStore.Web.Controllers;

public class AccountController : BaseController
{
    private readonly UserManager<ApplicationUser> _users;
    private readonly SignInManager<ApplicationUser> _signIn;

    public AccountController(UserManager<ApplicationUser> users, SignInManager<ApplicationUser> signIn)
    {
        _users = users;
        _signIn = signIn;
    }

    public IActionResult Register() => View(new RegisterViewModel());

    [HttpPost]
    public async Task<IActionResult> Register(RegisterViewModel model)
    {
        if (!ModelState.IsValid) return View(model);

        var user = new ApplicationUser { UserName = model.Email, Email = model.Email, FullName = model.FullName };
        var result = await _users.CreateAsync(user, model.Password);
        if (!result.Succeeded)
        {
            foreach (var error in result.Errors) ModelState.AddModelError("", error.Description);
            return View(model);
        }

        await _users.AddToRoleAsync(user, Roles.Customer);
        await _signIn.SignInAsync(user, isPersistent: false);
        Notify(true, "Hoş geldiniz, üyeliğiniz oluşturuldu.");
        return RedirectToAction("Index", "Home");
    }

    public IActionResult Login(string? returnUrl = null)
    {
        ViewData["ReturnUrl"] = returnUrl;
        return View(new LoginViewModel());
    }

    [HttpPost]
    public async Task<IActionResult> Login(LoginViewModel model, string? returnUrl = null)
    {
        ViewData["ReturnUrl"] = returnUrl;
        if (!ModelState.IsValid) return View(model);

        var result = await _signIn.PasswordSignInAsync(model.Email, model.Password, model.RememberMe, lockoutOnFailure: true);
        if (result.Succeeded)
            return Url.IsLocalUrl(returnUrl) ? LocalRedirect(returnUrl!) : RedirectToAction("Index", "Home");

        ModelState.AddModelError("", result.IsLockedOut
            ? "Çok fazla hatalı deneme. Birkaç dakika sonra tekrar deneyin."
            : "E-posta veya şifre hatalı.");
        return View(model);
    }

    [HttpPost]
    public async Task<IActionResult> Logout()
    {
        await _signIn.SignOutAsync();
        HttpContext.Session.Clear();
        return RedirectToAction("Index", "Home");
    }

    [Authorize]
    public async Task<IActionResult> Profile()
    {
        var user = await _users.GetUserAsync(User);
        if (user == null) return Challenge();
        return View(new ProfileViewModel { Email = user.Email ?? "", FullName = user.FullName });
    }

    [Authorize, HttpPost]
    public async Task<IActionResult> Profile(ProfileViewModel model)
    {
        var user = await _users.GetUserAsync(User);
        if (user == null) return Challenge();
        model.Email = user.Email ?? "";
        if (!ModelState.IsValid) return View(model);

        user.FullName = model.FullName;
        await _users.UpdateAsync(user);
        Notify(true, "Bilgileriniz güncellendi.");
        return RedirectToAction(nameof(Profile));
    }

    [Authorize]
    public IActionResult ChangePassword() => View(new ChangePasswordViewModel());

    [Authorize, HttpPost]
    public async Task<IActionResult> ChangePassword(ChangePasswordViewModel model)
    {
        var user = await _users.GetUserAsync(User);
        if (user == null) return Challenge();
        if (!ModelState.IsValid) return View(model);

        var result = await _users.ChangePasswordAsync(user, model.CurrentPassword, model.NewPassword);
        if (!result.Succeeded)
        {
            foreach (var error in result.Errors) ModelState.AddModelError("", error.Description);
            return View(model);
        }
        await _signIn.RefreshSignInAsync(user);
        Notify(true, "Şifreniz değiştirildi.");
        return RedirectToAction(nameof(Profile));
    }

    public IActionResult AccessDenied() => View();
}
