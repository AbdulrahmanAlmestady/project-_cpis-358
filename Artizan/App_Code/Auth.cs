using System;
using System.Web;
using System.Web.SessionState;

/// <summary>
/// Reads the logged in user from the Session.
/// When the user logs in we save UserId, UserName, Email and Role in the Session.
/// </summary>
public static class Auth
{
    private static HttpSessionState Session
    {
        get { return HttpContext.Current.Session; }
    }

    public static bool IsLoggedIn
    {
        get { return Session["UserId"] != null; }
    }

    public static int UserId
    {
        get { return IsLoggedIn ? (int)Session["UserId"] : 0; }
    }

    public static string UserName
    {
        get { return Session["UserName"] as string; }
    }

    public static string Role
    {
        get { return Session["Role"] as string; }
    }

    public static bool IsSeller
    {
        get { return Role == "Seller"; }
    }

    public static void SignIn(int userId, string name, string email, string role)
    {
        Session["UserId"] = userId;
        Session["UserName"] = name;
        Session["Email"] = email;
        Session["Role"] = role;
        Session["LoginTime"] = DateTime.Now;
    }

    // send the visitor to the login page if he is not logged in
    public static void RequireLogin()
    {
        if (!IsLoggedIn)
        {
            string back = HttpUtility.UrlEncode(HttpContext.Current.Request.RawUrl);
            HttpContext.Current.Response.Redirect("~/Login.aspx?ReturnUrl=" + back, true);
        }
    }
}
