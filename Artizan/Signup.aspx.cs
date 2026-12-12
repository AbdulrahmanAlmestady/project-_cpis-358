using System;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class SignupPage : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // a logged in user does not need to sign up again
        if (!IsPostBack && Auth.IsLoggedIn)
            Response.Redirect("Account.aspx");
    }

    protected void cvTerms_ServerValidate(object source, ServerValidateEventArgs args)
    {
        args.IsValid = chkTerms.Checked;
    }

    protected void btnSignup_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid || !Db.IsReady)
            return;

        // receive and clean the data from the form
        string name = txtName.Text.Trim();
        string email = txtEmail.Text.Trim().ToLower();
        string phone = txtPhone.Text.Trim();
        string region = ddlRegion.SelectedValue;
        string role = rblRole.SelectedValue == "Seller" ? "Seller" : "Customer";

        // SEARCH: is this email already used?
        int used = (int)Db.Scalar("SELECT COUNT(*) FROM Users WHERE Email = @e", Db.P("@e", email));
        if (used > 0)
        {
            pnlMessage.Visible = true;
            litMessage.Text = "This email already has an account. <a href='Login.aspx'>Log in</a>";
            return;
        }

        // INSERT the new user (the password is saved as a hash)
        Db.Execute(
            @"INSERT INTO Users (FullName, Email, Phone, Region, PasswordHash, Role)
              VALUES (@n, @e, @p, @r, @h, @role)",
            Db.P("@n", name), Db.P("@e", email), Db.P("@p", phone), Db.P("@r", region),
            Db.P("@h", Db.HashPassword(txtPassword.Text)), Db.P("@role", role));

        Response.Redirect("Login.aspx?registered=1");
    }
}
