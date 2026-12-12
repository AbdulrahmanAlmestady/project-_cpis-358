using System;
using System.Data;
using System.Web;
using System.Web.UI;

public partial class LoginPage : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            // COOKIE: if the user checked "Remember me" before, write his email for him
            HttpCookie remember = Request.Cookies["RememberEmail"];
            if (remember != null)
            {
                txtEmail.Text = remember.Value;
                chkRemember.Checked = true;
            }

            if (Request.QueryString["ReturnUrl"] != null)
                ShowMessage("Please log in first to continue.", "info");

            if (Request.QueryString["registered"] == "1")
                ShowMessage("Your account was created. You can log in now.", "ok");
        }
    }

    protected void btnLogin_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid || !Db.IsReady)
            return;

        // receive the data from the form
        string email = txtEmail.Text.Trim().ToLower();
        string hash = Db.HashPassword(txtPassword.Text);

        // RETRIEVE: look for the user with this email and password
        DataTable user = Db.Query(
            "SELECT UserId, FullName, Email, Role FROM Users WHERE Email = @e AND PasswordHash = @h",
            Db.P("@e", email), Db.P("@h", hash));

        if (user.Rows.Count == 0)
        {
            ShowMessage("Wrong email or password.", "error");
            return;
        }

        DataRow row = user.Rows[0];

        // SESSION: save who is logged in
        Auth.SignIn((int)row["UserId"], (string)row["FullName"], (string)row["Email"], (string)row["Role"]);

        // COOKIE: remember the email (never the password) for 7 days
        HttpCookie cookie = new HttpCookie("RememberEmail", email);
        if (chkRemember.Checked)
            cookie.Expires = DateTime.Now.AddDays(7);
        else
            cookie.Expires = DateTime.Now.AddDays(-1);   // delete it
        Response.Cookies.Add(cookie);

        // go back to the page that asked for login (only pages of our site)
        string back = Request.QueryString["ReturnUrl"];
        if (!string.IsNullOrEmpty(back) && back.StartsWith("/") && !back.StartsWith("//"))
            Response.Redirect(back);
        else if (Auth.IsSeller)
            Response.Redirect("ManageProducts.aspx");
        else
            Response.Redirect("Products.aspx");
    }

    private void ShowMessage(string text, string type)
    {
        pnlMessage.Visible = true;
        pnlMessage.CssClass = "msg " + type;
        litMessage.Text = Server.HtmlEncode(text);
    }
}
