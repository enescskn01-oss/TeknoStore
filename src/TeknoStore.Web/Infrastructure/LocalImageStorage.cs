using TeknoStore.Core.Interfaces;

namespace TeknoStore.Web.Infrastructure;

public class LocalImageStorage : IImageStorage
{
    private const int MaxBytes = 2 * 1024 * 1024;
    private readonly string _root;

    public LocalImageStorage(IWebHostEnvironment env, IConfiguration config) =>
        _root = config["ImageRoot"] is { Length: > 0 } path
            ? Path.GetFullPath(path, env.ContentRootPath)
            : env.WebRootPath;

    public async Task<string?> SaveAsync(Stream content, string fileName)
    {
        using var buffer = new MemoryStream();
        await content.CopyToAsync(buffer);
        var data = buffer.ToArray();
        var ext = Path.GetExtension(fileName).ToLowerInvariant();
        if (data.Length is < 12 or > MaxBytes || !HasValidSignature(data, ext)) return null;

        var folder = Path.Combine(_root, "uploads");
        Directory.CreateDirectory(folder);
        var name = Guid.NewGuid().ToString("N") + ext;
        await File.WriteAllBytesAsync(Path.Combine(folder, name), data);
        return "/uploads/" + name;
    }

    private static bool HasValidSignature(byte[] d, string ext) => ext switch
    {
        ".jpg" or ".jpeg" => d[0] == 0xFF && d[1] == 0xD8,
        ".png" => d[0] == 0x89 && d[1] == 0x50 && d[2] == 0x4E && d[3] == 0x47,
        ".webp" => d[0] == 'R' && d[1] == 'I' && d[2] == 'F' && d[3] == 'F' && d[8] == 'W' && d[9] == 'E',
        _ => false
    };
}
