using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class ManageProductsPage : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // SESSION: only a logged in seller can open this page
        Auth.RequireLogin();
        if (!Auth.IsSeller)
        {
            Response.Redirect("Account.aspx?msg=sellers");
            return;
        }

        litSeller.Text = Server.HtmlEncode(Auth.UserName);

        if (!IsPostBack && Db.IsReady)
            BindGrid();
    }

    // ---------------- RETRIEVE + SEARCH ----------------
    private void BindGrid()
    {
        string sql = @"SELECT ProductId, Name, Category, Price, Stock, ImageUrl, ISNULL(Description, '') AS Description
                       FROM Products WHERE SellerId = @s";
        List<SqlParameter> parameters = new List<SqlParameter>();
        parameters.Add(Db.P("@s", Auth.UserId));

        string word = txtSearch.Text.Trim();
        if (word != "")
        {
            sql += " AND (Name LIKE @w OR Category LIKE @w)";
            parameters.Add(Db.P("@w", "%" + word + "%"));
        }
        sql += " ORDER BY ProductId DESC";

        gvProducts.DataSource = Db.Query(sql, parameters.ToArray());
        gvProducts.DataBind();

        // numbers for the dashboard
        DataTable s = Db.Query(
            @"SELECT COUNT(*) AS Cnt, ISNULL(SUM(Stock), 0) AS Stk, ISNULL(SUM(Stock * Price), 0) AS Val,
                     (SELECT ISNULL(SUM(oi.Quantity), 0) FROM OrderItems oi JOIN Products p ON p.ProductId = oi.ProductId
                      WHERE p.SellerId = @s) AS Sold
              FROM Products WHERE SellerId = @s", Db.P("@s", Auth.UserId));
        litCount.Text = s.Rows[0]["Cnt"].ToString();
        litStock.Text = s.Rows[0]["Stk"].ToString();
        litValue.Text = Convert.ToDecimal(s.Rows[0]["Val"]).ToString("0.00");
        litSold.Text = s.Rows[0]["Sold"].ToString();
    }

    protected void btnSearch_Click(object sender, EventArgs e)
    {
        gvProducts.EditIndex = -1;
        BindGrid();
    }

    protected void btnShowAll_Click(object sender, EventArgs e)
    {
        txtSearch.Text = "";
        gvProducts.EditIndex = -1;
        BindGrid();
    }

    // ---------------- INSERT ----------------
    protected void btnAdd_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        string imageUrl = ddlImage.SelectedValue;

        // if the seller uploaded a photo, save it in images/uploads
        if (fuImage.HasFile)
        {
            string ext = Path.GetExtension(fuImage.FileName).ToLower();
            if (ext != ".jpg" && ext != ".jpeg" && ext != ".png")
            {
                ShowMessage("The photo must be jpg or png.", "error");
                return;
            }
            if (fuImage.PostedFile.ContentLength > 2 * 1024 * 1024)
            {
                ShowMessage("The photo is bigger than 2 MB.", "error");
                return;
            }

            string folder = Server.MapPath("~/images/uploads");
            Directory.CreateDirectory(folder);
            string fileName = Guid.NewGuid().ToString("N") + ext;   // a new safe name
            fuImage.SaveAs(Path.Combine(folder, fileName));
            imageUrl = "images/uploads/" + fileName;
        }

        Db.Execute(
            @"INSERT INTO Products (SellerId, Name, Category, Price, Stock, ImageUrl, Description)
              VALUES (@s, @n, @c, @p, @st, @img, @d)",
            Db.P("@s", Auth.UserId),
            Db.P("@n", txtName.Text.Trim()),
            Db.P("@c", ddlCategory.SelectedValue),
            Db.P("@p", decimal.Parse(txtPrice.Text)),
            Db.P("@st", int.Parse(txtStock.Text)),
            Db.P("@img", imageUrl),
            Db.P("@d", txtDescription.Text.Trim()));

        ShowMessage("\"" + Server.HtmlEncode(txtName.Text.Trim()) + "\" was added to your store.", "ok");

        // clear the form
        txtName.Text = "";
        txtPrice.Text = "";
        txtStock.Text = "1";
        txtDescription.Text = "";
        BindGrid();
    }

    // ---------------- UPDATE ----------------
    protected void gvProducts_RowEditing(object sender, GridViewEditEventArgs e)
    {
        gvProducts.EditIndex = e.NewEditIndex;
        BindGrid();
    }

    protected void gvProducts_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
    {
        gvProducts.EditIndex = -1;
        BindGrid();
    }

    protected void gvProducts_RowUpdating(object sender, GridViewUpdateEventArgs e)
    {
        Page.Validate("edit");
        if (!Page.IsValid) return;

        int id = (int)gvProducts.DataKeys[e.RowIndex].Value;
        GridViewRow row = gvProducts.Rows[e.RowIndex];

        string name = ((TextBox)row.FindControl("txtEditName")).Text.Trim();
        string category = ((TextBox)row.FindControl("txtEditCategory")).Text.Trim();
        string description = ((TextBox)row.FindControl("txtEditDescription")).Text.Trim();
        decimal price;
        int stock;

        if (name == "" || category == "" ||
            !decimal.TryParse(((TextBox)row.FindControl("txtEditPrice")).Text, out price) || price <= 0 ||
            !int.TryParse(((TextBox)row.FindControl("txtEditStock")).Text, out stock) || stock < 0)
        {
            ShowMessage("Please check the values you entered.", "error");
            return;
        }

        // "AND SellerId = @s" so a seller can change only his own products
        Db.Execute(
            @"UPDATE Products SET Name = @n, Category = @c, Price = @p, Stock = @st, Description = @d
              WHERE ProductId = @id AND SellerId = @s",
            Db.P("@n", name), Db.P("@c", category), Db.P("@p", price), Db.P("@st", stock),
            Db.P("@d", description), Db.P("@id", id), Db.P("@s", Auth.UserId));

        gvProducts.EditIndex = -1;
        ShowMessage("The product was updated.", "ok");
        BindGrid();
    }

    // ---------------- DELETE ----------------
    protected void gvProducts_RowDeleting(object sender, GridViewDeleteEventArgs e)
    {
        int id = (int)gvProducts.DataKeys[e.RowIndex].Value;

        // a product that was ordered before can not be deleted (orders need it)
        int ordered = (int)Db.Scalar("SELECT COUNT(*) FROM OrderItems WHERE ProductId = @id", Db.P("@id", id));
        if (ordered > 0)
        {
            Db.Execute("UPDATE Products SET Stock = 0 WHERE ProductId = @id AND SellerId = @s",
                Db.P("@id", id), Db.P("@s", Auth.UserId));
            ShowMessage("This product has orders, so it was marked as Sold Out instead of deleted.", "info");
        }
        else
        {
            Db.Execute("DELETE FROM Products WHERE ProductId = @id AND SellerId = @s",
                Db.P("@id", id), Db.P("@s", Auth.UserId));
            ShowMessage("The product was deleted.", "ok");
        }

        gvProducts.EditIndex = -1;
        BindGrid();
    }

    private void ShowMessage(string html, string type)
    {
        pnlMessage.Visible = true;
        pnlMessage.CssClass = "msg " + type;
        litMessage.Text = html;
    }
}
