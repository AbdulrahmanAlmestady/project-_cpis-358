using System;
using System.Web;
using System.Web.UI;

public partial class SiteMaster : MasterPage
{
    // "dark" or "" - used in <body class="...">
    protected string ThemeClass = "";

    protected void Page_Load(object sender, EventArgs e)
    {
        // ---------- SESSION: count the pages this visitor opened ----------
        if (!IsPostBack)
        {
            int views = Session["PageViews"] == null ? 0 : (int)Session["PageViews"];
            Session["PageViews"] = views + 1;
        }

        // ---------- COOKIE 1: last visit date ----------
        // we read the old cookie only one time in each session, then save the new date
        if (Session["PreviousVisit"] == null)
        {
            HttpCookie old = Request.Cookies["LastVisit"];
            Session["PreviousVisit"] = (old != null) ? old.Value : "first";

            HttpCookie now = new HttpCookie("LastVisit", DateTime.Now.ToString("dd/MM/yyyy hh:mm tt"));
            now.Expires = DateTime.Now.AddDays(30);
            Response.Cookies.Add(now);
        }

        string previous = (string)Session["PreviousVisit"];
        litLastVisit.Text = (previous == "first")
            ? "Welcome! This is your first visit to Artizan."
            : "Welcome back! Your last visit was on " + HttpUtility.HtmlEncode(previous);

        // ---------- COOKIE 2: the theme the user chose (light / dark) ----------
        HttpCookie theme = Request.Cookies["Theme"];
        ThemeClass = (theme != null && theme.Value == "dark") ? "dark" : "";

        litOnline.Text = Application["OnlineUsers"] == null ? "1" : Application["OnlineUsers"].ToString();
    }

    protected void btnTheme_Click(object sender, EventArgs e)
    {
        // switch the theme and remember it for 30 days
        string newTheme = (ThemeClass == "dark") ? "light" : "dark";
        HttpCookie cookie = new HttpCookie("Theme", newTheme);
        cookie.Expires = DateTime.Now.AddDays(30);
        Response.Cookies.Add(cookie);
        ThemeClass = (newTheme == "dark") ? "dark" : "";
    }

    // PreRender runs after the button events, so the cart number is always correct
    protected void Page_PreRender(object sender, EventArgs e)
    {
        litCartCount.Text = Cart.Count.ToString();

        phGuest.Visible = !Auth.IsLoggedIn;
        phUser.Visible = Auth.IsLoggedIn;
        phSeller.Visible = Auth.IsSeller;
        if (Auth.IsLoggedIn)
            litUserName.Text = HttpUtility.HtmlEncode(Auth.UserName);

        btnTheme.Text = (ThemeClass == "dark") ? "&#9728; Light" : "&#9790; Dark";

        if (!Db.IsReady)
        {
            pnlDbError.Visible = true;
            litDbError.Text = HttpUtility.HtmlEncode(Db.StartupError);
        }
    }
}
