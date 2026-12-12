/* =========================================================
   Artizan - CPIS358 Group 13 - Assignment 3
   SQL Server database script
   (the site also creates all of this by itself on the first run - see App_Code/Db.cs)
   ========================================================= */

IF DB_ID('ArtizanDB') IS NULL
    CREATE DATABASE ArtizanDB;
GO

USE ArtizanDB;
GO

-- users: customers and sellers (home-based families)
CREATE TABLE Users (
    UserId       INT IDENTITY(1,1) PRIMARY KEY,
    FullName     NVARCHAR(50)  NOT NULL,
    Email        NVARCHAR(100) NOT NULL UNIQUE,
    Phone        NVARCHAR(10)  NOT NULL,
    Region       NVARCHAR(30)  NOT NULL,
    PasswordHash NVARCHAR(64)  NOT NULL,   -- SHA-256, never the real password
    Role         NVARCHAR(10)  NOT NULL,   -- 'Customer' or 'Seller'
    CreatedAt    DATETIME      NOT NULL DEFAULT GETDATE()
);

-- products that the sellers add
CREATE TABLE Products (
    ProductId    INT IDENTITY(1,1) PRIMARY KEY,
    SellerId     INT           NOT NULL REFERENCES Users(UserId),
    Name         NVARCHAR(80)  NOT NULL,
    Category     NVARCHAR(40)  NOT NULL,
    Price        DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    Stock        INT           NOT NULL CHECK (Stock >= 0),
    ImageUrl     NVARCHAR(200) NOT NULL,
    Description  NVARCHAR(300) NULL,
    CreatedAt    DATETIME      NOT NULL DEFAULT GETDATE()
);

-- reviews written on the home page
CREATE TABLE Reviews (
    ReviewId     INT IDENTITY(1,1) PRIMARY KEY,
    Name         NVARCHAR(50)  NOT NULL,
    Comment      NVARCHAR(300) NOT NULL,
    Rating       INT           NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    CreatedAt    DATETIME      NOT NULL DEFAULT GETDATE()
);

-- orders made from the cart
CREATE TABLE Orders (
    OrderId      INT IDENTITY(1,1) PRIMARY KEY,
    UserId       INT           NOT NULL REFERENCES Users(UserId),
    OrderDate    DATETIME      NOT NULL DEFAULT GETDATE(),
    Total        DECIMAL(10,2) NOT NULL
);

CREATE TABLE OrderItems (
    OrderItemId  INT IDENTITY(1,1) PRIMARY KEY,
    OrderId      INT           NOT NULL REFERENCES Orders(OrderId),
    ProductId    INT           NOT NULL REFERENCES Products(ProductId),
    Quantity     INT           NOT NULL,
    UnitPrice    DECIMAL(10,2) NOT NULL
);
GO

-- demo seller (password: Artizan123)
INSERT INTO Users (FullName, Email, Phone, Region, PasswordHash, Role)
VALUES (N'Umm Ahmad Crafts', N'seller@artizan.com', N'0500000000', N'Makkah',
        N'a30e7ae4fa75843ed7b919977b9ca9abc6756e4bab6802713b2d0d2d5ba4ace6', N'Seller');

DECLARE @s INT = SCOPE_IDENTITY();

INSERT INTO Products (SellerId, Name, Category, Price, Stock, ImageUrl, Description) VALUES
(@s, N'Handmade Clay Cup',     N'Pottery',     45.00, 12, N'images/pottery.jpg',  N'A clay cup made on the wheel and painted by hand.'),
(@s, N'Pottery Gift Set',      N'Pottery',    160.00,  5, N'images/products.jpg', N'Three small pots in a gift box.'),
(@s, N'Palm Leaf Basket',      N'Home Decor',  70.00,  8, N'images/workshop.jpg', N'A basket woven from palm leaves.'),
(@s, N'Embroidered Cushion',   N'Textiles',    95.00, 10, N'images/products.jpg', N'Cotton cushion cover with Sadu embroidery.'),
(@s, N'Clay Incense Burner',   N'Pottery',     55.00, 15, N'images/pottery.jpg',  N'Traditional burner made from local clay.'),
(@s, N'Wooden Serving Tray',   N'Home Decor', 120.00,  4, N'images/workshop.jpg', N'Carved wooden tray for coffee and dates.');

INSERT INTO Reviews (Name, Comment, Rating) VALUES
(N'Sara',   N'The clay cup arrived quickly and it is beautiful!', 5),
(N'Faisal', N'Great idea to support home-based families.', 4);
GO
