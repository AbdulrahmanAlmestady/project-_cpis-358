# Artizan – CPIS358 Group 13 – Assignment 3 (ASP.NET)

Online store for home-based families, built with ASP.NET Web Forms (C#) and SQL Server.

**Team:** Omar Samkari (2437160), Abdulrahman Almestady (2440760) – Section IS1

## How to run

1. Open Visual Studio, then **File > Open > Web Site...** and choose the `Artizan` folder.
2. Press **Ctrl + F5**.
3. The first run creates the `ArtizanDB` database on `(LocalDB)\MSSQLLocalDB` (it comes with Visual Studio).
   If LocalDB is not installed, the site also tries `.\SQLEXPRESS`. You can also run `Database/ArtizanDB.sql` yourself.

Demo seller account: `seller@artizan.com` / `Artizan123`

## Pages

| Page | What it does |
|---|---|
| `Site.master` | Master page: header, image map logo, menus, breadcrumb, theme button, footer |
| `Default.aspx` | Home: idea, new products, reviews form (INSERT + RETRIEVE) |
| `Products.aspx` | Shop: SEARCH / filter / sort products, add to cart (Session) |
| `Cart.aspx` | Cart in the Session, place order (INSERT order + UPDATE stock in a transaction) |
| `Login.aspx` | Login (Session) + "Remember me" (Cookie) |
| `Signup.aspx` | Create account (form validation + INSERT) |
| `Account.aspx` | Profile UPDATE, my orders, shows the Session and the Cookies |
| `ManageProducts.aspx` | Seller dashboard: INSERT, UPDATE, DELETE, SEARCH products, photo upload |
| `Logout.aspx` | Ends the Session |

## Where are the ASP.NET requirements

- **Forms:** every form uses ASP.NET validators (Required, RegularExpression, Compare, Range, Custom) and is checked again on the server with `Page.IsValid`.
- **CRUD:** `App_Code/Db.cs` (all queries use `SqlParameter`).
- **Cookies:** `LastVisit` and `Theme` (`Site.master.cs`), `RememberEmail` (`Login.aspx.cs`), delete cookies (`Account.aspx.cs`).
- **Sessions:** login data (`App_Code/Auth.cs`), shopping cart (`App_Code/Cart.cs`), page views counter, protected pages, `Session.Abandon()` in `Logout.aspx`, online users in `Global.asax`.
