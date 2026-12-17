# TeknoStore — E-Ticaret Projesi

Teknoloji ürünleri satan bir e-ticaret sitesi ve REST API.
**ASP.NET Core 8 (MVC + Web API) · Entity Framework Core 8 · SQL Server · ASP.NET Core Identity · Bootstrap 5**

---

## 1. Projeyi çalıştırma

`baslat.bat` dosyasına **çift tıklayın**. Sırasıyla görselleri kontrol eder, projeyi derler, veritabanını hazırlar,
iki sunucuyu açar ve hazır olunca tarayıcıda mağaza ile Swagger'ı kendiliğinden açar.

| | Adres |
|---|---|
| Mağaza | http://localhost:5100 |
| Yönetim paneli | http://localhost:5100/Admin |
| API (Swagger) | http://localhost:5200/swagger |

- Gerekenler: .NET 8 SDK, SQL Server. İlk çalıştırmada internet gerekir (paket ve görsel indirme).
- Kapatmak için siyah pencereyi kapatın. Arkadaki küçük API penceresi sonraki çalıştırmada otomatik kapatılır.
- SQL Express kullanılan bilgisayarda iki `appsettings.json` dosyasında `Server=localhost\SQLEXPRESS` yazın.
- Sorun olursa ayrıntılar `kurulum.log` dosyasındadır.

### Veritabanı
Proje tek veritabanı kullanır: `TeknoStoreV2`. `baslat.bat` onu kendisi oluşturur.
Elle kurmak için `TeknoStore_veritabani.sql` dosyasını SSMS'te açıp **F5**'e basın; veritabanını, tabloları ve
örnek verileri oluşturur. Veritabanı zaten varsa hiçbir şeyi değiştirmez.

### Deneme bilgileri

| | |
|---|---|
| Yönetici | `admin@teknostore.local` / `Admin123!` |
| Müşteri | `musteri@teknostore.local` / `Musteri123!` (siparişleri ve favorileri hazır) |
| Kuponlar | `TEKNO5` (%5), `HOSGELDIN10` (%10, en az 1.000 ₺), `BUYUK15` (%15, en az 50.000 ₺), `YAZ20` (süresi dolmuş) |
| Test kartı | `4242 4242 4242 4242`, ileri bir tarih, herhangi 3 haneli CVV |
| API anahtarı | `teknostore-gelistirme-anahtari` |

---