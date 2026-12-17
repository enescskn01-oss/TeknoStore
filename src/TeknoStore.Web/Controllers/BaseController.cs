using Microsoft.AspNetCore.Mvc;
using TeknoStore.Core.Models;

namespace TeknoStore.Web.Controllers;

public abstract class BaseController : Controller
{
    protected void Notify(OperationResult result) => Notify(result.Success, result.Message);

    protected void Notify(bool success, string message)
    {
        TempData["Message"] = message;
        TempData["MessageType"] = success ? "success" : "danger";
    }
}
