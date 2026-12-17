using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Entities;
using TeknoStore.Core.Interfaces;

namespace TeknoStore.API.Controllers;

public record ReviewInput(int ProductId, [Range(1, 5)] int Rating, [Required, StringLength(500, MinimumLength = 3)] string Comment);

[ApiController]
[Route("api/reviews")]
public class ReviewsController : ControllerBase
{
    private readonly IReviewService _reviews;
    private readonly UserManager<ApplicationUser> _users;

    public ReviewsController(IReviewService reviews, UserManager<ApplicationUser> users)
    {
        _reviews = reviews;
        _users = users;
    }

    [HttpGet("product/{productId:int}")]
    public async Task<IEnumerable<ReviewDto>> ForProduct(int productId) =>
        (await _reviews.GetForProductAsync(productId)).Select(ReviewDto.From);

    [HttpGet("latest")]
    public async Task<IEnumerable<ReviewDto>> Latest(int count = 20) =>
        (await _reviews.GetLatestAsync(Math.Clamp(count, 1, 100))).Select(ReviewDto.From);

    [Authorize, HttpPost]
    public async Task<IActionResult> Save(ReviewInput input)
    {
        var user = await _users.GetUserAsync(User);
        if (user == null) return Unauthorized();
        var result = await _reviews.SaveAsync(input.ProductId, user.Id, user.FullName, input.Rating, input.Comment);
        return result.Success ? Ok(new { result.Message }) : BadRequest(new { result.Message });
    }

    [ApiKey, HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        var result = await _reviews.DeleteAsync(id);
        return result.Success ? Ok(new { result.Message }) : NotFound(new { result.Message });
    }
}
