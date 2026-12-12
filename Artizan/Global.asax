<%@ Application Language="C#" %>

<script runat="server">

    void Application_Start(object sender, EventArgs e)
    {
        // create the database and the tables the first time the site runs
        Db.EnsureDatabase();

        // count how many visitors are online now
        Application["OnlineUsers"] = 0;
    }

    void Session_Start(object sender, EventArgs e)
    {
        // a new visitor came to the site
        Session["PageViews"] = 0;
        Session["StartTime"] = DateTime.Now;

        Application.Lock();
        Application["OnlineUsers"] = (int)Application["OnlineUsers"] + 1;
        Application.UnLock();
    }

    void Session_End(object sender, EventArgs e)
    {
        Application.Lock();
        Application["OnlineUsers"] = Math.Max(0, (int)Application["OnlineUsers"] - 1);
        Application.UnLock();
    }

</script>
