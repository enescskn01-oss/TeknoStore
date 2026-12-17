using System.Text.Json;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using TeknoStore.Core.Entities;

namespace TeknoStore.Data;

public static class SeedData
{
    private record CatalogItem(string c, string n, string b, decimal p, decimal? o, string i);

    private static readonly (string Key, string Name, string Description)[] Categories =
    {
        ("Telefon", "Cep Telefonu", "Akıllı telefonlar"),
        ("Laptop", "Laptop", "Dizüstü ve oyuncu bilgisayarları"),
        ("Tablet", "Tablet", "Android tabletler ve iPad"),
        ("Televizyon", "Televizyon", "4K ve akıllı televizyonlar"),
        ("Monitor", "Monitör", "Oyuncu ve ofis monitörleri"),
        ("Kulaklik", "Kulaklık", "Kablosuz ve kablolu kulaklıklar"),
        ("Saat", "Akıllı Saat", "Giyilebilir teknoloji"),
        ("Hoparlor", "Hoparlör", "Bluetooth ve parti hoparlörleri"),
        ("Konsol", "Oyun Konsolu", "Konsollar ve el konsolları"),
        ("Kamera", "Fotoğraf Makinesi", "Dijital ve anlık fotoğraf makineleri"),
        ("Klavye", "Klavye", "Klavye ve klavye-mouse setleri"),
        ("Mouse", "Mouse", "Oyuncu mouseları"),
        ("Supurge", "Robot Süpürge", "Akıllı ev temizliği"),
        ("Kahve", "Kahve Makinesi", "Espresso ve Türk kahvesi makineleri")
    };

    public static async Task RunAsync(AppDbContext context, UserManager<ApplicationUser> users,
        RoleManager<IdentityRole> roles, IConfiguration config)
    {
        foreach (var role in new[] { Roles.Admin, Roles.Customer })
            if (!await roles.RoleExistsAsync(role))
                await roles.CreateAsync(new IdentityRole(role));

        await EnsureUserAsync(users, config["SeedAdmin:Email"], config["SeedAdmin:Password"], "Site Yöneticisi", Roles.Admin);

        if (await context.Categories.AnyAsync()) return;

        var random = new Random(42);
        var products = await AddCatalogAsync(context, random);
        var customers = await AddCustomersAsync(users, config, random);
        if (customers.Count == 0) return;

        AddOrders(context, products, customers, random);
        AddReviews(context, products, customers, random);
        foreach (var customer in customers.Take(8))
            foreach (var product in products.OrderBy(_ => random.Next()).Take(customer == customers[0] ? 8 : 3))
                context.Favorites.Add(new Favorite { UserId = customer.Id, ProductId = product.Id });

        context.Coupons.AddRange(
            new Coupon { Code = "HOSGELDIN10", Percent = 10, MinTotal = 1000, ExpiresAt = DateTime.Today.AddYears(1) },
            new Coupon { Code = "TEKNO5", Percent = 5, MinTotal = 0, ExpiresAt = DateTime.Today.AddYears(1) },
            new Coupon { Code = "BUYUK15", Percent = 15, MinTotal = 50000, ExpiresAt = DateTime.Today.AddMonths(3) },
            new Coupon { Code = "YAZ20", Percent = 20, MinTotal = 0, ExpiresAt = DateTime.Today.AddMonths(-3) });
        await context.SaveChangesAsync();
    }

    private static async Task<ApplicationUser?> EnsureUserAsync(UserManager<ApplicationUser> users,
        string? email, string? password, string fullName, string role, DateTime? registeredAt = null)
    {
        if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(password)) return null;
        var existing = await users.FindByEmailAsync(email);
        if (existing != null) return existing;

        var user = new ApplicationUser
        {
            UserName = email, Email = email, FullName = fullName, EmailConfirmed = true,
            RegisteredAt = registeredAt ?? DateTime.Now
        };
        if (!(await users.CreateAsync(user, password)).Succeeded) return null;
        await users.AddToRoleAsync(user, role);
        return user;
    }

    private static async Task<List<Product>> AddCatalogAsync(AppDbContext context, Random random)
    {
        var categories = Categories.Select((c, i) => (c.Key, Entity: new Category
        { Name = c.Name, Description = c.Description, SortOrder = i })).ToDictionary(x => x.Key, x => x.Entity);
        context.Categories.AddRange(categories.Values);

        await using var stream = typeof(SeedData).Assembly.GetManifestResourceStream("katalog.json")!;
        var items = await JsonSerializer.DeserializeAsync<List<CatalogItem>>(stream) ?? new();

        var products = new List<Product>();
        foreach (var item in items)
        {
            var category = categories[item.c];
            var stock = random.Next(100) switch { < 4 => 0, < 12 => random.Next(1, 5), _ => random.Next(8, 60) };
            var product = new Product
            {
                Name = item.n, Brand = item.b, Category = category, Price = item.p, OldPrice = item.o,
                Stock = stock, ImageUrl = $"/img/urunler/{item.i}.jpg",
                IsFeatured = random.Next(8) == 0,
                CreatedAt = DateTime.Now.AddDays(-random.Next(0, 180)),
                Description = Describe(item.n, item.b, category.Name),
                Specs = ExtractSpecs(item.n, item.b, category.Name)
            };

            if (product.OldPrice == null && random.Next(100) < 22)
                product.OldPrice = Math.Ceiling(product.Price * (1 + random.Next(6, 22) / 100m) / 10) * 10 - 1;
            products.Add(product);
        }
        context.Products.AddRange(products);
        await context.SaveChangesAsync();
        return products;
    }

    private static string Describe(string name, string brand, string category) =>
        $"{brand} markasının {category.ToLower(new System.Globalization.CultureInfo("tr-TR"))} kategorisindeki {name} modeli. " +
        "Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.";

    private static string ExtractSpecs(string name, string brand, string category)
    {
        var lines = new List<string> { $"Marka: {brand}", $"Kategori: {category}" };
        void Add(string label, string pattern, Func<Match, string> value)
        {
            var match = Regex.Match(name, pattern, RegexOptions.IgnoreCase);
            if (match.Success) lines.Add($"{label}: {value(match)}");
        }
        var memory = Regex.Match(name, @"(\d{1,2})\s?/\s?(\d{2,4})\s?G(B)?", RegexOptions.IgnoreCase);
        if (memory.Success)
        {
            lines.Add($"RAM: {memory.Groups[1].Value} GB");
            lines.Add($"Depolama: {memory.Groups[2].Value} GB");
        }
        else
        {
            Add("RAM", @"(\d{1,2})\s?GB\s?RAM", m => m.Groups[1].Value + " GB");
            Add("Depolama", @"(\d{3})\s?GB(?!\s?RAM)|(\d)\s?TB", m => m.Value.ToUpperInvariant());
        }
        Add("Ekran boyutu", @"(\d{1,2}([.,]\d)?)\s?(inç|""|'')", m => m.Groups[1].Value + " inç");
        Add("Yenileme hızı", @"(\d{2,3})\s?Hz", m => m.Groups[1].Value + " Hz");
        Add("Bağlantı", @"Bluetooth|Kablosuz|Wireless|Kablolu|USB", m => m.Value);
        Add("Renk", @"\b(Siyah|Beyaz|Gri|Mavi|Gümüş|Pembe|Mor|Yeşil|Bej|Kırmızı|Lacivert|Antrasit|Turuncu|Lavanta)\b", m => m.Value);
        lines.Add("Garanti: 2 yıl");
        return string.Join("\n", lines);
    }

    private static async Task<List<ApplicationUser>> AddCustomersAsync(UserManager<ApplicationUser> users,
        IConfiguration config, Random random)
    {
        var customers = new List<ApplicationUser>();
        var password = config["SeedCustomer:Password"];
        var demo = await EnsureUserAsync(users, config["SeedCustomer:Email"], password, "Deniz Korkmaz",
            Roles.Customer, DateTime.Now.AddDays(-200));
        if (demo != null) customers.Add(demo);

        string[] names =
        {
            "Ayşe Yılmaz", "Mehmet Kaya", "Zeynep Demir", "Ahmet Çelik", "Elif Şahin", "Mustafa Yıldız",
            "Fatma Aydın", "Emre Arslan", "Merve Doğan", "Burak Kılıç", "Selin Aslan", "Can Çetin",
            "Büşra Kara", "Oğuz Koç", "Ece Kurt", "Hakan Özkan", "Derya Şimşek", "Kerem Polat",
            "Gizem Acar", "Serkan Güneş", "Ceren Aktaş", "Yusuf Erdem", "İrem Tekin", "Barış Uçar"
        };
        for (var i = 0; i < names.Length; i++)
        {
            var user = await EnsureUserAsync(users, EmailFor(names[i]), password, names[i],
                Roles.Customer, DateTime.Now.AddDays(-random.Next(5, 300)));
            if (user != null) customers.Add(user);
        }
        return customers;
    }

    private static string EmailFor(string name) =>
        new string(name.ToLower(new System.Globalization.CultureInfo("tr-TR")).Select(c => c switch
        {
            'ç' => 'c', 'ğ' => 'g', 'ı' => 'i', 'ö' => 'o', 'ş' => 's', 'ü' => 'u', ' ' => '.', _ => c
        }).ToArray()) + "@mail.local";

    private static void AddOrders(AppDbContext context, List<Product> products,
        List<ApplicationUser> customers, Random random)
    {
        string[] cities = { "Konya", "İstanbul", "Ankara", "İzmir", "Antalya", "Bursa", "Kayseri", "Eskişehir" };
        string[] streets =
        {
            "Cumhuriyet Mah. Atatürk Cad.", "Yeni Mah. Gül Sok.", "Bahçelievler Mah. 7. Cad.", "Fatih Mah. Çınar Sok.",
            "Zafer Mah. İstasyon Cad.", "Barış Mah. Lale Sok.", "Hürriyet Mah. İnönü Cad.", "Kültür Mah. Menekşe Sok."
        };
        var popular = products.OrderBy(_ => random.Next()).Take(40).ToList();

        for (var n = 0; n < 220; n++)
        {
            var customer = n < 6 ? customers[0] : customers[random.Next(customers.Count)];
            var daysAgo = n < 40 ? random.Next(0, 8) : random.Next(0, 90);
            var date = DateTime.Today.AddDays(-daysAgo).AddMinutes(random.Next(0, 1439));
            if (date > DateTime.Now) date = DateTime.Now.AddMinutes(-random.Next(1, 120));

            var status = random.Next(100) < 7 ? OrderStatus.IptalEdildi
                : daysAgo > 6 ? OrderStatus.TeslimEdildi
                : daysAgo > 2 ? OrderStatus.Kargoda : OrderStatus.Hazirlaniyor;

            var order = new Order
            {
                UserId = customer.Id, FullName = customer.FullName, Phone = $"05{random.Next(30, 56)} {random.Next(100, 1000)} {random.Next(10, 100)} {random.Next(10, 100)}",
                City = cities[random.Next(cities.Length)], Address = $"{streets[random.Next(streets.Length)]} No: {random.Next(1, 90)}",
                CreatedAt = date, Status = status, CardLast4 = random.Next(1000, 10000).ToString(),
                PaymentReference = $"TRX-{random.Next(0x10000, 0xFFFFF):X5}{n:X5}"
            };

            var count = random.Next(100) < 70 ? 1 : random.Next(2, 4);
            var chosen = Enumerable.Range(0, count)
                .Select(_ => random.Next(2) == 0 ? popular[random.Next(popular.Count)] : products[random.Next(products.Count)])
                .Distinct();
            foreach (var product in chosen)
            {
                var quantity = product.Price < 3000 ? random.Next(1, 4) : 1;
                order.Items.Add(new OrderItem
                { ProductId = product.Id, ProductName = product.Name, UnitPrice = product.Price, Quantity = quantity });
                if (status != OrderStatus.IptalEdildi) product.SoldCount += quantity;
            }
            order.Total = order.Items.Sum(i => i.UnitPrice * i.Quantity);
            context.Orders.Add(order);
        }
    }

    private static void AddReviews(AppDbContext context, List<Product> products,
        List<ApplicationUser> customers, Random random)
    {
        var comments = new Dictionary<int, string[]>
        {
            [5] = new[] { "Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.", "Hızlı kargo, sağlam paketleme. Çok memnunum.",
                "Fiyatına göre performansı harika.", "İki haftadır kullanıyorum, hiçbir sorun yaşamadım.", "Hediye aldım, çok beğenildi." },
            [4] = new[] { "Genel olarak memnunum, ufak eksikleri var.", "Kalitesi güzel, kargo biraz geç geldi.",
                "Fiyat performans ürünü, tavsiye ederim.", "Kullanımı kolay, malzeme kalitesi iyi." },
            [3] = new[] { "İdare eder, beklentim biraz daha yüksekti.", "Ortalama bir ürün, indirimdeyken alınır.",
                "İşimi görüyor ama daha iyisi olabilirdi." },
            [2] = new[] { "Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.", "Beklediğim performansı alamadım." }
        };

        foreach (var product in products)
        {
            var count = random.Next(0, 8);
            var reviewers = customers.OrderBy(_ => random.Next()).Take(count).ToList();
            var total = 0;
            foreach (var user in reviewers)
            {
                var rating = random.Next(100) switch { < 55 => 5, < 85 => 4, < 95 => 3, _ => 2 };
                total += rating;
                context.Reviews.Add(new Review
                {
                    ProductId = product.Id, UserId = user.Id, UserName = user.FullName, Rating = rating,
                    Comment = comments[rating][random.Next(comments[rating].Length)],
                    CreatedAt = DateTime.Now.AddDays(-random.Next(0, 90)).AddMinutes(-random.Next(0, 1400))
                });
            }
            product.RatingCount = reviewers.Count;
            product.RatingAverage = reviewers.Count == 0 ? 0 : Math.Round((double)total / reviewers.Count, 1);
        }
    }
}
