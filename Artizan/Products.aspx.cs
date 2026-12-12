using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class ProductsPage : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack && Db.IsReady)
        {
            // fill the categories list from the database
            ddlCategory.DataSource = Db.Query("SELECT DISTINCT Category FROM Products ORDER BY Category");
            ddlCategory.DataTextField = "Category";
            ddlCategory.DataValueField = "Category";
            ddlCategory.DataBind();

            // the home page can send a search word in the address: Products.aspx?q=...
            if (Request.QueryString["q"] != null)
                txtSearch.Text = Request.QueryString["q"];

            LoadProducts();
        }
    }

    // SEARCH + RETRIEVE: build the query from what the user chose
    private void LoadProducts()
    {
        string sql = @"SELECT p.ProductId, p.Name, p.Category, p.Price, p.Stock, p.ImageUrl,
                              ISNULL(p.Description, '') AS Description, u.FullName AS SellerName
                       FROM Products p JOIN Users u ON u.UserId = p.SellerId
                       WHERE 1 = 1";
        List<SqlParameter> parameters = new List<SqlParameter>();

        string word = txtSearch.Text.Trim();
        if (word != "")
        {
            sql += " AND (p.Name LIKE @word OR p.Description LIKE @word)";
            parameters.Add(Db.P("@word", "%" + word + "%"));
        }

        if (ddlCategory.SelectedValue != "")
        {
            sql += " AND p.Category = @cat";
            parameters.Add(Db.P("@cat", ddlCategory.SelectedValue));
        }

        decimal maxPrice;
        if (decimal.TryParse(txtMaxPrice.Text, out maxPrice) && maxPrice > 0)
        {
            sql += " AND p.Price <= @max";
            parameters.Add(Db.P("@max", maxPrice));
        }

        if (ddlSort.SelectedValue == "low") sql += " ORDER BY p.Price ASC";
        else if (ddlSort.SelectedValue == "high") sql += " ORDER BY p.Price DESC";
        else sql += " ORDER BY p.CreatedAt DESC, p.ProductId DESC";

        DataTable products = Db.Query(sql, parameters.ToArray());
        rptProducts.DataSource = products;
        rptProducts.DataBind();

        pnlEmpty.Visible = products.Rows.Count == 0;
        litResult.Text = products.Rows.Count + " product(s) found";
    }

    protected void btnSearch_Click(object sender, EventArgs e)
    {
        // check the "max price" field on the server, then search
        Page.Validate();
        if (Page.IsValid) LoadProducts();
    }

    protected void btnReset_Click(object sender, EventArgs e)
    {
        txtSearch.Text = "";
        txtMaxPrice.Text = "";
        ddlCategory.SelectedIndex = 0;
        ddlSort.SelectedIndex = 0;
        LoadProducts();
    }

    // "Add to Cart" was pressed on one product
    protected void rptProducts_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName != "Add") return;

        int id = int.Parse(e.CommandArgument.ToString());

        // read the real price from the database (never trust the page)
        DataTable t = Db.Query("SELECT Name, Price, Stock, ImageUrl FROM Products WHERE ProductId = @id", Db.P("@id", id));
        if (t.Rows.Count == 0) return;
        DataRow p = t.Rows[0];

        int inCart = 0;
        foreach (CartItem item in Cart.Items)
            if (item.ProductId == id) inCart = item.Quantity;

        pnlAdded.Visible = true;
        if (inCart >= (int)p["Stock"])
        {
            pnlAdded.CssClass = "msg error";
            litAdded.Text = "Sorry, there is no more stock of " + Server.HtmlEncode((string)p["Name"]) + ".";
        }
        else
        {
            // SESSION: the cart is saved in the Session
            Cart.Add(id, (string)p["Name"], (decimal)p["Price"], (string)p["ImageUrl"]);
            pnlAdded.CssClass = "msg ok";
            litAdded.Text = Server.HtmlEncode((string)p["Name"]) + " was added to your cart.";
        }

        LoadProducts();
    }
}
