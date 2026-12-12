using System;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class CartPage : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
            ShowCart();
    }

    private void ShowCart()
    {
        // the cart list comes from the Session (see App_Code/Cart.cs)
        gvCart.DataSource = Cart.Items;
        gvCart.DataBind();

        bool empty = Cart.Items.Count == 0;
        gvCart.Visible = !empty;
        pnlTotal.Visible = !empty;
        pnlEmpty.Visible = empty;

        litCount.Text = Cart.Count.ToString();
        litTotal.Text = Cart.Total.ToString("0.00");
    }

    protected void gvCart_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        int id = int.Parse(e.CommandArgument.ToString());

        foreach (CartItem item in Cart.Items)
        {
            if (item.ProductId != id) continue;

            if (e.CommandName == "Plus")
            {
                int stock = (int)Db.Scalar("SELECT Stock FROM Products WHERE ProductId = @id", Db.P("@id", id));
                if (item.Quantity < stock) item.Quantity++;
                else ShowMessage("Only " + stock + " left in stock.", "error");
            }
            else if (e.CommandName == "Minus")
            {
                item.Quantity--;
            }
            break;
        }

        if (e.CommandName == "RemoveItem")
            Cart.Remove(id);

        // remove the items with 0 quantity
        Cart.Items.RemoveAll(i => i.Quantity <= 0);
        ShowCart();
    }

    protected void btnClear_Click(object sender, EventArgs e)
    {
        Cart.Clear();
        ShowCart();
    }

    protected void btnCheckout_Click(object sender, EventArgs e)
    {
        // you must be logged in to order (we know it from the Session)
        Auth.RequireLogin();

        if (Cart.Items.Count == 0 || !Db.IsReady)
            return;

        int orderId;

        // INSERT the order and its items, and UPDATE the stock - all or nothing
        using (SqlConnection con = Db.Open())
        using (SqlTransaction tr = con.BeginTransaction())
        {
            try
            {
                SqlCommand order = new SqlCommand(
                    "INSERT INTO Orders (UserId, Total) VALUES (@u, @t); SELECT CAST(SCOPE_IDENTITY() AS INT);", con, tr);
                order.Parameters.AddWithValue("@u", Auth.UserId);
                order.Parameters.AddWithValue("@t", Cart.Total);
                orderId = (int)order.ExecuteScalar();

                foreach (CartItem item in Cart.Items)
                {
                    SqlCommand stock = new SqlCommand(
                        "UPDATE Products SET Stock = Stock - @q WHERE ProductId = @p AND Stock >= @q", con, tr);
                    stock.Parameters.AddWithValue("@q", item.Quantity);
                    stock.Parameters.AddWithValue("@p", item.ProductId);
                    if (stock.ExecuteNonQuery() == 0)
                        throw new Exception(item.Name + " does not have enough stock.");

                    SqlCommand line = new SqlCommand(
                        "INSERT INTO OrderItems (OrderId, ProductId, Quantity, UnitPrice) VALUES (@o, @p, @q, @pr)", con, tr);
                    line.Parameters.AddWithValue("@o", orderId);
                    line.Parameters.AddWithValue("@p", item.ProductId);
                    line.Parameters.AddWithValue("@q", item.Quantity);
                    line.Parameters.AddWithValue("@pr", item.Price);
                    line.ExecuteNonQuery();
                }

                tr.Commit();
            }
            catch (Exception ex)
            {
                tr.Rollback();
                ShowMessage("The order was not placed: " + Server.HtmlEncode(ex.Message), "error");
                return;
            }
        }

        Cart.Clear();
        ShowCart();
        ShowMessage("Thank you " + Server.HtmlEncode(Auth.UserName) + "! Your order #" + orderId +
                    " was placed. You can see it in <a href='Account.aspx'>My Account</a>.", "ok");
    }

    private void ShowMessage(string html, string type)
    {
        pnlMessage.Visible = true;
        pnlMessage.CssClass = "msg " + type;
        litMessage.Text = html;
    }
}
