SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO
USE [master];
GO
IF DB_ID(N'TeknoStoreV2') IS NOT NULL
BEGIN
    RAISERROR(N'TeknoStoreV2 zaten var, dosya mevcut veritabaninin uzerine yazmaz.', 16, 1);
    SET NOEXEC ON;
END
GO
CREATE DATABASE [TeknoStoreV2];
GO
USE [TeknoStoreV2];
GO
IF OBJECT_ID(N'[__EFMigrationsHistory]') IS NULL
BEGIN
    CREATE TABLE [__EFMigrationsHistory] (
        [MigrationId] nvarchar(150) NOT NULL,
        [ProductVersion] nvarchar(32) NOT NULL,
        CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId])
    );
END;
GO

BEGIN TRANSACTION;
GO

CREATE TABLE [AspNetRoles] (
    [Id] nvarchar(450) NOT NULL,
    [Name] nvarchar(256) NULL,
    [NormalizedName] nvarchar(256) NULL,
    [ConcurrencyStamp] nvarchar(max) NULL,
    CONSTRAINT [PK_AspNetRoles] PRIMARY KEY ([Id])
);
GO

CREATE TABLE [AspNetUsers] (
    [Id] nvarchar(450) NOT NULL,
    [FullName] nvarchar(max) NOT NULL,
    [UserName] nvarchar(256) NULL,
    [NormalizedUserName] nvarchar(256) NULL,
    [Email] nvarchar(256) NULL,
    [NormalizedEmail] nvarchar(256) NULL,
    [EmailConfirmed] bit NOT NULL,
    [PasswordHash] nvarchar(max) NULL,
    [SecurityStamp] nvarchar(max) NULL,
    [ConcurrencyStamp] nvarchar(max) NULL,
    [PhoneNumber] nvarchar(max) NULL,
    [PhoneNumberConfirmed] bit NOT NULL,
    [TwoFactorEnabled] bit NOT NULL,
    [LockoutEnd] datetimeoffset NULL,
    [LockoutEnabled] bit NOT NULL,
    [AccessFailedCount] int NOT NULL,
    CONSTRAINT [PK_AspNetUsers] PRIMARY KEY ([Id])
);
GO

CREATE TABLE [Categories] (
    [Id] int NOT NULL IDENTITY,
    [Name] nvarchar(60) NOT NULL,
    [Description] nvarchar(300) NULL,
    [CreatedAt] datetime2 NOT NULL,
    CONSTRAINT [PK_Categories] PRIMARY KEY ([Id])
);
GO

CREATE TABLE [AspNetRoleClaims] (
    [Id] int NOT NULL IDENTITY,
    [RoleId] nvarchar(450) NOT NULL,
    [ClaimType] nvarchar(max) NULL,
    [ClaimValue] nvarchar(max) NULL,
    CONSTRAINT [PK_AspNetRoleClaims] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_AspNetRoleClaims_AspNetRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [AspNetRoles] ([Id]) ON DELETE CASCADE
);
GO

CREATE TABLE [AspNetUserClaims] (
    [Id] int NOT NULL IDENTITY,
    [UserId] nvarchar(450) NOT NULL,
    [ClaimType] nvarchar(max) NULL,
    [ClaimValue] nvarchar(max) NULL,
    CONSTRAINT [PK_AspNetUserClaims] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_AspNetUserClaims_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
);
GO

CREATE TABLE [AspNetUserLogins] (
    [LoginProvider] nvarchar(450) NOT NULL,
    [ProviderKey] nvarchar(450) NOT NULL,
    [ProviderDisplayName] nvarchar(max) NULL,
    [UserId] nvarchar(450) NOT NULL,
    CONSTRAINT [PK_AspNetUserLogins] PRIMARY KEY ([LoginProvider], [ProviderKey]),
    CONSTRAINT [FK_AspNetUserLogins_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
);
GO

CREATE TABLE [AspNetUserRoles] (
    [UserId] nvarchar(450) NOT NULL,
    [RoleId] nvarchar(450) NOT NULL,
    CONSTRAINT [PK_AspNetUserRoles] PRIMARY KEY ([UserId], [RoleId]),
    CONSTRAINT [FK_AspNetUserRoles_AspNetRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [AspNetRoles] ([Id]) ON DELETE CASCADE,
    CONSTRAINT [FK_AspNetUserRoles_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
);
GO

CREATE TABLE [AspNetUserTokens] (
    [UserId] nvarchar(450) NOT NULL,
    [LoginProvider] nvarchar(450) NOT NULL,
    [Name] nvarchar(450) NOT NULL,
    [Value] nvarchar(max) NULL,
    CONSTRAINT [PK_AspNetUserTokens] PRIMARY KEY ([UserId], [LoginProvider], [Name]),
    CONSTRAINT [FK_AspNetUserTokens_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
);
GO

CREATE TABLE [Orders] (
    [Id] int NOT NULL IDENTITY,
    [UserId] nvarchar(450) NOT NULL,
    [FullName] nvarchar(100) NOT NULL,
    [Phone] nvarchar(20) NOT NULL,
    [City] nvarchar(50) NOT NULL,
    [Address] nvarchar(400) NOT NULL,
    [Total] decimal(18,2) NOT NULL,
    [Status] int NOT NULL,
    [CardLast4] nvarchar(4) NOT NULL,
    [PaymentReference] nvarchar(max) NOT NULL,
    [CreatedAt] datetime2 NOT NULL,
    CONSTRAINT [PK_Orders] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Orders_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
);
GO

CREATE TABLE [Products] (
    [Id] int NOT NULL IDENTITY,
    [Name] nvarchar(120) NOT NULL,
    [Brand] nvarchar(60) NOT NULL,
    [Description] nvarchar(2000) NOT NULL,
    [Price] decimal(18,2) NOT NULL,
    [Stock] int NOT NULL,
    [ImageUrl] nvarchar(300) NULL,
    [IsFeatured] bit NOT NULL,
    [IsActive] bit NOT NULL,
    [CategoryId] int NOT NULL,
    [CreatedAt] datetime2 NOT NULL,
    CONSTRAINT [PK_Products] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Products_Categories_CategoryId] FOREIGN KEY ([CategoryId]) REFERENCES [Categories] ([Id]) ON DELETE NO ACTION
);
GO

CREATE TABLE [OrderItems] (
    [Id] int NOT NULL IDENTITY,
    [OrderId] int NOT NULL,
    [ProductId] int NOT NULL,
    [ProductName] nvarchar(120) NOT NULL,
    [UnitPrice] decimal(18,2) NOT NULL,
    [Quantity] int NOT NULL,
    [CreatedAt] datetime2 NOT NULL,
    CONSTRAINT [PK_OrderItems] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_OrderItems_Orders_OrderId] FOREIGN KEY ([OrderId]) REFERENCES [Orders] ([Id]) ON DELETE CASCADE,
    CONSTRAINT [FK_OrderItems_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION
);
GO

CREATE INDEX [IX_AspNetRoleClaims_RoleId] ON [AspNetRoleClaims] ([RoleId]);
GO

CREATE UNIQUE INDEX [RoleNameIndex] ON [AspNetRoles] ([NormalizedName]) WHERE [NormalizedName] IS NOT NULL;
GO

CREATE INDEX [IX_AspNetUserClaims_UserId] ON [AspNetUserClaims] ([UserId]);
GO

CREATE INDEX [IX_AspNetUserLogins_UserId] ON [AspNetUserLogins] ([UserId]);
GO

CREATE INDEX [IX_AspNetUserRoles_RoleId] ON [AspNetUserRoles] ([RoleId]);
GO

CREATE INDEX [EmailIndex] ON [AspNetUsers] ([NormalizedEmail]);
GO

CREATE UNIQUE INDEX [UserNameIndex] ON [AspNetUsers] ([NormalizedUserName]) WHERE [NormalizedUserName] IS NOT NULL;
GO

CREATE UNIQUE INDEX [IX_Categories_Name] ON [Categories] ([Name]);
GO

CREATE INDEX [IX_OrderItems_OrderId] ON [OrderItems] ([OrderId]);
GO

CREATE INDEX [IX_OrderItems_ProductId] ON [OrderItems] ([ProductId]);
GO

CREATE INDEX [IX_Orders_UserId] ON [Orders] ([UserId]);
GO

CREATE INDEX [IX_Products_CategoryId] ON [Products] ([CategoryId]);
GO

INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
VALUES (N'20261214162030_InitialCreate', N'8.0.34');
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

DECLARE @var0 sysname;
SELECT @var0 = [d].[name]
FROM [sys].[default_constraints] [d]
INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Products]') AND [c].[name] = N'Name');
IF @var0 IS NOT NULL EXEC(N'ALTER TABLE [Products] DROP CONSTRAINT [' + @var0 + '];');
ALTER TABLE [Products] ALTER COLUMN [Name] nvarchar(250) NOT NULL;
GO

ALTER TABLE [Products] ADD [OldPrice] decimal(18,2) NULL;
GO

ALTER TABLE [Products] ADD [RatingAverage] float NOT NULL DEFAULT 0.0E0;
GO

ALTER TABLE [Products] ADD [RatingCount] int NOT NULL DEFAULT 0;
GO

ALTER TABLE [Products] ADD [SoldCount] int NOT NULL DEFAULT 0;
GO

ALTER TABLE [Products] ADD [Specs] nvarchar(2000) NOT NULL DEFAULT N'';
GO

ALTER TABLE [Orders] ADD [CouponCode] nvarchar(20) NULL;
GO

ALTER TABLE [Orders] ADD [Discount] decimal(18,2) NOT NULL DEFAULT 0.0;
GO

DECLARE @var1 sysname;
SELECT @var1 = [d].[name]
FROM [sys].[default_constraints] [d]
INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
WHERE ([d].[parent_object_id] = OBJECT_ID(N'[OrderItems]') AND [c].[name] = N'ProductName');
IF @var1 IS NOT NULL EXEC(N'ALTER TABLE [OrderItems] DROP CONSTRAINT [' + @var1 + '];');
ALTER TABLE [OrderItems] ALTER COLUMN [ProductName] nvarchar(250) NOT NULL;
GO

ALTER TABLE [Categories] ADD [SortOrder] int NOT NULL DEFAULT 0;
GO

ALTER TABLE [AspNetUsers] ADD [RegisteredAt] datetime2 NOT NULL DEFAULT '0001-01-01T00:00:00.0000000';
GO

CREATE TABLE [Coupons] (
    [Id] int NOT NULL IDENTITY,
    [Code] nvarchar(20) NOT NULL,
    [Percent] int NOT NULL,
    [MinTotal] decimal(18,2) NOT NULL,
    [ExpiresAt] datetime2 NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL,
    CONSTRAINT [PK_Coupons] PRIMARY KEY ([Id])
);
GO

CREATE TABLE [Favorites] (
    [Id] int NOT NULL IDENTITY,
    [UserId] nvarchar(450) NOT NULL,
    [ProductId] int NOT NULL,
    [CreatedAt] datetime2 NOT NULL,
    CONSTRAINT [PK_Favorites] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Favorites_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE,
    CONSTRAINT [FK_Favorites_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE CASCADE
);
GO

CREATE TABLE [Reviews] (
    [Id] int NOT NULL IDENTITY,
    [ProductId] int NOT NULL,
    [UserId] nvarchar(450) NOT NULL,
    [UserName] nvarchar(100) NOT NULL,
    [Rating] int NOT NULL,
    [Comment] nvarchar(500) NOT NULL,
    [CreatedAt] datetime2 NOT NULL,
    CONSTRAINT [PK_Reviews] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Reviews_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE,
    CONSTRAINT [FK_Reviews_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE CASCADE
);
GO

CREATE UNIQUE INDEX [IX_Coupons_Code] ON [Coupons] ([Code]);
GO

CREATE INDEX [IX_Favorites_ProductId] ON [Favorites] ([ProductId]);
GO

CREATE UNIQUE INDEX [IX_Favorites_UserId_ProductId] ON [Favorites] ([UserId], [ProductId]);
GO

CREATE UNIQUE INDEX [IX_Reviews_ProductId_UserId] ON [Reviews] ([ProductId], [UserId]);
GO

CREATE INDEX [IX_Reviews_UserId] ON [Reviews] ([UserId]);
GO

INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
VALUES (N'20261214184954_StoreFeatures', N'8.0.34');
GO

COMMIT;
GO


INSERT INTO [AspNetRoles] ([Id], [Name], [NormalizedName], [ConcurrencyStamp]) VALUES (N'6796338e-2c6a-4d65-a120-e834d9579aeb', N'Admin', N'ADMIN', NULL);
INSERT INTO [AspNetRoles] ([Id], [Name], [NormalizedName], [ConcurrencyStamp]) VALUES (N'bcb7df23-1eea-4f8a-8102-91dd2afd0740', N'Musteri', N'MUSTERI', NULL);
GO
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'uye15@ornek.local', N'UYE15@ORNEK.LOCAL', N'uye15@ornek.local', N'UYE15@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEES/zHFMVpVLX/plDtk9Yf7ByO8MiIeWhkURBTNhy/x4OYsmn7kN24W1AdYUkimqLg==', N'GTXZL6QPMB2KGSQR2ANJSIXPSY3RRQXS', N'd9d9520e-47e8-45a2-a113-77b56ece35b2', NULL, 0, 0, NULL, 1, 0, '2026-07-08T21:50:05.8314090');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', N'uye21@ornek.local', N'UYE21@ORNEK.LOCAL', N'uye21@ornek.local', N'UYE21@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEBnU29RcOZp/hUpoQFb6kBqYB9WRRU0CldJxyUpx1iKlnCXVPWE6Wi5aJYkUJOwT8g==', N'37J5DIGYNKM7DRG5OS6YA3L3LPBWF5VF', N'20daf418-52fe-4968-b41c-71b9144d3f3d', NULL, 0, 0, NULL, 1, 0, '2026-10-10T21:50:06.2042819');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', N'uye18@ornek.local', N'UYE18@ORNEK.LOCAL', N'uye18@ornek.local', N'UYE18@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEGST4gGc3+UoV+UjWqfswk1+TIKUZy9U/QbrEp4QdZCw3b2njYiOJ2+NWIYKmho3XA==', N'THLE3KM36JAAN5FYE4MAC2JSMIRTQ4RJ', N'53ed399f-8b0a-4467-83f6-312a3cde350a', NULL, 0, 0, NULL, 1, 0, '2026-03-12T21:50:06.0207612');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', N'uye8@ornek.local', N'UYE8@ORNEK.LOCAL', N'uye8@ornek.local', N'UYE8@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEF8C0TH/Qj7QJPgU/sHzYROcY8ic84Otqsk94AJnqy1OXedkTVXgKEOfE0YtYHL9ug==', N'UINBICP6BRFALQ3U5PF7LZ6CHPFEXZJI', N'69fe8bc7-7330-4a60-bb4b-f936af3c5f68', NULL, 0, 0, NULL, 1, 0, '2026-03-18T21:50:05.3678810');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', N'uye11@ornek.local', N'UYE11@ORNEK.LOCAL', N'uye11@ornek.local', N'UYE11@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEChmvVC8mQagpixmGzVYSXgRQRPot9661jIfnVLlJ4nBge9Y3tW9T5hDq0phFfMCDg==', N'CCTF5DICYH4RX57BCEO5QMTVVGNQ4KTL', N'4446612b-df6f-45ae-9cad-6ceb2c1fcdff', NULL, 0, 0, NULL, 1, 0, '2026-10-26T21:50:05.5634324');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', N'uye12@ornek.local', N'UYE12@ORNEK.LOCAL', N'uye12@ornek.local', N'UYE12@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEI66HVCQFthoRxZdVwAGuOCI/3aFV+U/BcMfj5HgmV+O/+OB3JoQUuV03mcdPwIVQA==', N'KKIAE7UOXKHZQOE7GSDWWXUTQD35K6R5', N'24c19f23-9139-4087-b357-ef7209374757', NULL, 0, 0, NULL, 1, 0, '2026-03-28T21:50:05.6273269');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'uye2@ornek.local', N'UYE2@ORNEK.LOCAL', N'uye2@ornek.local', N'UYE2@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEKhs9tntK5SA1w+YTCnUWOiYWR1FfST+v3Gum7vNZc0TUMwlhgmXceq1T4ShtLXoPg==', N'TTYS3LCPS7FUFWVGLNEOCGDTLSFQENFZ', N'e8c4993a-5879-4488-a16f-7f1ce8d9209c', NULL, 0, 0, NULL, 1, 0, '2026-03-27T21:50:04.9666385');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'uye24@ornek.local', N'UYE24@ORNEK.LOCAL', N'uye24@ornek.local', N'UYE24@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEB1MyfJhGC/bKJ7LO/cdQV4rhWWpv5XQI9IQIk/MIL0QIq9ziviGEyK9TvTramlgYQ==', N'A4FKZ7VTUQYKUAOIC5V6XZ7BWUBRXHKK', N'a24e2e7a-f408-4d80-ba39-049b66d724fa', NULL, 0, 0, NULL, 1, 0, '2026-10-14T21:50:06.3945632');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', N'uye19@ornek.local', N'UYE19@ORNEK.LOCAL', N'uye19@ornek.local', N'UYE19@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEF6IASRjxqnhC1P5miFDyWxmF5h4/Ju0lR3ooMOWrZvfhcxKoe8Sdyhd3OWIaVN+Zg==', N'X6CZ7SPB2BWMIPQNQUCINUWJ5FVXK4DM', N'd83080f0-252e-413f-8b15-52bde63a0a34', NULL, 0, 0, NULL, 1, 0, '2026-11-15T21:50:06.0810331');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', N'uye14@ornek.local', N'UYE14@ORNEK.LOCAL', N'uye14@ornek.local', N'UYE14@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEKFlWDzApRDedOrDlF/mv/LLtdUGHJuLBIw0e5Rkni6aFfS2A55LM4BSLCIbjxK1tg==', N'6KMJ7CVNZW3UUCIIKTDYV6Z54WGGOAS4', N'e2e1d750-4a92-48b5-bcac-a22e54a78ab4', NULL, 0, 0, NULL, 1, 0, '2026-11-10T21:50:05.7565007');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', N'uye13@ornek.local', N'UYE13@ORNEK.LOCAL', N'uye13@ornek.local', N'UYE13@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEDGnLxS0fdEPIoSl6TAVzM0enivyOt/ix+cc19CPypHq1fMLy0offHjQxbyPytkgGg==', N'ALAE4MZ3XLSLO76NPUZT3JMYLNJM4KUN', N'4ac4e2d4-990d-480e-8f12-a9b0546177da', NULL, 0, 0, NULL, 1, 0, '2026-04-30T21:50:05.6921000');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', N'uye9@ornek.local', N'UYE9@ORNEK.LOCAL', N'uye9@ornek.local', N'UYE9@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEKBf7278zH2Y6bkaeqA/6Nt5G7b65H4GdyCGdCJpimlvQ0I/1gyujBMiLI8XEjYQQw==', N'7J6O6MS25Y5KNOT5COFD4HXDIHUDKV3C', N'0fb0d05f-a871-4a75-824a-2fb1ac51a2f4', NULL, 0, 0, NULL, 1, 0, '2026-11-18T21:50:05.4352224');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', N'uye4@ornek.local', N'UYE4@ORNEK.LOCAL', N'uye4@ornek.local', N'UYE4@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEL2aAEDYgYKjksPr44ngmFZsl7DO6Ml/bt18tEZYUm2V477O287CHErxjVwIx/xbbQ==', N'4PXU3UYRY4DNBL2UX7SZYUOVYZ5TW27L', N'e138705d-eef6-42fa-818c-96a717f356f8', NULL, 0, 0, NULL, 1, 0, '2026-09-27T21:50:05.0903098');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', N'uye23@ornek.local', N'UYE23@ORNEK.LOCAL', N'uye23@ornek.local', N'UYE23@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEPWGAcPNn5kvFOXTCLv/2rLl/wg8ZiPfqZEG3rdckxBhh1yxiclqwZrdAgYfZdvWnw==', N'VQNORCJFZAMRBJZN7EEZ4RU6CXF42FRI', N'47973e4a-a94a-4cef-b894-23b24848fd2e', NULL, 0, 0, NULL, 1, 0, '2026-05-04T21:50:06.3342077');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', N'uye17@ornek.local', N'UYE17@ORNEK.LOCAL', N'uye17@ornek.local', N'UYE17@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEEUZR4aHe2usO3GqRQhTKsz25Nm3uEOUN6HslRd58b+g6PAGr0WCOkvl2V/25r3Ggw==', N'5YMKAGTQWSWXS43MXOSSP4TURYPS7MHL', N'0116b568-539d-4f9a-a8b0-886e9a252ead', NULL, 0, 0, NULL, 1, 0, '2026-06-10T21:50:05.9579445');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', N'uye1@ornek.local', N'UYE1@ORNEK.LOCAL', N'uye1@ornek.local', N'UYE1@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAELzeIF5XMn59FuGk1olNVTHdzzLdHDr8l3EMRFpezrrV2/KdtGEh8BWR4QDi7IvMTw==', N'LNTSZGQXIH24DL5KXG5GGFZCHPVBWXO3', N'6944a7e6-9fa4-4a43-b17a-c80efa450a2f', NULL, 0, 0, NULL, 1, 0, '2026-03-23T21:50:04.9044027');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', N'uye10@ornek.local', N'UYE10@ORNEK.LOCAL', N'uye10@ornek.local', N'UYE10@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEF8yDupzgjE7RguMSdUqRm+0mGjRL2PV1cRJu2wHnZyidU70ZqzzKDYIt1iM4Y7MNw==', N'J4NMO4VXBRG4OXGFHPSSUPYT3BD4YENC', N'88910c33-2fdb-43dc-b02c-9f9d25ebe7a3', NULL, 0, 0, NULL, 1, 0, '2026-03-17T21:50:05.4988968');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'musteri@teknostore.local', N'MUSTERI@TEKNOSTORE.LOCAL', N'musteri@teknostore.local', N'MUSTERI@TEKNOSTORE.LOCAL', 1, N'AQAAAAIAAYagAAAAEIOxy1lm8kS6BgxBAK94DMxDSf/M2SO0nOuO5yzloIKVL+XWeRxg01b6LH5TE725iA==', N'KMANNYFSXGGCI7STRHWKOXALVQLTR3OV', N'8f0a5359-c8ea-4f96-bdbb-36b8326ef7c2', NULL, 0, 0, NULL, 1, 0, '2026-05-28T21:50:04.8415612');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', N'uye22@ornek.local', N'UYE22@ORNEK.LOCAL', N'uye22@ornek.local', N'UYE22@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEO+bRIvBwbuqgH8jZrw7RG6zVvrB+P4g38JzwH3gjGMAy41ggGTvIY5olyuxamuVAg==', N'SJAJ2A5KLK7UAG2BLFBGWUSSJWVDYRHB', N'10c382c9-5d10-4513-b0ec-2a946c25e74a', NULL, 0, 0, NULL, 1, 0, '2026-06-02T21:50:06.2693038');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', N'uye5@ornek.local', N'UYE5@ORNEK.LOCAL', N'uye5@ornek.local', N'UYE5@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEN+XTUFcSjopBcbv+9ei5PjujoA3NDP4rrB9iMRHTTgqSqhUPljutFcjhrLvM34QVg==', N'BMWYVFLXL7GBCETS64JK3TAUHOGSZSEI', N'65ae6717-4a7c-459f-ad94-4b9293f00495', NULL, 0, 0, NULL, 1, 0, '2026-10-19T21:50:05.1614422');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'uye20@ornek.local', N'UYE20@ORNEK.LOCAL', N'uye20@ornek.local', N'UYE20@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEGVZwwIVRpV5BJT6Ee+r3IU1bWdELRfkSrdWK0bGghXDmqCmIgiBmpB7xQDIMOl9QA==', N'PY3LS7PGEORKS2CZS6OZJDGMRDM4UY2M', N'd26eff61-ef09-404c-a215-e2558e563c0b', NULL, 0, 0, NULL, 1, 0, '2026-07-26T21:50:06.1399365');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', N'uye16@ornek.local', N'UYE16@ORNEK.LOCAL', N'uye16@ornek.local', N'UYE16@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEC13Db5fBgLL7HDrXkq3/OXBGx4gPwgWliE64rDKXyK6Ea3Y88EGXPjKlIWpzkmyiQ==', N'2GMYL5BW2JAAHIMF7P2UWRRRXMCFLTEG', N'f09b5954-e0c9-4c6c-95c3-94d8c980e9d4', NULL, 0, 0, NULL, 1, 0, '2026-05-06T21:50:05.8949807');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', N'uye7@ornek.local', N'UYE7@ORNEK.LOCAL', N'uye7@ornek.local', N'UYE7@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEF6+xjjEioGO5Lcm59dRYmeiQuw9W0P+IuUuIi1Cwci4PYBSNnIoWFDbJxuvg87PCw==', N'HUGAMVTQSMNC764U457ZVH4TZSLNNXMW', N'395eda5f-b5f1-44f6-9a06-a63528ff2fff', NULL, 0, 0, NULL, 1, 0, '2026-05-30T21:50:05.3004619');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'd82c2d8f-3136-4f43-abfd-bade312d448b', N'Site Yöneticisi', N'admin@teknostore.local', N'ADMIN@TEKNOSTORE.LOCAL', N'admin@teknostore.local', N'ADMIN@TEKNOSTORE.LOCAL', 1, N'AQAAAAIAAYagAAAAEEfsbnjRJLThgMNFh05KxDLemnZWwsx91dOcX/jemLnFq9JajofICuriCjD4bJgxfg==', N'N5CN47Z3F3YNN6AG6XXL6TCQHXRUWLUY', N'b318115d-2654-4ceb-9f29-62a4c1c72d5c', NULL, 0, 0, NULL, 1, 0, '2026-12-14T21:50:04.4213100');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', N'uye6@ornek.local', N'UYE6@ORNEK.LOCAL', N'uye6@ornek.local', N'UYE6@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAEJe25E6gJUOrDKdQSM1MA/uY0v2ar6h47seQlS0w8YaqweBGEFolWYmZrjz5aSsiJw==', N'HUCCJWYEWJB57C5JYHOBWFNDGIV2H57F', N'3f012b30-0459-4ea2-9fbb-ef57c508267f', NULL, 0, 0, NULL, 1, 0, '2026-07-01T21:50:05.2327923');
INSERT INTO [AspNetUsers] ([Id], [FullName], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [RegisteredAt]) VALUES (N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', N'uye3@ornek.local', N'UYE3@ORNEK.LOCAL', N'uye3@ornek.local', N'UYE3@ORNEK.LOCAL', 1, N'AQAAAAIAAYagAAAAECQ/yZxp+onJWTn/dOnF508BEtrtI5vuZwJSXDBwXONLejgMZzUlyQirTLtrhbcoOw==', N'R2E2AMRKY5XL2BMRKBR4AD7NXJ5DTTOF', N'c824e0d9-795c-4230-9911-7c67f2c39a36', NULL, 0, 0, NULL, 1, 0, '2026-04-24T21:50:05.0287515');
GO
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'052935d4-bacb-43c0-9b28-b1958132886f', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'1825cd03-d846-41ca-b284-2f204e8af544', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'447b32db-a6ee-494b-b899-3b854ce367f7', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'71926c18-a287-4018-929d-7fd380787d79', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'7356d66c-4352-41f4-9d84-5defea922a2d', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'a441c133-aa34-461d-ae70-28ad9dea1816', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'adc8dd28-910d-4286-b95d-9f6e47511528', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'b81fb9af-c800-4b35-b60e-30b648224652', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'd82c2d8f-3136-4f43-abfd-bade312d448b', N'6796338e-2c6a-4d65-a120-e834d9579aeb');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'f4c69a18-7087-4603-b854-e48395ac2e73', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
INSERT INTO [AspNetUserRoles] ([UserId], [RoleId]) VALUES (N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'bcb7df23-1eea-4f8a-8102-91dd2afd0740');
GO
SET IDENTITY_INSERT [Categories] ON;
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (1, N'Cep Telefonu', N'Akıllı telefonlar', '2026-12-14T21:50:04.5943207', 0);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (2, N'Laptop', N'Dizüstü ve oyuncu bilgisayarları', '2026-12-14T21:50:04.5944583', 1);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (3, N'Tablet', N'Android tabletler ve iPad', '2026-12-14T21:50:04.5944668', 2);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (4, N'Televizyon', N'4K ve akıllı televizyonlar', '2026-12-14T21:50:04.5944671', 3);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (5, N'Monitör', N'Oyuncu ve ofis monitörleri', '2026-12-14T21:50:04.5944678', 4);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (6, N'Kulaklık', N'Kablosuz ve kablolu kulaklıklar', '2026-12-14T21:50:04.5944680', 5);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (7, N'Akıllı Saat', N'Giyilebilir teknoloji', '2026-12-14T21:50:04.5944681', 6);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (8, N'Hoparlör', N'Bluetooth ve parti hoparlörleri', '2026-12-14T21:50:04.5944683', 7);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (9, N'Oyun Konsolu', N'Konsollar ve el konsolları', '2026-12-14T21:50:04.5944686', 8);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (10, N'Fotoğraf Makinesi', N'Dijital ve anlık fotoğraf makineleri', '2026-12-14T21:50:04.5944688', 9);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (11, N'Klavye', N'Klavye ve klavye-mouse setleri', '2026-12-14T21:50:04.5944689', 10);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (12, N'Mouse', N'Oyuncu mouseları', '2026-12-14T21:50:04.5944691', 11);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (13, N'Robot Süpürge', N'Akıllı ev temizliği', '2026-12-14T21:50:04.5944693', 12);
INSERT INTO [Categories] ([Id], [Name], [Description], [CreatedAt], [SortOrder]) VALUES (14, N'Kahve Makinesi', N'Espresso ve Türk kahvesi makineleri', '2026-12-14T21:50:04.5944694', 13);
SET IDENTITY_INSERT [Categories] OFF;
GO
SET IDENTITY_INSERT [Products] ON;
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (1, N'ASUS Vivobook 15 X1504VA-BQ5383W/Intel® Core™ 5 120U İşlemci/8 GB RAM/512 GB SSD/15.6"/W11 Laptop Mavi', N'ASUS', N'ASUS markasının laptop kategorisindeki ASUS Vivobook 15 X1504VA-BQ5383W/Intel® Core™ 5 120U İşlemci/8 GB RAM/512 GB SSD/15.6"/W11 Laptop Mavi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 35999.00, 15, N'/img/urunler/ASSET_MMS_167937690.jpg', 0, 1, 2, '2026-09-11T21:50:04.6198323', 39599.00, 4.4, 5, 1, N'Marka: ASUS
Kategori: Laptop
RAM: 8 GB
Depolama: 512 GB
Ekran boyutu: 15.6 inç
Renk: Mavi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (2, N'MONSTER Abra A5 V22.4.7/Intel Core 5 205H İşlemci/8 GB RAM/500 GB SSD/RTX 3050 Ekran Kartı/15.6"/W11 Laptop', N'Monster', N'Monster markasının laptop kategorisindeki MONSTER Abra A5 V22.4.7/Intel Core 5 205H İşlemci/8 GB RAM/500 GB SSD/RTX 3050 Ekran Kartı/15.6"/W11 Laptop modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 46499.00, 34, N'/img/urunler/ASSET_MMS_190396718.jpg', 0, 1, 2, '2026-07-30T21:50:04.6281536', NULL, 4.7, 3, 2, N'Marka: Monster
Kategori: Laptop
RAM: 8 GB
Depolama: 500 GB
Ekran boyutu: 15.6 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (3, N'LENOVO IdeaPad Slim 3/AMD Ryzen 3 30/8 GB RAM/512 GB SSD/15.6" FHD/W11/Laptop 82XQ0113TX', N'Lenovo', N'Lenovo markasının laptop kategorisindeki LENOVO IdeaPad Slim 3/AMD Ryzen 3 30/8 GB RAM/512 GB SSD/15.6" FHD/W11/Laptop 82XQ0113TX modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 29999.00, 34, N'/img/urunler/ASSET_MMS_176107927.jpg', 0, 1, 2, '2026-10-07T21:50:04.6283432', NULL, 4.8, 6, 1, N'Marka: Lenovo
Kategori: Laptop
RAM: 8 GB
Depolama: 512 GB
Ekran boyutu: 15.6 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (4, N'CASPER Nirvana S100.1342-BE00P-G-F/Core i5-13420H/16 GB RAM/500 GB SSD/16"/W11 Laptop', N'Casper', N'Casper markasının laptop kategorisindeki CASPER Nirvana S100.1342-BE00P-G-F/Core i5-13420H/16 GB RAM/500 GB SSD/16"/W11 Laptop modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 42999.00, 9, N'/img/urunler/ASSET_MMS_152389314.jpg', 0, 1, 2, '2026-09-02T21:50:04.6283631', 45999.00, 3, 7, 0, N'Marka: Casper
Kategori: Laptop
RAM: 16 GB
Depolama: 500 GB
Ekran boyutu: 16 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (5, N'LENOVO LOQ/ AMD Ryzen 7 7445HS İşlemci/ 16 GB Ram/ 512 GB SSD/ RTX 3050 Ekran Kartı/ 15.6"/ W11/ Gaming Laptop 83DX00FWTR', N'Lenovo', N'Lenovo markasının laptop kategorisindeki LENOVO LOQ/ AMD Ryzen 7 7445HS İşlemci/ 16 GB Ram/ 512 GB SSD/ RTX 3050 Ekran Kartı/ 15.6"/ W11/ Gaming Laptop 83DX00FWTR modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 67999.00, 15, N'/img/urunler/ASSET_MMS_182551095.jpg', 1, 1, 2, '2026-08-10T21:50:04.6283898', NULL, 3, 1, 1, N'Marka: Lenovo
Kategori: Laptop
RAM: 16 GB
Depolama: 512 GB
Ekran boyutu: 15.6 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (6, N'SAMSUNG Galaxy A08 LTE 4/128GB Akıllı Telefon Gümüş', N'Samsung', N'Samsung markasının cep telefonu kategorisindeki SAMSUNG Galaxy A08 LTE 4/128GB Akıllı Telefon Gümüş modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 12499.00, 10, N'/img/urunler/ASSET_MMS_184636276.jpg', 0, 1, 1, '2026-11-18T21:50:04.6284095', NULL, 5, 1, 0, N'Marka: Samsung
Kategori: Cep Telefonu
RAM: 4 GB
Depolama: 128 GB
Renk: Gümüş
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (7, N'SAMSUNG Galaxy A17 5G 8/256GB Akıllı Telefon Mavi', N'Samsung', N'Samsung markasının cep telefonu kategorisindeki SAMSUNG Galaxy A17 5G 8/256GB Akıllı Telefon Mavi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 21999.00, 34, N'/img/urunler/ASSET_MMS_160682684.jpg', 0, 1, 1, '2026-12-07T21:50:04.6284201', NULL, 5, 3, 1, N'Marka: Samsung
Kategori: Cep Telefonu
RAM: 8 GB
Depolama: 256 GB
Renk: Mavi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (8, N'SAMSUNG Galaxy A08 LTE 4/128GB Akıllı Telefon Lacivert', N'Samsung', N'Samsung markasının cep telefonu kategorisindeki SAMSUNG Galaxy A08 LTE 4/128GB Akıllı Telefon Lacivert modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 12499.00, 50, N'/img/urunler/ASSET_MMS_184636418.jpg', 1, 1, 1, '2026-09-09T21:50:04.6284308', NULL, 4.7, 3, 1, N'Marka: Samsung
Kategori: Cep Telefonu
RAM: 4 GB
Depolama: 128 GB
Renk: Lacivert
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (9, N'XIAOMI Note 17 Pro 5G 8/256G Akıllı Telefon Gök Mavisi', N'Xiaomi', N'Xiaomi markasının cep telefonu kategorisindeki XIAOMI Note 17 Pro 5G 8/256G Akıllı Telefon Gök Mavisi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 36999.00, 27, N'/img/urunler/ASSET_MMS_184614911.jpg', 0, 1, 1, '2026-12-10T21:50:04.6284388', 43659.00, 0, 0, 3, N'Marka: Xiaomi
Kategori: Cep Telefonu
RAM: 8 GB
Depolama: 256 GB
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (10, N'SAMSUNG Galaxy A17 5G 8/256GB Akıllı Telefon Gri', N'Samsung', N'Samsung markasının cep telefonu kategorisindeki SAMSUNG Galaxy A17 5G 8/256GB Akıllı Telefon Gri modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 21999.00, 13, N'/img/urunler/ASSET_MMS_160682627.jpg', 0, 1, 1, '2026-07-28T21:50:04.6284497', NULL, 4.7, 3, 2, N'Marka: Samsung
Kategori: Cep Telefonu
RAM: 8 GB
Depolama: 256 GB
Renk: Gri
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (11, N'APPLE iPhone 15 128 GB Akıllı Telefon Mavi MTP43TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 15 128 GB Akıllı Telefon Mavi MTP43TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 55779.00, 15, N'/img/urunler/ASSET_MMS_120121342.jpg', 1, 1, 1, '2026-08-28T21:50:04.6284577', NULL, 5, 1, 4, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 128 GB
Renk: Mavi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (12, N'SAMSUNG Galaxy S26 FE 5G 8/256GB Akıllı Telefon Grafit Gri', N'Samsung', N'Samsung markasının cep telefonu kategorisindeki SAMSUNG Galaxy S26 FE 5G 8/256GB Akıllı Telefon Grafit Gri modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 46999.00, 2, N'/img/urunler/ASSET_MMS_183930385.jpg', 0, 1, 1, '2026-08-23T21:50:04.6284682', 49819.00, 5, 3, 0, N'Marka: Samsung
Kategori: Cep Telefonu
RAM: 8 GB
Depolama: 256 GB
Renk: Gri
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (13, N'APPLE iPhone 17 Pro Max 256 GB Akıllı Telefon Kozmik Turuncu MFYN4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 Pro Max 256 GB Akıllı Telefon Kozmik Turuncu MFYN4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 112999.00, 21, N'/img/urunler/ASSET_MMS_161684648.jpg', 1, 1, 1, '2026-08-07T21:50:04.6284810', 127689.00, 4.3, 6, 1, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 256 GB
Renk: Turuncu
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (14, N'APPLE iPhone 15 128 GB Akıllı Telefon Siyah MTP03TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 15 128 GB Akıllı Telefon Siyah MTP03TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 55779.00, 0, N'/img/urunler/ASSET_MMS_120111127.jpg', 0, 1, 1, '2026-09-26T21:50:04.6284935', NULL, 4.3, 7, 1, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 128 GB
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (15, N'SAMSUNG Galaxy A37 8/256GB Akıllı Telefon Antrasit', N'Samsung', N'Samsung markasının cep telefonu kategorisindeki SAMSUNG Galaxy A37 8/256GB Akıllı Telefon Antrasit modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 26999.00, 8, N'/img/urunler/ASSET_MMS_174068917.jpg', 0, 1, 1, '2026-12-12T21:50:04.6285026', 28889.00, 0, 0, 0, N'Marka: Samsung
Kategori: Cep Telefonu
RAM: 8 GB
Depolama: 256 GB
Renk: Antrasit
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (16, N'SAMSUNG Galaxy A27 5G 8/256GB Akıllı Telefon Siyah', N'Samsung', N'Samsung markasının cep telefonu kategorisindeki SAMSUNG Galaxy A27 5G 8/256GB Akıllı Telefon Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 23999.00, 9, N'/img/urunler/ASSET_MMS_180128066.jpg', 0, 1, 1, '2026-06-30T21:50:04.6285125', 25999.00, 5, 1, 2, N'Marka: Samsung
Kategori: Cep Telefonu
RAM: 8 GB
Depolama: 256 GB
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (17, N'SAMSUNG Galaxy Tab A11 8GB/128GB Tablet Silver', N'Samsung', N'Samsung markasının tablet kategorisindeki SAMSUNG Galaxy Tab A11 8GB/128GB Tablet Silver modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 7999.00, 27, N'/img/urunler/ASSET_MMS_188464468.jpg', 0, 1, 3, '2026-12-07T21:50:04.6285201', NULL, 5, 3, 1, N'Marka: Samsung
Kategori: Tablet
Depolama: 128GB
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (18, N'APPLE iPad (A16) Wi-Fi 128 GB Tablet Gümüş MD3Y4TU/A', N'Apple', N'Apple markasının tablet kategorisindeki APPLE iPad (A16) Wi-Fi 128 GB Tablet Gümüş MD3Y4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 27999.00, 30, N'/img/urunler/ASSET_MMS_151145145.jpg', 0, 1, 3, '2026-09-10T21:50:04.6285346', NULL, 4.6, 5, 1, N'Marka: Apple
Kategori: Tablet
Depolama: 128 GB
Renk: Gümüş
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (19, N'SAMSUNG Galaxy Tab S10FE 10.9 8/128GB Tam Dokunmatik Tablet Mavi SM-X520NLBRTUR', N'Samsung', N'Samsung markasının tablet kategorisindeki SAMSUNG Galaxy Tab S10FE 10.9 8/128GB Tam Dokunmatik Tablet Mavi SM-X520NLBRTUR modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 24999.00, 55, N'/img/urunler/ASSET_MMS_189742739.jpg', 0, 1, 3, '2026-08-04T21:50:04.6285457', 29999.00, 5, 4, 0, N'Marka: Samsung
Kategori: Tablet
RAM: 8 GB
Depolama: 128 GB
Renk: Mavi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (20, N'SAMSUNG Galaxy Tab A11 4/64GB Tam Dokunmatik Tablet Gri', N'Samsung', N'Samsung markasının tablet kategorisindeki SAMSUNG Galaxy Tab A11 4/64GB Tam Dokunmatik Tablet Gri modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 6499.00, 25, N'/img/urunler/ASSET_MMS_179955616.jpg', 0, 1, 3, '2026-11-15T21:50:04.6285578', 7349.00, 0, 0, 2, N'Marka: Samsung
Kategori: Tablet
RAM: 4 GB
Depolama: 64 GB
Renk: Gri
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (21, N'LENOVO Idea Tab 8/128 GB 11" 2.5K 500nits 90Hz Tablet+Kalem+Kılıf ZAFR0025TR', N'Lenovo', N'Lenovo markasının tablet kategorisindeki LENOVO Idea Tab 8/128 GB 11" 2.5K 500nits 90Hz Tablet+Kalem+Kılıf ZAFR0025TR modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 13499.00, 48, N'/img/urunler/ASSET_MMS_161468668.jpg', 0, 1, 3, '2026-11-20T21:50:04.6285700', 15529.00, 3.5, 2, 2, N'Marka: Lenovo
Kategori: Tablet
RAM: 8 GB
Depolama: 128 GB
Ekran boyutu: 11 inç
Yenileme hızı: 90 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (22, N'SAMSUNG Galaxy Tab A11+ 8/256 GB Tablet Gri', N'Samsung', N'Samsung markasının tablet kategorisindeki SAMSUNG Galaxy Tab A11+ 8/256 GB Tablet Gri modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 13999.00, 59, N'/img/urunler/ASSET_MMS_179955040.jpg', 0, 1, 3, '2026-08-16T21:50:04.6286286', NULL, 5, 2, 2, N'Marka: Samsung
Kategori: Tablet
RAM: 8 GB
Depolama: 256 GB
Renk: Gri
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (23, N'HUAWEI Yeni Matepad 11.5 inç 2025 8/256GB + Klavye Tablet Mor', N'Huawei', N'Huawei markasının tablet kategorisindeki HUAWEI Yeni Matepad 11.5 inç 2025 8/256GB + Klavye Tablet Mor modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 26999.00, 36, N'/img/urunler/ASSET_MMS_160245398.jpg', 0, 1, 3, '2026-08-19T21:50:04.6286405', 29969.00, 4.2, 4, 0, N'Marka: Huawei
Kategori: Tablet
RAM: 8 GB
Depolama: 256 GB
Ekran boyutu: 11.5 inç
Renk: Mor
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (24, N'SAMSUNG Galaxy Tab A11+ 6/128GB GB Tablet Gri', N'Samsung', N'Samsung markasının tablet kategorisindeki SAMSUNG Galaxy Tab A11+ 6/128GB GB Tablet Gri modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 10299.00, 9, N'/img/urunler/ASSET_MMS_189671911.jpg', 0, 1, 3, '2026-10-28T21:50:04.6286543', 11229.00, 4.5, 4, 2, N'Marka: Samsung
Kategori: Tablet
RAM: 6 GB
Depolama: 128 GB
Renk: Gri
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (25, N'SAMSUNG Galaxy Tab A11 4/64GB Tam Dokunmatik Tablet Gümüş', N'Samsung', N'Samsung markasının tablet kategorisindeki SAMSUNG Galaxy Tab A11 4/64GB Tam Dokunmatik Tablet Gümüş modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 6499.00, 29, N'/img/urunler/ASSET_MMS_179956204.jpg', 1, 1, 3, '2026-06-19T21:50:04.6286626', 6959.00, 5, 1, 0, N'Marka: Samsung
Kategori: Tablet
RAM: 4 GB
Depolama: 64 GB
Renk: Gümüş
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (26, N'CASPER PAD M10 Pro 12.2" Tablet + Kalem & Klavyeli Kılıf', N'Casper', N'Casper markasının tablet kategorisindeki CASPER PAD M10 Pro 12.2" Tablet + Kalem & Klavyeli Kılıf modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 17999.00, 24, N'/img/urunler/ASSET_MMS_174184807.jpg', 0, 1, 3, '2026-07-19T21:50:04.6286748', 19079.00, 4.3, 3, 1, N'Marka: Casper
Kategori: Tablet
Ekran boyutu: 12.2 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (27, N'HONOR PAD X8B/ 2.4GHZ/ 4GB/ 128GB/ 11"/ Android Tablet', N'Honor', N'Honor markasının tablet kategorisindeki HONOR PAD X8B/ 2.4GHZ/ 4GB/ 128GB/ 11"/ Android Tablet modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 8499.00, 54, N'/img/urunler/ASSET_MMS_172208134.jpg', 0, 1, 3, '2026-07-01T21:50:04.6286863', NULL, 4, 4, 0, N'Marka: Honor
Kategori: Tablet
Depolama: 128GB
Ekran boyutu: 11 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (28, N'LENOVO Tab One 8.7 inç 4/128 GB Tablet+Kılıf ZAF00214TR', N'Lenovo', N'Lenovo markasının tablet kategorisindeki LENOVO Tab One 8.7 inç 4/128 GB Tablet+Kılıf ZAF00214TR modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 5999.00, 36, N'/img/urunler/ASSET_MMS_162849969.jpg', 0, 1, 3, '2026-08-24T21:50:04.6286972', 6599.00, 4.4, 5, 2, N'Marka: Lenovo
Kategori: Tablet
RAM: 4 GB
Depolama: 128 GB
Ekran boyutu: 8.7 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (29, N'APPLE iPad (A16) Wi-Fi 128 GB Tablet Pembe MD4E4TU/A', N'Apple', N'Apple markasının tablet kategorisindeki APPLE iPad (A16) Wi-Fi 128 GB Tablet Pembe MD4E4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 27999.00, 9, N'/img/urunler/ASSET_MMS_151147735.jpg', 0, 1, 3, '2026-06-29T21:50:04.6287077', NULL, 4.8, 4, 0, N'Marka: Apple
Kategori: Tablet
Depolama: 128 GB
Renk: Pembe
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (30, N'SAMSUNG Galaxy Tab A11+ 8/256 GB Tablet Gümüş', N'Samsung', N'Samsung markasının tablet kategorisindeki SAMSUNG Galaxy Tab A11+ 8/256 GB Tablet Gümüş modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 13999.00, 15, N'/img/urunler/ASSET_MMS_179953802.jpg', 0, 1, 3, '2026-11-11T21:50:04.6287177', NULL, 4, 1, 0, N'Marka: Samsung
Kategori: Tablet
RAM: 8 GB
Depolama: 256 GB
Renk: Gümüş
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (31, N'SAMSUNG Galaxy Tab A11+ 6/128GB GB Tablet Gümüş', N'Samsung', N'Samsung markasının tablet kategorisindeki SAMSUNG Galaxy Tab A11+ 6/128GB GB Tablet Gümüş modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 10299.00, 36, N'/img/urunler/ASSET_MMS_189672005.jpg', 0, 1, 3, '2026-11-23T21:50:04.6287255', NULL, 0, 0, 1, N'Marka: Samsung
Kategori: Tablet
RAM: 6 GB
Depolama: 128 GB
Renk: Gümüş
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (32, N'LENOVO Idea Tab Plus 8/256GB 12.1 inç Tablet+Kalem+Klavye ZAG70609TR', N'Lenovo', N'Lenovo markasının tablet kategorisindeki LENOVO Idea Tab Plus 8/256GB 12.1 inç Tablet+Kalem+Klavye ZAG70609TR modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 23999.00, 53, N'/img/urunler/ASSET_MMS_166288369.jpg', 0, 1, 3, '2026-10-13T21:50:04.6287348', NULL, 4, 2, 3, N'Marka: Lenovo
Kategori: Tablet
RAM: 8 GB
Depolama: 256 GB
Ekran boyutu: 12.1 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (33, N'SAMSUNG Galaxy Tab A11 8GB/ 128GB Tablet Gri', N'Samsung', N'Samsung markasının tablet kategorisindeki SAMSUNG Galaxy Tab A11 8GB/ 128GB Tablet Gri modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 8999.00, 36, N'/img/urunler/ASSET_MMS_189386456.jpg', 0, 1, 3, '2026-07-22T21:50:04.6287434', 9629.00, 4.6, 5, 3, N'Marka: Samsung
Kategori: Tablet
Depolama: 128GB
Renk: Gri
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (34, N'HUAWEI Yeni Matepad 11.5 inç 2025 8/128 GB Tablet Uzay Grisi', N'Huawei', N'Huawei markasının tablet kategorisindeki HUAWEI Yeni Matepad 11.5 inç 2025 8/128 GB Tablet Uzay Grisi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 14999.00, 0, N'/img/urunler/ASSET_MMS_160108968.jpg', 0, 1, 3, '2026-06-28T21:50:04.6287570', NULL, 4.7, 3, 1, N'Marka: Huawei
Kategori: Tablet
RAM: 8 GB
Depolama: 128 GB
Ekran boyutu: 11.5 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (35, N'SAMSUNG Galaxy Tab S10 Lite 8/256 GB Tablet Mercan', N'Samsung', N'Samsung markasının tablet kategorisindeki SAMSUNG Galaxy Tab S10 Lite 8/256 GB Tablet Mercan modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 21999.00, 38, N'/img/urunler/ASSET_MMS_179956738.jpg', 0, 1, 3, '2026-11-22T21:50:04.6287646', NULL, 4, 3, 2, N'Marka: Samsung
Kategori: Tablet
RAM: 8 GB
Depolama: 256 GB
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (36, N'CASPER PAD M10 Pen 8/128 GB Tablet + Kalem & Kılıf', N'Casper', N'Casper markasının tablet kategorisindeki CASPER PAD M10 Pen 8/128 GB Tablet + Kalem & Kılıf modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 14999.00, 54, N'/img/urunler/ASSET_MMS_174193205.jpg', 0, 1, 3, '2026-10-15T21:50:04.6287729', NULL, 5, 2, 1, N'Marka: Casper
Kategori: Tablet
RAM: 8 GB
Depolama: 128 GB
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (37, N'LENOVO Tab 10.1 inç 4/128GB WUXGA Tablet + Kılıf ZAEH0039TR', N'Lenovo', N'Lenovo markasının tablet kategorisindeki LENOVO Tab 10.1 inç 4/128GB WUXGA Tablet + Kılıf ZAEH0039TR modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 8499.00, 57, N'/img/urunler/ASSET_MMS_149860847.jpg', 0, 1, 3, '2026-08-02T21:50:04.6287835', NULL, 4, 4, 1, N'Marka: Lenovo
Kategori: Tablet
RAM: 4 GB
Depolama: 128 GB
Ekran boyutu: 10.1 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (38, N'SAMSUNG Galaxy Tab S10 Lite 6/128 GB Tablet Mercan', N'Samsung', N'Samsung markasının tablet kategorisindeki SAMSUNG Galaxy Tab S10 Lite 6/128 GB Tablet Mercan modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 18499.00, 35, N'/img/urunler/ASSET_MMS_179956810.jpg', 0, 1, 3, '2026-10-31T21:50:04.6287905', NULL, 5, 1, 0, N'Marka: Samsung
Kategori: Tablet
RAM: 6 GB
Depolama: 128 GB
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (39, N'HUAWEI Yeni Matepad 12X 2025 12/256 GB Bundle Klavye + Kalem Tablet Yeşil', N'Huawei', N'Huawei markasının tablet kategorisindeki HUAWEI Yeni Matepad 12X 2025 12/256 GB Bundle Klavye + Kalem Tablet Yeşil modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 36999.00, 17, N'/img/urunler/ASSET_MMS_188688424.jpg', 0, 1, 3, '2026-11-03T21:50:04.6288004', NULL, 0, 0, 2, N'Marka: Huawei
Kategori: Tablet
RAM: 12 GB
Depolama: 256 GB
Renk: Yeşil
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (40, N'HUAWEI Matepad SE 11 8/128 GB Tablet Uzay Grisi', N'Huawei', N'Huawei markasının tablet kategorisindeki HUAWEI Matepad SE 11 8/128 GB Tablet Uzay Grisi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 11999.00, 12, N'/img/urunler/ASSET_MMS_173957259.jpg', 0, 1, 3, '2026-07-23T21:50:04.6288115', NULL, 4, 5, 1, N'Marka: Huawei
Kategori: Tablet
RAM: 8 GB
Depolama: 128 GB
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (41, N'LG 65QNED70B6C 65 inç 165 Ekran Uydu Alıcılı Smart 4K AI Sihirli Kumanda 60Hz VRR webOS26 AI QNED MiniLED TV', N'LG', N'LG markasının televizyon kategorisindeki LG 65QNED70B6C 65 inç 165 Ekran Uydu Alıcılı Smart 4K AI Sihirli Kumanda 60Hz VRR webOS26 AI QNED MiniLED TV modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 50999.00, 57, N'/img/urunler/ASSET_MMS_179388244.jpg', 0, 1, 4, '2026-09-22T21:50:04.6288189', NULL, 0, 0, 3, N'Marka: LG
Kategori: Televizyon
Ekran boyutu: 65 inç
Yenileme hızı: 60 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (42, N'PEAQ 43A7000 43 inç 108 Ekran Smart TV – Android İşletim Sistemli, Dahili Uydu Alıcılı Full HD LED TV', N'Peaq', N'Peaq markasının televizyon kategorisindeki PEAQ 43A7000 43 inç 108 Ekran Smart TV – Android İşletim Sistemli, Dahili Uydu Alıcılı Full HD LED TV modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 11999.00, 16, N'/img/urunler/ASSET_MMS_178708661.jpg', 0, 1, 4, '2026-11-06T21:50:04.6288387', NULL, 4.2, 5, 0, N'Marka: Peaq
Kategori: Televizyon
Ekran boyutu: 43 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (43, N'SAMSUNG UE65M70HAUXTK 65 inç 165 Ekran Uydu Alıcılı 4K Smart Mini LED TV (2026)', N'Samsung', N'Samsung markasının televizyon kategorisindeki SAMSUNG UE65M70HAUXTK 65 inç 165 Ekran Uydu Alıcılı 4K Smart Mini LED TV (2026) modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 55499.00, 44, N'/img/urunler/ASSET_MMS_179355126.jpg', 1, 1, 4, '2026-07-22T21:50:04.6288537', NULL, 4.8, 5, 7, N'Marka: Samsung
Kategori: Televizyon
Ekran boyutu: 65 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (44, N'GRUNDIG 55 GQ 750A 55 inç 139 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV', N'Grundig', N'Grundig markasının televizyon kategorisindeki GRUNDIG 55 GQ 750A 55 inç 139 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 28999.00, 45, N'/img/urunler/ASSET_MMS_166777851.jpg', 0, 1, 4, '2026-09-10T21:50:04.6288672', NULL, 4.6, 7, 1, N'Marka: Grundig
Kategori: Televizyon
Ekran boyutu: 55 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (45, N'GRUNDIG 65 GQ 750A 65 inç 165 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV', N'Grundig', N'Grundig markasının televizyon kategorisindeki GRUNDIG 65 GQ 750A 65 inç 165 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 37999.00, 18, N'/img/urunler/ASSET_MMS_165994877.jpg', 0, 1, 4, '2026-12-05T21:50:04.6288822', 41419.00, 4.4, 5, 2, N'Marka: Grundig
Kategori: Televizyon
Ekran boyutu: 65 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (46, N'LG 65NU900B6LA 65 inç 165 Ekran Uydu Alıcılı Smart 4K AI Sihirli Kumanda 60Hz VRR webOS26 AI NANO UHD TV', N'LG', N'LG markasının televizyon kategorisindeki LG 65NU900B6LA 65 inç 165 Ekran Uydu Alıcılı Smart 4K AI Sihirli Kumanda 60Hz VRR webOS26 AI NANO UHD TV modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 48599.00, 16, N'/img/urunler/ASSET_MMS_179383486.jpg', 0, 1, 4, '2026-10-27T21:50:04.6288948', NULL, 4.5, 4, 1, N'Marka: LG
Kategori: Televizyon
Ekran boyutu: 65 inç
Yenileme hızı: 60 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (47, N'GRUNDIG 50 GQ 750A 50 inç 126 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV', N'Grundig', N'Grundig markasının televizyon kategorisindeki GRUNDIG 50 GQ 750A 50 inç 126 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 26999.00, 27, N'/img/urunler/ASSET_MMS_166734471.jpg', 0, 1, 4, '2026-07-30T21:50:04.6289111', NULL, 4.2, 4, 0, N'Marka: Grundig
Kategori: Televizyon
Ekran boyutu: 50 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (48, N'SAMSUNG UE75M70HAUXTK 75 inç 190 Ekran Uydu Alıcılı Mini LED M70H 4K Samsung Vision AI Smart TV (2026)', N'Samsung', N'Samsung markasının televizyon kategorisindeki SAMSUNG UE75M70HAUXTK 75 inç 190 Ekran Uydu Alıcılı Mini LED M70H 4K Samsung Vision AI Smart TV (2026) modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 66699.00, 26, N'/img/urunler/ASSET_MMS_178527573.jpg', 0, 1, 4, '2026-10-19T21:50:04.6289255', 80709.00, 5, 1, 0, N'Marka: Samsung
Kategori: Televizyon
Ekran boyutu: 75 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (49, N'GRUNDIG 75 GQ 750A 75 inç 189 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV', N'Grundig', N'Grundig markasının televizyon kategorisindeki GRUNDIG 75 GQ 750A 75 inç 189 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 42999.00, 39, N'/img/urunler/ASSET_MMS_165383748.jpg', 0, 1, 4, '2026-06-25T21:50:04.6289405', 48589.00, 0, 0, 4, N'Marka: Grundig
Kategori: Televizyon
Ekran boyutu: 75 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (50, N'MSI 27 MAG 274F 27 inç 200Hz 0.5 Ms Full HD Flat Rapid IPS Gaming Monitör', N'MSI', N'MSI markasının monitör kategorisindeki MSI 27 MAG 274F 27 inç 200Hz 0.5 Ms Full HD Flat Rapid IPS Gaming Monitör modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 6299.00, 24, N'/img/urunler/ASSET_MMS_157627344.jpg', 0, 1, 5, '2026-07-09T21:50:04.6289560', 6399.00, 4.4, 5, 1, N'Marka: MSI
Kategori: Monitör
Ekran boyutu: 27 inç
Yenileme hızı: 200 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (51, N'MSI Pro MP271 E14A 27 inç 144 hz 1 ms (MPRT) Flat FHD IPS Freesync Monitör', N'MSI', N'MSI markasının monitör kategorisindeki MSI Pro MP271 E14A 27 inç 144 hz 1 ms (MPRT) Flat FHD IPS Freesync Monitör modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 5599.00, 8, N'/img/urunler/ASSET_MMS_182968173.jpg', 0, 1, 5, '2026-09-01T21:50:04.6289685', 6719.00, 2.5, 2, 5, N'Marka: MSI
Kategori: Monitör
Ekran boyutu: 27 inç
Yenileme hızı: 144 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (52, N'LENOVO L24-4C 24 inç 1 ms 144 hz Full HD IPS Monitör Gri 67DDKAC6TK', N'Lenovo', N'Lenovo markasının monitör kategorisindeki LENOVO L24-4C 24 inç 1 ms 144 hz Full HD IPS Monitör Gri 67DDKAC6TK modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 4699.00, 43, N'/img/urunler/ASSET_MMS_178838660.jpg', 0, 1, 5, '2026-06-20T21:50:04.6289806', 4899.00, 4.8, 6, 1, N'Marka: Lenovo
Kategori: Monitör
Ekran boyutu: 24 inç
Yenileme hızı: 144 Hz
Renk: Gri
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (53, N'RAMPAGE Crimson CR25R180 25'''' 200Hz 0.5ms CSOT FAST IPS FHD Freesync/G-Sync PC Flat Oyuncu Monitörü', N'Rampage', N'Rampage markasının monitör kategorisindeki RAMPAGE Crimson CR25R180 25'''' 200Hz 0.5ms CSOT FAST IPS FHD Freesync/G-Sync PC Flat Oyuncu Monitörü modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 4999.00, 56, N'/img/urunler/ASSET_MMS_147696031.jpg', 0, 1, 5, '2026-12-09T21:50:04.6289929', NULL, 0, 0, 3, N'Marka: Rampage
Kategori: Monitör
Ekran boyutu: 25 inç
Yenileme hızı: 200 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (54, N'SAMSUNG LS25HG402EUXUF Odyssey G4 25 inç 1 ms 300 hz FHD Gaming Monitör', N'Samsung', N'Samsung markasının monitör kategorisindeki SAMSUNG LS25HG402EUXUF Odyssey G4 25 inç 1 ms 300 hz FHD Gaming Monitör modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 7999.00, 10, N'/img/urunler/ASSET_MMS_180685008.jpg', 0, 1, 5, '2026-09-12T21:50:04.6290063', NULL, 4.5, 6, 3, N'Marka: Samsung
Kategori: Monitör
Ekran boyutu: 25 inç
Yenileme hızı: 300 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (55, N'SAMSUNG LS27FG530EUXUF G5 27 inç 200 Hz 1 ms IPS QHD Gaming Monitör', N'Samsung', N'Samsung markasının monitör kategorisindeki SAMSUNG LS27FG530EUXUF G5 27 inç 200 Hz 1 ms IPS QHD Gaming Monitör modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 9299.00, 19, N'/img/urunler/ASSET_MMS_170708777.jpg', 0, 1, 5, '2026-08-21T21:50:04.6290226', NULL, 4.9, 7, 1, N'Marka: Samsung
Kategori: Monitör
Ekran boyutu: 27 inç
Yenileme hızı: 200 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (56, N'MSI Pro MP243W E14 1920 x 1080 Flat IPS 144HZ 1MS Adaptive-Sync Monitör Beyaz', N'MSI', N'MSI markasının monitör kategorisindeki MSI Pro MP243W E14 1920 x 1080 Flat IPS 144HZ 1MS Adaptive-Sync Monitör Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 4799.00, 42, N'/img/urunler/ASSET_MMS_186548919.jpg', 1, 1, 5, '2026-11-20T21:50:04.6290342', NULL, 4.5, 2, 0, N'Marka: MSI
Kategori: Monitör
Yenileme hızı: 144 Hz
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (57, N'ASUS Tuf Gaming VG27AQ5A 27 inç 210Hz 0.3ms Fast IPS Gaming Monitör Siyah', N'ASUS', N'ASUS markasının monitör kategorisindeki ASUS Tuf Gaming VG27AQ5A 27 inç 210Hz 0.3ms Fast IPS Gaming Monitör Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 10899.00, 58, N'/img/urunler/ASSET_MMS_160109233.jpg', 0, 1, 5, '2026-12-14T21:50:04.6290506', NULL, 4.2, 5, 2, N'Marka: ASUS
Kategori: Monitör
Ekran boyutu: 27 inç
Yenileme hızı: 210 Hz
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (58, N'RAMPAGE CR25R300F Crimson 25 inç 300Hz 1 ms CSOT Fast IPS Full HD Freesync/G-Sync PC Flat Gaming Monitör', N'Rampage', N'Rampage markasının monitör kategorisindeki RAMPAGE CR25R300F Crimson 25 inç 300Hz 1 ms CSOT Fast IPS Full HD Freesync/G-Sync PC Flat Gaming Monitör modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 6999.00, 16, N'/img/urunler/ASSET_MMS_158436241.jpg', 0, 1, 5, '2026-08-21T21:50:04.6290742', 8469.00, 4.8, 4, 0, N'Marka: Rampage
Kategori: Monitör
Ekran boyutu: 25 inç
Yenileme hızı: 300 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (59, N'LENOVO Legion 24-10 24 inç 0.5 ms (MPRT) 240 Hz Full HD IPS Monitör 68C4GAC4TK', N'Lenovo', N'Lenovo markasının monitör kategorisindeki LENOVO Legion 24-10 24 inç 0.5 ms (MPRT) 240 Hz Full HD IPS Monitör 68C4GAC4TK modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 6999.00, 42, N'/img/urunler/ASSET_MMS_168002675.jpg', 0, 1, 5, '2026-08-21T21:50:04.6290947', NULL, 5, 7, 0, N'Marka: Lenovo
Kategori: Monitör
Ekran boyutu: 24 inç
Yenileme hızı: 240 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (60, N'ASUS Tuf Gaming VG249QM5A 23.8 inç 0.3 ms 240 hz Monitör', N'ASUS', N'ASUS markasının monitör kategorisindeki ASUS Tuf Gaming VG249QM5A 23.8 inç 0.3 ms 240 hz Monitör modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 6899.00, 26, N'/img/urunler/ASSET_MMS_165045336.jpg', 0, 1, 5, '2026-09-30T21:50:04.6291086', NULL, 4.5, 2, 0, N'Marka: ASUS
Kategori: Monitör
Ekran boyutu: 23.8 inç
Yenileme hızı: 240 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (61, N'CASPER Excalibur M.E27FVC-E 27'' 1 ms 300 Hz Full HD Fast VA Curved Oyuncu Monitörü Siyah', N'Casper', N'Casper markasının monitör kategorisindeki CASPER Excalibur M.E27FVC-E 27'' 1 ms 300 Hz Full HD Fast VA Curved Oyuncu Monitörü Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 8499.00, 49, N'/img/urunler/ASSET_MMS_148333378.jpg', 0, 1, 5, '2026-09-09T21:50:04.6291196', NULL, 4, 1, 0, N'Marka: Casper
Kategori: Monitör
Yenileme hızı: 300 Hz
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (62, N'LENOVO Legion 27-10 27" Full HD IPS 240Hz 0.5 ms (MPRT) Gaming Monitör 68C5GAC4TK', N'Lenovo', N'Lenovo markasının monitör kategorisindeki LENOVO Legion 27-10 27" Full HD IPS 240Hz 0.5 ms (MPRT) Gaming Monitör 68C5GAC4TK modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 7999.00, 42, N'/img/urunler/ASSET_MMS_168115001.jpg', 0, 1, 5, '2026-08-11T21:50:04.6291306', NULL, 3, 2, 1, N'Marka: Lenovo
Kategori: Monitör
Ekran boyutu: 27 inç
Yenileme hızı: 240 Hz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (63, N'JBL Tune 520BT Kablosuz Kulak Üstü Kulaklık Siyah', N'JBL', N'JBL markasının kulaklık kategorisindeki JBL Tune 520BT Kablosuz Kulak Üstü Kulaklık Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2399.00, 36, N'/img/urunler/ASSET_MMS_106093714.jpg', 0, 1, 6, '2026-08-12T21:50:04.6291445', NULL, 0, 0, 0, N'Marka: JBL
Kategori: Kulaklık
Bağlantı: Kablosuz
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (64, N'APPLE EarPods Kablolu Kulak İçi Kulaklık (Lightning Konnektörü)', N'Apple', N'Apple markasının kulaklık kategorisindeki APPLE EarPods Kablolu Kulak İçi Kulaklık (Lightning Konnektörü) modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1149.00, 47, N'/img/urunler/ASSET_MMS_148534679.jpg', 0, 1, 6, '2026-06-19T21:50:04.6291874', NULL, 4.8, 6, 0, N'Marka: Apple
Kategori: Kulaklık
Bağlantı: Kablolu
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (65, N'JBL Tune 730BT Wireless Kulak Üstü Kulaklık Siyah', N'JBL', N'JBL markasının kulaklık kategorisindeki JBL Tune 730BT Wireless Kulak Üstü Kulaklık Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 3889.00, 10, N'/img/urunler/ASSET_MMS_171260577.jpg', 0, 1, 6, '2026-09-30T21:50:04.6291965', 4479.00, 4.5, 6, 5, N'Marka: JBL
Kategori: Kulaklık
Bağlantı: Wireless
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (66, N'HUAWEI Freebuds SE 3 TWS Bluetooth Kulak İçi Kulaklık Seramik Bej', N'Huawei', N'Huawei markasının kulaklık kategorisindeki HUAWEI Freebuds SE 3 TWS Bluetooth Kulak İçi Kulaklık Seramik Bej modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1999.00, 8, N'/img/urunler/ASSET_MMS_148801633.jpg', 0, 1, 6, '2026-09-22T21:50:04.6292081', NULL, 3.8, 4, 0, N'Marka: Huawei
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Bej
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (67, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Siyah', N'Xiaomi', N'Xiaomi markasının kulaklık kategorisindeki XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 799.00, 45, N'/img/urunler/ASSET_MMS_145516793.jpg', 0, 1, 6, '2026-11-27T21:50:04.6292165', 949.00, 5, 1, 14, N'Marka: Xiaomi
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (68, N'XIAOMI Redmi Buds 8 Active TWS Bluetooth Kulak İçi Kulaklık Siyah', N'Xiaomi', N'Xiaomi markasının kulaklık kategorisindeki XIAOMI Redmi Buds 8 Active TWS Bluetooth Kulak İçi Kulaklık Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1249.00, 55, N'/img/urunler/ASSET_MMS_183463112.jpg', 0, 1, 6, '2026-09-15T21:50:04.6292238', 1519.00, 5, 3, 0, N'Marka: Xiaomi
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (69, N'JBL VIBE Beam2 True Wireless Kulak İçi Kulaklık Pembe', N'JBL', N'JBL markasının kulaklık kategorisindeki JBL VIBE Beam2 True Wireless Kulak İçi Kulaklık Pembe modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 3499.00, 40, N'/img/urunler/ASSET_MMS_171447329.jpg', 0, 1, 6, '2026-07-16T21:50:04.6292330', NULL, 5, 2, 1, N'Marka: JBL
Kategori: Kulaklık
Bağlantı: Wireless
Renk: Pembe
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (70, N'HONOR Choice X7e Active TWS Bluetooth Kulak İçi Kulaklık Beyaz', N'Honor', N'Honor markasının kulaklık kategorisindeki HONOR Choice X7e Active TWS Bluetooth Kulak İçi Kulaklık Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 999.00, 11, N'/img/urunler/ASSET_MMS_182905890.jpg', 1, 1, 6, '2026-07-05T21:50:04.6292397', NULL, 3, 1, 3, N'Marka: Honor
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (71, N'HUAWEI FreeBuds SE 4 ANC Bluetooth Kulak İçi Kulaklık Beyaz', N'Huawei', N'Huawei markasının kulaklık kategorisindeki HUAWEI FreeBuds SE 4 ANC Bluetooth Kulak İçi Kulaklık Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2499.00, 37, N'/img/urunler/ASSET_MMS_161249872.jpg', 0, 1, 6, '2026-10-08T21:50:04.6292465', 2779.00, 5, 2, 4, N'Marka: Huawei
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (72, N'JBL Tune Flex2 NC Bluetooth Kulak İçi Kulaklık Ghost Siyah KI /M', N'JBL', N'JBL markasının kulaklık kategorisindeki JBL Tune Flex2 NC Bluetooth Kulak İçi Kulaklık Ghost Siyah KI /M modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 5149.00, 1, N'/img/urunler/ASSET_MMS_148074818.jpg', 0, 1, 6, '2026-12-11T21:50:04.6292551', NULL, 4.3, 6, 0, N'Marka: JBL
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (73, N'JBL VIBE Beam2 True Wireless Kulak İçi Kulaklık Beyaz', N'JBL', N'JBL markasının kulaklık kategorisindeki JBL VIBE Beam2 True Wireless Kulak İçi Kulaklık Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 3499.00, 51, N'/img/urunler/ASSET_MMS_171447067.jpg', 0, 1, 6, '2026-10-04T21:50:04.6292618', NULL, 4.3, 3, 1, N'Marka: JBL
Kategori: Kulaklık
Bağlantı: Wireless
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (74, N'APPLE Airpods Pro 3 Bluetooth Kulak İçi Kulaklık MFHP4TU/A', N'Apple', N'Apple markasının kulaklık kategorisindeki APPLE Airpods Pro 3 Bluetooth Kulak İçi Kulaklık MFHP4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 14399.00, 49, N'/img/urunler/ASSET_MMS_162063273.jpg', 0, 1, 6, '2026-09-08T21:50:04.6292681', 15269.00, 4.6, 7, 2, N'Marka: Apple
Kategori: Kulaklık
Bağlantı: Bluetooth
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (75, N'HUAWEI Freebuds SE 3 TWS Bluetooth Kulak İçi Kulaklık Seramik Siyah', N'Huawei', N'Huawei markasının kulaklık kategorisindeki HUAWEI Freebuds SE 3 TWS Bluetooth Kulak İçi Kulaklık Seramik Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1999.00, 12, N'/img/urunler/ASSET_MMS_148801674.jpg', 0, 1, 6, '2026-07-26T21:50:04.6292770', NULL, 4.5, 2, 0, N'Marka: Huawei
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (76, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Beyaz', N'Xiaomi', N'Xiaomi markasının kulaklık kategorisindeki XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 799.00, 54, N'/img/urunler/ASSET_MMS_145518548.jpg', 0, 1, 6, '2026-07-07T21:50:04.6292843', NULL, 4, 4, 1, N'Marka: Xiaomi
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (77, N'JBL Tune 530BT Multi Connect Wireless Kulaklık Mavi', N'JBL', N'JBL markasının kulaklık kategorisindeki JBL Tune 530BT Multi Connect Wireless Kulaklık Mavi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2799.00, 52, N'/img/urunler/ASSET_MMS_171221977.jpg', 0, 1, 6, '2026-07-15T21:50:04.6292911', NULL, 4, 2, 0, N'Marka: JBL
Kategori: Kulaklık
Bağlantı: Wireless
Renk: Mavi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (78, N'PHILIPS TAH4209BL Kablosuz Kulak Üstü Kulaklık Mavi', N'Philips', N'Philips markasının kulaklık kategorisindeki PHILIPS TAH4209BL Kablosuz Kulak Üstü Kulaklık Mavi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1899.00, 42, N'/img/urunler/ASSET_MMS_188833489.jpg', 1, 1, 6, '2026-07-24T21:50:04.6293016', NULL, 4.2, 6, 6, N'Marka: Philips
Kategori: Kulaklık
Bağlantı: Kablosuz
Renk: Mavi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (79, N'UGREEN HiTune S3 True Clip Kablosuz Kulak İçi Kulaklık, 30 Saat Çalma Süresi, AI Gürültü Engelleme, Lila, 55430', N'Ugreen', N'Ugreen markasının kulaklık kategorisindeki UGREEN HiTune S3 True Clip Kablosuz Kulak İçi Kulaklık, 30 Saat Çalma Süresi, AI Gürültü Engelleme, Lila, 55430 modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2899.00, 17, N'/img/urunler/ASSET_MMS_155132993.jpg', 0, 1, 6, '2026-06-24T21:50:04.6293103', NULL, 5, 3, 3, N'Marka: Ugreen
Kategori: Kulaklık
Bağlantı: Kablosuz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (80, N'BASEUS D02 Pro Bluetooth Kulak Üstü Kulaklık Beyaz', N'Baseus', N'Baseus markasının kulaklık kategorisindeki BASEUS D02 Pro Bluetooth Kulak Üstü Kulaklık Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1299.00, 31, N'/img/urunler/ASSET_MMS_105939043.jpg', 0, 1, 6, '2026-11-09T21:50:04.6293236', NULL, 3, 3, 2, N'Marka: Baseus
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (81, N'CELLULARLINE Music Sound Maxi 3 ANC Katlanabilir Bluetooth Kulak Üstü Kulaklık Toz Pembe', N'Cellularline', N'Cellularline markasının kulaklık kategorisindeki CELLULARLINE Music Sound Maxi 3 ANC Katlanabilir Bluetooth Kulak Üstü Kulaklık Toz Pembe modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2999.00, 26, N'/img/urunler/ASSET_MMS_165220499.jpg', 0, 1, 6, '2026-07-02T21:50:04.6293354', NULL, 4.1, 7, 9, N'Marka: Cellularline
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Pembe
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (82, N'XIAOMI Redmi Buds 6 Play Bluetooth Kulak İçi Kulaklık Mavi', N'Xiaomi', N'Xiaomi markasının kulaklık kategorisindeki XIAOMI Redmi Buds 6 Play Bluetooth Kulak İçi Kulaklık Mavi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 799.00, 4, N'/img/urunler/ASSET_MMS_170669934.jpg', 0, 1, 6, '2026-07-14T21:50:04.6293446', NULL, 4.8, 4, 0, N'Marka: Xiaomi
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Mavi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (83, N'PHILIPS TAH4209BK Kablosuz Kulak Üstü Kulaklık Siyah', N'Philips', N'Philips markasının kulaklık kategorisindeki PHILIPS TAH4209BK Kablosuz Kulak Üstü Kulaklık Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1899.00, 4, N'/img/urunler/ASSET_MMS_143903134.jpg', 0, 1, 6, '2026-07-09T21:50:04.6293510', NULL, 4.3, 6, 0, N'Marka: Philips
Kategori: Kulaklık
Bağlantı: Kablosuz
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (84, N'XIAOMI Redmi Buds 8 Active TWS Bluetooth Kulak İçi Kulaklık Mavi', N'Xiaomi', N'Xiaomi markasının kulaklık kategorisindeki XIAOMI Redmi Buds 8 Active TWS Bluetooth Kulak İçi Kulaklık Mavi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1249.00, 9, N'/img/urunler/ASSET_MMS_183463169.jpg', 0, 1, 6, '2026-08-18T21:50:04.6293612', NULL, 3.8, 6, 4, N'Marka: Xiaomi
Kategori: Kulaklık
Bağlantı: Bluetooth
Renk: Mavi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (85, N'JBL Tune 530BT Multi Connect Wireless Kulaklık Siyah', N'JBL', N'JBL markasının kulaklık kategorisindeki JBL Tune 530BT Multi Connect Wireless Kulaklık Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2799.00, 18, N'/img/urunler/ASSET_MMS_171222052.jpg', 0, 1, 6, '2026-11-24T21:50:04.6293681', 3169.00, 4, 4, 0, N'Marka: JBL
Kategori: Kulaklık
Bağlantı: Wireless
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (86, N'UGREEN HiTune S3 True Clip Kablosuz Kulak İçi Kulaklık, Siyah, 45785', N'Ugreen', N'Ugreen markasının kulaklık kategorisindeki UGREEN HiTune S3 True Clip Kablosuz Kulak İçi Kulaklık, Siyah, 45785 modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2899.00, 37, N'/img/urunler/ASSET_MMS_155132550.jpg', 0, 1, 6, '2026-08-09T21:50:04.6293756', NULL, 4.7, 7, 3, N'Marka: Ugreen
Kategori: Kulaklık
Bağlantı: Kablosuz
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (87, N'APPLE MJKR4TU/A Watch SE 3 GPS 40 mm Yıldız Işığı Alüminyum Kasa ve Kum Spor Kordon - S/M', N'Apple', N'Apple markasının akıllı saat kategorisindeki APPLE MJKR4TU/A Watch SE 3 GPS 40 mm Yıldız Işığı Alüminyum Kasa ve Kum Spor Kordon - S/M modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 13999.00, 33, N'/img/urunler/ASSET_MMS_183560224.jpg', 0, 1, 7, '2026-09-10T21:50:04.6293864', 15399.00, 4.7, 3, 7, N'Marka: Apple
Kategori: Akıllı Saat
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (88, N'HUAWEI Watch Fit 5 Akıllı Saat Beyaz', N'Huawei', N'Huawei markasının akıllı saat kategorisindeki HUAWEI Watch Fit 5 Akıllı Saat Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 6999.00, 56, N'/img/urunler/ASSET_MMS_175677854.jpg', 0, 1, 7, '2026-06-24T21:50:04.6294001', 7399.00, 3.5, 2, 1, N'Marka: Huawei
Kategori: Akıllı Saat
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (89, N'HUAWEI Watch Fit 5 Akıllı Saat Siyah', N'Huawei', N'Huawei markasının akıllı saat kategorisindeki HUAWEI Watch Fit 5 Akıllı Saat Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 6999.00, 20, N'/img/urunler/ASSET_MMS_175678160.jpg', 0, 1, 7, '2026-07-18T21:50:04.6294057', 7399.00, 4.5, 6, 2, N'Marka: Huawei
Kategori: Akıllı Saat
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (90, N'XIAOMI Redmi Watch 6 Lite Akıllı Saat Steel Gray', N'Xiaomi', N'Xiaomi markasının akıllı saat kategorisindeki XIAOMI Redmi Watch 6 Lite Akıllı Saat Steel Gray modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 3799.00, 10, N'/img/urunler/ASSET_MMS_183891979.jpg', 0, 1, 7, '2026-09-24T21:50:04.6294109', NULL, 4.3, 7, 5, N'Marka: Xiaomi
Kategori: Akıllı Saat
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (91, N'HUAWEI Watch Fit 5 Akıllı Saat Mor', N'Huawei', N'Huawei markasının akıllı saat kategorisindeki HUAWEI Watch Fit 5 Akıllı Saat Mor modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 6999.00, 54, N'/img/urunler/ASSET_MMS_175677976.jpg', 0, 1, 7, '2026-07-09T21:50:04.6294185', 7399.00, 4.1, 7, 4, N'Marka: Huawei
Kategori: Akıllı Saat
Renk: Mor
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (92, N'HUAWEI Watch GT7 Pro 46 mm Akıllı Saat Siyah', N'Huawei', N'Huawei markasının akıllı saat kategorisindeki HUAWEI Watch GT7 Pro 46 mm Akıllı Saat Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 17999.00, 40, N'/img/urunler/ASSET_MMS_183783691.jpg', 0, 1, 7, '2026-09-23T21:50:04.6294235', NULL, 5, 2, 2, N'Marka: Huawei
Kategori: Akıllı Saat
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (93, N'XIAOMI Redmi Watch 6 Akıllı Saat Lite Siyah', N'Xiaomi', N'Xiaomi markasının akıllı saat kategorisindeki XIAOMI Redmi Watch 6 Akıllı Saat Lite Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 3799.00, 43, N'/img/urunler/ASSET_MMS_183432688.jpg', 0, 1, 7, '2026-10-09T21:50:04.6294306', 4069.00, 4, 2, 5, N'Marka: Xiaomi
Kategori: Akıllı Saat
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (94, N'HUAWEI Watch GT7 41 mm Akıllı Saat Pembe', N'Huawei', N'Huawei markasının akıllı saat kategorisindeki HUAWEI Watch GT7 41 mm Akıllı Saat Pembe modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 12799.00, 2, N'/img/urunler/ASSET_MMS_183781869.jpg', 0, 1, 7, '2026-10-12T21:50:04.6294358', NULL, 4.2, 6, 6, N'Marka: Huawei
Kategori: Akıllı Saat
Renk: Pembe
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (95, N'HONOR Watch x5i Akıllı Saat Beyaz', N'Honor', N'Honor markasının akıllı saat kategorisindeki HONOR Watch x5i Akıllı Saat Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2599.00, 16, N'/img/urunler/ASSET_MMS_175198805.jpg', 0, 1, 7, '2026-07-28T21:50:04.6294448', NULL, 4, 2, 1, N'Marka: Honor
Kategori: Akıllı Saat
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (96, N'HONOR Watch x5i Akıllı Saat Siyah', N'Honor', N'Honor markasının akıllı saat kategorisindeki HONOR Watch x5i Akıllı Saat Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2599.00, 57, N'/img/urunler/ASSET_MMS_175199233.jpg', 0, 1, 7, '2026-10-24T21:50:04.6294503', NULL, 4, 4, 2, N'Marka: Honor
Kategori: Akıllı Saat
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (97, N'HUAWEI Watch GT7 46 mm Akıllı Saat Siyah', N'Huawei', N'Huawei markasının akıllı saat kategorisindeki HUAWEI Watch GT7 46 mm Akıllı Saat Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 13499.00, 36, N'/img/urunler/ASSET_MMS_183783173.jpg', 1, 1, 7, '2026-11-19T21:50:04.6294549', NULL, 4, 2, 1, N'Marka: Huawei
Kategori: Akıllı Saat
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (98, N'LG Xboom CK43N 300W Party Hi-Fi Bluetooth Hoparlör Siyah', N'LG', N'LG markasının hoparlör kategorisindeki LG Xboom CK43N 300W Party Hi-Fi Bluetooth Hoparlör Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 4999.00, 46, N'/img/urunler/ASSET_MMS_168919664.jpg', 0, 1, 8, '2026-09-20T21:50:04.6294616', NULL, 0, 0, 5, N'Marka: LG
Kategori: Hoparlör
Bağlantı: Bluetooth
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (99, N'LG xboom Grab by will.i.am | Bluetooth Hoparlör | Kolay Taşınabilirlik ile xboom İmza Sesi', N'LG', N'LG markasının hoparlör kategorisindeki LG xboom Grab by will.i.am | Bluetooth Hoparlör | Kolay Taşınabilirlik ile xboom İmza Sesi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 4339.00, 50, N'/img/urunler/ASSET_MMS_166733936.jpg', 1, 1, 8, '2026-09-20T21:50:04.6294719', 5039.00, 4, 5, 3, N'Marka: LG
Kategori: Hoparlör
Bağlantı: Bluetooth
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (100, N'ONVO OVPS120F Taşınabilir Bluetooth Hoparlör', N'Onvo', N'Onvo markasının hoparlör kategorisindeki ONVO OVPS120F Taşınabilir Bluetooth Hoparlör modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 7497.00, 13, N'/img/urunler/ASSET_MMS_170590459.jpg', 0, 1, 8, '2026-08-07T21:50:04.6294809', 8647.00, 4.5, 2, 0, N'Marka: Onvo
Kategori: Hoparlör
Bağlantı: Bluetooth
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (101, N'PEAQ Iconic Vibe 2 - PPA 600-RW Robbie Williams Edition 120W Bluetooth Hoparlör', N'Peaq', N'Peaq markasının hoparlör kategorisindeki PEAQ Iconic Vibe 2 - PPA 600-RW Robbie Williams Edition 120W Bluetooth Hoparlör modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 6999.00, 36, N'/img/urunler/ASSET_MMS_165960635.jpg', 0, 1, 8, '2026-06-20T21:50:04.6294874', 8119.00, 4.5, 6, 1, N'Marka: Peaq
Kategori: Hoparlör
Bağlantı: Bluetooth
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (102, N'KONFTEL Ego 1000mAh Bluetooth/USB/AUX/ LED Panelli Hoparlör Siyah', N'Konftel', N'Konftel markasının hoparlör kategorisindeki KONFTEL Ego 1000mAh Bluetooth/USB/AUX/ LED Panelli Hoparlör Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 717.00, 32, N'/img/urunler/ASSET_MMS_145571552.jpg', 0, 1, 8, '2026-10-17T21:50:04.6294991', 757.00, 4.3, 6, 0, N'Marka: Konftel
Kategori: Hoparlör
Bağlantı: Bluetooth
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (103, N'JBL Charge6, Bluetooth Hoparlör, IP68, Siyah', N'JBL', N'JBL markasının hoparlör kategorisindeki JBL Charge6, Bluetooth Hoparlör, IP68, Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 10799.00, 22, N'/img/urunler/ASSET_MMS_153487689.jpg', 0, 1, 8, '2026-09-18T21:50:04.6295078', 11559.00, 5, 2, 0, N'Marka: JBL
Kategori: Hoparlör
Bağlantı: Bluetooth
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (104, N'JBL GRIP Bluetooth Hoparlör Siyah', N'JBL', N'JBL markasının hoparlör kategorisindeki JBL GRIP Bluetooth Hoparlör Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 4999.00, 19, N'/img/urunler/ASSET_MMS_164813942.jpg', 0, 1, 8, '2026-08-06T21:50:04.6295148', NULL, 4, 2, 2, N'Marka: JBL
Kategori: Hoparlör
Bağlantı: Bluetooth
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (105, N'LG Xboom Stage 501 by will.i.am | Karaoke Master | Bluetooth Hoparlör Siyah', N'LG', N'LG markasının hoparlör kategorisindeki LG Xboom Stage 501 by will.i.am | Karaoke Master | Bluetooth Hoparlör Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 19999.00, 9, N'/img/urunler/ASSET_MMS_179113022.jpg', 0, 1, 8, '2026-12-08T21:50:04.6295193', NULL, 3.8, 5, 0, N'Marka: LG
Kategori: Hoparlör
Bağlantı: Bluetooth
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (106, N'LG XBOOM CL65 950W 2.2 Kanal Bluetooth Parti Ses Sistemi', N'LG', N'LG markasının hoparlör kategorisindeki LG XBOOM CL65 950W 2.2 Kanal Bluetooth Parti Ses Sistemi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 9999.00, 1, N'/img/urunler/ASSET_MMS_173959896.jpg', 0, 1, 8, '2026-08-16T21:50:04.6295312', NULL, 4.2, 6, 0, N'Marka: LG
Kategori: Hoparlör
Bağlantı: Bluetooth
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (107, N'JBL GO5, IP67, Bluetooth Hoparlör Kırmızı', N'JBL', N'JBL markasının hoparlör kategorisindeki JBL GO5, IP67, Bluetooth Hoparlör Kırmızı modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 3299.00, 10, N'/img/urunler/ASSET_MMS_174309727.jpg', 0, 1, 8, '2026-07-05T21:50:04.6295417', NULL, 3.8, 4, 1, N'Marka: JBL
Kategori: Hoparlör
Bağlantı: Bluetooth
Renk: Kırmızı
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (108, N'JBL Clip 5 Taşınabilir Bluetooth Hoparlör Mavi', N'JBL', N'JBL markasının hoparlör kategorisindeki JBL Clip 5 Taşınabilir Bluetooth Hoparlör Mavi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 4489.00, 1, N'/img/urunler/ASSET_MMS_141787213.jpg', 0, 1, 8, '2026-10-22T21:50:04.6295486', 4939.00, 0, 0, 7, N'Marka: JBL
Kategori: Hoparlör
Bağlantı: Bluetooth
Renk: Mavi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (109, N'JBL Partybox 710 Bluetooth Hoparlör (Party Speaker ) Siyah', N'JBL', N'JBL markasının hoparlör kategorisindeki JBL Partybox 710 Bluetooth Hoparlör (Party Speaker ) Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 44899.00, 1, N'/img/urunler/ASSET_MMS_89947512.jpg', 0, 1, 8, '2026-11-17T21:50:04.6295571', NULL, 4.7, 6, 1, N'Marka: JBL
Kategori: Hoparlör
Bağlantı: Bluetooth
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (110, N'LOGITECH Pebble Keys 2 K380s Multi-Device Bluetooth Klavye Pudra Pembe (Türkçe Tuş Dizimi)', N'Logitech', N'Logitech markasının klavye kategorisindeki LOGITECH Pebble Keys 2 K380s Multi-Device Bluetooth Klavye Pudra Pembe (Türkçe Tuş Dizimi) modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1799.00, 30, N'/img/urunler/ASSET_MMS_166558099.jpg', 1, 1, 11, '2026-09-14T21:50:04.6295648', NULL, 0, 0, 0, N'Marka: Logitech
Kategori: Klavye
Bağlantı: Bluetooth
Renk: Pembe
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (111, N'LOGITECH MK295 Sessiz Kablosuz Türkçe Q Klavye Mouse Seti - Siyah', N'Logitech', N'Logitech markasının klavye kategorisindeki LOGITECH MK295 Sessiz Kablosuz Türkçe Q Klavye Mouse Seti - Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1699.00, 37, N'/img/urunler/ASSET_MMS_166598140.jpg', 0, 1, 11, '2026-09-18T21:50:04.6295753', NULL, 4.2, 4, 0, N'Marka: Logitech
Kategori: Klavye
Bağlantı: Kablosuz
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (112, N'LOGITECH MK250 Kablosuz Bluetooth Kablosuz Klavye ve Mouse Seti Beyaz', N'Logitech', N'Logitech markasının klavye kategorisindeki LOGITECH MK250 Kablosuz Bluetooth Kablosuz Klavye ve Mouse Seti Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1259.00, 0, N'/img/urunler/ASSET_MMS_160527031.jpg', 0, 1, 11, '2026-10-23T21:50:04.6295865', NULL, 4.5, 2, 0, N'Marka: Logitech
Kategori: Klavye
Bağlantı: Kablosuz
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (113, N'LOGITECH K120 USB Kablolu Türkçe Q Klavye - Siyah', N'Logitech', N'Logitech markasının klavye kategorisindeki LOGITECH K120 USB Kablolu Türkçe Q Klavye - Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 499.00, 4, N'/img/urunler/ASSET_MMS_56417620.jpg', 0, 1, 11, '2026-09-23T21:50:04.6295949', NULL, 4.5, 2, 2, N'Marka: Logitech
Kategori: Klavye
Bağlantı: USB
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (114, N'EVEREST KM-6284 Whisker Renkli Tuşlu Kablosuz Q Klavye + Mouse Set Bej', N'Everest', N'Everest markasının klavye kategorisindeki EVEREST KM-6284 Whisker Renkli Tuşlu Kablosuz Q Klavye + Mouse Set Bej modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1399.00, 39, N'/img/urunler/ASSET_MMS_134978135.jpg', 0, 1, 11, '2026-11-13T21:50:04.6296024', 1489.00, 4.4, 5, 11, N'Marka: Everest
Kategori: Klavye
Bağlantı: Kablosuz
Renk: Bej
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (115, N'HAVIT KB920L Plus-Tur RGB Mekanik Gaming Klavye Beyaz', N'Havit', N'Havit markasının klavye kategorisindeki HAVIT KB920L Plus-Tur RGB Mekanik Gaming Klavye Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2299.00, 55, N'/img/urunler/ASSET_MMS_186759755.jpg', 0, 1, 11, '2026-11-27T21:50:04.6296141', NULL, 4, 5, 1, N'Marka: Havit
Kategori: Klavye
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (116, N'DEXIM DKB0001 Prime Bluetooth Kablosuz Klavye Beyaz', N'Dexim', N'Dexim markasının klavye kategorisindeki DEXIM DKB0001 Prime Bluetooth Kablosuz Klavye Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 377.00, 18, N'/img/urunler/ASSET_MMS_81439723.jpg', 0, 1, 11, '2026-11-06T21:50:04.6296232', 397.00, 4.4, 5, 1, N'Marka: Dexim
Kategori: Klavye
Bağlantı: Bluetooth
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (117, N'HAVIT KB920L Plus-Tur RGB Mekanik Gaming Klavye Siyah', N'Havit', N'Havit markasının klavye kategorisindeki HAVIT KB920L Plus-Tur RGB Mekanik Gaming Klavye Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2299.00, 45, N'/img/urunler/ASSET_MMS_186766976.jpg', 0, 1, 11, '2026-11-15T21:50:04.6296311', 2789.00, 4.7, 3, 3, N'Marka: Havit
Kategori: Klavye
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (118, N'MYARCADE Gamer V Retro Konsol 220 Oyun Gri Mor', N'MyArcade', N'MyArcade markasının oyun konsolu kategorisindeki MYARCADE Gamer V Retro Konsol 220 Oyun Gri Mor modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1489.00, 18, N'/img/urunler/ASSET_MMS_148069979.jpg', 0, 1, 9, '2026-10-11T21:50:04.6296396', 1699.00, 5, 5, 3, N'Marka: MyArcade
Kategori: Oyun Konsolu
Renk: Gri
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (119, N'SONY Playstation 5 Digital E Chassis/Emae Oyun Konsolu', N'Sony', N'Sony markasının oyun konsolu kategorisindeki SONY Playstation 5 Digital E Chassis/Emae Oyun Konsolu modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 57999.00, 1, N'/img/urunler/ASSET_MMS_166412366.jpg', 0, 1, 9, '2026-08-09T21:50:04.6296481', 64379.00, 3.8, 4, 0, N'Marka: Sony
Kategori: Oyun Konsolu
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (120, N'SONY Playstation Portal Siyah', N'Sony', N'Sony markasının oyun konsolu kategorisindeki SONY Playstation Portal Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 23999.00, 43, N'/img/urunler/ASSET_MMS_164415780.jpg', 0, 1, 9, '2026-07-01T21:50:04.6296540', 25439.00, 4, 5, 1, N'Marka: Sony
Kategori: Oyun Konsolu
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (121, N'MYARCADE Gamestation Dataeast Jaleco Retro Konsol Siyah', N'MyArcade', N'MyArcade markasının oyun konsolu kategorisindeki MYARCADE Gamestation Dataeast Jaleco Retro Konsol Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 4497.00, 9, N'/img/urunler/ASSET_MMS_148067785.jpg', 0, 1, 9, '2026-09-18T21:50:04.6296582', 4747.00, 4.2, 4, 0, N'Marka: MyArcade
Kategori: Oyun Konsolu
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (122, N'SONY DS/PS5 Standart PS5 Konsol', N'Sony', N'Sony markasının oyun konsolu kategorisindeki SONY DS/PS5 Standart PS5 Konsol modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 66999.00, 58, N'/img/urunler/ASSET_MMS_168122989.jpg', 0, 1, 9, '2026-08-15T21:50:04.6296645', NULL, 4, 2, 1, N'Marka: Sony
Kategori: Oyun Konsolu
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (123, N'NINTENDO Switch 2 Konsol Legend Of Zelda 40TH Anniversary Paketi', N'Nintendo', N'Nintendo markasının oyun konsolu kategorisindeki NINTENDO Switch 2 Konsol Legend Of Zelda 40TH Anniversary Paketi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 54999.00, 11, N'/img/urunler/ASSET_MMS_188464986.jpg', 1, 1, 9, '2026-11-14T21:50:04.6296702', NULL, 5, 3, 0, N'Marka: Nintendo
Kategori: Oyun Konsolu
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (124, N'MYARCADE Pixel Player Atari Portable Retro Oyun Konsolu 308 Oyun', N'MyArcade', N'MyArcade markasının oyun konsolu kategorisindeki MYARCADE Pixel Player Atari Portable Retro Oyun Konsolu 308 Oyun modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2447.00, 43, N'/img/urunler/ASSET_MMS_155805417.jpg', 0, 1, 9, '2026-07-19T21:50:04.6296775', 2579.00, 5, 3, 15, N'Marka: MyArcade
Kategori: Oyun Konsolu
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (125, N'SONY Playstation 5 Digital/Wolverine Bundle Konsol', N'Sony', N'Sony markasının oyun konsolu kategorisindeki SONY Playstation 5 Digital/Wolverine Bundle Konsol modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 61999.00, 29, N'/img/urunler/ASSET_MMS_183631015.jpg', 0, 1, 9, '2026-07-21T21:50:04.6296855', 73779.00, 3.8, 4, 0, N'Marka: Sony
Kategori: Oyun Konsolu
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (126, N'NINTENDO Switch 2 Konsol Mavi Kırmızı', N'Nintendo', N'Nintendo markasının oyun konsolu kategorisindeki NINTENDO Switch 2 Konsol Mavi Kırmızı modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 45999.00, 18, N'/img/urunler/ASSET_MMS_164371869.jpg', 0, 1, 9, '2026-08-05T21:50:04.6296911', NULL, 4.6, 7, 4, N'Marka: Nintendo
Kategori: Oyun Konsolu
Renk: Mavi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (127, N'SONY Playstation Portal Remote Oyun Konsolu Beyaz', N'Sony', N'Sony markasının oyun konsolu kategorisindeki SONY Playstation Portal Remote Oyun Konsolu Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 17849.00, 46, N'/img/urunler/ASSET_MMS_139759078.jpg', 0, 1, 9, '2026-11-13T21:50:04.6296980', 23999.00, 5, 1, 1, N'Marka: Sony
Kategori: Oyun Konsolu
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (128, N'NINTENDO Switch Oled Konsol Kırmızı Mavi', N'Nintendo', N'Nintendo markasının oyun konsolu kategorisindeki NINTENDO Switch Oled Konsol Kırmızı Mavi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 34999.00, 32, N'/img/urunler/ASSET_MMS_141636147.jpg', 0, 1, 9, '2026-08-10T21:50:04.6297032', NULL, 0, 0, 1, N'Marka: Nintendo
Kategori: Oyun Konsolu
Renk: Kırmızı
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (129, N'NINTENDO Switch 2 Konsol Pokemon Pokopia Paketi', N'Nintendo', N'Nintendo markasının oyun konsolu kategorisindeki NINTENDO Switch 2 Konsol Pokemon Pokopia Paketi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 52999.00, 0, N'/img/urunler/ASSET_MMS_180399621.jpg', 0, 1, 9, '2026-06-27T21:50:04.6297078', NULL, 0, 0, 1, N'Marka: Nintendo
Kategori: Oyun Konsolu
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (130, N'MYARCADE Gamer V Retro Konsol 300 Oyun Gri', N'MyArcade', N'MyArcade markasının oyun konsolu kategorisindeki MYARCADE Gamer V Retro Konsol 300 Oyun Gri modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1997.00, 18, N'/img/urunler/ASSET_MMS_155909144.jpg', 1, 1, 9, '2026-08-25T21:50:04.6297147', 2199.00, 4.6, 7, 0, N'Marka: MyArcade
Kategori: Oyun Konsolu
Renk: Gri
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (131, N'MYARCADE Street Fighter II Champ Retro Konsol Gri', N'MyArcade', N'MyArcade markasının oyun konsolu kategorisindeki MYARCADE Street Fighter II Champ Retro Konsol Gri modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 5597.00, 40, N'/img/urunler/ASSET_MMS_148121453.jpg', 0, 1, 9, '2026-09-09T21:50:04.6297212', 5897.00, 4, 1, 1, N'Marka: MyArcade
Kategori: Oyun Konsolu
Renk: Gri
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (132, N'NINTENDO Switch 2 Konsol Sports Resort + 3 Ay Nso Paketi El Konsolu', N'Nintendo', N'Nintendo markasının oyun konsolu kategorisindeki NINTENDO Switch 2 Konsol Sports Resort + 3 Ay Nso Paketi El Konsolu modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 52999.00, 40, N'/img/urunler/ASSET_MMS_185205857.jpg', 0, 1, 9, '2026-08-22T21:50:04.6297254', NULL, 5, 5, 4, N'Marka: Nintendo
Kategori: Oyun Konsolu
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (133, N'MYARCADE Atari Retro Konsol 100 Oyun', N'MyArcade', N'MyArcade markasının oyun konsolu kategorisindeki MYARCADE Atari Retro Konsol 100 Oyun modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 3247.00, 9, N'/img/urunler/ASSET_MMS_148123700.jpg', 0, 1, 9, '2026-06-26T21:50:04.6297345', 3397.00, 4.5, 4, 3, N'Marka: MyArcade
Kategori: Oyun Konsolu
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (134, N'ROBOROCK QREVO 2 Pro Robot Süpürge Beyaz', N'Roborock', N'Roborock markasının robot süpürge kategorisindeki ROBOROCK QREVO 2 Pro Robot Süpürge Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 44999.00, 27, N'/img/urunler/ASSET_MMS_181121185.jpg', 0, 1, 13, '2026-11-29T21:50:04.6297406', NULL, 5, 1, 2, N'Marka: Roborock
Kategori: Robot Süpürge
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (135, N'ROBOROCK S8 Pro Robot Süpürge Beyaz', N'Roborock', N'Roborock markasının robot süpürge kategorisindeki ROBOROCK S8 Pro Robot Süpürge Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 14999.00, 1, N'/img/urunler/ASSET_MMS_153805803.jpg', 0, 1, 13, '2026-07-23T21:50:04.6297458', NULL, 3.5, 2, 2, N'Marka: Roborock
Kategori: Robot Süpürge
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (136, N'ROBOROCK Qrevo L Pro İstasyonlu Robot Süpürge Beyaz', N'Roborock', N'Roborock markasının robot süpürge kategorisindeki ROBOROCK Qrevo L Pro İstasyonlu Robot Süpürge Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 37999.00, 59, N'/img/urunler/ASSET_MMS_174729076.jpg', 0, 1, 13, '2026-07-21T21:50:04.6297512', NULL, 4.5, 2, 0, N'Marka: Roborock
Kategori: Robot Süpürge
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (137, N'ROBOROCK S9 Plus Robot Süpürge Beyaz', N'Roborock', N'Roborock markasının robot süpürge kategorisindeki ROBOROCK S9 Plus Robot Süpürge Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 24999.00, 30, N'/img/urunler/ASSET_MMS_176591073.jpg', 1, 1, 13, '2026-07-22T21:50:04.6297586', NULL, 3, 2, 3, N'Marka: Roborock
Kategori: Robot Süpürge
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (138, N'ROBOROCK S9 Robot Süpürge Beyaz', N'Roborock', N'Roborock markasının robot süpürge kategorisindeki ROBOROCK S9 Robot Süpürge Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 17999.00, 42, N'/img/urunler/ASSET_MMS_176590771.jpg', 0, 1, 13, '2026-07-27T21:50:04.6297640', 21419.00, 4.6, 7, 2, N'Marka: Roborock
Kategori: Robot Süpürge
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (139, N'DREAME F10 Robot Süpürge Beyaz', N'Dreame', N'Dreame markasının robot süpürge kategorisindeki DREAME F10 Robot Süpürge Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 14999.00, 4, N'/img/urunler/ASSET_MMS_167525392.jpg', 0, 1, 13, '2026-09-17T21:50:04.6297691', 16799.00, 4.4, 5, 3, N'Marka: Dreame
Kategori: Robot Süpürge
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (140, N'DYSON Spot+Scrub™ AI Islak ve Kuru Robot Süpürge', N'Dyson', N'Dyson markasının robot süpürge kategorisindeki DYSON Spot+Scrub™ AI Islak ve Kuru Robot Süpürge modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 39999.00, 3, N'/img/urunler/ASSET_MMS_170536744.jpg', 0, 1, 13, '2026-11-20T21:50:04.6297742', NULL, 5, 1, 1, N'Marka: Dyson
Kategori: Robot Süpürge
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (141, N'ROBOROCK S8 Pro Plus Robot Süpürge Beyaz', N'Roborock', N'Roborock markasının robot süpürge kategorisindeki ROBOROCK S8 Pro Plus Robot Süpürge Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 22999.00, 24, N'/img/urunler/ASSET_MMS_155420735.jpg', 1, 1, 13, '2026-12-13T21:50:04.6297821', NULL, 4.8, 5, 3, N'Marka: Roborock
Kategori: Robot Süpürge
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (142, N'DREAME L40 Ultra CE Robot Süpürge Beyaz', N'Dreame', N'Dreame markasının robot süpürge kategorisindeki DREAME L40 Ultra CE Robot Süpürge Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 34999.00, 45, N'/img/urunler/ASSET_MMS_189039624.jpg', 0, 1, 13, '2026-09-07T21:50:04.6297876', NULL, 4.7, 6, 5, N'Marka: Dreame
Kategori: Robot Süpürge
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (143, N'ROBOROCK Qrevo C Pro İstasyonlu Robot Süpürge Beyaz', N'Roborock', N'Roborock markasının robot süpürge kategorisindeki ROBOROCK Qrevo C Pro İstasyonlu Robot Süpürge Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 39999.00, 56, N'/img/urunler/ASSET_MMS_170570416.jpg', 0, 1, 13, '2026-09-24T21:50:04.6297932', NULL, 4.7, 3, 0, N'Marka: Roborock
Kategori: Robot Süpürge
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (144, N'ROBOROCK Saros 20 Robot Süpürge Siyah', N'Roborock', N'Roborock markasının robot süpürge kategorisindeki ROBOROCK Saros 20 Robot Süpürge Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 74999.00, 51, N'/img/urunler/ASSET_MMS_174779847.jpg', 1, 1, 13, '2026-11-28T21:50:04.6297981', NULL, 5, 1, 0, N'Marka: Roborock
Kategori: Robot Süpürge
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (145, N'DREAME L40 Plus Robot Süpürge', N'Dreame', N'Dreame markasının robot süpürge kategorisindeki DREAME L40 Plus Robot Süpürge modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 24999.00, 9, N'/img/urunler/ASSET_MMS_174194193.jpg', 0, 1, 13, '2026-06-21T21:50:04.6298051', NULL, 4.5, 2, 4, N'Marka: Dreame
Kategori: Robot Süpürge
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (146, N'PHILIPS EP5544/50 Tam Otomatik Espresso Makinesi Gri Siyah', N'Philips', N'Philips markasının kahve makinesi kategorisindeki PHILIPS EP5544/50 Tam Otomatik Espresso Makinesi Gri Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 22999.00, 24, N'/img/urunler/ASSET_MMS_188460203.jpg', 0, 1, 14, '2026-09-11T21:50:04.6298110', NULL, 0, 0, 0, N'Marka: Philips
Kategori: Kahve Makinesi
Renk: Gri
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (147, N'DELONGHI Magnifica Plus ECAM320.70.TB Tam Otomatik Kahve Makinesi', N'DeLonghi', N'DeLonghi markasının kahve makinesi kategorisindeki DELONGHI Magnifica Plus ECAM320.70.TB Tam Otomatik Kahve Makinesi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 29999.00, 37, N'/img/urunler/ASSET_MMS_146916100.jpg', 1, 1, 14, '2026-12-07T21:50:04.6298205', NULL, 4.3, 3, 0, N'Marka: DeLonghi
Kategori: Kahve Makinesi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (148, N'ARZUM OK004 Okka Minio Otomatik Türk Kahve Makinesi Bakır', N'Arzum', N'Arzum markasının kahve makinesi kategorisindeki ARZUM OK004 Okka Minio Otomatik Türk Kahve Makinesi Bakır modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1869.00, 44, N'/img/urunler/ASSET_MMS_150022053.jpg', 0, 1, 14, '2026-11-08T21:50:04.6298302', NULL, 3.7, 6, 0, N'Marka: Arzum
Kategori: Kahve Makinesi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (149, N'PHILIPS LatteGo EP3347/90 Tam Otomatik Espresso Makinesi', N'Philips', N'Philips markasının kahve makinesi kategorisindeki PHILIPS LatteGo EP3347/90 Tam Otomatik Espresso Makinesi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 18099.00, 48, N'/img/urunler/ASSET_MMS_147380889.jpg', 0, 1, 14, '2026-11-25T21:50:04.6298414', NULL, 4, 2, 0, N'Marka: Philips
Kategori: Kahve Makinesi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (150, N'GRUNDIG TCM 7061 D 1100W İkili Çelik Türk Kahve Makinesi Siyah', N'Grundig', N'Grundig markasının kahve makinesi kategorisindeki GRUNDIG TCM 7061 D 1100W İkili Çelik Türk Kahve Makinesi Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 9499.00, 26, N'/img/urunler/ASSET_MMS_135299644.jpg', 1, 1, 14, '2026-08-15T21:50:04.6298510', 10449.00, 4.4, 5, 0, N'Marka: Grundig
Kategori: Kahve Makinesi
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (151, N'PHILIPS 5000 Serisi Türk Kahve Makinesi HDA150/61 Siyah Gümüş', N'Philips', N'Philips markasının kahve makinesi kategorisindeki PHILIPS 5000 Serisi Türk Kahve Makinesi HDA150/61 Siyah Gümüş modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 4199.00, 16, N'/img/urunler/ASSET_MMS_134715875.jpg', 0, 1, 14, '2026-08-17T21:50:04.6298629', NULL, 5, 2, 0, N'Marka: Philips
Kategori: Kahve Makinesi
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (152, N'DELONGHI Magnifica Evo ECAM290.85.SBB Tam Otomatik Espresso Makinesi', N'DeLonghi', N'DeLonghi markasının kahve makinesi kategorisindeki DELONGHI Magnifica Evo ECAM290.85.SBB Tam Otomatik Espresso Makinesi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 25999.00, 14, N'/img/urunler/ASSET_MMS_175227550.jpg', 0, 1, 14, '2026-10-12T21:50:04.6298744', NULL, 4.2, 6, 0, N'Marka: DeLonghi
Kategori: Kahve Makinesi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (153, N'GRUNDIG KSM 6430 Delisia Coffee Yarı Otomatik Kapsüllü Süt Hazneli Espresso Makinesi', N'Grundig', N'Grundig markasının kahve makinesi kategorisindeki GRUNDIG KSM 6430 Delisia Coffee Yarı Otomatik Kapsüllü Süt Hazneli Espresso Makinesi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 9999.00, 32, N'/img/urunler/ASSET_MMS_143764579.jpg', 0, 1, 14, '2026-08-02T21:50:04.6298858', NULL, 0, 0, 0, N'Marka: Grundig
Kategori: Kahve Makinesi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (154, N'NESPRESSO F541 Kahve Köşesi Seti Beyaz', N'Nespresso', N'Nespresso markasının kahve makinesi kategorisindeki NESPRESSO F541 Kahve Köşesi Seti Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 24999.00, 15, N'/img/urunler/ASSET_MMS_182560583.jpg', 0, 1, 14, '2026-08-30T21:50:04.6298957', NULL, 0, 0, 1, N'Marka: Nespresso
Kategori: Kahve Makinesi
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (155, N'GRUNDIG KVA 7230 Delisia Coffee Entegre Süt Hazneli Tam Otomatik Espresso Makinesi', N'Grundig', N'Grundig markasının kahve makinesi kategorisindeki GRUNDIG KVA 7230 Delisia Coffee Entegre Süt Hazneli Tam Otomatik Espresso Makinesi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 19999.00, 4, N'/img/urunler/ASSET_MMS_137559375.jpg', 0, 1, 14, '2026-11-11T21:50:04.6299023', NULL, 5, 1, 0, N'Marka: Grundig
Kategori: Kahve Makinesi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (156, N'PHILIPS 8000 Serisi LatteGo Pro Café Aromis Kahve Makinesi, Evde Kafe Kalitesi, BrewExtract, 54 farklı Sıcak ve Soğuk İçecek, EP8757/20', N'Philips', N'Philips markasının kahve makinesi kategorisindeki PHILIPS 8000 Serisi LatteGo Pro Café Aromis Kahve Makinesi, Evde Kafe Kalitesi, BrewExtract, 54 farklı Sıcak ve Soğuk İçecek, EP8757/20 modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 44299.00, 33, N'/img/urunler/ASSET_MMS_167404315.jpg', 0, 1, 14, '2026-09-25T21:50:04.6299112', NULL, 4.5, 4, 1, N'Marka: Philips
Kategori: Kahve Makinesi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (157, N'KODAK Pixpro C1 Dijital Fotoğraf Makinesi Retro Siyah', N'Kodak', N'Kodak markasının fotoğraf makinesi kategorisindeki KODAK Pixpro C1 Dijital Fotoğraf Makinesi Retro Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 7999.00, 18, N'/img/urunler/ASSET_MMS_166566552.jpg', 0, 1, 10, '2026-08-28T21:50:04.6299303', NULL, 4.6, 7, 1, N'Marka: Kodak
Kategori: Fotoğraf Makinesi
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (158, N'YASHICA City Tank Dijital Fotoğraf Makinesi Pembe', N'Yashica', N'Yashica markasının fotoğraf makinesi kategorisindeki YASHICA City Tank Dijital Fotoğraf Makinesi Pembe modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 5999.00, 28, N'/img/urunler/ASSET_MMS_175005896.jpg', 0, 1, 10, '2026-11-17T21:50:04.6299361', 6999.00, 4.7, 6, 2, N'Marka: Yashica
Kategori: Fotoğraf Makinesi
Renk: Pembe
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (159, N'BOOD Anında Baskı Çocuk Fotoğraf Makinesi Pembe', N'Bood', N'Bood markasının fotoğraf makinesi kategorisindeki BOOD Anında Baskı Çocuk Fotoğraf Makinesi Pembe modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1799.00, 3, N'/img/urunler/ASSET_MMS_175438979.jpg', 1, 1, 10, '2026-07-14T21:50:04.6299410', NULL, 4.5, 4, 0, N'Marka: Bood
Kategori: Fotoğraf Makinesi
Renk: Pembe
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (160, N'AGFAPHOTO Realishot DC5500 Fotoğraf Makinesi Siyah', N'AgfaPhoto', N'AgfaPhoto markasının fotoğraf makinesi kategorisindeki AGFAPHOTO Realishot DC5500 Fotoğraf Makinesi Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 3299.00, 24, N'/img/urunler/ASSET_MMS_167414499.jpg', 0, 1, 10, '2026-10-11T21:50:04.6299469', 4247.00, 4, 6, 5, N'Marka: AgfaPhoto
Kategori: Fotoğraf Makinesi
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (161, N'YASHICA City Tank Bronz Dijital Fotoğraf Makinesi Siyah', N'Yashica', N'Yashica markasının fotoğraf makinesi kategorisindeki YASHICA City Tank Bronz Dijital Fotoğraf Makinesi Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 5999.00, 1, N'/img/urunler/ASSET_MMS_175006200.jpg', 0, 1, 10, '2026-10-12T21:50:04.6299592', 6999.00, 4.5, 2, 0, N'Marka: Yashica
Kategori: Fotoğraf Makinesi
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (162, N'CANON D.Cam IXUS 285 HS A BK Dijital Fotoğraf Makinesi', N'Canon', N'Canon markasının fotoğraf makinesi kategorisindeki CANON D.Cam IXUS 285 HS A BK Dijital Fotoğraf Makinesi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 29399.00, 3, N'/img/urunler/ASSET_MMS_176126196.jpg', 0, 1, 10, '2026-07-16T21:50:04.6299645', NULL, 4.7, 3, 4, N'Marka: Canon
Kategori: Fotoğraf Makinesi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (163, N'SJCAM ZV200 Dijital Fotoğraf Makinesi Siyah', N'SJCAM', N'SJCAM markasının fotoğraf makinesi kategorisindeki SJCAM ZV200 Dijital Fotoğraf Makinesi Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 9899.00, 44, N'/img/urunler/ASSET_MMS_189903170.jpg', 1, 1, 10, '2026-11-07T21:50:04.6299714', NULL, 4, 1, 3, N'Marka: SJCAM
Kategori: Fotoğraf Makinesi
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (164, N'FUJIFILM Wide 400 Anlık Fotoğraf Makinesi Yeşil', N'Fujifilm', N'Fujifilm markasının fotoğraf makinesi kategorisindeki FUJIFILM Wide 400 Anlık Fotoğraf Makinesi Yeşil modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 9999.00, 26, N'/img/urunler/ASSET_MMS_145823027.jpg', 0, 1, 10, '2026-08-19T21:50:04.6299787', 10599.00, 3.8, 4, 1, N'Marka: Fujifilm
Kategori: Fotoğraf Makinesi
Renk: Yeşil
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (165, N'YASHICA Digipix 100 Dijital Fotoğraf Makinesi Gümüş', N'Yashica', N'Yashica markasının fotoğraf makinesi kategorisindeki YASHICA Digipix 100 Dijital Fotoğraf Makinesi Gümüş modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 3999.00, 51, N'/img/urunler/ASSET_MMS_178114726.jpg', 0, 1, 10, '2026-07-31T21:50:04.6299861', 5939.00, 4, 1, 2, N'Marka: Yashica
Kategori: Fotoğraf Makinesi
Renk: Gümüş
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (166, N'KODAK Pixpro C1 Dijital Fotoğraf Makinesi Retro Kahve', N'Kodak', N'Kodak markasının fotoğraf makinesi kategorisindeki KODAK Pixpro C1 Dijital Fotoğraf Makinesi Retro Kahve modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 7999.00, 35, N'/img/urunler/ASSET_MMS_166565492.jpg', 0, 1, 10, '2026-12-07T21:50:04.6299929', NULL, 3.7, 3, 0, N'Marka: Kodak
Kategori: Fotoğraf Makinesi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (167, N'BOOD Anında Baskı Çocuk Fotoğraf Makinesi Mavi', N'Bood', N'Bood markasının fotoğraf makinesi kategorisindeki BOOD Anında Baskı Çocuk Fotoğraf Makinesi Mavi modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1597.00, 49, N'/img/urunler/ASSET_MMS_175438791.jpg', 0, 1, 10, '2026-08-13T21:50:04.6299986', 1697.00, 4.2, 6, 0, N'Marka: Bood
Kategori: Fotoğraf Makinesi
Renk: Mavi
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (168, N'HAVIT MS1037CM Oyuncu Mouse Ve Mouse Pad Beyaz', N'Havit', N'Havit markasının mouse kategorisindeki HAVIT MS1037CM Oyuncu Mouse Ve Mouse Pad Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 699.00, 39, N'/img/urunler/ASSET_MMS_157344076.jpg', 0, 1, 12, '2026-07-29T21:50:04.6300069', NULL, 3, 2, 0, N'Marka: Havit
Kategori: Mouse
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (169, N'LOGITECH G G305 LIGHTSPEED 12000 DPI Kablosuz Oyuncu Mouse - Siyah', N'Logitech', N'Logitech markasının mouse kategorisindeki LOGITECH G G305 LIGHTSPEED 12000 DPI Kablosuz Oyuncu Mouse - Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2559.00, 3, N'/img/urunler/ASSET_MMS_166558066.jpg', 0, 1, 12, '2026-09-24T21:50:04.6300149', NULL, 3.8, 5, 3, N'Marka: Logitech
Kategori: Mouse
Bağlantı: Kablosuz
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (170, N'LOGITECH G G305 Lightspeed 12000 DPI Kablosuz Oyuncu Mouse Beyaz', N'Logitech', N'Logitech markasının mouse kategorisindeki LOGITECH G G305 Lightspeed 12000 DPI Kablosuz Oyuncu Mouse Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2559.00, 43, N'/img/urunler/ASSET_MMS_166560551.jpg', 1, 1, 12, '2026-07-13T21:50:04.6300257', 3019.00, 4.3, 3, 8, N'Marka: Logitech
Kategori: Mouse
Bağlantı: Kablosuz
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (171, N'STEELSERIES Rival 3 Gen 2 Oyuncu Mouse Beyaz', N'SteelSeries', N'SteelSeries markasının mouse kategorisindeki STEELSERIES Rival 3 Gen 2 Oyuncu Mouse Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1199.00, 26, N'/img/urunler/ASSET_MMS_157549287.jpg', 0, 1, 12, '2026-11-18T21:50:04.6300363', 1249.00, 4.1, 7, 0, N'Marka: SteelSeries
Kategori: Mouse
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (172, N'STEELSERIES Rival 3 Wireless Gen 2 Kablosuz Oyuncu Mouse Beyaz', N'SteelSeries', N'SteelSeries markasının mouse kategorisindeki STEELSERIES Rival 3 Wireless Gen 2 Kablosuz Oyuncu Mouse Beyaz modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1899.00, 54, N'/img/urunler/ASSET_MMS_157497225.jpg', 0, 1, 12, '2026-08-27T21:50:04.6300450', NULL, 5, 2, 0, N'Marka: SteelSeries
Kategori: Mouse
Bağlantı: Wireless
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (173, N'HAVIT KB887CM Combo RGB Oyuncu Paketi Siyah', N'Havit', N'Havit markasının mouse kategorisindeki HAVIT KB887CM Combo RGB Oyuncu Paketi Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1999.00, 36, N'/img/urunler/ASSET_MMS_157176117.jpg', 0, 1, 12, '2026-11-19T21:50:04.6300512', NULL, 0, 0, 3, N'Marka: Havit
Kategori: Mouse
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (174, N'HYPERX Pulsefire Fuse Kablosuz Oyuncu Mouse Siyah', N'HyperX', N'HyperX markasının mouse kategorisindeki HYPERX Pulsefire Fuse Kablosuz Oyuncu Mouse Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 2699.00, 46, N'/img/urunler/ASSET_MMS_158593595.jpg', 1, 1, 12, '2026-10-02T21:50:04.6300673', 3219.00, 4, 5, 1, N'Marka: HyperX
Kategori: Mouse
Bağlantı: Kablosuz
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (175, N'LOGITECH G Pro X3 Superstrike Kablosuz Oyuncu Mouse Siyah', N'Logitech', N'Logitech markasının mouse kategorisindeki LOGITECH G Pro X3 Superstrike Kablosuz Oyuncu Mouse Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 12499.00, 38, N'/img/urunler/ASSET_MMS_184357916.jpg', 0, 1, 12, '2026-09-08T21:50:04.6300752', NULL, 4.6, 5, 0, N'Marka: Logitech
Kategori: Mouse
Bağlantı: Kablosuz
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (176, N'STEELSERIES CS2 Dragon Lore Counter-Strike Wireless Oyuncu Mouse Yeşil', N'SteelSeries', N'SteelSeries markasının mouse kategorisindeki STEELSERIES CS2 Dragon Lore Counter-Strike Wireless Oyuncu Mouse Yeşil modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 7449.00, 8, N'/img/urunler/ASSET_MMS_157571501.jpg', 0, 1, 12, '2026-08-31T21:50:04.6300816', 8419.00, 4, 1, 1, N'Marka: SteelSeries
Kategori: Mouse
Bağlantı: Wireless
Renk: Yeşil
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (177, N'LOGITECH G Pro X Superlight 2 Dex Kablosuz Oyuncu Mouse Siyah', N'Logitech', N'Logitech markasının mouse kategorisindeki LOGITECH G Pro X Superlight 2 Dex Kablosuz Oyuncu Mouse Siyah modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 7249.00, 47, N'/img/urunler/ASSET_MMS_144818964.jpg', 0, 1, 12, '2026-09-19T21:50:04.6300880', NULL, 4.7, 3, 0, N'Marka: Logitech
Kategori: Mouse
Bağlantı: Kablosuz
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (178, N'ASUS Rog Keris II Wireless Ace 42000 DPI 750 IPS Optik Sensör Aura Kablosuz Oyuncu Mouse', N'ASUS', N'ASUS markasının mouse kategorisindeki ASUS Rog Keris II Wireless Ace 42000 DPI 750 IPS Optik Sensör Aura Kablosuz Oyuncu Mouse modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 6499.00, 3, N'/img/urunler/ASSET_MMS_151815702.jpg', 0, 1, 12, '2026-11-02T21:50:04.6301037', NULL, 4, 4, 0, N'Marka: ASUS
Kategori: Mouse
Bağlantı: Wireless
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (179, N'STEELSERIES Rival 3 Wireless Gen 2 Kablosuz Oyuncu Mouse Lavender', N'SteelSeries', N'SteelSeries markasının mouse kategorisindeki STEELSERIES Rival 3 Wireless Gen 2 Kablosuz Oyuncu Mouse Lavender modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 1899.00, 23, N'/img/urunler/ASSET_MMS_157496719.jpg', 1, 1, 12, '2026-09-05T21:50:04.6301160', NULL, 0, 0, 2, N'Marka: SteelSeries
Kategori: Mouse
Bağlantı: Wireless
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (180, N'APPLE MHFC4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Gümüş', N'Apple', N'Apple markasının laptop kategorisindeki APPLE MHFC4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Gümüş modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 49999.00, 38, N'/img/urunler/ASSET_MMS_172344401.jpg', 1, 1, 2, '2026-11-23T21:50:04.6301222', NULL, 4.8, 4, 3, N'Marka: Apple
Kategori: Laptop
RAM: 8 GB
Depolama: 512GB
Ekran boyutu: 13 inç
Renk: Gümüş
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (181, N'APPLE Z1ML001PL/MacBook Pro/Apple M5 Pro İşlemci(15 Çekirdek CPU-16 Çekirdek GPU)/24 GB RAM/1TB SSD/14.2"/96Watt Adaptör/Space Black', N'Apple', N'Apple markasının laptop kategorisindeki APPLE Z1ML001PL/MacBook Pro/Apple M5 Pro İşlemci(15 Çekirdek CPU-16 Çekirdek GPU)/24 GB RAM/1TB SSD/14.2"/96Watt Adaptör/Space Black modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 163999.00, 49, N'/img/urunler/ASSET_MMS_185161263.jpg', 0, 1, 2, '2026-06-28T21:50:04.6301403', NULL, 4.8, 4, 3, N'Marka: Apple
Kategori: Laptop
RAM: 24 GB
Depolama: 1TB
Ekran boyutu: 14.2 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (182, N'APPLE MHFH4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/256GB SSD/13"/Pastel Pembe', N'Apple', N'Apple markasının laptop kategorisindeki APPLE MHFH4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/256GB SSD/13"/Pastel Pembe modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 45999.00, 17, N'/img/urunler/ASSET_MMS_172344271.jpg', 0, 1, 2, '2026-11-20T21:50:04.6301601', NULL, 4.5, 2, 0, N'Marka: Apple
Kategori: Laptop
RAM: 8 GB
Depolama: 256GB
Ekran boyutu: 13 inç
Renk: Pembe
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (183, N'APPLE MDHA4TU/A/MacBook Air/Apple M5 İşlemci(10 Çekirdek CPU-8 Çekirdek GPU)/16GB RAM/512GB SSD/13.6"/Yıldız Işığı', N'Apple', N'Apple markasının laptop kategorisindeki APPLE MDHA4TU/A/MacBook Air/Apple M5 İşlemci(10 Çekirdek CPU-8 Çekirdek GPU)/16GB RAM/512GB SSD/13.6"/Yıldız Işığı modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 84999.00, 9, N'/img/urunler/ASSET_MMS_172288032.jpg', 0, 1, 2, '2026-10-10T21:50:04.6301795', NULL, 4, 5, 0, N'Marka: Apple
Kategori: Laptop
RAM: 16 GB
Depolama: 512GB
Ekran boyutu: 13.6 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (184, N'APPLE MDH74TU/A/MacBook Air/Apple M5 İşlemci(10 Çekirdek CPU-8 Çekirdek GPU)/16GB RAM/512GB SSD/13.6"/Gümüş', N'Apple', N'Apple markasının laptop kategorisindeki APPLE MDH74TU/A/MacBook Air/Apple M5 İşlemci(10 Çekirdek CPU-8 Çekirdek GPU)/16GB RAM/512GB SSD/13.6"/Gümüş modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 84999.00, 0, N'/img/urunler/ASSET_MMS_172285210.jpg', 0, 1, 2, '2026-10-06T21:50:04.6301957', 98599.00, 4.9, 7, 1, N'Marka: Apple
Kategori: Laptop
RAM: 16 GB
Depolama: 512GB
Ekran boyutu: 13.6 inç
Renk: Gümüş
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (185, N'APPLE MGEA4TU/A/MacBook Pro/Apple M5 Pro İşlemci(18 Çekirdek CPU-20 Çekirdek GPU)/24GB RAM/1TB SSD/16"/Uzay Siyahı', N'Apple', N'Apple markasının laptop kategorisindeki APPLE MGEA4TU/A/MacBook Pro/Apple M5 Pro İşlemci(18 Çekirdek CPU-20 Çekirdek GPU)/24GB RAM/1TB SSD/16"/Uzay Siyahı modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 199999.00, 34, N'/img/urunler/ASSET_MMS_172296665.jpg', 0, 1, 2, '2026-09-18T21:50:04.6302133', 219999.00, 0, 0, 1, N'Marka: Apple
Kategori: Laptop
RAM: 24 GB
Depolama: 1TB
Ekran boyutu: 16 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (186, N'APPLE MHFG4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Indigo', N'Apple', N'Apple markasının laptop kategorisindeki APPLE MHFG4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Indigo modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 49999.00, 59, N'/img/urunler/ASSET_MMS_172344443.jpg', 0, 1, 2, '2026-10-09T21:50:04.6302293', NULL, 4, 1, 0, N'Marka: Apple
Kategori: Laptop
RAM: 8 GB
Depolama: 512GB
Ekran boyutu: 13 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (187, N'APPLE MHFJ4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Blush', N'Apple', N'Apple markasının laptop kategorisindeki APPLE MHFJ4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Blush modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 49999.00, 32, N'/img/urunler/ASSET_MMS_172344496.jpg', 0, 1, 2, '2026-07-22T21:50:04.6302446', NULL, 0, 0, 2, N'Marka: Apple
Kategori: Laptop
RAM: 8 GB
Depolama: 512GB
Ekran boyutu: 13 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (188, N'APPLE Z1KJ000N9/MacBook Pro/Apple M5 İşlemci(10 Çekirdek CPU-10 Çekirdek GPU)/16GB RAM/1TB SSD/14.2"/96Watt Adaptör/Space Black', N'Apple', N'Apple markasının laptop kategorisindeki APPLE Z1KJ000N9/MacBook Pro/Apple M5 İşlemci(10 Çekirdek CPU-10 Çekirdek GPU)/16GB RAM/1TB SSD/14.2"/96Watt Adaptör/Space Black modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 124999.00, 24, N'/img/urunler/ASSET_MMS_185161217.jpg', 0, 1, 2, '2026-11-17T21:50:04.6302595', NULL, 4.6, 7, 0, N'Marka: Apple
Kategori: Laptop
RAM: 16 GB
Depolama: 1TB
Ekran boyutu: 14.2 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (189, N'APPLE Z1TV0006K/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Eng/Blush', N'Apple', N'Apple markasının laptop kategorisindeki APPLE Z1TV0006K/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Eng/Blush modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 49999.00, 47, N'/img/urunler/ASSET_MMS_186139468.jpg', 0, 1, 2, '2026-09-11T21:50:04.6302788', NULL, 4, 5, 5, N'Marka: Apple
Kategori: Laptop
RAM: 8 GB
Depolama: 512GB
Ekran boyutu: 13 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (190, N'APPLE MHFF4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/256GB SSD/13"/Indigo', N'Apple', N'Apple markasının laptop kategorisindeki APPLE MHFF4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/256GB SSD/13"/Indigo modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 45999.00, 46, N'/img/urunler/ASSET_MMS_172344203.jpg', 0, 1, 2, '2026-07-27T21:50:04.6303006', NULL, 4.5, 4, 0, N'Marka: Apple
Kategori: Laptop
RAM: 8 GB
Depolama: 256GB
Ekran boyutu: 13 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (191, N'ASUS Tuf FX610JH-TU014W/Intel Core i5-14450HX İşlemci/16 GB RAM/512 GB SSD/RTX 5050/16"/W11 Gaming Laptop', N'ASUS', N'ASUS markasının laptop kategorisindeki ASUS Tuf FX610JH-TU014W/Intel Core i5-14450HX İşlemci/16 GB RAM/512 GB SSD/RTX 5050/16"/W11 Gaming Laptop modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 80999.00, 9, N'/img/urunler/ASSET_MMS_185166332.jpg', 0, 1, 2, '2026-11-23T21:50:04.6303146', 98009.00, 4, 1, 4, N'Marka: ASUS
Kategori: Laptop
RAM: 16 GB
Depolama: 512 GB
Ekran boyutu: 16 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (192, N'ASUS Tuf F16 FX607VJB-RL107W/Intel Core 5 210H/8 GB RAM/512 GB SSD/RTX 3050/16"/W11 Gaming Laptop', N'ASUS', N'ASUS markasının laptop kategorisindeki ASUS Tuf F16 FX607VJB-RL107W/Intel Core 5 210H/8 GB RAM/512 GB SSD/RTX 3050/16"/W11 Gaming Laptop modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 64999.00, 53, N'/img/urunler/ASSET_MMS_172938804.jpg', 0, 1, 2, '2026-12-12T21:50:04.6303383', 77349.00, 4.2, 5, 1, N'Marka: ASUS
Kategori: Laptop
RAM: 8 GB
Depolama: 512 GB
Ekran boyutu: 16 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (193, N'CASPER G870.1362-AEJ0A-C / Intel Core i7 13620H işlemci/ 12GB Ram/ 480GB SSD/ RTX3050 Ekran Kartı/ 15.6"/ W11 Excalibur Gaming Laptop', N'Casper', N'Casper markasının laptop kategorisindeki CASPER G870.1362-AEJ0A-C / Intel Core i7 13620H işlemci/ 12GB Ram/ 480GB SSD/ RTX3050 Ekran Kartı/ 15.6"/ W11 Excalibur Gaming Laptop modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 55999.00, 32, N'/img/urunler/ASSET_MMS_170117499.jpg', 0, 1, 2, '2026-09-05T21:50:04.6303573', NULL, 0, 0, 0, N'Marka: Casper
Kategori: Laptop
RAM: 12 GB
Depolama: 480GB
Ekran boyutu: 15.6 inç
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (194, N'APPLE iPhone 17 256 GB Akıllı Telefon Siyah MG6J4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 256 GB Akıllı Telefon Siyah MG6J4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 87299.00, 8, N'/img/urunler/ASSET_MMS_161685725.jpg', 0, 1, 1, '2026-09-01T21:50:04.6303834', NULL, 4, 7, 6, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 256 GB
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (195, N'APPLE iPhone 17 256 GB Akıllı Telefon Sis Mavisi MG6L4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 256 GB Akıllı Telefon Sis Mavisi MG6L4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 87299.00, 48, N'/img/urunler/ASSET_MMS_161686349.jpg', 0, 1, 1, '2026-08-04T21:50:04.6303931', NULL, 5, 2, 1, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 256 GB
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (196, N'APPLE iPhone 17 256 GB Akıllı Telefon Beyaz MG6K4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 256 GB Akıllı Telefon Beyaz MG6K4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 87299.00, 23, N'/img/urunler/ASSET_MMS_161686207.jpg', 0, 1, 1, '2026-10-06T21:50:04.6304037', NULL, 4, 4, 0, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 256 GB
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (197, N'APPLE iPhone 17 512 GB Akıllı Telefon Lavanta MG6U4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 512 GB Akıllı Telefon Lavanta MG6U4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 95659.00, 59, N'/img/urunler/ASSET_MMS_161687923.jpg', 0, 1, 1, '2026-10-18T21:50:04.6304145', 97899.00, 4.3, 6, 5, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 512 GB
Renk: Lavanta
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (198, N'APPLE iPhone 17 256 GB Akıllı Telefon Lavanta MG6M4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 256 GB Akıllı Telefon Lavanta MG6M4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 87299.00, 0, N'/img/urunler/ASSET_MMS_161686814.jpg', 0, 1, 1, '2026-08-19T21:50:04.6304236', NULL, 4.8, 6, 2, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 256 GB
Renk: Lavanta
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (199, N'APPLE iPhone 17 512 GB Akıllı Telefon Siyah MG6P4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 512 GB Akıllı Telefon Siyah MG6P4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 95659.00, 30, N'/img/urunler/ASSET_MMS_161686075.jpg', 0, 1, 1, '2026-11-19T21:50:04.6304324', 97899.00, 0, 0, 0, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 512 GB
Renk: Siyah
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (200, N'APPLE iPhone 17 512 GB Akıllı Telefon Adaçayı MG6V4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 512 GB Akıllı Telefon Adaçayı MG6V4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 95659.00, 12, N'/img/urunler/ASSET_MMS_161688317.jpg', 1, 1, 1, '2026-07-10T21:50:04.6304430', 97899.00, 4, 7, 0, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 512 GB
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (201, N'APPLE iPhone 17 512 GB Akıllı Telefon Sis Mavisi MG6T4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 512 GB Akıllı Telefon Sis Mavisi MG6T4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 95659.00, 0, N'/img/urunler/ASSET_MMS_161686466.jpg', 0, 1, 1, '2026-06-30T21:50:04.6304526', 97899.00, 3.5, 4, 0, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 512 GB
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (202, N'APPLE iPhone 17 512 GB Akıllı Telefon Beyaz MG6Q4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 512 GB Akıllı Telefon Beyaz MG6Q4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 95659.00, 42, N'/img/urunler/ASSET_MMS_161693256.jpg', 0, 1, 1, '2026-07-24T21:50:04.6304623', 97899.00, 4.2, 6, 0, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 512 GB
Renk: Beyaz
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (203, N'APPLE iPhone 17 256 GB Akıllı Telefon Adaçayı MG6N4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 256 GB Akıllı Telefon Adaçayı MG6N4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 87299.00, 14, N'/img/urunler/ASSET_MMS_161688196.jpg', 0, 1, 1, '2026-09-13T21:50:04.6304727', NULL, 4.2, 6, 1, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 256 GB
Garanti: 2 yıl');
INSERT INTO [Products] ([Id], [Name], [Brand], [Description], [Price], [Stock], [ImageUrl], [IsFeatured], [IsActive], [CategoryId], [CreatedAt], [OldPrice], [RatingAverage], [RatingCount], [SoldCount], [Specs]) VALUES (204, N'APPLE iPhone 17 Pro 512 GB Akıllı Telefon Kozmik Turuncu MG8M4TU/A', N'Apple', N'Apple markasının cep telefonu kategorisindeki APPLE iPhone 17 Pro 512 GB Akıllı Telefon Kozmik Turuncu MG8M4TU/A modeli. Ürün sıfır ve kapalı kutudur, 2 yıl garantilidir. 14 gün içinde koşulsuz iade edebilirsiniz.', 112999.00, 52, N'/img/urunler/ASSET_MMS_161684006.jpg', 0, 1, 1, '2026-11-04T21:50:04.6304821', NULL, 5, 1, 1, N'Marka: Apple
Kategori: Cep Telefonu
Depolama: 512 GB
Renk: Turuncu
Garanti: 2 yıl');
SET IDENTITY_INSERT [Products] OFF;
GO
SET IDENTITY_INSERT [Coupons] ON;
INSERT INTO [Coupons] ([Id], [Code], [Percent], [MinTotal], [ExpiresAt], [IsActive], [CreatedAt]) VALUES (1, N'HOSGELDIN10', 10, 1000.00, '2027-12-14T00:00:00.0000000', 1, '2026-12-14T21:50:06.5153734');
INSERT INTO [Coupons] ([Id], [Code], [Percent], [MinTotal], [ExpiresAt], [IsActive], [CreatedAt]) VALUES (2, N'TEKNO5', 5, 0.00, '2027-12-14T00:00:00.0000000', 1, '2026-12-14T21:50:06.5154434');
INSERT INTO [Coupons] ([Id], [Code], [Percent], [MinTotal], [ExpiresAt], [IsActive], [CreatedAt]) VALUES (3, N'BUYUK15', 15, 50000.00, '2027-03-14T00:00:00.0000000', 1, '2026-12-14T21:50:06.5154437');
INSERT INTO [Coupons] ([Id], [Code], [Percent], [MinTotal], [ExpiresAt], [IsActive], [CreatedAt]) VALUES (4, N'YAZ20', 20, 0.00, '2026-09-14T00:00:00.0000000', 1, '2026-12-14T21:50:06.5154457');
SET IDENTITY_INSERT [Coupons] OFF;
GO
SET IDENTITY_INSERT [Orders] ON;
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (1, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 9', 3299.00, 1, N'4242', N'TST-SEED0000', '2026-12-11T21:34:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (2, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 6', 36999.00, 1, N'4242', N'TST-SEED0001', '2026-12-09T03:26:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (3, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 8', 13999.00, 1, N'4242', N'TST-SEED0002', '2026-12-11T06:15:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (4, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 68', 55779.00, 0, N'4242', N'TST-SEED0003', '2026-12-13T02:06:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (5, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 6', 4999.00, 0, N'4242', N'TST-SEED0004', '2026-12-13T03:00:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (6, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 20', 8997.00, 1, N'4242', N'TST-SEED0005', '2026-12-10T11:41:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (7, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 50', 23999.00, 2, N'4242', N'TST-SEED0006', '2026-12-07T10:58:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (8, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 15', 3299.00, 0, N'4242', N'TST-SEED0007', '2026-12-14T00:09:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (9, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 81', 99497.00, 2, N'4242', N'TST-SEED0008', '2026-12-07T16:16:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (10, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 81', 23999.00, 2, N'4242', N'TST-SEED0009', '2026-12-07T22:43:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (11, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 31', 6496.00, 1, N'4242', N'TST-SEED0010', '2026-12-11T02:23:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (12, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 48', 7798.00, 1, N'4242', N'TST-SEED0011', '2026-12-09T17:29:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (13, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 87', 55499.00, 0, N'4242', N'TST-SEED0012', '2026-12-12T19:36:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (14, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 19', 8693.00, 1, N'4242', N'TST-SEED0013', '2026-12-09T03:45:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (15, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 54', 6299.00, 0, N'4242', N'TST-SEED0014', '2026-12-12T20:28:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (16, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 81', 18498.00, 1, N'4242', N'TST-SEED0015', '2026-12-08T03:37:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (17, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 29', 1598.00, 3, N'4242', N'TST-SEED0016', '2026-12-14T13:44:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (18, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 65', 10888.00, 1, N'4242', N'TST-SEED0017', '2026-12-09T05:44:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (19, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 87', 80999.00, 0, N'4242', N'TST-SEED0018', '2026-12-12T09:31:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (20, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 26', 42999.00, 1, N'4242', N'TST-SEED0019', '2026-12-11T08:09:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (21, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 38', 2499.00, 1, N'4242', N'TST-SEED0020', '2026-12-11T22:08:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (22, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 7', 9999.00, 3, N'4242', N'TST-SEED0021', '2026-12-14T21:23:06.4841828', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (23, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 77', 17999.00, 0, N'4242', N'TST-SEED0022', '2026-12-14T00:01:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (24, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 20', 2798.00, 1, N'4242', N'TST-SEED0023', '2026-12-11T07:19:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (25, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 14', 24999.00, 1, N'4242', N'TST-SEED0024', '2026-12-10T08:10:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (26, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 46', 3889.00, 3, N'4242', N'TST-SEED0025', '2026-12-09T03:17:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (27, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 1', 110896.00, 0, N'4242', N'TST-SEED0026', '2026-12-14T21:28:06.4843781', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (28, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 70', 87299.00, 0, N'4242', N'TST-SEED0027', '2026-12-13T20:24:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (29, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 52', 10899.00, 0, N'4242', N'TST-SEED0028', '2026-12-14T04:58:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (30, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 20', 4489.00, 1, N'4242', N'TST-SEED0029', '2026-12-09T14:02:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (31, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 65', 95659.00, 3, N'4242', N'TST-SEED0030', '2026-12-14T06:19:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (32, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 33', 7999.00, 2, N'4242', N'TST-SEED0031', '2026-12-07T11:40:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (33, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 20', 55499.00, 0, N'4242', N'TST-SEED0032', '2026-12-12T13:37:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (34, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 54', 7341.00, 1, N'4242', N'TST-SEED0033', '2026-12-08T17:47:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (35, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 22', 29399.00, 2, N'4242', N'TST-SEED0034', '2026-12-07T11:39:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (36, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 13', 31297.00, 1, N'4242', N'TST-SEED0035', '2026-12-08T05:24:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (37, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 6', 222797.00, 0, N'4242', N'TST-SEED0036', '2026-12-14T11:43:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (38, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 65', 155997.00, 0, N'4242', N'TST-SEED0037', '2026-12-14T01:36:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (39, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 49', 3247.00, 1, N'4242', N'TST-SEED0038', '2026-12-08T15:44:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (40, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 29', 87299.00, 1, N'4242', N'TST-SEED0039', '2026-12-08T21:40:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (41, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 62', 12298.00, 2, N'4242', N'TST-SEED0040', '2026-09-30T03:12:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (42, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 76', 87299.00, 2, N'4242', N'TST-SEED0041', '2026-11-19T18:47:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (43, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 31', 17849.00, 2, N'4242', N'TST-SEED0042', '2026-09-17T10:53:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (44, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 67', 4999.00, 2, N'4242', N'TST-SEED0043', '2026-12-06T12:51:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (45, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 85', 24965.00, 2, N'4242', N'TST-SEED0044', '2026-11-12T13:22:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (46, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 12', 6999.00, 2, N'4242', N'TST-SEED0045', '2026-10-07T03:37:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (47, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 46', 29399.00, 2, N'4242', N'TST-SEED0046', '2026-12-06T14:33:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (48, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 61', 3299.00, 2, N'4242', N'TST-SEED0047', '2026-10-14T01:41:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (49, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 70', 46499.00, 2, N'4242', N'TST-SEED0048', '2026-11-18T03:59:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (50, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 7', 3799.00, 2, N'4242', N'TST-SEED0049', '2026-11-09T23:22:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (51, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 79', 49999.00, 2, N'4242', N'TST-SEED0050', '2026-12-04T06:55:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (52, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 68', 87299.00, 2, N'4242', N'TST-SEED0051', '2026-10-26T14:28:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (53, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 64', 3889.00, 2, N'4242', N'TST-SEED0052', '2026-11-30T03:47:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (54, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 68', 3799.00, 3, N'4242', N'TST-SEED0053', '2026-12-11T06:28:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (55, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 53', 48599.00, 2, N'4242', N'TST-SEED0054', '2026-10-20T11:56:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (56, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 66', 4489.00, 2, N'4242', N'TST-SEED0055', '2026-12-03T16:14:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (57, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 32', 7999.00, 2, N'4242', N'TST-SEED0056', '2026-10-28T12:59:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (58, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 51', 112999.00, 2, N'4242', N'TST-SEED0057', '2026-11-04T18:18:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (59, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 2', 2397.00, 2, N'4242', N'TST-SEED0058', '2026-10-14T05:49:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (60, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 47', 163999.00, 2, N'4242', N'TST-SEED0059', '2026-10-26T12:47:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (61, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 26', 54898.00, 0, N'4242', N'TST-SEED0060', '2026-12-13T03:23:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (62, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 43', 138298.00, 2, N'4242', N'TST-SEED0061', '2026-10-15T13:51:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (63, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 83', 36999.00, 2, N'4242', N'TST-SEED0062', '2026-10-28T10:12:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (64, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 83', 14999.00, 2, N'4242', N'TST-SEED0063', '2026-09-26T23:18:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (65, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 52', 5999.00, 2, N'4242', N'TST-SEED0064', '2026-10-10T21:44:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (66, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 21', 377.00, 2, N'4242', N'TST-SEED0065', '2026-09-29T12:26:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (67, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 57', 67999.00, 2, N'4242', N'TST-SEED0066', '2026-10-25T04:23:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (68, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 78', 8997.00, 3, N'4242', N'TST-SEED0067', '2026-12-14T14:20:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (69, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 8', 7999.00, 2, N'4242', N'TST-SEED0068', '2026-09-29T19:18:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (70, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 89', 6999.00, 2, N'4242', N'TST-SEED0069', '2026-10-09T18:05:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (71, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 45', 97997.00, 2, N'4242', N'TST-SEED0070', '2026-11-27T05:20:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (72, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 82', 34999.00, 0, N'4242', N'TST-SEED0071', '2026-12-13T09:14:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (73, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 12', 34999.00, 2, N'4242', N'TST-SEED0072', '2026-09-19T00:38:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (74, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 6', 52999.00, 2, N'4242', N'TST-SEED0073', '2026-10-11T00:29:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (75, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 85', 137298.00, 2, N'4242', N'TST-SEED0074', '2026-11-16T06:47:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (76, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 15', 1598.00, 2, N'4242', N'TST-SEED0075', '2026-11-08T22:37:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (77, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 80', 95659.00, 2, N'4242', N'TST-SEED0076', '2026-10-08T21:51:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (78, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 31', 23999.00, 2, N'4242', N'TST-SEED0077', '2026-12-04T00:32:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (79, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 69', 80999.00, 2, N'4242', N'TST-SEED0078', '2026-11-11T06:48:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (80, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 53', 155577.00, 2, N'4242', N'TST-SEED0079', '2026-10-19T21:23:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (81, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 68', 29698.00, 2, N'4242', N'TST-SEED0080', '2026-10-18T18:17:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (82, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 36', 16045.00, 2, N'4242', N'TST-SEED0081', '2026-11-13T06:00:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (83, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 28', 4339.00, 2, N'4242', N'TST-SEED0082', '2026-11-22T19:34:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (84, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 16', 40246.00, 2, N'4242', N'TST-SEED0083', '2026-11-02T00:12:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (85, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 83', 6999.00, 2, N'4242', N'TST-SEED0084', '2026-10-14T21:56:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (86, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 38', 8999.00, 2, N'4242', N'TST-SEED0085', '2026-09-26T15:37:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (87, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 27', 13999.00, 2, N'4242', N'TST-SEED0086', '2026-10-20T00:58:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (88, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 64', 60617.00, 2, N'4242', N'TST-SEED0087', '2026-10-10T16:31:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (89, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 47', 37999.00, 2, N'4242', N'TST-SEED0088', '2026-11-18T06:38:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (90, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 87', 5097.00, 2, N'4242', N'TST-SEED0089', '2026-12-04T01:35:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (91, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 62', 9899.00, 2, N'4242', N'TST-SEED0090', '2026-11-01T09:34:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (92, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 78', 49999.00, 2, N'4242', N'TST-SEED0091', '2026-09-29T04:32:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (93, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 64', 123657.00, 2, N'4242', N'TST-SEED0092', '2026-10-24T03:55:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (94, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 53', 49338.00, 2, N'4242', N'TST-SEED0093', '2026-09-29T05:36:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (95, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 88', 6999.00, 2, N'4242', N'TST-SEED0094', '2026-10-10T05:29:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (96, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 13', 17298.00, 2, N'4242', N'TST-SEED0095', '2026-11-19T11:20:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (97, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 31', 6499.00, 2, N'4242', N'TST-SEED0096', '2026-11-29T21:28:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (98, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 6', 4197.00, 2, N'4242', N'TST-SEED0097', '2026-10-30T05:55:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (99, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 68', 17999.00, 2, N'4242', N'TST-SEED0098', '2026-09-30T03:01:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (100, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 54', 48596.00, 2, N'4242', N'TST-SEED0099', '2026-10-01T15:05:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (101, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 80', 87299.00, 2, N'4242', N'TST-SEED0100', '2026-11-27T18:38:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (102, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 88', 2397.00, 2, N'4242', N'TST-SEED0101', '2026-11-14T05:02:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (103, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 68', 4999.00, 3, N'4242', N'TST-SEED0102', '2026-10-16T06:22:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (104, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 19', 3299.00, 2, N'4242', N'TST-SEED0103', '2026-11-26T01:47:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (105, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 6', 113798.00, 2, N'4242', N'TST-SEED0104', '2026-10-22T16:47:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (106, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 33', 5198.00, 2, N'4242', N'TST-SEED0105', '2026-11-21T21:11:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (107, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 18', 1249.00, 2, N'4242', N'TST-SEED0106', '2026-10-25T21:32:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (108, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 66', 24999.00, 3, N'4242', N'TST-SEED0107', '2026-11-15T17:33:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (109, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 70', 59988.00, 1, N'4242', N'TST-SEED0108', '2026-12-08T19:19:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (110, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 3', 13999.00, 1, N'4242', N'TST-SEED0109', '2026-12-09T04:35:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (111, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 9', 46499.00, 2, N'4242', N'TST-SEED0110', '2026-11-22T16:32:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (112, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 30', 34999.00, 2, N'4242', N'TST-SEED0111', '2026-11-30T04:02:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (113, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 23', 7999.00, 2, N'4242', N'TST-SEED0112', '2026-10-07T22:15:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (114, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 54', 23095.00, 2, N'4242', N'TST-SEED0113', '2026-11-10T21:22:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (115, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 7', 48888.00, 2, N'4242', N'TST-SEED0114', '2026-09-16T23:04:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (116, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 79', 205997.00, 2, N'4242', N'TST-SEED0115', '2026-10-21T09:34:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (117, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 9', 9899.00, 2, N'4242', N'TST-SEED0116', '2026-10-30T02:24:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (118, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 61', 104297.00, 2, N'4242', N'TST-SEED0117', '2026-11-19T13:48:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (119, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 88', 73778.00, 2, N'4242', N'TST-SEED0118', '2026-09-16T22:48:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (120, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 16', 12799.00, 2, N'4242', N'TST-SEED0119', '2026-11-12T22:16:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (121, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 48', 3799.00, 2, N'4242', N'TST-SEED0120', '2026-10-04T07:54:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (122, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 24', 22676.00, 2, N'4242', N'TST-SEED0121', '2026-11-09T10:04:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (123, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 69', 54797.00, 2, N'4242', N'TST-SEED0122', '2026-10-13T12:16:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (124, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 51', 4894.00, 2, N'4242', N'TST-SEED0123', '2026-10-20T04:52:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (125, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 34', 47998.00, 2, N'4242', N'TST-SEED0124', '2026-11-21T22:26:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (126, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 46', 11999.00, 2, N'4242', N'TST-SEED0125', '2026-12-02T23:26:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (127, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 4', 34999.00, 3, N'4242', N'TST-SEED0126', '2026-11-26T21:40:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (128, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 7', 5599.00, 2, N'4242', N'TST-SEED0127', '2026-10-12T01:23:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (129, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 13', 55597.00, 2, N'4242', N'TST-SEED0128', '2026-10-02T03:09:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (130, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 54', 6999.00, 3, N'4242', N'TST-SEED0129', '2026-11-20T09:25:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (131, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 37', 73176.00, 2, N'4242', N'TST-SEED0130', '2026-10-22T01:25:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (132, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 22', 14399.00, 2, N'4242', N'TST-SEED0131', '2026-10-07T03:15:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (133, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 53', 1999.00, 2, N'4242', N'TST-SEED0132', '2026-11-05T23:02:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (134, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 52', 163999.00, 2, N'4242', N'TST-SEED0133', '2026-10-09T15:24:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (135, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 78', 2447.00, 2, N'4242', N'TST-SEED0134', '2026-11-27T22:54:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (136, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 87', 74998.00, 2, N'4242', N'TST-SEED0135', '2026-11-01T10:39:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (137, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 78', 4197.00, 2, N'4242', N'TST-SEED0136', '2026-11-12T22:15:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (138, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 74', 121457.00, 2, N'4242', N'TST-SEED0137', '2026-11-04T07:28:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (139, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 16', 1249.00, 2, N'4242', N'TST-SEED0138', '2026-09-21T11:50:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (140, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 87', 2299.00, 2, N'4242', N'TST-SEED0139', '2026-10-14T06:09:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (141, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 62', 3799.00, 2, N'4242', N'TST-SEED0140', '2026-10-24T12:48:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (142, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 83', 145557.00, 1, N'4242', N'TST-SEED0141', '2026-12-10T00:57:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (143, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 71', 13499.00, 2, N'4242', N'TST-SEED0142', '2026-11-30T03:34:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (144, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 24', 58998.00, 2, N'4242', N'TST-SEED0143', '2026-11-20T16:15:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (145, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 68', 13499.00, 2, N'4242', N'TST-SEED0144', '2026-10-26T08:24:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (146, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 7', 95998.00, 2, N'4242', N'TST-SEED0145', '2026-11-11T21:25:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (147, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 46', 6499.00, 2, N'4242', N'TST-SEED0146', '2026-11-19T01:26:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (148, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 55', 143497.00, 2, N'4242', N'TST-SEED0147', '2026-11-28T04:43:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (149, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 13', 4999.00, 3, N'4242', N'TST-SEED0148', '2026-10-05T15:40:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (150, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 34', 34999.00, 2, N'4242', N'TST-SEED0149', '2026-11-13T09:58:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (151, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 3', 45999.00, 0, N'4242', N'TST-SEED0150', '2026-12-14T12:07:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (152, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 18', 24999.00, 2, N'4242', N'TST-SEED0151', '2026-11-15T13:58:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (153, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 36', 4489.00, 2, N'4242', N'TST-SEED0152', '2026-10-29T08:01:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (154, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 72', 799.00, 2, N'4242', N'TST-SEED0153', '2026-11-13T12:10:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (155, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 12', 4467.00, 2, N'4242', N'TST-SEED0154', '2026-12-07T15:04:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (156, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 44', 28998.00, 2, N'4242', N'TST-SEED0155', '2026-11-25T18:33:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (157, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 48', 8697.00, 2, N'4242', N'TST-SEED0156', '2026-10-05T12:48:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (158, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 69', 42999.00, 2, N'4242', N'TST-SEED0157', '2026-11-26T10:42:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (159, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 51', 3299.00, 2, N'4242', N'TST-SEED0158', '2026-11-04T12:29:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (160, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 50', 101397.00, 2, N'4242', N'TST-SEED0159', '2026-11-23T00:36:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (161, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 75', 24999.00, 2, N'4242', N'TST-SEED0160', '2026-09-28T09:23:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (162, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 33', 17999.00, 2, N'4242', N'TST-SEED0161', '2026-09-26T10:21:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (163, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 55', 64999.00, 2, N'4242', N'TST-SEED0162', '2026-11-19T16:56:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (164, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 1', 1899.00, 2, N'4242', N'TST-SEED0163', '2026-10-25T23:04:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (165, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 48', 12598.00, 2, N'4242', N'TST-SEED0164', '2026-10-13T17:37:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (166, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 31', 103397.00, 2, N'4242', N'TST-SEED0165', '2026-10-30T01:56:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (167, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 72', 32295.00, 3, N'4242', N'TST-SEED0166', '2026-10-18T10:05:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (168, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 34', 57998.00, 2, N'4242', N'TST-SEED0167', '2026-11-20T00:57:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (169, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 6', 20897.00, 2, N'4242', N'TST-SEED0168', '2026-11-14T10:41:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (170, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 65', 95396.00, 1, N'4242', N'TST-SEED0169', '2026-12-08T20:34:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (171, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 9', 5697.00, 2, N'4242', N'TST-SEED0170', '2026-11-02T01:28:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (172, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 60', 799.00, 2, N'4242', N'TST-SEED0171', '2026-09-22T14:02:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (173, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 75', 22999.00, 2, N'4242', N'TST-SEED0172', '2026-09-28T01:55:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (174, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 48', 14999.00, 2, N'4242', N'TST-SEED0173', '2026-10-14T21:50:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (175, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 55', 9795.00, 2, N'4242', N'TST-SEED0174', '2026-11-04T13:07:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (176, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 66', 60778.00, 2, N'4242', N'TST-SEED0175', '2026-09-21T09:21:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (177, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 75', 4489.00, 2, N'4242', N'TST-SEED0176', '2026-11-10T09:42:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (178, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 82', 68397.00, 3, N'4242', N'TST-SEED0177', '2026-10-17T11:12:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (179, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 47', 8999.00, 2, N'4242', N'TST-SEED0178', '2026-09-20T02:17:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (180, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 56', 29398.00, 2, N'4242', N'TST-SEED0179', '2026-09-17T17:01:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (181, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 11', 43797.00, 2, N'4242', N'TST-SEED0180', '2026-09-22T01:05:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (182, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 33', 88676.00, 2, N'4242', N'TST-SEED0181', '2026-11-11T13:51:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (183, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 58', 45999.00, 2, N'4242', N'TST-SEED0182', '2026-10-12T22:21:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (184, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 86', 2899.00, 1, N'4242', N'TST-SEED0183', '2026-12-10T03:39:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (185, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 10', 7341.00, 2, N'4242', N'TST-SEED0184', '2026-12-02T15:55:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (186, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 66', 5599.00, 2, N'4242', N'TST-SEED0185', '2026-09-19T20:20:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (187, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 29', 5599.00, 0, N'4242', N'TST-SEED0186', '2026-12-14T17:00:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (188, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 27', 2499.00, 2, N'4242', N'TST-SEED0187', '2026-09-21T01:55:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (189, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 45', 3799.00, 2, N'4242', N'TST-SEED0188', '2026-12-06T08:26:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (190, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 64', 4894.00, 2, N'4242', N'TST-SEED0189', '2026-11-30T16:13:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (191, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 46', 7999.00, 2, N'4242', N'TST-SEED0190', '2026-12-01T06:23:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (192, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 4', 12799.00, 2, N'4242', N'TST-SEED0191', '2026-10-26T05:07:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (193, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 29', 9299.00, 2, N'4242', N'TST-SEED0192', '2026-10-29T23:51:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (194, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 68', 27999.00, 2, N'4242', N'TST-SEED0193', '2026-10-31T09:18:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (195, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 70', 14999.00, 2, N'4242', N'TST-SEED0194', '2026-11-21T23:15:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (196, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 50', 5599.00, 2, N'4242', N'TST-SEED0195', '2026-10-17T06:47:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (197, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 53', 4489.00, 2, N'4242', N'TST-SEED0196', '2026-09-20T22:00:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (198, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 70', 35292.00, 2, N'4242', N'TST-SEED0197', '2026-11-28T06:58:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (199, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 74', 24999.00, 2, N'4242', N'TST-SEED0198', '2026-12-02T23:36:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (200, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 34', 1899.00, 2, N'4242', N'TST-SEED0199', '2026-10-16T04:00:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (201, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 63', 12799.00, 2, N'4242', N'TST-SEED0200', '2026-11-11T01:09:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (202, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 27', 24999.00, 2, N'4242', N'TST-SEED0201', '2026-12-07T10:16:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (203, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 58', 58498.00, 2, N'4242', N'TST-SEED0202', '2026-10-18T13:15:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (204, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 26', 90997.00, 2, N'4242', N'TST-SEED0203', '2026-11-03T15:43:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (205, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 66', 62798.00, 1, N'4242', N'TST-SEED0204', '2026-12-11T02:29:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (206, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 21', 71998.00, 2, N'4242', N'TST-SEED0205', '2026-11-09T07:43:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (207, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 68', 3889.00, 0, N'4242', N'TST-SEED0206', '2026-12-14T05:51:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (208, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 22', 14999.00, 3, N'4242', N'TST-SEED0207', '2026-09-22T21:26:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (209, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 54', 13999.00, 2, N'4242', N'TST-SEED0208', '2026-10-09T22:28:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (210, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 24', 10888.00, 2, N'4242', N'TST-SEED0209', '2026-11-09T08:54:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (211, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', N'0555 000 00 00', N'Kayseri', N'Örnek Mahallesi, Deneme Sokak No: 42', 8997.00, 2, N'4242', N'TST-SEED0210', '2026-10-08T01:21:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (212, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', N'0555 000 00 00', N'Konya', N'Örnek Mahallesi, Deneme Sokak No: 21', 3247.00, 0, N'4242', N'TST-SEED0211', '2026-12-12T21:35:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (213, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Eskişehir', N'Örnek Mahallesi, Deneme Sokak No: 5', 158997.00, 2, N'4242', N'TST-SEED0212', '2026-10-13T18:35:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (214, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 36', 4339.00, 2, N'4242', N'TST-SEED0213', '2026-10-05T23:53:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (215, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', N'0555 000 00 00', N'Bursa', N'Örnek Mahallesi, Deneme Sokak No: 19', 5999.00, 2, N'4242', N'TST-SEED0214', '2026-11-20T19:26:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (216, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', N'0555 000 00 00', N'İstanbul', N'Örnek Mahallesi, Deneme Sokak No: 75', 13999.00, 2, N'4242', N'TST-SEED0215', '2026-09-29T08:12:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (217, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 81', 13999.00, 2, N'4242', N'TST-SEED0216', '2026-10-03T07:15:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (218, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', N'0555 000 00 00', N'Antalya', N'Örnek Mahallesi, Deneme Sokak No: 79', 54596.00, 2, N'4242', N'TST-SEED0217', '2026-11-13T02:35:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (219, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', N'0555 000 00 00', N'İzmir', N'Örnek Mahallesi, Deneme Sokak No: 53', 5999.00, 2, N'4242', N'TST-SEED0218', '2026-10-02T19:55:00.0000000', NULL, 0.00);
INSERT INTO [Orders] ([Id], [UserId], [FullName], [Phone], [City], [Address], [Total], [Status], [CardLast4], [PaymentReference], [CreatedAt], [CouponCode], [Discount]) VALUES (220, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', N'0555 000 00 00', N'Ankara', N'Örnek Mahallesi, Deneme Sokak No: 81', 109658.00, 2, N'4242', N'TST-SEED0219', '2026-10-31T07:57:00.0000000', NULL, 0.00);
SET IDENTITY_INSERT [Orders] OFF;
GO
SET IDENTITY_INSERT [OrderItems] ON;
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (181, 129, 1, N'ASUS Vivobook 15 X1504VA-BQ5383W/Intel® Core™ 5 120U İşlemci/8 GB RAM/512 GB SSD/15.6"/W11 Laptop Mavi', 35999.00, 1, '2026-12-14T21:50:06.4890508');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (150, 111, 2, N'MONSTER Abra A5 V22.4.7/Intel Core 5 205H İşlemci/8 GB RAM/500 GB SSD/RTX 3050 Ekran Kartı/15.6"/W11 Laptop', 46499.00, 1, '2026-12-14T21:50:06.4881928');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (67, 49, 2, N'MONSTER Abra A5 V22.4.7/Intel Core 5 205H İşlemci/8 GB RAM/500 GB SSD/RTX 3050 Ekran Kartı/15.6"/W11 Laptop', 46499.00, 1, '2026-12-14T21:50:06.4854281');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (114, 84, 3, N'LENOVO IdeaPad Slim 3/AMD Ryzen 3 30/8 GB RAM/512 GB SSD/15.6" FHD/W11/Laptop 82XQ0113TX', 29999.00, 1, '2026-12-14T21:50:06.4869980');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (87, 67, 5, N'LENOVO LOQ/ AMD Ryzen 7 7445HS İşlemci/ 16 GB Ram/ 512 GB SSD/ RTX 3050 Ekran Kartı/ 15.6"/ W11/ Gaming Laptop 83DX00FWTR', 67999.00, 1, '2026-12-14T21:50:06.4862174');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (191, 136, 7, N'SAMSUNG Galaxy A17 5G 8/256GB Akıllı Telefon Mavi', 21999.00, 1, '2026-12-14T21:50:06.4893748');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (105, 80, 8, N'SAMSUNG Galaxy A08 LTE 4/128GB Akıllı Telefon Lacivert', 12499.00, 1, '2026-12-14T21:50:06.4867644');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (83, 63, 9, N'XIAOMI Note 17 Pro 5G 8/256G Akıllı Telefon Gök Mavisi', 36999.00, 1, '2026-12-14T21:50:06.4860634');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (209, 148, 9, N'XIAOMI Note 17 Pro 5G 8/256G Akıllı Telefon Gök Mavisi', 36999.00, 1, '2026-12-14T21:50:06.4900146');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (225, 160, 9, N'XIAOMI Note 17 Pro 5G 8/256G Akıllı Telefon Gök Mavisi', 36999.00, 1, '2026-12-14T21:50:06.4905065');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (46, 36, 10, N'SAMSUNG Galaxy A17 5G 8/256GB Akıllı Telefon Gri', 21999.00, 1, '2026-12-14T21:50:06.4847686');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (49, 37, 10, N'SAMSUNG Galaxy A17 5G 8/256GB Akıllı Telefon Gri', 21999.00, 1, '2026-12-14T21:50:06.4848387');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (4, 4, 11, N'APPLE iPhone 15 128 GB Akıllı Telefon Mavi MTP43TU/A', 55779.00, 1, '2026-12-14T21:50:06.4831907');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (103, 80, 11, N'APPLE iPhone 15 128 GB Akıllı Telefon Mavi MTP43TU/A', 55779.00, 1, '2026-12-14T21:50:06.4867637');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (254, 176, 11, N'APPLE iPhone 15 128 GB Akıllı Telefon Mavi MTP43TU/A', 55779.00, 1, '2026-12-14T21:50:06.4913235');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (184, 131, 11, N'APPLE iPhone 15 128 GB Akıllı Telefon Mavi MTP43TU/A', 55779.00, 1, '2026-12-14T21:50:06.4891556');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (76, 58, 13, N'APPLE iPhone 17 Pro Max 256 GB Akıllı Telefon Kozmik Turuncu MFYN4TU/A', 112999.00, 1, '2026-12-14T21:50:06.4858112');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (165, 119, 14, N'APPLE iPhone 15 128 GB Akıllı Telefon Siyah MTP03TU/A', 55779.00, 1, '2026-12-14T21:50:06.4886040');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (101, 78, 16, N'SAMSUNG Galaxy A27 5G 8/256GB Akıllı Telefon Siyah', 23999.00, 1, '2026-12-14T21:50:06.4866846');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (306, 213, 16, N'SAMSUNG Galaxy A27 5G 8/256GB Akıllı Telefon Siyah', 23999.00, 1, '2026-12-14T21:50:06.4931026');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (41, 32, 17, N'SAMSUNG Galaxy Tab A11 8GB/128GB Tablet Silver', 7999.00, 1, '2026-12-14T21:50:06.4846168');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (279, 194, 18, N'APPLE iPad (A16) Wi-Fi 128 GB Tablet Gümüş MD3Y4TU/A', 27999.00, 1, '2026-12-14T21:50:06.4921162');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (208, 147, 20, N'SAMSUNG Galaxy Tab A11 4/64GB Tam Dokunmatik Tablet Gri', 6499.00, 1, '2026-12-14T21:50:06.4899792');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (133, 97, 20, N'SAMSUNG Galaxy Tab A11 4/64GB Tam Dokunmatik Tablet Gri', 6499.00, 1, '2026-12-14T21:50:06.4876177');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (22, 16, 21, N'LENOVO Idea Tab 8/128 GB 11" 2.5K 500nits 90Hz Tablet+Kalem+Kılıf ZAFR0025TR', 13499.00, 1, '2026-12-14T21:50:06.4838074');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (205, 145, 21, N'LENOVO Idea Tab 8/128 GB 11" 2.5K 500nits 90Hz Tablet+Kalem+Kılıf ZAFR0025TR', 13499.00, 1, '2026-12-14T21:50:06.4898870');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (312, 217, 22, N'SAMSUNG Galaxy Tab A11+ 8/256 GB Tablet Gri', 13999.00, 1, '2026-12-14T21:50:06.4932811');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (317, 220, 22, N'SAMSUNG Galaxy Tab A11+ 8/256 GB Tablet Gri', 13999.00, 1, '2026-12-14T21:50:06.4934297');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (153, 114, 24, N'SAMSUNG Galaxy Tab A11+ 6/128GB GB Tablet Gri', 10299.00, 1, '2026-12-14T21:50:06.4883037');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (132, 96, 24, N'SAMSUNG Galaxy Tab A11+ 6/128GB GB Tablet Gri', 10299.00, 1, '2026-12-14T21:50:06.4875656');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (228, 162, 26, N'CASPER PAD M10 Pro 12.2" Tablet + Kalem & Klavyeli Kılıf', 17999.00, 1, '2026-12-14T21:50:06.4906105');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (47, 36, 28, N'LENOVO Tab One 8.7 inç 4/128 GB Tablet+Kılıf ZAF00214TR', 5999.00, 1, '2026-12-14T21:50:06.4847688');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (316, 219, 28, N'LENOVO Tab One 8.7 inç 4/128 GB Tablet+Kılıf ZAF00214TR', 5999.00, 1, '2026-12-14T21:50:06.4933922');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (56, 41, 31, N'SAMSUNG Galaxy Tab A11+ 6/128GB GB Tablet Gümüş', 10299.00, 1, '2026-12-14T21:50:06.4850710');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (12, 10, 32, N'LENOVO Idea Tab Plus 8/256GB 12.1 inç Tablet+Kalem+Klavye ZAG70609TR', 23999.00, 1, '2026-12-14T21:50:06.4834806');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (219, 156, 32, N'LENOVO Idea Tab Plus 8/256GB 12.1 inç Tablet+Kalem+Klavye ZAG70609TR', 23999.00, 1, '2026-12-14T21:50:06.4903422');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (238, 167, 32, N'LENOVO Idea Tab Plus 8/256GB 12.1 inç Tablet+Kalem+Klavye ZAG70609TR', 23999.00, 1, '2026-12-14T21:50:06.4908482');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (160, 116, 32, N'LENOVO Idea Tab Plus 8/256GB 12.1 inç Tablet+Kalem+Klavye ZAG70609TR', 23999.00, 1, '2026-12-14T21:50:06.4884244');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (260, 179, 33, N'SAMSUNG Galaxy Tab A11 8GB/ 128GB Tablet Gri', 8999.00, 1, '2026-12-14T21:50:06.4914938');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (116, 86, 33, N'SAMSUNG Galaxy Tab A11 8GB/ 128GB Tablet Gri', 8999.00, 1, '2026-12-14T21:50:06.4871058');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (109, 82, 33, N'SAMSUNG Galaxy Tab A11 8GB/ 128GB Tablet Gri', 8999.00, 1, '2026-12-14T21:50:06.4868860');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (314, 218, 34, N'HUAWEI Yeni Matepad 11.5 inç 2025 8/128 GB Tablet Uzay Grisi', 14999.00, 1, '2026-12-14T21:50:06.4933176');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (298, 206, 35, N'SAMSUNG Galaxy Tab S10 Lite 8/256 GB Tablet Mercan', 21999.00, 1, '2026-12-14T21:50:06.4927153');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (34, 27, 35, N'SAMSUNG Galaxy Tab S10 Lite 8/256 GB Tablet Mercan', 21999.00, 1, '2026-12-14T21:50:06.4843812');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (84, 64, 36, N'CASPER PAD M10 Pen 8/128 GB Tablet + Kalem & Kılıf', 14999.00, 1, '2026-12-14T21:50:06.4861049');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (291, 203, 37, N'LENOVO Tab 10.1 inç 4/128GB WUXGA Tablet + Kılıf ZAEH0039TR', 8499.00, 1, '2026-12-14T21:50:06.4924966');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (2, 2, 39, N'HUAWEI Yeni Matepad 12X 2025 12/256 GB Bundle Klavye + Kalem Tablet Yeşil', 36999.00, 1, '2026-12-14T21:50:06.4830375');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (313, 218, 39, N'HUAWEI Yeni Matepad 12X 2025 12/256 GB Bundle Klavye + Kalem Tablet Yeşil', 36999.00, 1, '2026-12-14T21:50:06.4933171');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (176, 126, 40, N'HUAWEI Matepad SE 11 8/128 GB Tablet Uzay Grisi', 11999.00, 1, '2026-12-14T21:50:06.4889392');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (171, 123, 41, N'LG 65QNED70B6C 65 inç 165 Ekran Uydu Alıcılı Smart 4K AI Sihirli Kumanda 60Hz VRR webOS26 AI QNED MiniLED TV', 50999.00, 1, '2026-12-14T21:50:06.4887931');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (210, 148, 41, N'LG 65QNED70B6C 65 inç 165 Ekran Uydu Alıcılı Smart 4K AI Sihirli Kumanda 60Hz VRR webOS26 AI QNED MiniLED TV', 50999.00, 1, '2026-12-14T21:50:06.4900150');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (81, 62, 41, N'LG 65QNED70B6C 65 inç 165 Ekran Uydu Alıcılı Smart 4K AI Sihirli Kumanda 60Hz VRR webOS26 AI QNED MiniLED TV', 50999.00, 1, '2026-12-14T21:50:06.4859805');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (119, 88, 43, N'SAMSUNG UE65M70HAUXTK 65 inç 165 Ekran Uydu Alıcılı 4K Smart Mini LED TV (2026)', 55499.00, 1, '2026-12-14T21:50:06.4871812');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (10, 9, 43, N'SAMSUNG UE65M70HAUXTK 65 inç 165 Ekran Uydu Alıcılı 4K Smart Mini LED TV (2026)', 55499.00, 1, '2026-12-14T21:50:06.4833989');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (17, 13, 43, N'SAMSUNG UE65M70HAUXTK 65 inç 165 Ekran Uydu Alıcılı 4K Smart Mini LED TV (2026)', 55499.00, 1, '2026-12-14T21:50:06.4836472');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (42, 33, 43, N'SAMSUNG UE65M70HAUXTK 65 inç 165 Ekran Uydu Alıcılı 4K Smart Mini LED TV (2026)', 55499.00, 1, '2026-12-14T21:50:06.4846570');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (211, 148, 43, N'SAMSUNG UE65M70HAUXTK 65 inç 165 Ekran Uydu Alıcılı 4K Smart Mini LED TV (2026)', 55499.00, 1, '2026-12-14T21:50:06.4900152');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (203, 144, 43, N'SAMSUNG UE65M70HAUXTK 65 inç 165 Ekran Uydu Alıcılı 4K Smart Mini LED TV (2026)', 55499.00, 1, '2026-12-14T21:50:06.4898343');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (148, 109, 43, N'SAMSUNG UE65M70HAUXTK 65 inç 165 Ekran Uydu Alıcılı 4K Smart Mini LED TV (2026)', 55499.00, 1, '2026-12-14T21:50:06.4881010');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (284, 198, 44, N'GRUNDIG 55 GQ 750A 55 inç 139 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV', 28999.00, 1, '2026-12-14T21:50:06.4922679');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (120, 89, 45, N'GRUNDIG 65 GQ 750A 65 inç 165 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV', 37999.00, 1, '2026-12-14T21:50:06.4872338');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (92, 71, 45, N'GRUNDIG 65 GQ 750A 65 inç 165 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV', 37999.00, 1, '2026-12-14T21:50:06.4863742');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (73, 55, 46, N'LG 65NU900B6LA 65 inç 165 Ekran Uydu Alıcılı Smart 4K AI Sihirli Kumanda 60Hz VRR webOS26 AI NANO UHD TV', 48599.00, 1, '2026-12-14T21:50:06.4856621');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (136, 100, 49, N'GRUNDIG 75 GQ 750A 75 inç 189 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV', 42999.00, 1, '2026-12-14T21:50:06.4877279');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (27, 20, 49, N'GRUNDIG 75 GQ 750A 75 inç 189 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV', 42999.00, 1, '2026-12-14T21:50:06.4840705');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (222, 158, 49, N'GRUNDIG 75 GQ 750A 75 inç 189 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV', 42999.00, 1, '2026-12-14T21:50:06.4904340');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (175, 125, 49, N'GRUNDIG 75 GQ 750A 75 inç 189 Ekran Uydu Alıcılı Google TV Smart 4K Ultra HD QLED TV', 42999.00, 1, '2026-12-14T21:50:06.4888863');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (20, 15, 50, N'MSI 27 MAG 274F 27 inç 200Hz 0.5 Ms Full HD Flat Rapid IPS Gaming Monitör', 6299.00, 1, '2026-12-14T21:50:06.4837621');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (180, 129, 51, N'MSI Pro MP271 E14A 27 inç 144 hz 1 ms (MPRT) Flat FHD IPS Freesync Monitör', 5599.00, 1, '2026-12-14T21:50:06.4890506');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (178, 128, 51, N'MSI Pro MP271 E14A 27 inç 144 hz 1 ms (MPRT) Flat FHD IPS Freesync Monitör', 5599.00, 1, '2026-12-14T21:50:06.4890144');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (281, 196, 51, N'MSI Pro MP271 E14A 27 inç 144 hz 1 ms (MPRT) Flat FHD IPS Freesync Monitör', 5599.00, 1, '2026-12-14T21:50:06.4921911');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (271, 186, 51, N'MSI Pro MP271 E14A 27 inç 144 hz 1 ms (MPRT) Flat FHD IPS Freesync Monitör', 5599.00, 1, '2026-12-14T21:50:06.4918181');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (272, 187, 51, N'MSI Pro MP271 E14A 27 inç 144 hz 1 ms (MPRT) Flat FHD IPS Freesync Monitör', 5599.00, 1, '2026-12-14T21:50:06.4918566');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (106, 81, 52, N'LENOVO L24-4C 24 inç 1 ms 144 hz Full HD IPS Monitör Gri 67DDKAC6TK', 4699.00, 1, '2026-12-14T21:50:06.4868319');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (220, 156, 53, N'RAMPAGE Crimson CR25R180 25'''' 200Hz 0.5ms CSOT FAST IPS FHD Freesync/G-Sync PC Flat Oyuncu Monitörü', 4999.00, 1, '2026-12-14T21:50:06.4903426');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (174, 125, 53, N'RAMPAGE Crimson CR25R180 25'''' 200Hz 0.5ms CSOT FAST IPS FHD Freesync/G-Sync PC Flat Oyuncu Monitörü', 4999.00, 1, '2026-12-14T21:50:06.4888858');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (212, 149, 53, N'RAMPAGE Crimson CR25R180 25'''' 200Hz 0.5ms CSOT FAST IPS FHD Freesync/G-Sync PC Flat Oyuncu Monitörü', 4999.00, 1, '2026-12-14T21:50:06.4900836');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (293, 204, 53, N'RAMPAGE Crimson CR25R180 25'''' 200Hz 0.5ms CSOT FAST IPS FHD Freesync/G-Sync PC Flat Oyuncu Monitörü', 4999.00, 1, '2026-12-14T21:50:06.4925500');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (152, 113, 54, N'SAMSUNG LS25HG402EUXUF Odyssey G4 25 inç 1 ms 300 hz FHD Gaming Monitör', 7999.00, 1, '2026-12-14T21:50:06.4882654');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (242, 169, 54, N'SAMSUNG LS25HG402EUXUF Odyssey G4 25 inç 1 ms 300 hz FHD Gaming Monitör', 7999.00, 1, '2026-12-14T21:50:06.4909678');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (89, 69, 54, N'SAMSUNG LS25HG402EUXUF Odyssey G4 25 inç 1 ms 300 hz FHD Gaming Monitör', 7999.00, 1, '2026-12-14T21:50:06.4862961');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (278, 193, 55, N'SAMSUNG LS27FG530EUXUF G5 27 inç 200 Hz 1 ms IPS QHD Gaming Monitör', 9299.00, 1, '2026-12-14T21:50:06.4920805');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (38, 29, 57, N'ASUS Tuf Gaming VG27AQ5A 27 inç 210Hz 0.3ms Fast IPS Gaming Monitör Siyah', 10899.00, 1, '2026-12-14T21:50:06.4844939');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (243, 169, 57, N'ASUS Tuf Gaming VG27AQ5A 27 inç 210Hz 0.3ms Fast IPS Gaming Monitör Siyah', 10899.00, 1, '2026-12-14T21:50:06.4909680');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (257, 178, 62, N'LENOVO Legion 27-10 27" Full HD IPS 240Hz 0.5 ms (MPRT) Gaming Monitör 68C5GAC4TK', 7999.00, 1, '2026-12-14T21:50:06.4914238');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (75, 57, 62, N'LENOVO Legion 27-10 27" Full HD IPS 240Hz 0.5 ms (MPRT) Gaming Monitör 68C5GAC4TK', 7999.00, 1, '2026-12-14T21:50:06.4857709');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (33, 26, 65, N'JBL Tune 730BT Wireless Kulak Üstü Kulaklık Siyah', 3889.00, 1, '2026-12-14T21:50:06.4843436');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (71, 53, 65, N'JBL Tune 730BT Wireless Kulak Üstü Kulaklık Siyah', 3889.00, 1, '2026-12-14T21:50:06.4855858');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (25, 18, 65, N'JBL Tune 730BT Wireless Kulak Üstü Kulaklık Siyah', 3889.00, 1, '2026-12-14T21:50:06.4839262');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (156, 115, 65, N'JBL Tune 730BT Wireless Kulak Üstü Kulaklık Siyah', 3889.00, 1, '2026-12-14T21:50:06.4883704');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (299, 207, 65, N'JBL Tune 730BT Wireless Kulak Üstü Kulaklık Siyah', 3889.00, 1, '2026-12-14T21:50:06.4928499');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (303, 210, 65, N'JBL Tune 730BT Wireless Kulak Üstü Kulaklık Siyah', 3889.00, 1, '2026-12-14T21:50:06.4929742');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (193, 138, 67, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Siyah', 799.00, 1, '2026-12-14T21:50:06.4894732');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (248, 172, 67, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Siyah', 799.00, 1, '2026-12-14T21:50:06.4911430');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (23, 17, 67, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Siyah', 799.00, 2, '2026-12-14T21:50:06.4838764');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (35, 27, 67, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Siyah', 799.00, 2, '2026-12-14T21:50:06.4843817');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (50, 37, 67, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Siyah', 799.00, 1, '2026-12-14T21:50:06.4848389');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (77, 59, 67, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Siyah', 799.00, 3, '2026-12-14T21:50:06.4858510');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (99, 76, 67, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Siyah', 799.00, 2, '2026-12-14T21:50:06.4866094');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (139, 102, 67, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Siyah', 799.00, 3, '2026-12-14T21:50:06.4878214');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (142, 105, 67, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Siyah', 799.00, 1, '2026-12-14T21:50:06.4879361');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (13, 11, 69, N'JBL VIBE Beam2 True Wireless Kulak İçi Kulaklık Pembe', 3499.00, 1, '2026-12-14T21:50:06.4835217');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (14, 11, 70, N'HONOR Choice X7e Active TWS Bluetooth Kulak İçi Kulaklık Beyaz', 999.00, 3, '2026-12-14T21:50:06.4835222');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (28, 21, 71, N'HUAWEI FreeBuds SE 4 ANC Bluetooth Kulak İçi Kulaklık Beyaz', 2499.00, 1, '2026-12-14T21:50:06.4841292');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (251, 175, 71, N'HUAWEI FreeBuds SE 4 ANC Bluetooth Kulak İçi Kulaklık Beyaz', 2499.00, 2, '2026-12-14T21:50:06.4912550');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (273, 188, 71, N'HUAWEI FreeBuds SE 4 ANC Bluetooth Kulak İçi Kulaklık Beyaz', 2499.00, 1, '2026-12-14T21:50:06.4918922');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (204, 144, 73, N'JBL VIBE Beam2 True Wireless Kulak İçi Kulaklık Beyaz', 3499.00, 1, '2026-12-14T21:50:06.4898348');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (186, 132, 74, N'APPLE Airpods Pro 3 Bluetooth Kulak İçi Kulaklık MFHP4TU/A', 14399.00, 1, '2026-12-14T21:50:06.4892218');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (258, 178, 74, N'APPLE Airpods Pro 3 Bluetooth Kulak İçi Kulaklık MFHP4TU/A', 14399.00, 1, '2026-12-14T21:50:06.4914242');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (262, 180, 74, N'APPLE Airpods Pro 3 Bluetooth Kulak İçi Kulaklık MFHP4TU/A', 14399.00, 1, '2026-12-14T21:50:06.4915306');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (217, 154, 76, N'XIAOMI Redmi Buds 6 Play Bluetooth Kablosuz Kulak İçi Kulaklık Beyaz', 799.00, 1, '2026-12-14T21:50:06.4902695');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (230, 164, 78, N'PHILIPS TAH4209BL Kablosuz Kulak Üstü Kulaklık Mavi', 1899.00, 1, '2026-12-14T21:50:06.4906889');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (247, 171, 78, N'PHILIPS TAH4209BL Kablosuz Kulak Üstü Kulaklık Mavi', 1899.00, 3, '2026-12-14T21:50:06.4911031');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (287, 200, 78, N'PHILIPS TAH4209BL Kablosuz Kulak Üstü Kulaklık Mavi', 1899.00, 1, '2026-12-14T21:50:06.4923848');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (79, 61, 78, N'PHILIPS TAH4209BL Kablosuz Kulak Üstü Kulaklık Mavi', 1899.00, 1, '2026-12-14T21:50:06.4859257');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (221, 157, 79, N'UGREEN HiTune S3 True Clip Kablosuz Kulak İçi Kulaklık, 30 Saat Çalma Süresi, AI Gürültü Engelleme, Lila, 55430', 2899.00, 3, '2026-12-14T21:50:06.4903949');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (315, 218, 80, N'BASEUS D02 Pro Bluetooth Kulak Üstü Kulaklık Beyaz', 1299.00, 2, '2026-12-14T21:50:06.4933214');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (304, 211, 81, N'CELLULARLINE Music Sound Maxi 3 ANC Katlanabilir Bluetooth Kulak Üstü Kulaklık Toz Pembe', 2999.00, 3, '2026-12-14T21:50:06.4930278');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (154, 114, 81, N'CELLULARLINE Music Sound Maxi 3 ANC Katlanabilir Bluetooth Kulak Üstü Kulaklık Toz Pembe', 2999.00, 3, '2026-12-14T21:50:06.4883041');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (88, 68, 81, N'CELLULARLINE Music Sound Maxi 3 ANC Katlanabilir Bluetooth Kulak Üstü Kulaklık Toz Pembe', 2999.00, 3, '2026-12-14T21:50:06.4862583');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (6, 6, 81, N'CELLULARLINE Music Sound Maxi 3 ANC Katlanabilir Bluetooth Kulak Üstü Kulaklık Toz Pembe', 2999.00, 3, '2026-12-14T21:50:06.4832745');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (145, 107, 84, N'XIAOMI Redmi Buds 8 Active TWS Bluetooth Kulak İçi Kulaklık Mavi', 1249.00, 1, '2026-12-14T21:50:06.4880249');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (122, 90, 84, N'XIAOMI Redmi Buds 8 Active TWS Bluetooth Kulak İçi Kulaklık Mavi', 1249.00, 2, '2026-12-14T21:50:06.4872717');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (196, 139, 84, N'XIAOMI Redmi Buds 8 Active TWS Bluetooth Kulak İçi Kulaklık Mavi', 1249.00, 1, '2026-12-14T21:50:06.4895680');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (246, 170, 86, N'UGREEN HiTune S3 True Clip Kablosuz Kulak İçi Kulaklık, Siyah, 45785', 2899.00, 2, '2026-12-14T21:50:06.4910367');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (269, 184, 86, N'UGREEN HiTune S3 True Clip Kablosuz Kulak İçi Kulaklık, Siyah, 45785', 2899.00, 1, '2026-12-14T21:50:06.4917442');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (149, 110, 87, N'APPLE MJKR4TU/A Watch SE 3 GPS 40 mm Yıldız Işığı Alüminyum Kasa ve Kum Spor Kordon - S/M', 13999.00, 1, '2026-12-14T21:50:06.4881559');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (179, 129, 87, N'APPLE MJKR4TU/A Watch SE 3 GPS 40 mm Yıldız Işığı Alüminyum Kasa ve Kum Spor Kordon - S/M', 13999.00, 1, '2026-12-14T21:50:06.4890503');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (164, 118, 87, N'APPLE MJKR4TU/A Watch SE 3 GPS 40 mm Yıldız Işığı Alüminyum Kasa ve Kum Spor Kordon - S/M', 13999.00, 1, '2026-12-14T21:50:06.4885346');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (117, 87, 87, N'APPLE MJKR4TU/A Watch SE 3 GPS 40 mm Yıldız Işığı Alüminyum Kasa ve Kum Spor Kordon - S/M', 13999.00, 1, '2026-12-14T21:50:06.4871420');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (3, 3, 87, N'APPLE MJKR4TU/A Watch SE 3 GPS 40 mm Yıldız Işığı Alüminyum Kasa ve Kum Spor Kordon - S/M', 13999.00, 1, '2026-12-14T21:50:06.4831396');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (301, 209, 87, N'APPLE MJKR4TU/A Watch SE 3 GPS 40 mm Yıldız Işığı Alüminyum Kasa ve Kum Spor Kordon - S/M', 13999.00, 1, '2026-12-14T21:50:06.4929354');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (311, 216, 87, N'APPLE MJKR4TU/A Watch SE 3 GPS 40 mm Yıldız Işığı Alüminyum Kasa ve Kum Spor Kordon - S/M', 13999.00, 1, '2026-12-14T21:50:06.4932439');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (90, 70, 88, N'HUAWEI Watch Fit 5 Akıllı Saat Beyaz', 6999.00, 1, '2026-12-14T21:50:06.4863322');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (131, 96, 89, N'HUAWEI Watch Fit 5 Akıllı Saat Siyah', 6999.00, 1, '2026-12-14T21:50:06.4875651');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (64, 46, 89, N'HUAWEI Watch Fit 5 Akıllı Saat Siyah', 6999.00, 1, '2026-12-14T21:50:06.4853141');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (72, 54, 90, N'XIAOMI Redmi Watch 6 Lite Akıllı Saat Steel Gray', 3799.00, 1, '2026-12-14T21:50:06.4856255');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (18, 14, 90, N'XIAOMI Redmi Watch 6 Lite Akıllı Saat Steel Gray', 3799.00, 1, '2026-12-14T21:50:06.4837037');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (110, 82, 90, N'XIAOMI Redmi Watch 6 Lite Akıllı Saat Steel Gray', 3799.00, 1, '2026-12-14T21:50:06.4868862');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (168, 121, 90, N'XIAOMI Redmi Watch 6 Lite Akıllı Saat Steel Gray', 3799.00, 1, '2026-12-14T21:50:06.4886999');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (155, 114, 90, N'XIAOMI Redmi Watch 6 Lite Akıllı Saat Steel Gray', 3799.00, 1, '2026-12-14T21:50:06.4883043');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (198, 141, 90, N'XIAOMI Redmi Watch 6 Lite Akıllı Saat Steel Gray', 3799.00, 1, '2026-12-14T21:50:06.4896876');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (182, 130, 91, N'HUAWEI Watch Fit 5 Akıllı Saat Mor', 6999.00, 1, '2026-12-14T21:50:06.4891190');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (235, 166, 91, N'HUAWEI Watch Fit 5 Akıllı Saat Mor', 6999.00, 1, '2026-12-14T21:50:06.4907808');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (115, 85, 91, N'HUAWEI Watch Fit 5 Akıllı Saat Mor', 6999.00, 1, '2026-12-14T21:50:06.4870670');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (130, 95, 91, N'HUAWEI Watch Fit 5 Akıllı Saat Mor', 6999.00, 1, '2026-12-14T21:50:06.4875264');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (24, 18, 91, N'HUAWEI Watch Fit 5 Akıllı Saat Mor', 6999.00, 1, '2026-12-14T21:50:06.4839256');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (135, 99, 92, N'HUAWEI Watch GT7 Pro 46 mm Akıllı Saat Siyah', 17999.00, 1, '2026-12-14T21:50:06.4876924');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (159, 116, 92, N'HUAWEI Watch GT7 Pro 46 mm Akıllı Saat Siyah', 17999.00, 1, '2026-12-14T21:50:06.4884242');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (236, 167, 93, N'XIAOMI Redmi Watch 6 Akıllı Saat Lite Siyah', 3799.00, 1, '2026-12-14T21:50:06.4908474');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (252, 175, 93, N'XIAOMI Redmi Watch 6 Akıllı Saat Lite Siyah', 3799.00, 1, '2026-12-14T21:50:06.4912554');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (263, 181, 93, N'XIAOMI Redmi Watch 6 Akıllı Saat Lite Siyah', 3799.00, 1, '2026-12-14T21:50:06.4915826');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (274, 189, 93, N'XIAOMI Redmi Watch 6 Akıllı Saat Lite Siyah', 3799.00, 1, '2026-12-14T21:50:06.4919302');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (16, 12, 93, N'XIAOMI Redmi Watch 6 Akıllı Saat Lite Siyah', 3799.00, 1, '2026-12-14T21:50:06.4835844');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (68, 50, 93, N'XIAOMI Redmi Watch 6 Akıllı Saat Lite Siyah', 3799.00, 1, '2026-12-14T21:50:06.4854672');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (63, 45, 94, N'HUAWEI Watch GT7 41 mm Akıllı Saat Pembe', 12799.00, 1, '2026-12-14T21:50:06.4852453');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (277, 192, 94, N'HUAWEI Watch GT7 41 mm Akıllı Saat Pembe', 12799.00, 1, '2026-12-14T21:50:06.4920433');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (288, 201, 94, N'HUAWEI Watch GT7 41 mm Akıllı Saat Pembe', 12799.00, 1, '2026-12-14T21:50:06.4924228');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (167, 120, 94, N'HUAWEI Watch GT7 41 mm Akıllı Saat Pembe', 12799.00, 1, '2026-12-14T21:50:06.4886616');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (183, 131, 94, N'HUAWEI Watch GT7 41 mm Akıllı Saat Pembe', 12799.00, 1, '2026-12-14T21:50:06.4891551');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (296, 205, 94, N'HUAWEI Watch GT7 41 mm Akıllı Saat Pembe', 12799.00, 1, '2026-12-14T21:50:06.4926178');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (121, 90, 95, N'HONOR Watch x5i Akıllı Saat Beyaz', 2599.00, 1, '2026-12-14T21:50:06.4872711');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (144, 106, 96, N'HONOR Watch x5i Akıllı Saat Siyah', 2599.00, 2, '2026-12-14T21:50:06.4879892');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (202, 143, 97, N'HUAWEI Watch GT7 46 mm Akıllı Saat Siyah', 13499.00, 1, '2026-12-14T21:50:06.4897988');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (201, 142, 98, N'LG Xboom CK43N 300W Party Hi-Fi Bluetooth Hoparlör Siyah', 4999.00, 1, '2026-12-14T21:50:06.4897311');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (125, 93, 98, N'LG Xboom CK43N 300W Party Hi-Fi Bluetooth Hoparlör Siyah', 4999.00, 1, '2026-12-14T21:50:06.4874045');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (60, 44, 98, N'LG Xboom CK43N 300W Party Hi-Fi Bluetooth Hoparlör Siyah', 4999.00, 1, '2026-12-14T21:50:06.4852061');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (21, 16, 98, N'LG Xboom CK43N 300W Party Hi-Fi Bluetooth Hoparlör Siyah', 4999.00, 1, '2026-12-14T21:50:06.4838068');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (5, 5, 98, N'LG Xboom CK43N 300W Party Hi-Fi Bluetooth Hoparlör Siyah', 4999.00, 1, '2026-12-14T21:50:06.4832348');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (111, 83, 99, N'LG xboom Grab by will.i.am | Bluetooth Hoparlör | Kolay Taşınabilirlik ile xboom İmza Sesi', 4339.00, 1, '2026-12-14T21:50:06.4869557');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (129, 94, 99, N'LG xboom Grab by will.i.am | Bluetooth Hoparlör | Kolay Taşınabilirlik ile xboom İmza Sesi', 4339.00, 1, '2026-12-14T21:50:06.4874729');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (309, 214, 99, N'LG xboom Grab by will.i.am | Bluetooth Hoparlör | Kolay Taşınabilirlik ile xboom İmza Sesi', 4339.00, 1, '2026-12-14T21:50:06.4931698');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (302, 210, 101, N'PEAQ Iconic Vibe 2 - PPA 600-RW Robbie Williams Edition 120W Bluetooth Hoparlör', 6999.00, 1, '2026-12-14T21:50:06.4929737');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (140, 103, 104, N'JBL GRIP Bluetooth Hoparlör Siyah', 4999.00, 1, '2026-12-14T21:50:06.4878597');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (292, 204, 104, N'JBL GRIP Bluetooth Hoparlör Siyah', 4999.00, 1, '2026-12-14T21:50:06.4925496');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (255, 176, 104, N'JBL GRIP Bluetooth Hoparlör Siyah', 4999.00, 1, '2026-12-14T21:50:06.4913239');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (1, 1, 107, N'JBL GO5, IP67, Bluetooth Hoparlör Kırmızı', 3299.00, 1, '2026-12-14T21:50:06.4573787');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (62, 45, 108, N'JBL Clip 5 Taşınabilir Bluetooth Hoparlör Mavi', 4489.00, 1, '2026-12-14T21:50:06.4852450');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (39, 30, 108, N'JBL Clip 5 Taşınabilir Bluetooth Hoparlör Mavi', 4489.00, 1, '2026-12-14T21:50:06.4845379');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (74, 56, 108, N'JBL Clip 5 Taşınabilir Bluetooth Hoparlör Mavi', 4489.00, 1, '2026-12-14T21:50:06.4857339');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (256, 177, 108, N'JBL Clip 5 Taşınabilir Bluetooth Hoparlör Mavi', 4489.00, 1, '2026-12-14T21:50:06.4913772');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (282, 197, 108, N'JBL Clip 5 Taşınabilir Bluetooth Hoparlör Mavi', 4489.00, 1, '2026-12-14T21:50:06.4922297');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (216, 153, 108, N'JBL Clip 5 Taşınabilir Bluetooth Hoparlör Mavi', 4489.00, 1, '2026-12-14T21:50:06.4902314');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (147, 109, 108, N'JBL Clip 5 Taşınabilir Bluetooth Hoparlör Mavi', 4489.00, 1, '2026-12-14T21:50:06.4881005');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (199, 142, 109, N'JBL Partybox 710 Bluetooth Hoparlör (Party Speaker ) Siyah', 44899.00, 1, '2026-12-14T21:50:06.4897305');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (253, 175, 113, N'LOGITECH K120 USB Kablolu Türkçe Q Klavye - Siyah', 499.00, 2, '2026-12-14T21:50:06.4912561');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (283, 198, 114, N'EVEREST KM-6284 Whisker Renkli Tuşlu Kablosuz Q Klavye + Mouse Set Bej', 1399.00, 1, '2026-12-14T21:50:06.4922674');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (192, 137, 114, N'EVEREST KM-6284 Whisker Renkli Tuşlu Kablosuz Q Klavye + Mouse Set Bej', 1399.00, 3, '2026-12-14T21:50:06.4894368');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (134, 98, 114, N'EVEREST KM-6284 Whisker Renkli Tuşlu Kablosuz Q Klavye + Mouse Set Bej', 1399.00, 3, '2026-12-14T21:50:06.4876546');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (113, 84, 114, N'EVEREST KM-6284 Whisker Renkli Tuşlu Kablosuz Q Klavye + Mouse Set Bej', 1399.00, 2, '2026-12-14T21:50:06.4869978');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (31, 24, 114, N'EVEREST KM-6284 Whisker Renkli Tuşlu Kablosuz Q Klavye + Mouse Set Bej', 1399.00, 2, '2026-12-14T21:50:06.4842690');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (245, 170, 115, N'HAVIT KB920L Plus-Tur RGB Mekanik Gaming Klavye Beyaz', 2299.00, 1, '2026-12-14T21:50:06.4910363');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (86, 66, 116, N'DEXIM DKB0001 Prime Bluetooth Kablosuz Klavye Beyaz', 377.00, 1, '2026-12-14T21:50:06.4861816');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (197, 140, 117, N'HAVIT KB920L Plus-Tur RGB Mekanik Gaming Klavye Siyah', 2299.00, 1, '2026-12-14T21:50:06.4896317');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (185, 131, 117, N'HAVIT KB920L Plus-Tur RGB Mekanik Gaming Klavye Siyah', 2299.00, 2, '2026-12-14T21:50:06.4891559');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (218, 155, 118, N'MYARCADE Gamer V Retro Konsol 220 Oyun Gri Mor', 1489.00, 3, '2026-12-14T21:50:06.4903067');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (7, 7, 120, N'SONY Playstation Portal Siyah', 23999.00, 1, '2026-12-14T21:50:06.4833173');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (237, 167, 121, N'MYARCADE Gamestation Dataeast Jaleco Retro Konsol Siyah', 4497.00, 1, '2026-12-14T21:50:06.4908480');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (234, 166, 122, N'SONY DS/PS5 Standart PS5 Konsol', 66999.00, 1, '2026-12-14T21:50:06.4907806');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (270, 185, 124, N'MYARCADE Pixel Player Atari Portable Retro Oyun Konsolu 308 Oyun', 2447.00, 3, '2026-12-14T21:50:06.4917818');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (285, 198, 124, N'MYARCADE Pixel Player Atari Portable Retro Oyun Konsolu 308 Oyun', 2447.00, 2, '2026-12-14T21:50:06.4922682');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (275, 190, 124, N'MYARCADE Pixel Player Atari Portable Retro Oyun Konsolu 308 Oyun', 2447.00, 2, '2026-12-14T21:50:06.4919681');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (189, 135, 124, N'MYARCADE Pixel Player Atari Portable Retro Oyun Konsolu 308 Oyun', 2447.00, 1, '2026-12-14T21:50:06.4893368');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (173, 124, 124, N'MYARCADE Pixel Player Atari Portable Retro Oyun Konsolu 308 Oyun', 2447.00, 2, '2026-12-14T21:50:06.4888476');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (19, 14, 124, N'MYARCADE Pixel Player Atari Portable Retro Oyun Konsolu 308 Oyun', 2447.00, 2, '2026-12-14T21:50:06.4837043');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (43, 34, 124, N'MYARCADE Pixel Player Atari Portable Retro Oyun Konsolu 308 Oyun', 2447.00, 3, '2026-12-14T21:50:06.4846941');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (162, 118, 126, N'NINTENDO Switch 2 Konsol Mavi Kırmızı', 45999.00, 1, '2026-12-14T21:50:06.4885338');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (214, 151, 126, N'NINTENDO Switch 2 Konsol Mavi Kırmızı', 45999.00, 1, '2026-12-14T21:50:06.4901569');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (207, 146, 126, N'NINTENDO Switch 2 Konsol Mavi Kırmızı', 45999.00, 1, '2026-12-14T21:50:06.4899262');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (259, 178, 126, N'NINTENDO Switch 2 Konsol Mavi Kırmızı', 45999.00, 1, '2026-12-14T21:50:06.4914244');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (268, 183, 126, N'NINTENDO Switch 2 Konsol Mavi Kırmızı', 45999.00, 1, '2026-12-14T21:50:06.4917054');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (59, 43, 127, N'SONY Playstation Portal Remote Oyun Konsolu Beyaz', 17849.00, 1, '2026-12-14T21:50:06.4851631');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (151, 112, 128, N'NINTENDO Switch Oled Konsol Kırmızı Mavi', 34999.00, 1, '2026-12-14T21:50:06.4882304');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (52, 38, 129, N'NINTENDO Switch 2 Konsol Pokemon Pokopia Paketi', 52999.00, 1, '2026-12-14T21:50:06.4849107');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (137, 100, 131, N'MYARCADE Street Fighter II Champ Retro Konsol Gri', 5597.00, 1, '2026-12-14T21:50:06.4877304');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (80, 61, 132, N'NINTENDO Switch 2 Konsol Sports Resort + 3 Ay Nso Paketi El Konsolu', 52999.00, 1, '2026-12-14T21:50:06.4859261');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (96, 74, 132, N'NINTENDO Switch 2 Konsol Sports Resort + 3 Ay Nso Paketi El Konsolu', 52999.00, 1, '2026-12-14T21:50:06.4865178');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (51, 38, 132, N'NINTENDO Switch 2 Konsol Sports Resort + 3 Ay Nso Paketi El Konsolu', 52999.00, 1, '2026-12-14T21:50:06.4849101');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (190, 136, 132, N'NINTENDO Switch 2 Konsol Sports Resort + 3 Ay Nso Paketi El Konsolu', 52999.00, 1, '2026-12-14T21:50:06.4893742');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (54, 39, 133, N'MYARCADE Atari Retro Konsol 100 Oyun', 3247.00, 1, '2026-12-14T21:50:06.4849955');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (108, 82, 133, N'MYARCADE Atari Retro Konsol 100 Oyun', 3247.00, 1, '2026-12-14T21:50:06.4868855');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (305, 212, 133, N'MYARCADE Atari Retro Konsol 100 Oyun', 3247.00, 1, '2026-12-14T21:50:06.4930645');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (128, 94, 134, N'ROBOROCK QREVO 2 Pro Robot Süpürge Beyaz', 44999.00, 1, '2026-12-14T21:50:06.4874725');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (157, 115, 134, N'ROBOROCK QREVO 2 Pro Robot Süpürge Beyaz', 44999.00, 1, '2026-12-14T21:50:06.4883709');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (280, 195, 135, N'ROBOROCK S8 Pro Robot Süpürge Beyaz', 14999.00, 1, '2026-12-14T21:50:06.4921557');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (264, 181, 135, N'ROBOROCK S8 Pro Robot Süpürge Beyaz', 14999.00, 1, '2026-12-14T21:50:06.4915831');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (289, 202, 137, N'ROBOROCK S9 Plus Robot Süpürge Beyaz', 24999.00, 1, '2026-12-14T21:50:06.4924586');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (195, 138, 137, N'ROBOROCK S9 Plus Robot Süpürge Beyaz', 24999.00, 1, '2026-12-14T21:50:06.4894738');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (32, 25, 137, N'ROBOROCK S9 Plus Robot Süpürge Beyaz', 24999.00, 1, '2026-12-14T21:50:06.4843079');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (30, 23, 138, N'ROBOROCK S9 Robot Süpürge Beyaz', 17999.00, 1, '2026-12-14T21:50:06.4842237');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (166, 119, 138, N'ROBOROCK S9 Robot Süpürge Beyaz', 17999.00, 1, '2026-12-14T21:50:06.4886050');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (169, 122, 139, N'DREAME F10 Robot Süpürge Beyaz', 14999.00, 1, '2026-12-14T21:50:06.4887364');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (261, 180, 139, N'DREAME F10 Robot Süpürge Beyaz', 14999.00, 1, '2026-12-14T21:50:06.4915302');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (250, 174, 139, N'DREAME F10 Robot Süpürge Beyaz', 14999.00, 1, '2026-12-14T21:50:06.4912170');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (300, 208, 139, N'DREAME F10 Robot Süpürge Beyaz', 14999.00, 1, '2026-12-14T21:50:06.4928960');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (9, 9, 140, N'DYSON Spot+Scrub™ AI Islak ve Kuru Robot Süpürge', 39999.00, 1, '2026-12-14T21:50:06.4833982');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (127, 93, 141, N'ROBOROCK S8 Pro Plus Robot Süpürge Beyaz', 22999.00, 1, '2026-12-14T21:50:06.4874053');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (249, 173, 141, N'ROBOROCK S8 Pro Plus Robot Süpürge Beyaz', 22999.00, 1, '2026-12-14T21:50:06.4911789');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (240, 168, 141, N'ROBOROCK S8 Pro Plus Robot Süpürge Beyaz', 22999.00, 1, '2026-12-14T21:50:06.4909147');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (239, 168, 142, N'DREAME L40 Ultra CE Robot Süpürge Beyaz', 34999.00, 1, '2026-12-14T21:50:06.4909142');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (224, 160, 142, N'DREAME L40 Ultra CE Robot Süpürge Beyaz', 34999.00, 1, '2026-12-14T21:50:06.4905061');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (177, 127, 142, N'DREAME L40 Ultra CE Robot Süpürge Beyaz', 34999.00, 1, '2026-12-14T21:50:06.4889762');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (213, 150, 142, N'DREAME L40 Ultra CE Robot Süpürge Beyaz', 34999.00, 1, '2026-12-14T21:50:06.4901196');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (94, 72, 142, N'DREAME L40 Ultra CE Robot Süpürge Beyaz', 34999.00, 1, '2026-12-14T21:50:06.4864420');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (95, 73, 142, N'DREAME L40 Ultra CE Robot Süpürge Beyaz', 34999.00, 1, '2026-12-14T21:50:06.4864780');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (146, 108, 145, N'DREAME L40 Plus Robot Süpürge', 24999.00, 1, '2026-12-14T21:50:06.4880618');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (215, 152, 145, N'DREAME L40 Plus Robot Süpürge', 24999.00, 1, '2026-12-14T21:50:06.4901961');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (227, 161, 145, N'DREAME L40 Plus Robot Süpürge', 24999.00, 1, '2026-12-14T21:50:06.4905728');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (265, 181, 145, N'DREAME L40 Plus Robot Süpürge', 24999.00, 1, '2026-12-14T21:50:06.4915834');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (286, 199, 145, N'DREAME L40 Plus Robot Süpürge', 24999.00, 1, '2026-12-14T21:50:06.4923447');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (29, 22, 153, N'GRUNDIG KSM 6430 Delisia Coffee Yarı Otomatik Kapsüllü Süt Hazneli Espresso Makinesi', 9999.00, 1, '2026-12-14T21:50:06.4841861');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (107, 81, 154, N'NESPRESSO F541 Kahve Köşesi Seti Beyaz', 24999.00, 1, '2026-12-14T21:50:06.4868324');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (163, 118, 156, N'PHILIPS 8000 Serisi LatteGo Pro Café Aromis Kahve Makinesi, Evde Kafe Kalitesi, BrewExtract, 54 farklı Sıcak ve Soğuk İçecek, EP8757/20', 44299.00, 1, '2026-12-14T21:50:06.4885344');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (276, 191, 157, N'KODAK Pixpro C1 Dijital Fotoğraf Makinesi Retro Siyah', 7999.00, 1, '2026-12-14T21:50:06.4920046');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (85, 65, 158, N'YASHICA City Tank Dijital Fotoğraf Makinesi Pembe', 5999.00, 1, '2026-12-14T21:50:06.4861429');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (310, 215, 158, N'YASHICA City Tank Dijital Fotoğraf Makinesi Pembe', 5999.00, 1, '2026-12-14T21:50:06.4932080');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (141, 104, 160, N'AGFAPHOTO Realishot DC5500 Fotoğraf Makinesi Siyah', 3299.00, 1, '2026-12-14T21:50:06.4878965');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (8, 8, 160, N'AGFAPHOTO Realishot DC5500 Fotoğraf Makinesi Siyah', 3299.00, 1, '2026-12-14T21:50:06.4833568');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (45, 36, 160, N'AGFAPHOTO Realishot DC5500 Fotoğraf Makinesi Siyah', 3299.00, 1, '2026-12-14T21:50:06.4847681');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (66, 48, 160, N'AGFAPHOTO Realishot DC5500 Fotoğraf Makinesi Siyah', 3299.00, 1, '2026-12-14T21:50:06.4853890');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (223, 159, 160, N'AGFAPHOTO Realishot DC5500 Fotoğraf Makinesi Siyah', 3299.00, 1, '2026-12-14T21:50:06.4904684');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (226, 160, 162, N'CANON D.Cam IXUS 285 HS A BK Dijital Fotoğraf Makinesi', 29399.00, 1, '2026-12-14T21:50:06.4905067');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (233, 166, 162, N'CANON D.Cam IXUS 285 HS A BK Dijital Fotoğraf Makinesi', 29399.00, 1, '2026-12-14T21:50:06.4907800');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (65, 47, 162, N'CANON D.Cam IXUS 285 HS A BK Dijital Fotoğraf Makinesi', 29399.00, 1, '2026-12-14T21:50:06.4853507');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (44, 35, 162, N'CANON D.Cam IXUS 285 HS A BK Dijital Fotoğraf Makinesi', 29399.00, 1, '2026-12-14T21:50:06.4847324');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (123, 91, 163, N'SJCAM ZV200 Dijital Fotoğraf Makinesi Siyah', 9899.00, 1, '2026-12-14T21:50:06.4873286');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (232, 165, 163, N'SJCAM ZV200 Dijital Fotoğraf Makinesi Siyah', 9899.00, 1, '2026-12-14T21:50:06.4907279');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (161, 117, 163, N'SJCAM ZV200 Dijital Fotoğraf Makinesi Siyah', 9899.00, 1, '2026-12-14T21:50:06.4884920');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (91, 71, 164, N'FUJIFILM Wide 400 Anlık Fotoğraf Makinesi Yeşil', 9999.00, 1, '2026-12-14T21:50:06.4863737');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (11, 9, 165, N'YASHICA Digipix 100 Dijital Fotoğraf Makinesi Gümüş', 3999.00, 1, '2026-12-14T21:50:06.4833993');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (15, 12, 165, N'YASHICA Digipix 100 Dijital Fotoğraf Makinesi Gümüş', 3999.00, 1, '2026-12-14T21:50:06.4835839');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (61, 45, 169, N'LOGITECH G G305 LIGHTSPEED 12000 DPI Kablosuz Oyuncu Mouse - Siyah', 2559.00, 3, '2026-12-14T21:50:06.4852446');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (118, 88, 170, N'LOGITECH G G305 Lightspeed 12000 DPI Kablosuz Oyuncu Mouse Beyaz', 2559.00, 2, '2026-12-14T21:50:06.4871808');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (170, 122, 170, N'LOGITECH G G305 Lightspeed 12000 DPI Kablosuz Oyuncu Mouse Beyaz', 2559.00, 3, '2026-12-14T21:50:06.4887368');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (267, 182, 170, N'LOGITECH G G305 Lightspeed 12000 DPI Kablosuz Oyuncu Mouse Beyaz', 2559.00, 3, '2026-12-14T21:50:06.4916509');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (241, 169, 173, N'HAVIT KB887CM Combo RGB Oyuncu Paketi Siyah', 1999.00, 1, '2026-12-14T21:50:06.4909674');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (187, 133, 173, N'HAVIT KB887CM Combo RGB Oyuncu Paketi Siyah', 1999.00, 1, '2026-12-14T21:50:06.4892623');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (57, 41, 173, N'HAVIT KB887CM Combo RGB Oyuncu Paketi Siyah', 1999.00, 1, '2026-12-14T21:50:06.4850716');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (231, 165, 174, N'HYPERX Pulsefire Fuse Kablosuz Oyuncu Mouse Siyah', 2699.00, 1, '2026-12-14T21:50:06.4907274');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (112, 84, 176, N'STEELSERIES CS2 Dragon Lore Counter-Strike Wireless Oyuncu Mouse Yeşil', 7449.00, 1, '2026-12-14T21:50:06.4869973');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (172, 123, 179, N'STEELSERIES Rival 3 Wireless Gen 2 Kablosuz Oyuncu Mouse Lavender', 1899.00, 2, '2026-12-14T21:50:06.4887939');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (290, 203, 180, N'APPLE MHFC4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Gümüş', 49999.00, 1, '2026-12-14T21:50:06.4924961');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (98, 75, 180, N'APPLE MHFC4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Gümüş', 49999.00, 1, '2026-12-14T21:50:06.4865566');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (53, 38, 180, N'APPLE MHFC4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Gümüş', 49999.00, 1, '2026-12-14T21:50:06.4849110');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (78, 60, 181, N'APPLE Z1ML001PL/MacBook Pro/Apple M5 Pro İşlemci(15 Çekirdek CPU-16 Çekirdek GPU)/24 GB RAM/1TB SSD/14.2"/96Watt Adaptör/Space Black', 163999.00, 1, '2026-12-14T21:50:06.4858890');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (158, 116, 181, N'APPLE Z1ML001PL/MacBook Pro/Apple M5 Pro İşlemci(15 Çekirdek CPU-16 Çekirdek GPU)/24 GB RAM/1TB SSD/14.2"/96Watt Adaptör/Space Black', 163999.00, 1, '2026-12-14T21:50:06.4884237');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (188, 134, 181, N'APPLE Z1ML001PL/MacBook Pro/Apple M5 Pro İşlemci(15 Çekirdek CPU-16 Çekirdek GPU)/24 GB RAM/1TB SSD/14.2"/96Watt Adaptör/Space Black', 163999.00, 1, '2026-12-14T21:50:06.4893003');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (308, 213, 184, N'APPLE MDH74TU/A/MacBook Air/Apple M5 İşlemci(10 Çekirdek CPU-8 Çekirdek GPU)/16GB RAM/512GB SSD/13.6"/Gümüş', 84999.00, 1, '2026-12-14T21:50:06.4931034');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (48, 37, 185, N'APPLE MGEA4TU/A/MacBook Pro/Apple M5 Pro İşlemci(18 Çekirdek CPU-20 Çekirdek GPU)/24GB RAM/1TB SSD/16"/Uzay Siyahı', 199999.00, 1, '2026-12-14T21:50:06.4848382');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (93, 71, 187, N'APPLE MHFJ4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Blush', 49999.00, 1, '2026-12-14T21:50:06.4863745');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (295, 205, 187, N'APPLE MHFJ4TU/A/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Blush', 49999.00, 1, '2026-12-14T21:50:06.4926174');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (297, 206, 189, N'APPLE Z1TV0006K/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Eng/Blush', 49999.00, 1, '2026-12-14T21:50:06.4927147');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (307, 213, 189, N'APPLE Z1TV0006K/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Eng/Blush', 49999.00, 1, '2026-12-14T21:50:06.4931030');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (124, 92, 189, N'APPLE Z1TV0006K/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Eng/Blush', 49999.00, 1, '2026-12-14T21:50:06.4873643');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (69, 51, 189, N'APPLE Z1TV0006K/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Eng/Blush', 49999.00, 1, '2026-12-14T21:50:06.4855119');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (206, 146, 189, N'APPLE Z1TV0006K/MacBook Neo/Apple A18 Pro İşlemci(6 Çekirdek CPU-5 Çekirdek GPU)/8GB RAM/512GB SSD/13"/Eng/Blush', 49999.00, 1, '2026-12-14T21:50:06.4899258');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (266, 182, 191, N'ASUS Tuf FX610JH-TU014W/Intel Core i5-14450HX İşlemci/16 GB RAM/512 GB SSD/RTX 5050/16"/W11 Gaming Laptop', 80999.00, 1, '2026-12-14T21:50:06.4916504');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (26, 19, 191, N'ASUS Tuf FX610JH-TU014W/Intel Core i5-14450HX İşlemci/16 GB RAM/512 GB SSD/RTX 5050/16"/W11 Gaming Laptop', 80999.00, 1, '2026-12-14T21:50:06.4840269');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (102, 79, 191, N'ASUS Tuf FX610JH-TU014W/Intel Core i5-14450HX İşlemci/16 GB RAM/512 GB SSD/RTX 5050/16"/W11 Gaming Laptop', 80999.00, 1, '2026-12-14T21:50:06.4867218');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (294, 204, 191, N'ASUS Tuf FX610JH-TU014W/Intel Core i5-14450HX İşlemci/16 GB RAM/512 GB SSD/RTX 5050/16"/W11 Gaming Laptop', 80999.00, 1, '2026-12-14T21:50:06.4925502');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (229, 163, 192, N'ASUS Tuf F16 FX607VJB-RL107W/Intel Core 5 210H/8 GB RAM/512 GB SSD/RTX 3050/16"/W11 Gaming Laptop', 64999.00, 1, '2026-12-14T21:50:06.4906508');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (244, 170, 194, N'APPLE iPhone 17 256 GB Akıllı Telefon Siyah MG6J4TU/A', 87299.00, 1, '2026-12-14T21:50:06.4910358');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (104, 80, 194, N'APPLE iPhone 17 256 GB Akıllı Telefon Siyah MG6J4TU/A', 87299.00, 1, '2026-12-14T21:50:06.4867641');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (82, 62, 194, N'APPLE iPhone 17 256 GB Akıllı Telefon Siyah MG6J4TU/A', 87299.00, 1, '2026-12-14T21:50:06.4859809');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (138, 101, 194, N'APPLE iPhone 17 256 GB Akıllı Telefon Siyah MG6J4TU/A', 87299.00, 1, '2026-12-14T21:50:06.4877818');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (36, 27, 194, N'APPLE iPhone 17 256 GB Akıllı Telefon Siyah MG6J4TU/A', 87299.00, 1, '2026-12-14T21:50:06.4843821');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (58, 42, 194, N'APPLE iPhone 17 256 GB Akıllı Telefon Siyah MG6J4TU/A', 87299.00, 1, '2026-12-14T21:50:06.4851270');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (55, 40, 195, N'APPLE iPhone 17 256 GB Akıllı Telefon Sis Mavisi MG6L4TU/A', 87299.00, 1, '2026-12-14T21:50:06.4850332');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (40, 31, 197, N'APPLE iPhone 17 512 GB Akıllı Telefon Lavanta MG6U4TU/A', 95659.00, 1, '2026-12-14T21:50:06.4845770');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (126, 93, 197, N'APPLE iPhone 17 512 GB Akıllı Telefon Lavanta MG6U4TU/A', 95659.00, 1, '2026-12-14T21:50:06.4874050');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (100, 77, 197, N'APPLE iPhone 17 512 GB Akıllı Telefon Lavanta MG6U4TU/A', 95659.00, 1, '2026-12-14T21:50:06.4866458');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (200, 142, 197, N'APPLE iPhone 17 512 GB Akıllı Telefon Lavanta MG6U4TU/A', 95659.00, 1, '2026-12-14T21:50:06.4897309');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (194, 138, 197, N'APPLE iPhone 17 512 GB Akıllı Telefon Lavanta MG6U4TU/A', 95659.00, 1, '2026-12-14T21:50:06.4894736');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (318, 220, 197, N'APPLE iPhone 17 512 GB Akıllı Telefon Lavanta MG6U4TU/A', 95659.00, 1, '2026-12-14T21:50:06.4934301');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (97, 75, 198, N'APPLE iPhone 17 256 GB Akıllı Telefon Lavanta MG6M4TU/A', 87299.00, 1, '2026-12-14T21:50:06.4865561');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (37, 28, 198, N'APPLE iPhone 17 256 GB Akıllı Telefon Lavanta MG6M4TU/A', 87299.00, 1, '2026-12-14T21:50:06.4844545');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (70, 52, 203, N'APPLE iPhone 17 256 GB Akıllı Telefon Adaçayı MG6N4TU/A', 87299.00, 1, '2026-12-14T21:50:06.4855495');
INSERT INTO [OrderItems] ([Id], [OrderId], [ProductId], [ProductName], [UnitPrice], [Quantity], [CreatedAt]) VALUES (143, 105, 204, N'APPLE iPhone 17 Pro 512 GB Akıllı Telefon Kozmik Turuncu MG8M4TU/A', 112999.00, 1, '2026-12-14T21:50:06.4879367');
SET IDENTITY_INSERT [OrderItems] OFF;
GO
SET IDENTITY_INSERT [Reviews] ON;
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (26, 7, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-20T03:32:06.5017452');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (50, 16, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'Fiyatına göre performansı harika.', '2026-12-06T02:20:06.5020953');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (67, 23, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'Hediye aldım, çok beğenildi.', '2026-10-27T23:00:06.5023093');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (146, 47, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-06T20:25:06.5032435');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (166, 54, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-12-01T14:27:06.5034730');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (208, 65, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-11-05T04:33:06.5039610');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (226, 72, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-12-10T18:48:06.5041757');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (233, 74, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-30T01:10:06.5042558');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (244, 76, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 2, N'Beklediğim performansı alamadım.', '2026-10-19T20:43:06.5043813');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (267, 82, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-27T15:02:06.5046472');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (325, 94, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'Hediye aldım, çok beğenildi.', '2026-10-08T18:27:06.5053085');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (348, 101, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'Hediye aldım, çok beğenildi.', '2026-11-13T06:24:06.5055789');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (363, 105, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-10-04T12:48:06.5057589');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (383, 111, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-10-12T05:28:06.5060058');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (445, 130, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-28T05:39:06.5069321');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (450, 131, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-30T09:34:06.5069879');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (468, 138, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-20T17:40:06.5072238');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (517, 152, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-02T02:49:06.5080473');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (547, 160, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-11T16:33:06.5083860');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (555, 164, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-10-05T23:12:06.5084854');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (563, 167, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-09-23T21:44:06.5085957');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (574, 169, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-10-09T01:12:06.5087314');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (578, 170, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-14T04:47:06.5087775');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (652, 194, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-11-02T02:10:06.5096232');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (658, 195, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-23T16:30:06.5096880');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (697, 203, N'052935d4-bacb-43c0-9b28-b1958132886f', N'Ece Kurt', 5, N'Hediye aldım, çok beğenildi.', '2026-10-16T15:17:06.5101265');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (696, 203, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-10-15T09:38:06.5101168');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (682, 200, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Fiyatına göre performansı harika.', '2026-12-11T18:53:06.5099583');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (692, 202, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 2, N'Beklediğim performansı alamadım.', '2026-09-25T14:03:06.5100716');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (664, 197, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-30T15:43:06.5097611');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (651, 194, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-16T18:40:06.5096122');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (586, 172, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-12T10:09:06.5088663');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (592, 174, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Fiyatına göre performansı harika.', '2026-09-28T15:02:06.5089331');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (603, 178, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-24T17:49:06.5090678');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (621, 184, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Hediye aldım, çok beğenildi.', '2026-11-29T22:56:06.5092694');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (630, 188, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-19T01:20:06.5093727');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (569, 168, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-13T04:38:06.5086746');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (560, 166, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-10T11:48:06.5085477');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (536, 158, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-13T11:57:06.5082646');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (516, 152, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-03T14:04:06.5080356');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (521, 155, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-03T15:41:06.5080941');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (522, 156, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Fiyatına göre performansı harika.', '2026-10-31T11:29:06.5081083');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (529, 157, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Hediye aldım, çok beğenildi.', '2026-10-16T21:12:06.5081879');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (488, 142, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-23T00:34:06.5074995');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (393, 115, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-30T07:49:06.5061400');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (359, 105, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-12-09T18:14:06.5057136');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (412, 119, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-09-25T23:47:06.5064408');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (423, 121, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-10-22T05:15:06.5065990');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (336, 99, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-21T11:12:06.5054380');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (292, 86, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Fiyatına göre performansı harika.', '2026-09-19T19:03:06.5049292');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (297, 88, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-25T11:50:06.5049888');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (306, 90, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-12-08T18:11:06.5050905');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (318, 92, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-06T04:33:06.5052265');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (280, 84, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-07T02:21:06.5047925');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (198, 64, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Fiyatına göre performansı harika.', '2026-11-28T10:10:06.5038448');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (148, 48, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-08T20:43:06.5032683');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (1, 1, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-19T10:34:06.4948780');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (6, 2, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-25T08:09:06.5013222');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (141, 46, N'0b259c7c-2c77-45e6-aeff-1276bcc02699', N'Ceren Aktaş', 5, N'Fiyatına göre performansı harika.', '2026-12-06T04:24:06.5031887');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (144, 47, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-19T17:30:06.5032221');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (85, 28, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-24T11:15:06.5025215');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (99, 33, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-14T00:15:06.5026924');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (25, 7, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Fiyatına göre performansı harika.', '2026-10-05T14:46:06.5017305');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (152, 50, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-10-26T02:28:06.5033152');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (173, 55, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-22T05:33:06.5035548');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (163, 54, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-20T22:53:06.5034426');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (199, 64, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-27T06:38:06.5038612');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (188, 59, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-07T20:31:06.5037281');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (271, 83, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-10-04T06:13:06.5046923');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (264, 81, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-11-19T20:16:06.5046114');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (258, 80, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-10-09T02:19:06.5045426');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (216, 68, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-23T07:21:06.5040559');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (312, 91, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Fiyatına göre performansı harika.', '2026-12-11T06:30:06.5051594');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (307, 90, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-18T06:22:06.5051029');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (324, 94, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-12-14T16:02:06.5052985');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (347, 101, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Fiyatına göre performansı harika.', '2026-12-04T18:42:06.5055645');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (416, 120, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-31T05:02:06.5065047');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (400, 116, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-10-26T18:58:06.5062588');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (483, 141, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-22T01:49:06.5074240');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (446, 130, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Fiyatına göre performansı harika.', '2026-10-28T03:23:06.5069443');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (456, 133, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-21T13:17:06.5070583');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (501, 148, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-11-28T17:06:06.5077603');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (591, 174, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-12-08T00:32:06.5089234');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (583, 171, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-28T13:55:06.5088342');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (567, 167, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-12-01T17:11:06.5086519');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (638, 189, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-20T10:37:06.5094627');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (690, 202, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Hediye aldım, çok beğenildi.', '2026-10-21T13:05:06.5100524');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (674, 198, N'1825cd03-d846-41ca-b284-2f204e8af544', N'Kerem Polat', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-21T10:02:06.5098710');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (643, 190, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-13T19:45:06.5095183');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (665, 197, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-28T01:47:06.5097726');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (580, 171, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-25T12:42:06.5088020');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (600, 177, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Fiyatına göre performansı harika.', '2026-12-12T16:33:06.5090321');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (512, 150, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Hediye aldım, çok beğenildi.', '2026-09-23T16:28:06.5079637');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (546, 160, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-03T01:30:06.5083762');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (564, 167, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-09T03:55:06.5086106');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (458, 133, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-02T01:35:06.5070819');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (447, 130, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-09-26T13:28:06.5069550');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (428, 123, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Hediye aldım, çok beğenildi.', '2026-11-09T11:33:06.5066996');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (442, 127, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-14T08:08:06.5068878');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (484, 141, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-10T08:07:06.5074340');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (477, 139, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-26T21:45:06.5073523');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (407, 118, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-04T08:36:06.5063763');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (417, 120, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-03T07:52:06.5065149');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (344, 101, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Fiyatına göre performansı harika.', '2026-10-07T09:51:06.5055342');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (327, 94, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-05T02:28:06.5053277');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (313, 91, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-25T21:39:06.5051699');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (294, 87, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-10T03:59:06.5049534');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (287, 86, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-09-26T20:40:06.5048762');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (245, 77, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-22T13:08:06.5043959');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (250, 78, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Fiyatına göre performansı harika.', '2026-12-05T02:50:06.5044532');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (270, 83, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-30T21:33:06.5046793');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (284, 85, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-03T18:11:06.5048398');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (191, 59, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-16T11:51:06.5037577');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (196, 62, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-11-30T01:14:06.5038187');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (203, 64, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-27T23:17:06.5039044');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (64, 21, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 2, N'Beklediğim performansı alamadım.', '2026-10-11T15:02:06.5022689');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (120, 42, N'2ebb4dd5-523b-48bb-9ec7-ae4e588cbe44', N'Emre Arslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-12T15:29:06.5029472');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (111, 37, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-09T11:46:06.5028369');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (118, 42, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-29T19:39:06.5029207');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (130, 44, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'Hediye aldım, çok beğenildi.', '2026-10-11T10:11:06.5030624');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (84, 28, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-09-23T22:40:06.5025106');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (47, 14, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-10T07:40:06.5020607');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (41, 13, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-06T13:21:06.5019927');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (30, 10, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-09-18T20:15:06.5018380');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (190, 59, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'Hediye aldım, çok beğenildi.', '2026-12-14T13:49:06.5037479');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (162, 54, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-09-26T14:41:06.5034310');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (263, 81, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-04T13:01:06.5046003');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (230, 73, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'Fiyatına göre performansı harika.', '2026-12-03T19:07:06.5042202');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (299, 89, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'Fiyatına göre performansı harika.', '2026-11-22T13:48:06.5050134');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (321, 93, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-12-08T08:47:06.5052614');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (382, 111, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-07T13:05:06.5059774');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (396, 115, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-17T18:42:06.5061806');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (463, 136, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-13T21:22:06.5071439');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (490, 142, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-06T12:09:06.5075344');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (439, 126, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'Fiyatına göre performansı harika.', '2026-11-07T01:09:06.5068516');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (449, 130, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-19T23:41:06.5069754');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (460, 134, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-19T10:24:06.5071040');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (539, 159, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'Fiyatına göre performansı harika.', '2026-10-11T13:07:06.5082998');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (505, 148, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-27T04:47:06.5078276');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (531, 157, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-05T13:36:06.5082077');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (655, 194, N'3705e9e5-fe66-4e7a-af0b-6f4cbf242666', N'Selin Aslan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-22T01:57:06.5096558');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (676, 200, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-09T23:46:06.5098950');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (698, 203, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-12T22:37:06.5101362');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (596, 175, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-09-25T21:44:06.5089833');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (625, 184, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Fiyatına göre performansı harika.', '2026-10-01T23:28:06.5093136');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (617, 183, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-11T23:11:06.5092267');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (534, 158, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Hediye aldım, çok beğenildi.', '2026-11-07T16:33:06.5082444');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (473, 138, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-02T01:53:06.5072946');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (384, 112, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-09-29T02:50:06.5060237');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (378, 109, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Hediye aldım, çok beğenildi.', '2026-11-05T06:05:06.5059303');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (319, 92, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-08T15:46:06.5052379');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (310, 90, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-09-29T00:37:06.5051336');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (334, 97, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-11-19T00:47:06.5054133');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (341, 100, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-01T18:56:06.5054965');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (355, 103, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-25T12:58:06.5056606');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (239, 75, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Fiyatına göre performansı harika.', '2026-11-17T21:10:06.5043226');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (221, 71, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Hediye aldım, çok beğenildi.', '2026-10-09T08:03:06.5041182');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (255, 79, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-23T23:23:06.5045083');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (275, 83, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-13T18:39:06.5047320');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (277, 84, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Fiyatına göre performansı harika.', '2026-11-04T21:19:06.5047614');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (156, 52, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Fiyatına göre performansı harika.', '2026-11-21T21:47:06.5033623');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (182, 58, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-11T11:04:06.5036600');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (8, 2, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Fiyatına göre performansı harika.', '2026-11-10T11:02:06.5013668');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (46, 14, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Fiyatına göre performansı harika.', '2026-11-11T07:26:06.5020506');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (62, 19, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Hediye aldım, çok beğenildi.', '2026-12-13T00:23:06.5022434');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (91, 29, N'3fe24a40-97e1-42ea-844f-b3c9d674b5a1', N'Can Çetin', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-10T15:33:06.5025927');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (106, 36, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Hediye aldım, çok beğenildi.', '2026-10-19T06:32:06.5027793');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (137, 45, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-29T13:14:06.5031430');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (122, 42, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-12T21:50:06.5029691');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (59, 19, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-09-27T18:04:06.5022090');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (44, 14, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-18T06:29:06.5020299');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (42, 13, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-06T08:45:06.5020029');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (17, 4, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Fiyatına göre performansı harika.', '2026-10-06T00:01:06.5015318');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (200, 64, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-24T03:45:06.5038719');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (207, 65, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-11T08:40:06.5039510');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (151, 50, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-02T19:03:06.5033049');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (165, 54, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Fiyatına göre performansı harika.', '2026-11-06T15:24:06.5034632');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (225, 72, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Fiyatına göre performansı harika.', '2026-10-14T16:55:06.5041634');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (352, 102, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-12T07:33:06.5056250');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (335, 97, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-11T21:35:06.5054247');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (311, 91, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-23T00:22:06.5051468');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (304, 90, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-02T13:57:06.5050690');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (320, 93, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Hediye aldım, çok beğenildi.', '2026-11-12T09:02:06.5052505');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (418, 120, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-31T22:59:06.5065329');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (459, 133, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-01T14:42:06.5070918');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (509, 150, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-13T11:10:06.5079124');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (550, 161, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 5, N'Fiyatına göre performansı harika.', '2026-12-12T18:33:06.5084216');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (570, 168, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 2, N'Beklediğim performansı alamadım.', '2026-11-03T06:39:06.5086855');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (559, 165, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-07T17:15:06.5085343');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (612, 181, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-15T05:14:06.5091652');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (568, 167, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-11-02T15:35:06.5086621');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (680, 200, N'447b32db-a6ee-494b-b899-3b854ce367f7', N'Mehmet Kaya', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-24T21:28:06.5099385');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (695, 203, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-14T03:32:06.5101069');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (656, 194, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-12-08T11:48:06.5096655');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (662, 196, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-24T18:01:06.5097363');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (637, 189, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-08T07:10:06.5094502');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (589, 174, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-09-27T15:27:06.5089034');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (616, 183, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-24T16:45:06.5092135');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (629, 188, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-09-29T22:54:06.5093616');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (571, 169, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-09-27T07:02:06.5086982');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (511, 150, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-10T11:34:06.5079523');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (498, 147, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-25T06:48:06.5077163');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (523, 156, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-30T11:24:06.5081196');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (520, 152, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-09-19T22:32:06.5080794');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (461, 135, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-25T16:43:06.5071197');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (493, 143, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-07T17:53:06.5075732');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (455, 132, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-06T19:30:06.5070454');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (420, 121, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 5, N'Hediye aldım, çok beğenildi.', '2026-10-22T12:06:06.5065579');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (316, 91, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-12T02:18:06.5051996');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (338, 99, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 2, N'Beklediğim performansı alamadım.', '2026-10-09T23:09:06.5054639');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (236, 74, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-16T17:21:06.5042897');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (259, 81, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-25T01:24:06.5045557');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (179, 57, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-03T13:31:06.5036258');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (211, 66, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-09-17T21:19:06.5039949');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (33, 11, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-21T21:44:06.5018916');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (35, 12, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-22T09:32:06.5019183');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (70, 23, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-14T12:39:06.5023427');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (140, 46, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-08T15:08:06.5031757');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (103, 35, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-10-24T03:09:06.5027433');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (76, 26, N'44f7d682-570a-4749-9390-3d3d0723e8b8', N'Barış Uçar', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-06T15:11:06.5024148');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (78, 26, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-04T21:25:06.5024359');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (96, 33, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-11-13T13:53:06.5026614');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (125, 43, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-27T14:20:06.5030046');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (116, 40, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-09T01:05:06.5028962');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (75, 25, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'Hediye aldım, çok beğenildi.', '2026-11-26T14:26:06.5024013');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (29, 8, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-04T02:51:06.5017823');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (181, 57, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-24T05:18:06.5036455');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (279, 84, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 2, N'Beklediğim performansı alamadım.', '2026-11-16T07:09:06.5047824');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (241, 76, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-18T08:39:06.5043497');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (300, 89, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'Fiyatına göre performansı harika.', '2026-12-10T19:18:06.5050238');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (409, 118, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-21T23:16:06.5063986');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (388, 114, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-04T05:48:06.5060713');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (485, 142, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-09-16T20:10:06.5074635');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (479, 140, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-08T01:50:06.5073747');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (469, 138, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-08T08:18:06.5072349');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (457, 133, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-11T17:01:06.5070717');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (451, 132, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-16T19:40:06.5070037');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (518, 152, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-19T09:22:06.5080578');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (535, 158, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-05T21:07:06.5082547');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (507, 149, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-28T02:00:06.5078711');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (557, 164, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-13T03:01:06.5085107');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (540, 159, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-10T07:34:06.5083106');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (685, 201, N'71926c18-a287-4018-929d-7fd380787d79', N'Gizem Acar', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-10-25T05:28:06.5099947');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (641, 190, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Hediye aldım, çok beğenildi.', '2026-11-18T19:32:06.5094951');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (654, 194, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-14T07:35:06.5096460');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (671, 198, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-09-28T02:33:06.5098379');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (635, 188, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-16T06:37:06.5094267');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (599, 177, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-10T07:25:06.5090213');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (515, 152, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-10-07T23:08:06.5080200');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (526, 157, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-09-22T10:44:06.5081566');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (454, 132, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Fiyatına göre performansı harika.', '2026-11-10T06:37:06.5070357');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (432, 125, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Fiyatına göre performansı harika.', '2026-10-13T08:44:06.5067592');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (470, 138, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-09-30T13:00:06.5072462');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (474, 139, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Hediye aldım, çok beğenildi.', '2026-10-07T17:37:06.5073074');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (390, 114, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Fiyatına göre performansı harika.', '2026-11-26T01:54:06.5060943');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (365, 106, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Hediye aldım, çok beğenildi.', '2026-10-01T05:27:06.5057839');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (399, 116, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Fiyatına göre performansı harika.', '2026-11-27T13:09:06.5062481');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (422, 121, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-09T13:51:06.5065789');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (290, 86, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-23T22:35:06.5049064');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (349, 102, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-12-02T06:52:06.5055923');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (333, 96, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-24T14:57:06.5054005');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (329, 95, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-12-13T21:37:06.5053537');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (227, 72, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-12-10T05:50:06.5041861');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (219, 69, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-02T23:20:06.5040909');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (276, 84, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-15T14:08:06.5047488');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (247, 78, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-06T09:05:06.5044203');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (192, 59, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-02T05:12:06.5037675');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (45, 14, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-26T14:52:06.5020405');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (68, 23, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-12-10T20:09:06.5023200');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (65, 22, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Hediye aldım, çok beğenildi.', '2026-11-24T03:08:06.5022852');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (37, 13, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-25T16:23:06.5019458');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (24, 7, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-29T13:46:06.5017171');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (15, 4, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-11-08T20:23:06.5014921');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (4, 1, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-09-17T23:45:06.5011972');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (119, 42, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-11-08T13:36:06.5029323');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (112, 38, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Fiyatına göre performansı harika.', '2026-10-23T03:51:06.5028490');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (113, 40, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-09-30T11:27:06.5028624');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (128, 44, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Fiyatına göre performansı harika.', '2026-11-27T12:02:06.5030409');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (89, 29, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Hediye aldım, çok beğenildi.', '2026-11-12T11:28:06.5025686');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (87, 28, N'7356d66c-4352-41f4-9d84-5defea922a2d', N'Oğuz Koç', 5, N'Fiyatına göre performansı harika.', '2026-12-02T10:39:06.5025416');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (95, 33, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Hediye aldım, çok beğenildi.', '2026-10-17T22:54:06.5026491');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (10, 3, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-08T18:56:06.5014145');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (193, 60, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-15T02:58:06.5037825');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (210, 66, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Fiyatına göre performansı harika.', '2026-11-15T09:27:06.5039839');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (206, 65, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-18T21:04:06.5039405');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (169, 55, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-14T21:26:06.5035130');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (278, 84, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-24T16:21:06.5047723');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (286, 86, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Hediye aldım, çok beğenildi.', '2026-12-08T14:21:06.5048644');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (218, 69, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Hediye aldım, çok beğenildi.', '2026-11-20T23:36:06.5040800');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (305, 90, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-24T09:50:06.5050802');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (414, 119, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Fiyatına göre performansı harika.', '2026-09-28T03:12:06.5064714');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (397, 115, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Fiyatına göre performansı harika.', '2026-10-19T07:48:06.5061905');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (368, 106, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-11-25T00:34:06.5058166');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (475, 139, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-22T12:14:06.5073276');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (464, 136, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-14T15:34:06.5071552');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (465, 137, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 2, N'Beklediğim performansı alamadım.', '2026-11-10T14:23:06.5071843');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (495, 145, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-18T02:55:06.5076237');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (437, 126, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Fiyatına göre performansı harika.', '2026-09-19T17:01:06.5068308');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (453, 132, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-21T15:32:06.5070256');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (448, 130, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-14T21:23:06.5069653');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (499, 147, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-28T17:09:06.5077287');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (503, 148, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-14T06:13:06.5077833');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (552, 162, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-14T11:29:06.5084486');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (545, 160, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-10-15T14:37:06.5083662');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (556, 164, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-22T13:00:06.5084966');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (601, 177, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Fiyatına göre performansı harika.', '2026-10-05T13:37:06.5090421');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (562, 166, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 2, N'Beklediğim performansı alamadım.', '2026-11-07T01:35:06.5085809');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (606, 180, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Hediye aldım, çok beğenildi.', '2026-11-07T17:56:06.5091001');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (619, 183, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-09-18T14:55:06.5092468');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (613, 181, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-08T12:34:06.5091772');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (666, 197, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-13T17:26:06.5097825');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (681, 200, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-12-10T17:40:06.5099485');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (683, 201, N'7e8c158e-d443-4b8d-a257-20bffa0aa009', N'Büşra Kara', 2, N'Beklediğim performansı alamadım.', '2026-09-20T09:03:06.5099708');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (686, 201, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Hediye aldım, çok beğenildi.', '2026-09-26T01:59:06.5100046');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (691, 202, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Hediye aldım, çok beğenildi.', '2026-10-27T15:34:06.5100623');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (659, 195, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-13T12:12:06.5097020');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (640, 189, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-13T00:42:06.5094825');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (608, 180, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-23T18:16:06.5091233');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (626, 184, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-09T20:03:06.5093235');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (597, 175, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-12-01T05:03:06.5089931');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (590, 174, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-30T04:14:06.5089134');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (553, 162, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Hediye aldım, çok beğenildi.', '2026-10-13T14:03:06.5084597');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (452, 132, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Hediye aldım, çok beğenildi.', '2026-11-01T05:45:06.5070151');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (435, 126, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-08T06:47:06.5068043');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (374, 109, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-09T11:01:06.5058887');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (360, 105, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Fiyatına göre performansı harika.', '2026-10-07T18:28:06.5057250');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (291, 86, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-01T16:56:06.5049165');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (328, 95, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-26T22:34:06.5053420');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (223, 72, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Fiyatına göre performansı harika.', '2026-10-17T20:32:06.5041424');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (256, 80, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-28T23:35:06.5045213');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (175, 56, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-11T11:38:06.5035768');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (2, 1, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Fiyatına göre performansı harika.', '2026-11-28T21:11:06.5011315');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (57, 18, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-19T13:30:06.5021823');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (114, 40, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-01T14:26:06.5028737');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (127, 43, N'7f3d175e-a629-49c5-964f-af1ff61f1ba9', N'Merve Doğan', 5, N'Fiyatına göre performansı harika.', '2026-12-08T14:13:06.5030278');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (110, 37, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-23T23:19:06.5028244');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (129, 44, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Hediye aldım, çok beğenildi.', '2026-10-25T13:28:06.5030521');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (93, 32, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-05T00:28:06.5026212');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (97, 33, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-02T09:55:06.5026719');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (80, 27, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-11-12T08:43:06.5024622');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (43, 14, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Hediye aldım, çok beğenildi.', '2026-11-06T02:22:06.5020162');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (55, 18, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-10-06T12:01:06.5021612');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (34, 12, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-08T19:52:06.5019063');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (170, 55, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-10T05:00:06.5035229');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (160, 52, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Hediye aldım, çok beğenildi.', '2026-10-12T14:11:06.5034031');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (285, 85, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-26T20:30:06.5048497');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (281, 84, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-10-12T21:44:06.5048052');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (217, 68, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-03T01:26:06.5040669');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (331, 96, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-10-16T13:23:06.5053778');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (337, 99, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-13T19:17:06.5054490');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (351, 102, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-10-31T05:30:06.5056151');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (296, 88, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 2, N'Beklediğim performansı alamadım.', '2026-10-02T15:17:06.5049756');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (309, 90, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Fiyatına göre performansı harika.', '2026-11-13T08:52:06.5051238');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (358, 104, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-11-20T05:15:06.5056998');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (427, 123, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-23T12:38:06.5066818');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (430, 124, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Fiyatına göre performansı harika.', '2026-10-31T09:25:06.5067254');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (441, 126, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Fiyatına göre performansı harika.', '2026-11-27T07:03:06.5068725');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (487, 142, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Fiyatına göre performansı harika.', '2026-12-10T00:21:06.5074889');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (513, 151, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-13T16:45:06.5079944');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (623, 184, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Fiyatına göre performansı harika.', '2026-11-23T10:28:06.5092933');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (614, 182, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-29T19:14:06.5091897');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (618, 183, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-12-04T17:17:06.5092370');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (649, 192, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-27T07:11:06.5095877');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (688, 202, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-26T13:00:06.5100276');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (694, 203, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', N'Ahmet Çelik', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-08T08:24:06.5100947');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (653, 194, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Fiyatına göre performansı harika.', '2026-11-27T15:33:06.5096354');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (636, 189, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-11-20T01:37:06.5094395');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (587, 172, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Hediye aldım, çok beğenildi.', '2026-12-13T20:19:06.5088772');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (598, 176, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-09-18T09:29:06.5090079');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (595, 175, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Fiyatına göre performansı harika.', '2026-11-26T15:22:06.5089734');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (579, 171, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-02T21:41:06.5087910');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (500, 148, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-23T20:28:06.5077443');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (486, 142, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Hediye aldım, çok beğenildi.', '2026-12-14T04:00:06.5074776');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (431, 125, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-29T04:24:06.5067391');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (425, 122, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Hediye aldım, çok beğenildi.', '2026-12-05T17:22:06.5066576');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (354, 102, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Fiyatına göre performansı harika.', '2026-11-09T19:34:06.5056478');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (375, 109, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-23T18:21:06.5059000');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (386, 113, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-27T10:23:06.5060476');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (228, 72, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-03T09:22:06.5041961');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (154, 51, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-10-20T19:04:06.5033378');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (143, 46, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Fiyatına göre performansı harika.', '2026-11-04T16:55:06.5032097');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (201, 64, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Hediye aldım, çok beğenildi.', '2026-09-28T03:09:06.5038840');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (178, 57, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-20T07:59:06.5036155');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (38, 13, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-14T11:22:06.5019577');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (27, 8, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-02T16:41:06.5017598');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (18, 4, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-11-24T03:32:06.5015435');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (54, 18, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Hediye aldım, çok beğenildi.', '2026-10-03T04:14:06.5021483');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (51, 17, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-11T15:37:06.5021096');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (61, 19, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-25T03:58:06.5022331');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (100, 34, N'8b0423ab-dd5e-4a40-8177-c35ebe3ab350', N'İrem Tekin', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-20T00:01:06.5027053');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (108, 37, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-09-28T12:01:06.5028031');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (81, 27, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 5, N'Fiyatına göre performansı harika.', '2026-10-04T13:10:06.5024726');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (72, 24, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-12-06T20:39:06.5023664');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (184, 58, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-19T05:39:06.5036821');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (187, 59, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-23T10:54:06.5037174');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (171, 55, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-02T01:11:06.5035327');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (237, 74, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-12-03T07:00:06.5042996');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (240, 75, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-13T12:35:06.5043365');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (272, 83, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-09-30T10:44:06.5047026');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (389, 114, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-10-19T00:59:06.5060841');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (366, 106, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-12T16:42:06.5057943');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (415, 120, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 2, N'Beklediğim performansı alamadım.', '2026-10-27T23:10:06.5064844');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (289, 86, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-09T14:21:06.5048966');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (346, 101, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-23T23:08:06.5055545');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (436, 126, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-04T10:27:06.5068199');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (497, 147, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-19T23:53:06.5076851');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (494, 144, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-20T00:08:06.5075876');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (537, 158, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 5, N'Fiyatına göre performansı harika.', '2026-11-26T07:30:06.5082768');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (565, 167, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-25T01:29:06.5086299');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (577, 170, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-22T22:53:06.5087672');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (648, 192, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-12T16:59:06.5095771');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (645, 191, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-09-16T16:18:06.5095405');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (639, 189, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-10-04T18:54:06.5094728');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (657, 194, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-11-18T20:24:06.5096753');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (670, 198, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 5, N'Hediye aldım, çok beğenildi.', '2026-10-21T08:08:06.5098268');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (677, 200, N'97ca891f-4ead-4963-98aa-cc00e381bc5e', N'Derya Şimşek', 5, N'Hediye aldım, çok beğenildi.', '2026-12-13T09:47:06.5099059');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (684, 201, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-09-27T00:58:06.5099821');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (687, 202, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-09-24T17:07:06.5100169');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (699, 204, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-12T16:12:06.5101480');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (661, 196, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Hediye aldım, çok beğenildi.', '2026-12-07T10:57:06.5097261');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (631, 188, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-08T14:56:06.5093829');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (533, 158, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Fiyatına göre performansı harika.', '2026-11-26T08:31:06.5082334');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (544, 160, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-21T13:34:06.5083562');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (514, 151, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Hediye aldım, çok beğenildi.', '2026-10-03T16:23:06.5080055');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (491, 143, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-19T05:11:06.5075484');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (489, 142, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-13T14:40:06.5075242');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (471, 138, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-18T04:41:06.5072615');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (343, 101, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-10-26T07:30:06.5055231');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (339, 99, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-30T16:58:06.5054740');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (353, 102, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-12-13T04:59:06.5056372');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (301, 89, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Fiyatına göre performansı harika.', '2026-09-22T06:19:06.5050337');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (317, 91, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-05T03:46:06.5052094');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (377, 109, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Hediye aldım, çok beğenildi.', '2026-10-02T09:20:06.5059203');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (232, 74, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Fiyatına göre performansı harika.', '2026-10-15T23:45:06.5042453');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (251, 78, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-09-19T17:56:06.5044631');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (213, 66, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-09-21T13:41:06.5040177');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (176, 56, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-08T01:46:06.5035879');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (158, 52, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Fiyatına göre performansı harika.', '2026-11-28T12:36:06.5033836');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (186, 59, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-23T06:20:06.5037046');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (202, 64, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-04T03:11:06.5038946');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (60, 19, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-09T05:37:06.5022221');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (48, 14, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-12T14:12:06.5020708');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (28, 8, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-30T11:56:06.5017718');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (82, 27, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-14T22:35:06.5024826');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (101, 34, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-21T10:44:06.5027194');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (132, 44, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-12-12T14:54:06.5030849');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (138, 45, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-12-14T13:13:06.5031530');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (115, 40, N'a441c133-aa34-461d-ae70-28ad9dea1816', N'Ayşe Yılmaz', 5, N'Fiyatına göre performansı harika.', '2026-10-26T10:57:06.5028857');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (123, 43, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-01T07:24:06.5029826');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (133, 44, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Hediye aldım, çok beğenildi.', '2026-12-08T08:44:06.5030950');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (104, 35, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-31T17:09:06.5027542');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (16, 4, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-10-17T18:02:06.5015045');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (53, 17, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-14T01:07:06.5021314');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (66, 22, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Hediye aldım, çok beğenildi.', '2026-09-19T01:40:06.5022962');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (73, 24, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-07T10:33:06.5023768');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (205, 65, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-14T16:54:06.5039286');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (195, 61, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-14T07:11:06.5038060');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (153, 50, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Hediye aldım, çok beğenildi.', '2026-11-16T05:27:06.5033249');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (174, 55, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-25T02:34:06.5035644');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (248, 78, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-26T11:49:06.5044312');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (266, 82, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-04T18:29:06.5046358');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (357, 104, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-21T08:14:06.5056844');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (362, 105, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-28T20:42:06.5057460');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (342, 100, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-08T02:36:06.5055077');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (332, 96, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-01T15:59:06.5053878');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (492, 143, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-02T08:19:06.5075621');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (434, 125, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-10-25T03:36:06.5067911');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (444, 130, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-26T18:45:06.5069217');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (541, 159, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-05T08:15:06.5083204');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (566, 167, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Fiyatına göre performansı harika.', '2026-12-01T17:52:06.5086397');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (634, 188, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-29T23:14:06.5094167');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (622, 184, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-11T19:39:06.5092806');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (609, 180, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-12-14T06:31:06.5091331');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (602, 178, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-11-30T07:26:06.5090562');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (673, 198, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 5, N'Hediye aldım, çok beğenildi.', '2026-11-01T05:14:06.5098576');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (644, 190, N'a74a0a0b-36f8-40b9-9fee-3634b8be4629', N'Burak Kılıç', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-19T10:01:06.5095286');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (689, 202, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-09-19T08:12:06.5100382');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (675, 198, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-09T08:11:06.5098814');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (594, 175, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-27T07:48:06.5089632');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (620, 183, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-23T03:18:06.5092568');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (607, 180, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'Hediye aldım, çok beğenildi.', '2026-10-24T15:32:06.5091131');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (538, 158, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-11T07:57:06.5082870');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (510, 150, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-17T16:44:06.5079225');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (504, 148, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-17T17:36:06.5077937');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (530, 157, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-10T11:05:06.5081976');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (482, 141, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-09T02:50:06.5074138');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (356, 103, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-08T20:47:06.5056720');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (303, 89, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-12-01T13:54:06.5050561');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (295, 87, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-05T21:40:06.5049634');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (391, 114, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'Hediye aldım, çok beğenildi.', '2026-12-05T11:54:06.5061043');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (408, 118, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-27T23:26:06.5063883');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (405, 117, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'Hediye aldım, çok beğenildi.', '2026-10-01T17:37:06.5063455');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (261, 81, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-31T08:16:06.5045802');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (254, 79, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-03T00:52:06.5044964');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (269, 82, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'Fiyatına göre performansı harika.', '2026-10-23T19:03:06.5046671');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (242, 76, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'Hediye aldım, çok beğenildi.', '2026-10-17T19:19:06.5043608');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (161, 52, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'Hediye aldım, çok beğenildi.', '2026-11-19T14:17:06.5034129');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (58, 18, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-08T14:35:06.5021928');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (23, 6, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 5, N'Fiyatına göre performansı harika.', '2026-10-20T05:43:06.5016988');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (86, 28, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-23T16:30:06.5025317');
GO
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (136, 45, N'adc8dd28-910d-4286-b95d-9f6e47511528', N'Örnek Müşteri', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-12-02T15:47:06.5031323');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (79, 27, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-22T10:36:06.5024503');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (94, 32, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-09-20T19:57:06.5026324');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (11, 3, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Fiyatına göre performansı harika.', '2026-10-23T13:11:06.5014438');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (3, 1, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-30T19:38:06.5011818');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (7, 2, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Fiyatına göre performansı harika.', '2026-10-26T07:16:06.5013530');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (56, 18, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-12T08:09:06.5021719');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (167, 54, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Hediye aldım, çok beğenildi.', '2026-09-22T01:33:06.5034882');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (177, 57, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Hediye aldım, çok beğenildi.', '2026-10-27T10:45:06.5036038');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (183, 58, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-27T12:28:06.5036717');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (229, 73, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-27T07:35:06.5042091');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (262, 81, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-16T06:49:06.5045902');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (426, 123, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Hediye aldım, çok beğenildi.', '2026-11-17T10:08:06.5066707');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (387, 113, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-06T01:32:06.5060582');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (379, 109, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-20T19:33:06.5059425');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (380, 111, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-08T10:32:06.5059557');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (288, 86, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-03T01:08:06.5048867');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (345, 101, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-29T13:02:06.5055444');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (315, 91, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-12T02:38:06.5051900');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (443, 130, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-26T06:02:06.5069104');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (438, 126, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-11-25T13:18:06.5068414');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (532, 157, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Hediye aldım, çok beğenildi.', '2026-10-06T12:13:06.5082199');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (543, 160, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-11-22T03:44:06.5083453');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (561, 166, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-11T12:52:06.5085592');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (605, 178, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-24T05:14:06.5090876');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (632, 188, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-10T02:04:06.5093931');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (588, 174, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-12-01T01:44:06.5088923');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (576, 170, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Hediye aldım, çok beğenildi.', '2026-09-30T10:12:06.5087540');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (573, 169, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-01T17:52:06.5087217');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (693, 203, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-12T09:31:06.5100839');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (642, 190, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-01T19:21:06.5095062');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (667, 197, N'b81fb9af-c800-4b35-b60e-30b648224652', N'Yusuf Erdem', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-10-13T13:27:06.5097924');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (575, 169, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-30T23:09:06.5087414');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (582, 171, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-26T08:09:06.5088238');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (627, 184, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Fiyatına göre performansı harika.', '2026-11-05T19:08:06.5093333');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (542, 159, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-21T05:35:06.5083321');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (524, 156, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-07T13:28:06.5081312');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (472, 138, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-25T16:17:06.5072842');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (480, 141, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-29T01:02:06.5073887');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (478, 139, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-10-24T13:22:06.5073627');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (323, 94, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-12-01T11:30:06.5052884');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (298, 89, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-09-29T06:14:06.5050021');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (385, 112, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Fiyatına göre performansı harika.', '2026-12-01T04:17:06.5060354');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (370, 107, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Fiyatına göre performansı harika.', '2026-10-10T03:05:06.5058400');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (403, 117, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-23T18:01:06.5062937');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (410, 118, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Fiyatına göre performansı harika.', '2026-10-07T23:50:06.5064086');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (398, 116, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-13T03:50:06.5062222');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (249, 78, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-12T21:49:06.5044412');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (243, 76, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Hediye aldım, çok beğenildi.', '2026-10-13T04:41:06.5043712');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (234, 74, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-19T04:38:06.5042656');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (155, 51, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-11-01T07:01:06.5033487');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (36, 12, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Hediye aldım, çok beğenildi.', '2026-09-23T18:14:06.5019315');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (63, 21, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-28T02:46:06.5022570');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (69, 23, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-04T10:14:06.5023323');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (9, 3, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Hediye aldım, çok beğenildi.', '2026-10-08T15:00:06.5014017');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (5, 1, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-02T00:20:06.5012102');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (21, 4, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-11-03T04:40:06.5015849');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (105, 35, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-10T05:51:06.5027644');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (92, 30, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-02T04:37:06.5026064');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (134, 44, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-15T14:48:06.5031049');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (135, 45, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-04T07:01:06.5031179');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (124, 43, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-06T03:25:06.5029940');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (117, 40, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', N'Elif Şahin', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-29T19:09:06.5029064');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (139, 45, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-24T19:05:06.5031630');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (88, 29, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-02T22:48:06.5025547');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (77, 26, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-18T13:01:06.5024257');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (13, 3, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-12T13:07:06.5014674');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (149, 50, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-21T18:07:06.5032817');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (185, 58, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 5, N'Hediye aldım, çok beğenildi.', '2026-10-04T18:51:06.5036919');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (212, 66, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-12-08T11:22:06.5040076');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (204, 65, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 5, N'Hediye aldım, çok beğenildi.', '2026-09-28T10:15:06.5039174');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (283, 85, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-22T14:17:06.5048297');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (395, 115, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 2, N'Beklediğim performansı alamadım.', '2026-12-12T19:25:06.5061624');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (402, 116, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-02T18:26:06.5062790');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (411, 119, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 2, N'Kutusu hasarlı geldi, ürün çalışıyor ama üzdü.', '2026-09-23T15:31:06.5064208');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (361, 105, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-11-10T11:42:06.5057355');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (308, 90, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-14T08:03:06.5051137');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (466, 137, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-26T03:14:06.5071979');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (433, 125, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 2, N'Beklediğim performansı alamadım.', '2026-10-19T19:51:06.5067800');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (462, 135, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 2, N'Beklediğim performansı alamadım.', '2026-11-17T03:05:06.5071312');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (593, 175, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-03T09:24:06.5089518');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (668, 197, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-17T02:48:06.5098023');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (672, 198, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 5, N'Hediye aldım, çok beğenildi.', '2026-10-21T16:28:06.5098477');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (663, 196, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-11-24T02:19:06.5097461');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (646, 192, N'cb6ba687-1fb9-4823-99ff-78034c6dca30', N'Serkan Güneş', 5, N'Hediye aldım, çok beğenildi.', '2026-09-18T03:54:06.5095539');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (660, 196, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-25T20:25:06.5097150');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (679, 200, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-24T17:56:06.5099282');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (585, 171, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-08T10:10:06.5088537');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (624, 184, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-12T04:53:06.5093035');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (429, 124, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-29T12:56:06.5067143');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (440, 126, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Fiyatına göre performansı harika.', '2026-10-20T02:38:06.5068621');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (467, 138, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-07T12:44:06.5072121');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (496, 145, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-27T10:51:06.5076495');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (527, 157, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-18T14:03:06.5081683');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (506, 149, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-01T02:32:06.5078506');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (554, 163, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-07T02:11:06.5084723');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (572, 169, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-30T18:37:06.5087116');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (293, 87, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-03T01:51:06.5049424');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (330, 96, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Hediye aldım, çok beğenildi.', '2026-11-22T07:10:06.5053668');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (371, 107, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 2, N'Beklediğim performansı alamadım.', '2026-10-31T17:02:06.5058514');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (367, 106, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-02T04:17:06.5058042');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (406, 118, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Fiyatına göre performansı harika.', '2026-09-16T19:00:06.5063583');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (401, 116, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-10-23T13:58:06.5062691');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (424, 122, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-12-09T20:16:06.5066148');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (268, 82, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Fiyatına göre performansı harika.', '2026-12-06T21:30:06.5046572');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (214, 67, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Fiyatına göre performansı harika.', '2026-11-24T14:01:06.5040296');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (222, 71, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-06T18:19:06.5041298');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (209, 65, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-21T02:15:06.5039710');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (172, 55, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Hediye aldım, çok beğenildi.', '2026-09-23T15:06:06.5035446');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (20, 4, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-09-24T07:42:06.5015657');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (31, 10, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-12-04T20:12:06.5018648');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (90, 29, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-07T03:10:06.5025795');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (98, 33, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Hediye aldım, çok beğenildi.', '2026-11-04T19:38:06.5026822');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (121, 42, N'ccce187b-d4ff-4ffc-8b95-553568ebf2b5', N'Hakan Özkan', 5, N'Hediye aldım, çok beğenildi.', '2026-10-28T14:17:06.5029589');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (126, 43, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-17T06:51:06.5030177');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (145, 47, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-11-18T08:52:06.5032332');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (109, 37, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-11-10T07:36:06.5028141');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (107, 36, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-07T19:44:06.5027907');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (102, 34, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'Fiyatına göre performansı harika.', '2026-09-30T21:01:06.5027303');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (32, 10, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-09-24T07:39:06.5018779');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (39, 13, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-30T23:54:06.5019711');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (12, 3, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-12-10T13:05:06.5014567');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (49, 14, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 2, N'Beklediğim performansı alamadım.', '2026-12-10T17:43:06.5020807');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (157, 52, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-21T18:01:06.5033735');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (197, 62, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-03T14:53:06.5038311');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (224, 72, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-11-25T18:46:06.5041534');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (235, 74, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'Fiyatına göre performansı harika.', '2026-09-16T11:07:06.5042795');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (265, 81, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-04T06:55:06.5046212');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (274, 83, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'Hediye aldım, çok beğenildi.', '2026-12-13T03:08:06.5047222');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (404, 117, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-23T08:53:06.5063352');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (369, 106, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-02T09:45:06.5058270');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (373, 107, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-07T12:31:06.5058715');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (381, 111, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-09-19T12:49:06.5059671');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (340, 99, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-28T04:20:06.5054840');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (548, 160, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-17T19:11:06.5083979');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (508, 150, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-17T20:41:06.5078838');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (584, 171, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-01T23:10:06.5088439');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (604, 178, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', N'Fatma Aydın', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-09-23T02:06:06.5090779');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (581, 171, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-09-23T20:25:06.5088119');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (633, 188, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-12-07T11:27:06.5094065');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (610, 181, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Hediye aldım, çok beğenildi.', '2026-09-24T03:54:06.5091450');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (615, 182, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Fiyatına göre performansı harika.', '2026-12-04T18:29:06.5092004');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (678, 200, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-11-06T05:54:06.5099158');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (650, 192, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-10-19T04:01:06.5095987');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (549, 161, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-18T18:59:06.5084104');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (558, 164, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-17T16:36:06.5085221');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (481, 141, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 4, N'Genel olarak memnunum, ufak eksikleri var.', '2026-11-07T18:39:06.5074030');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (326, 94, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Hediye aldım, çok beğenildi.', '2026-11-24T06:12:06.5053180');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (302, 89, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-11-14T09:16:06.5050460');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (364, 106, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-10T12:00:06.5057725');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (273, 83, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-06T04:09:06.5047124');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (260, 81, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-21T23:10:06.5045694');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (238, 74, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-20T11:32:06.5043093');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (246, 77, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-09-21T23:27:06.5044074');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (252, 78, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-12-06T09:36:06.5044731');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (194, 60, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-27T17:13:06.5037939');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (159, 52, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-27T18:36:06.5033933');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (147, 47, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-10-03T07:08:06.5032561');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (164, 54, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-09-21T21:37:06.5034531');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (168, 55, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-02T21:15:06.5035021');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (71, 24, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Hediye aldım, çok beğenildi.', '2026-12-10T08:52:06.5023551');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (14, 3, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-11-17T08:11:06.5014778');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (40, 13, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-08T21:43:06.5019823');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (22, 5, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-11-08T03:12:06.5016675');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (83, 28, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-11-01T01:32:06.5024954');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (131, 44, N'f4c69a18-7087-4603-b854-e48395ac2e73', N'Mustafa Yıldız', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-04T16:09:06.5030749');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (142, 46, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-10-21T19:09:06.5031996');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (19, 4, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 2, N'Beklediğim performansı alamadım.', '2026-10-05T23:49:06.5015549');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (74, 24, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-23T10:50:06.5023868');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (52, 17, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-11-12T08:47:06.5021211');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (180, 57, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 2, N'Beklediğim performansı alamadım.', '2026-10-27T04:42:06.5036357');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (150, 50, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-09-19T17:19:06.5032925');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (189, 59, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-03T13:21:06.5037380');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (253, 79, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'Hızlı kargo, sağlam paketleme. Çok memnunum.', '2026-10-02T06:00:06.5044854');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (231, 73, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-28T01:07:06.5042318');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (220, 70, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-11-28T02:21:06.5041028');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (215, 68, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'Fiyatına göre performansı harika.', '2026-10-20T22:37:06.5040427');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (257, 80, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 2, N'Beklediğim performansı alamadım.', '2026-10-22T06:20:06.5045322');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (282, 85, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-11-25T12:01:06.5048184');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (372, 107, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-12-08T08:11:06.5058617');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (376, 109, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-10-19T19:53:06.5059103');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (392, 114, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-10-07T09:04:06.5061140');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (394, 115, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'İki haftadır kullanıyorum, hiçbir sorun yaşamadım.', '2026-12-05T02:25:06.5061520');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (421, 121, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-12-05T13:22:06.5065689');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (413, 119, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'Fiyatına göre performansı harika.', '2026-12-03T06:26:06.5064591');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (419, 120, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 3, N'İşimi görüyor ama daha iyisi olabilirdi.', '2026-12-11T10:25:06.5065454');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (314, 91, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 3, N'İdare eder, beklentim biraz daha yüksekti.', '2026-10-16T03:49:06.5051800');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (322, 94, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-09-30T00:03:06.5052769');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (350, 102, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'Beklediğimden de iyi çıktı, gönül rahatlığıyla alabilirsiniz.', '2026-12-06T01:10:06.5056047');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (476, 139, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'Fiyatına göre performansı harika.', '2026-11-16T18:46:06.5073418');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (551, 162, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'Hediye aldım, çok beğenildi.', '2026-10-09T03:09:06.5084341');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (502, 148, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 2, N'Beklediğim performansı alamadım.', '2026-11-07T01:19:06.5077721');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (528, 157, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 4, N'Kullanımı kolay, malzeme kalitesi iyi.', '2026-11-24T10:07:06.5081782');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (525, 156, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-12-05T08:15:06.5081413');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (519, 152, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-19T06:00:06.5080688');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (647, 192, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 3, N'Ortalama bir ürün, indirimdeyken alınır.', '2026-10-03T08:45:06.5095647');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (669, 197, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 4, N'Kalitesi güzel, kargo biraz geç geldi.', '2026-10-18T06:02:06.5098136');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (611, 181, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 5, N'Fiyatına göre performansı harika.', '2026-11-23T01:50:06.5091554');
INSERT INTO [Reviews] ([Id], [ProductId], [UserId], [UserName], [Rating], [Comment], [CreatedAt]) VALUES (628, 186, N'fe855023-b0ca-442f-9015-0f68422cd3ea', N'Zeynep Demir', 4, N'Fiyat performans ürünü, tavsiye ederim.', '2026-12-07T07:47:06.5093469');
SET IDENTITY_INSERT [Reviews] OFF;
GO
SET IDENTITY_INSERT [Favorites] ON;
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (1, N'adc8dd28-910d-4286-b95d-9f6e47511528', 71, '2026-12-14T21:50:06.5105864');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (2, N'adc8dd28-910d-4286-b95d-9f6e47511528', 138, '2026-12-14T21:50:06.5148238');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (3, N'adc8dd28-910d-4286-b95d-9f6e47511528', 37, '2026-12-14T21:50:06.5148495');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (4, N'adc8dd28-910d-4286-b95d-9f6e47511528', 53, '2026-12-14T21:50:06.5148655');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (5, N'adc8dd28-910d-4286-b95d-9f6e47511528', 149, '2026-12-14T21:50:06.5148776');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (6, N'adc8dd28-910d-4286-b95d-9f6e47511528', 77, '2026-12-14T21:50:06.5148877');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (7, N'adc8dd28-910d-4286-b95d-9f6e47511528', 16, '2026-12-14T21:50:06.5148974');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (8, N'adc8dd28-910d-4286-b95d-9f6e47511528', 136, '2026-12-14T21:50:06.5149069');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (9, N'a441c133-aa34-461d-ae70-28ad9dea1816', 191, '2026-12-14T21:50:06.5149563');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (10, N'a441c133-aa34-461d-ae70-28ad9dea1816', 54, '2026-12-14T21:50:06.5149740');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (11, N'a441c133-aa34-461d-ae70-28ad9dea1816', 39, '2026-12-14T21:50:06.5149851');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (12, N'447b32db-a6ee-494b-b899-3b854ce367f7', 67, '2026-12-14T21:50:06.5150092');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (13, N'447b32db-a6ee-494b-b899-3b854ce367f7', 74, '2026-12-14T21:50:06.5150226');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (14, N'447b32db-a6ee-494b-b899-3b854ce367f7', 160, '2026-12-14T21:50:06.5150328');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (15, N'fe855023-b0ca-442f-9015-0f68422cd3ea', 44, '2026-12-14T21:50:06.5150561');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (16, N'fe855023-b0ca-442f-9015-0f68422cd3ea', 104, '2026-12-14T21:50:06.5150690');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (17, N'fe855023-b0ca-442f-9015-0f68422cd3ea', 62, '2026-12-14T21:50:06.5150792');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (18, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', 95, '2026-12-14T21:50:06.5151012');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (19, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', 125, '2026-12-14T21:50:06.5151128');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (20, N'86b56b11-37eb-48ba-8ebd-932619b6bc7f', 147, '2026-12-14T21:50:06.5151225');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (21, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', 123, '2026-12-14T21:50:06.5151412');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (22, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', 173, '2026-12-14T21:50:06.5151523');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (23, N'c7b3cfd1-2910-46e9-8285-a8b48e47e072', 196, '2026-12-14T21:50:06.5151620');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (24, N'f4c69a18-7087-4603-b854-e48395ac2e73', 79, '2026-12-14T21:50:06.5151799');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (25, N'f4c69a18-7087-4603-b854-e48395ac2e73', 170, '2026-12-14T21:50:06.5151904');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (26, N'f4c69a18-7087-4603-b854-e48395ac2e73', 34, '2026-12-14T21:50:06.5151998');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (27, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', 95, '2026-12-14T21:50:06.5152182');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (28, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', 59, '2026-12-14T21:50:06.5152295');
INSERT INTO [Favorites] ([Id], [UserId], [ProductId], [CreatedAt]) VALUES (29, N'd25e7fcd-56b2-47f6-8c59-2aa7b18cc32f', 15, '2026-12-14T21:50:06.5152392');
SET IDENTITY_INSERT [Favorites] OFF;
GO
UPDATE p SET RatingCount = x.n, RatingAverage = x.a FROM Products p CROSS APPLY (SELECT COUNT(*) n, ISNULL(ROUND(AVG(CAST(Rating AS float)),1),0) a FROM Reviews r WHERE r.ProductId = p.Id) x WHERE p.Id IN (124);
GO
SET NOEXEC OFF;
GO
