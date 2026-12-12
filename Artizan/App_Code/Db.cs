using System;
using System.Collections.Generic;
using System.Configuration;
using Microsoft.Win32;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Text;

/// <summary>
/// All the database work of Artizan is here.
/// Every query uses SqlParameter so the site is safe from SQL injection.
/// </summary>
public static class Db
{
    public const string DatabaseName = "ArtizanDB";

    // the connection string that worked (found in Application_Start)
    private static string connectionString;

    // the error message if no SQL Server was found
    public static string StartupError;

    private static bool tried;

    public static string ConnectionString
    {
        get
        {
            // try to connect only one time (Global.asax calls EnsureDatabase on start)
            if (connectionString == null && !tried)
                EnsureDatabase();
            return connectionString;
        }
    }

    public static bool IsReady
    {
        get { return ConnectionString != null; }
    }

    // ------------------------------------------------------------
    // 1) find a SQL Server, create the database and the tables
    // ------------------------------------------------------------
    public static void EnsureDatabase()
    {
        tried = true;

        // first the one in Web.config, then LocalDB, then every SQL Server installed on this computer
        string fromConfig = ConfigurationManager.ConnectionStrings["ArtizanDB"].ConnectionString;
        List<string> servers = new List<string> { null, @"(LocalDB)\MSSQLLocalDB" };
        servers.AddRange(InstalledServers());
        servers.Add("localhost");

        foreach (string server in servers)
        {
            SqlConnectionStringBuilder builder = new SqlConnectionStringBuilder(fromConfig);
            if (server != null)
                builder.DataSource = server;

            try
            {
                // connect to "master" to create our database if it is not there
                SqlConnectionStringBuilder master = new SqlConnectionStringBuilder(builder.ConnectionString);
                master.InitialCatalog = "master";
                using (SqlConnection con = new SqlConnection(master.ConnectionString))
                {
                    con.Open();
                    SqlCommand cmd = new SqlCommand(
                        "IF DB_ID('" + DatabaseName + "') IS NULL CREATE DATABASE [" + DatabaseName + "]", con);
                    cmd.ExecuteNonQuery();
                }

                builder.InitialCatalog = DatabaseName;
                CreateTables(builder.ConnectionString);
                connectionString = builder.ConnectionString;
                StartupError = null;
                return;
            }
            catch (Exception ex)
            {
                StartupError = ex.Message;
            }
        }
    }

    // reads the names of the SQL Server instances from the Windows registry
    // (for example SQLEXPRESS -> ".\SQLEXPRESS", MSSQLSERVER -> ".")
    private static List<string> InstalledServers()
    {
        List<string> list = new List<string>();
        try
        {
            using (RegistryKey baseKey = RegistryKey.OpenBaseKey(RegistryHive.LocalMachine, RegistryView.Registry64))
            using (RegistryKey key = baseKey.OpenSubKey(@"SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL"))
            {
                if (key != null)
                {
                    foreach (string name in key.GetValueNames())
                        list.Add(name == "MSSQLSERVER" ? "." : @".\" + name);
                }
            }
        }
        catch (Exception)
        {
            // no permission to read the registry - use the other servers
        }
        return list;
    }

    private static void CreateTables(string cs)
    {
        string sql = @"
IF OBJECT_ID('Users') IS NULL
CREATE TABLE Users (
    UserId       INT IDENTITY(1,1) PRIMARY KEY,
    FullName     NVARCHAR(50)  NOT NULL,
    Email        NVARCHAR(100) NOT NULL UNIQUE,
    Phone        NVARCHAR(10)  NOT NULL,
    Region       NVARCHAR(30)  NOT NULL,
    PasswordHash NVARCHAR(64)  NOT NULL,
    Role         NVARCHAR(10)  NOT NULL,  -- Customer or Seller
    CreatedAt    DATETIME      NOT NULL DEFAULT GETDATE()
);

IF OBJECT_ID('Products') IS NULL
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

IF OBJECT_ID('Reviews') IS NULL
CREATE TABLE Reviews (
    ReviewId     INT IDENTITY(1,1) PRIMARY KEY,
    Name         NVARCHAR(50)  NOT NULL,
    Comment      NVARCHAR(300) NOT NULL,
    Rating       INT           NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    CreatedAt    DATETIME      NOT NULL DEFAULT GETDATE()
);

IF OBJECT_ID('Orders') IS NULL
CREATE TABLE Orders (
    OrderId      INT IDENTITY(1,1) PRIMARY KEY,
    UserId       INT           NOT NULL REFERENCES Users(UserId),
    OrderDate    DATETIME      NOT NULL DEFAULT GETDATE(),
    Total        DECIMAL(10,2) NOT NULL
);

IF OBJECT_ID('OrderItems') IS NULL
CREATE TABLE OrderItems (
    OrderItemId  INT IDENTITY(1,1) PRIMARY KEY,
    OrderId      INT           NOT NULL REFERENCES Orders(OrderId),
    ProductId    INT           NOT NULL REFERENCES Products(ProductId),
    Quantity     INT           NOT NULL,
    UnitPrice    DECIMAL(10,2) NOT NULL
);";

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            new SqlCommand(sql, con).ExecuteNonQuery();

            // add a demo seller and some products the first time only
            int count = (int)new SqlCommand("SELECT COUNT(*) FROM Users", con).ExecuteScalar();
            if (count == 0)
            {
                SqlCommand seller = new SqlCommand(
                    @"INSERT INTO Users (FullName, Email, Phone, Region, PasswordHash, Role)
                      VALUES (@n, @e, @p, @r, @h, 'Seller'); SELECT SCOPE_IDENTITY();", con);
                seller.Parameters.AddWithValue("@n", "Umm Ahmad Crafts");
                seller.Parameters.AddWithValue("@e", "seller@artizan.com");
                seller.Parameters.AddWithValue("@p", "0500000000");
                seller.Parameters.AddWithValue("@r", "Makkah");
                seller.Parameters.AddWithValue("@h", HashPassword("Artizan123"));
                int sellerId = Convert.ToInt32(seller.ExecuteScalar());

                string seed = @"
INSERT INTO Products (SellerId, Name, Category, Price, Stock, ImageUrl, Description) VALUES
(@s, N'Handmade Clay Cup',     N'Pottery',     45.00, 12, N'images/pottery.jpg',  N'A clay cup made on the wheel and painted by hand.'),
(@s, N'Pottery Gift Set',      N'Pottery',    160.00,  5, N'images/products.jpg', N'Three small pots in a gift box.'),
(@s, N'Palm Leaf Basket',      N'Home Decor',  70.00,  8, N'images/workshop.jpg', N'A basket woven from palm leaves.'),
(@s, N'Embroidered Cushion',   N'Textiles',    95.00, 10, N'images/products.jpg', N'Cotton cushion cover with Sadu embroidery.'),
(@s, N'Clay Incense Burner',   N'Pottery',     55.00, 15, N'images/pottery.jpg',  N'Traditional burner made from local clay.'),
(@s, N'Wooden Serving Tray',   N'Home Decor', 120.00,  4, N'images/workshop.jpg', N'Carved wooden tray for coffee and dates.');

INSERT INTO Reviews (Name, Comment, Rating) VALUES
(N'Sara',  N'The clay cup arrived quickly and it is beautiful!', 5),
(N'Faisal', N'Great idea to support home-based families.', 4);";
                SqlCommand products = new SqlCommand(seed, con);
                products.Parameters.AddWithValue("@s", sellerId);
                products.ExecuteNonQuery();
            }
        }
    }

    // ------------------------------------------------------------
    // 2) small helpers used by all pages
    // ------------------------------------------------------------
    public static SqlConnection Open()
    {
        SqlConnection con = new SqlConnection(ConnectionString);
        con.Open();
        return con;
    }

    // run SELECT and return the rows in a DataTable
    public static DataTable Query(string sql, params SqlParameter[] parameters)
    {
        using (SqlConnection con = Open())
        using (SqlCommand cmd = new SqlCommand(sql, con))
        {
            cmd.Parameters.AddRange(parameters);
            DataTable table = new DataTable();
            new SqlDataAdapter(cmd).Fill(table);
            return table;
        }
    }

    // run INSERT / UPDATE / DELETE and return how many rows changed
    public static int Execute(string sql, params SqlParameter[] parameters)
    {
        using (SqlConnection con = Open())
        using (SqlCommand cmd = new SqlCommand(sql, con))
        {
            cmd.Parameters.AddRange(parameters);
            return cmd.ExecuteNonQuery();
        }
    }

    // run a query that returns one value
    public static object Scalar(string sql, params SqlParameter[] parameters)
    {
        using (SqlConnection con = Open())
        using (SqlCommand cmd = new SqlCommand(sql, con))
        {
            cmd.Parameters.AddRange(parameters);
            return cmd.ExecuteScalar();
        }
    }

    public static SqlParameter P(string name, object value)
    {
        return new SqlParameter(name, value ?? DBNull.Value);
    }

    // we never save the real password, only its SHA-256 hash
    public static string HashPassword(string password)
    {
        using (SHA256 sha = SHA256.Create())
        {
            byte[] bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(password));
            StringBuilder sb = new StringBuilder();
            foreach (byte b in bytes)
                sb.Append(b.ToString("x2"));
            return sb.ToString();
        }
    }
}
