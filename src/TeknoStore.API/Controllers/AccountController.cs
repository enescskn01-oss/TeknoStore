using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;

namespace TeknoStore.API.Controllers;

public record RegisterInput([Required, StringLength(100)] string FullName, [Required, EmailAddress] string Email,
    [Required, MinLength(6)] string Password);

public record LoginInput([Required, EmailAddress] string Email, [Required] string Password);

public record ProfileInput([Required, StringLength(100)] string FullName);

public record PasswordInput([Required] string CurrentPassword, [Required, MinLength(6)] string NewPassword);

[ApiController]
[Route("api/account")]
public class AccountController : ControllerBase
{
    private readonly UserManager<ApplicationUser> _users;
    private readonly SignInManager<ApplicationUser> _signIn;

    public AccountController(UserManager<ApplicationUser> users, SignInManager<ApplicationUser> signIn)
    {
        _users = users;
        _signIn = signIn;
    }

    [HttpPost("register")]
    public async Task<IActionResult> Register(RegisterInput input)
    {
        var user = new ApplicationUser { UserName = input.Email, Email = input.Email, FullName = input.FullName };
        var result = await _users.CreateAsync(user, input.Password);
        if (!result.Succeeded) return BadRequest(new { message = string.Join(" ", result.Errors.Select(e => e.Description)) });

        await _users.AddToRoleAsync(user, Roles.Customer);
        await _signIn.SignInAsync(user, isPersistent: false);
        return Ok(new { message = "Üyelik oluşturuldu.", user.Email });
    }

    [HttpPost("login")]
    public async Task<IActionResult> Login(LoginInput input)
    {
        var result = await _signIn.PasswordSignInAsync(input.Email, input.Password, false, lockoutOnFailure: true);
        return result.Succeeded
            ? Ok(new { message = "Giriş yapıldı." })
            : Unauthorized(new { message = "E-posta veya şifre hatalı." });
    }

    [HttpPost("logout")]
    public async Task<IActionResult> Logout()
    {
        await _signIn.SignOutAsync();
        HttpContext.Session.Clear();
        return Ok(new { message = "Çıkış yapıldı." });
    }

    [Authorize, HttpGet("me")]
    public async Task<IActionResult> Me()
    {
        var user = await _users.GetUserAsync(User);
        if (user == null) return Unauthorized();
        return Ok(new { user.FullName, user.Email, roles = await _users.GetRolesAsync(user), user.RegisteredAt });
    }

    [Authorize, HttpPut("me")]
    public async Task<IActionResult> Update(ProfileInput input)
    {
        var user = await _users.GetUserAsync(User);
        if (user == null) return Unauthorized();
        user.FullName = input.FullName;
        await _users.UpdateAsync(user);
        return NoContent();
    }

    [Authorize, HttpPost("change-password")]
    public async Task<IActionResult> ChangePassword(PasswordInput input)
    {
        var user = await _users.GetUserAsync(User);
        if (user == null) return Unauthorized();
        var result = await _users.ChangePasswordAsync(user, input.CurrentPassword, input.NewPassword);
        if (!result.Succeeded) return BadRequest(new { message = string.Join(" ", result.Errors.Select(e => e.Description)) });
        await _signIn.RefreshSignInAsync(user);
        return NoContent();
    }
}
