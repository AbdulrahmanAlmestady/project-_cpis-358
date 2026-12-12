<%@ Page Title="Artizan - Home" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Default.aspx.cs" Inherits="DefaultPage" %>

<asp:Content ID="Head" ContentPlaceHolderID="head" runat="server">
  <!-- styles only for this page (internal css) -->
  <style type="text/css">
    .left  { float: left;  width: 42%; }
    .right { float: right; width: 42%; }
    .boxes { height: 260px; }
    .tall  { height: 320px; }
    .photo {
      float: right;
      margin-left: 20px;
      border: 5px solid white;
      border-radius: 15px;
    }
  </style>

  <!-- embedded java script: check the review before sending it to the server -->
  <script>
    function checkReview() {
      var name = document.getElementById("txtReviewName").value;
      var text = document.getElementById("txtReviewText").value;
      var msg = document.getElementById("reviewMessage");

      if (name == "" || text == "") {
        msg.innerHTML = "Please write your name and your comment.";
        msg.style.color = "red";
        return false;   // stop, do not send the form
      }
      if (text.length < 5) {
        msg.innerHTML = "Your comment is too short.";
        msg.style.color = "red";
        return false;
      }
      msg.innerHTML = "Sending...";
      msg.style.color = "green";
      return true;      // ok, send it to the server
    }
  </script>
</asp:Content>

<asp:Content ID="Main" ContentPlaceHolderID="main" runat="server">

  <!-- big photo at the top -->
  <div class="banner" id="top">
    <div class="layer"></div>
    <div class="content banner-text">
      <h1 id="bannerTitle">Crafting a digital presence for artisans</h1>
      <p id="bannerLine">Artizan brings home-based families into one trusted online store.</p>
      <p><a href="Products.aspx" class="button">Start Shopping</a> <a href="Signup.aspx" class="button">Join Artizan</a></p>
    </div>
  </div>

  <!-- links to jump to each part of the page -->
  <p class="center">
    <a href="#idea">The Idea</a> |
    <a href="#featured">New Products</a> |
    <a href="#benefits">Benefits</a> |
    <a href="#how">How It Works</a> |
    <a href="#compare">Why Artizan</a> |
    <a href="#reviews">Reviews</a>
  </p>

  <!-- the idea part -->
  <section class="part" id="idea">
    <article class="content tall">
      <img class="photo" src="images/pottery.jpg" alt="Making a clay cup by hand" width="230" height="300">
      <h2>What is Artizan?</h2>
      <p>Many families make beautiful products at home, but they can not reach customers outside their area.</p>
      <p>Most of them sell only on social media. Orders are written by hand in chats, and mistakes and delays happen a lot.</p>
      <p>Artizan gives these families <strong>one website</strong> to show their products, receive orders and get ratings from customers.</p>
      <%-- numbers come from the database --%>
      <p class="stats">
        <span><strong><asp:Literal ID="litProducts" runat="server" Text="0" /></strong> products</span>
        <span><strong><asp:Literal ID="litSellers" runat="server" Text="0" /></strong> families</span>
        <span><strong><asp:Literal ID="litReviews" runat="server" Text="0" /></strong> reviews</span>
      </p>
    </article>
  </section>

  <!-- newest products from the database -->
  <section class="part light" id="featured">
    <div class="content">
      <h2 class="center">New in the Store</h2>
      <div class="grid">
        <asp:Repeater ID="rptFeatured" runat="server">
          <ItemTemplate>
            <div class="card">
              <img src='<%# Eval("ImageUrl") %>' alt='<%# Eval("Name") %>'>
              <h3><%# Server.HtmlEncode(Eval("Name").ToString()) %></h3>
              <p class="price"><%# Eval("Price", "{0:0.00}") %> SAR</p>
              <a class="button" href='Products.aspx?q=<%# Server.UrlEncode(Eval("Name").ToString()) %>'>View</a>
            </div>
          </ItemTemplate>
        </asp:Repeater>
      </div>
    </div>
  </section>

  <!-- benefits part -->
  <section class="part" id="benefits">
    <div class="content">
      <h2 class="center">Who Benefits from Artizan?</h2>
      <div class="boxes">
        <article class="box left">
          <h3>Home-Based Families</h3>
          <ul>
            <li>Show their products in one place.</li>
            <li>Reach customers in other cities.</li>
            <li>Manage orders easily.</li>
            <li>Get a more stable income.</li>
          </ul>
        </article>
        <article class="box right">
          <h3>Customers</h3>
          <ul>
            <li>Find real handmade products.</li>
            <li>See clear prices and photos.</li>
            <li>Read reviews from other buyers.</li>
            <li>Support local families.</li>
          </ul>
        </article>
      </div>
    </div>
  </section>

  <!-- how it works steps -->
  <section class="part light" id="how">
    <div class="content">
      <h2 class="center">How It Works</h2>
      <ol class="box">
        <li><strong>Join:</strong> the family creates a free account.</li>
        <li><strong>Add:</strong> they upload photos and prices of their products.</li>
        <li><strong>Order:</strong> customers choose products and order them.</li>
        <li><strong>Review:</strong> the buyer gets the order and leaves a rating.</li>
      </ol>
    </div>
  </section>

  <!-- compare table -->
  <section class="part" id="compare">
    <div class="content">
      <h2 class="center">Why Artizan and Not Only Social Media?</h2>
      <table>
        <caption>Comparison</caption>
        <thead>
          <tr><th>Feature</th><th>Social Media</th><th>Artizan</th></tr>
        </thead>
        <tfoot>
          <tr><td colspan="3">Result: more customers and more income for every family</td></tr>
        </tfoot>
        <tbody>
          <tr><td>Reach</td><td>People in the same area</td><td>Customers from all regions</td></tr>
          <tr><td>Orders</td><td>Written in chats</td><td>Organized in one page</td></tr>
          <tr><td>Trust</td><td>Hard to know the seller</td><td>Ratings and reviews</td></tr>
        </tbody>
      </table>
    </div>
  </section>

  <!-- customer reviews (saved in the database) -->
  <section class="part light" id="reviews">
    <div class="content">
      <h2 class="center">Customer Reviews</h2>

      <div class="box form-box">
        <p>
          <label>Your name:<br>
            <asp:TextBox ID="txtReviewName" runat="server" ClientIDMode="Static" MaxLength="50" Columns="30" />
          </label>
          <asp:RequiredFieldValidator ID="rfvReviewName" runat="server" ControlToValidate="txtReviewName"
            ErrorMessage="Name is required" CssClass="error" Display="Dynamic" ValidationGroup="review" />
        </p>
        <p>
          <label>Comment:<br>
            <asp:TextBox ID="txtReviewText" runat="server" ClientIDMode="Static" MaxLength="300" Columns="40" />
          </label>
          <asp:RequiredFieldValidator ID="rfvReviewText" runat="server" ControlToValidate="txtReviewText"
            ErrorMessage="Comment is required" CssClass="error" Display="Dynamic" ValidationGroup="review" />
        </p>
        <p>
          <label>Rating:<br>
            <asp:DropDownList ID="ddlRating" runat="server">
              <asp:ListItem Value="5" Selected="True">5 - Excellent</asp:ListItem>
              <asp:ListItem Value="4">4 - Very good</asp:ListItem>
              <asp:ListItem Value="3">3 - Good</asp:ListItem>
              <asp:ListItem Value="2">2 - Not bad</asp:ListItem>
              <asp:ListItem Value="1">1 - Bad</asp:ListItem>
            </asp:DropDownList>
          </label>
        </p>
        <p>
          <asp:Button ID="btnAddReview" runat="server" Text="Add Review" CssClass="button"
            OnClientClick="return checkReview();" OnClick="btnAddReview_Click" ValidationGroup="review" />
        </p>
        <p id="reviewMessage"><asp:Literal ID="litReviewMsg" runat="server" /></p>
      </div>

      <!-- reviews from the database -->
      <div id="reviewList">
        <asp:Repeater ID="rptReviews" runat="server">
          <ItemTemplate>
            <div class="box review">
              <h3><%# Server.HtmlEncode(Eval("Name").ToString()) %>
                <span class="stars"><%# "&#9733;&#9733;&#9733;&#9733;&#9733;".Substring(0, 7 * (int)Eval("Rating")) %></span></h3>
              <p><%# Server.HtmlEncode(Eval("Comment").ToString()) %></p>
              <p class="small"><%# Eval("CreatedAt", "{0:dd/MM/yyyy}") %></p>
            </div>
          </ItemTemplate>
        </asp:Repeater>
      </div>
    </div>
  </section>

</asp:Content>
