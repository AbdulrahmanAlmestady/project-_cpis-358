using System;
using System.Web.UI;

public partial class DefaultPage : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack && Db.IsReady)
        {
            LoadData();
        }
    }

    private void LoadData()
    {
        // RETRIEVE: the newest 3 products
        rptFeatured.DataSource = Db.Query(
            "SELECT TOP 3 ProductId, Name, Price, ImageUrl FROM Products ORDER BY CreatedAt DESC, ProductId DESC");
        rptFeatured.DataBind();

        // RETRIEVE: the newest reviews
        rptReviews.DataSource = Db.Query(
            "SELECT TOP 6 Name, Comment, Rating, CreatedAt FROM Reviews ORDER BY ReviewId DESC");
        rptReviews.DataBind();

        // small numbers about the store
        litProducts.Text = Db.Scalar("SELECT COUNT(*) FROM Products").ToString();
        litSellers.Text = Db.Scalar("SELECT COUNT(*) FROM Users WHERE Role = 'Seller'").ToString();
        litReviews.Text = Db.Scalar("SELECT COUNT(*) FROM Reviews").ToString();
    }

    // the user pressed "Add Review"
    protected void btnAddReview_Click(object sender, EventArgs e)
    {
        // check again on the server (JavaScript can be turned off)
        if (!Page.IsValid || !Db.IsReady)
            return;

        string name = txtReviewName.Text.Trim();
        string comment = txtReviewText.Text.Trim();
        int rating = int.Parse(ddlRating.SelectedValue);

        // INSERT the review
        Db.Execute("INSERT INTO Reviews (Name, Comment, Rating) VALUES (@n, @c, @r)",
            Db.P("@n", name), Db.P("@c", comment), Db.P("@r", rating));

        litReviewMsg.Text = "<span class='ok'>Thank you for your review, " + Server.HtmlEncode(name) + "!</span>";
        txtReviewName.Text = "";
        txtReviewText.Text = "";
        LoadData();
    }
}
