using System.Reflection;
using Microsoft.AspNetCore.Authorization;
using Microsoft.OpenApi.Models;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace TeknoStore.API;

public class SecurityOperationFilter : IOperationFilter
{
    public void Apply(OpenApiOperation operation, OperationFilterContext context)
    {
        var attributes = context.MethodInfo.GetCustomAttributes(true)
            .Concat(context.MethodInfo.DeclaringType!.GetCustomAttributes(true)).ToList();

        if (attributes.OfType<ApiKeyAttribute>().Any())
        {
            var reference = new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference { Type = ReferenceType.SecurityScheme, Id = "ApiKey" }
            };
            operation.Security.Add(new OpenApiSecurityRequirement { [reference] = Array.Empty<string>() });
        }
        else if (attributes.OfType<AuthorizeAttribute>().Any())
            operation.Summary = $"{operation.Summary} (üye girişi gerekir)".Trim();
    }
}
