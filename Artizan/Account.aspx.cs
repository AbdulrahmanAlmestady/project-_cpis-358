using System;
using System.Collections.Generic;
using System.Data;
using System.Web;
using System.Web.UI;

public partial class AccountPage : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // SESSION: this page needs a logged in user
        Auth.RequireLogin();

        if (!IsPostBack)
        {
            if (Request.QueryString["msg"] == "sellers")
                ShowMessage("Only seller accounts can open the seller dashboard.", "info");

            if (Db.IsReady)
            {
                LoadProfile();
                LoadOrders();
            }
        }
        ShowSessionAndCookies();
    }

    private void LoadProfile()
    {
        // RETRIEVE the user data
        DataTable t = Db.Query("SELECT FullName, Email, Phone, Region, Role FROM Users WHERE UserId = @id",
            Db.P("@id", Auth.UserId));
        if (t.Rows.Count == 0) return;

        DataRow u = t.Rows[0];
        txtName.Text = (string)u["FullName"];
        txtEmail.Text = (string)u["Email"];
        txtPhone.Text = (string)u["Phone"];
        ddlRegion.SelectedValue = (string)u["Region"];
        litRole.Text = (string)u["Role"];
        lnkDashboard.Visible = Auth.IsSeller;
    }

    private void LoadOrders()
    {
        gvOrders.DataSource = Db.Query(
            @"SELECT o.OrderId, o.OrderDate, o.Total,
                     STUFF((SELECT ', ' + p.Name + ' x' + CAST(oi.Quantity AS NVARCHAR(10))
                            FROM OrderItems oi JOIN Products p ON p.ProductId = oi.ProductId
                            WHERE oi.OrderId = o.OrderId FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS Products
              FROM Orders o WHERE o.UserId = @id ORDER BY o.OrderId DESC",
            Db.P("@id", Auth.UserId));
        gvOrders.DataBind();
    }

    private void ShowSessionAndCookies()
    {
        litSessionId.Text = Session.SessionID;
        litUserId.Text = Auth.UserId.ToString();
        litLoginTime.Text = Session["LoginTime"] == null ? "-" : ((DateTime)Session["LoginTime"]).ToString("hh:mm:ss tt");
        litViews.Text = Session["PageViews"] == null ? "0" : Session["PageViews"].ToString();
        litCart.Text = Cart.Count.ToString();
        litTimeout.Text = Session.Timeout.ToString();

        // list our cookies (not the session cookie)
        Dictionary<string, string> list = new Dictionary<string, string>();
        foreach (string name in new string[] { "LastVisit", "Theme", "RememberEmail" })
        {
            HttpCookie c = Request.Cookies[name];
            list[name] = (c == null) ? "(not saved)" : c.Value;
        }
        rptCookies.DataSource = list;
        rptCookies.DataBind();
    }

    // UPDATE the profile
    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid || !Db.IsReady) return;

        string name = txtName.Text.Trim();
        Db.Execute("UPDATE Users SET FullName = @n, Phone = @p, Region = @r WHERE UserId = @id",
            Db.P("@n", name), Db.P("@p", txtPhone.Text.Trim()), Db.P("@r", ddlRegion.SelectedValue),
            Db.P("@id", Auth.UserId));

        // the name in the menu comes from the Session, so update it too
        Session["UserName"] = name;
        ShowMessage("Your profile was saved.", "ok");
    }

    protected void btnClearCookies_Click(object sender, EventArgs e)
    {
        // to delete a cookie we send it again with an old date
        foreach (string name in new string[] { "LastVisit", "Theme", "RememberEmail" })
        {
            HttpCookie c = new HttpCookie(name);
            c.Expires = DateTime.Now.AddDays(-1);
            Response.Cookies.Add(c);
        }
        ShowMessage("Your cookies were deleted. They will be created again when you use the site.", "ok");

        // show the list without them
        Dictionary<string, string> list = new Dictionary<string, string>();
        list["LastVisit"] = "(deleted)";
        list["Theme"] = "(deleted)";
        list["RememberEmail"] = "(deleted)";
        rptCookies.DataSource = list;
        rptCookies.DataBind();
    }

    private void ShowMessage(string text, string type)
    {
        pnlMessage.Visible = true;
        pnlMessage.CssClass = "msg " + type;
        litMessage.Text = Server.HtmlEncode(text);
    }
}
