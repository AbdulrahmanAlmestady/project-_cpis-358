<%@ Page Language="C#" AutoEventWireup="true" %>

<script runat="server">
    protected void Page_Load(object sender, EventArgs e)
    {
        // SESSION: remove everything about this user and end the session
        Session.Clear();
        Session.Abandon();

        // also delete the session cookie from the browser
        HttpCookie sessionCookie = new HttpCookie("ASP.NET_SessionId", "");
        sessionCookie.Expires = DateTime.Now.AddDays(-1);
        Response.Cookies.Add(sessionCookie);

        Response.Redirect("Default.aspx");
    }
</script>
