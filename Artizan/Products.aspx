<%@ Page Title="Artizan - Shop" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Products.aspx.cs" Inherits="ProductsPage" %>

<asp:Content ID="Head" ContentPlaceHolderID="head" runat="server">
  <style type="text/css">
    .banner { background-image: url(images/products.jpg); }
  </style>
</asp:Content>

<asp:Content ID="Main" ContentPlaceHolderID="main" runat="server">

  <div class="banner" id="top">
    <div class="layer"></div>
    <div class="content banner-text">
      <h1>The Artizan Shop</h1>
      <p>Real handmade products from home-based families.</p>
    </div>
  </div>

  <section class="part">
    <div class="content">

      <!-- SEARCH form -->
      <asp:Panel ID="pnlSearch" runat="server" CssClass="box search-bar" DefaultButton="btnSearch">
        <label>Search:
          <asp:TextBox ID="txtSearch" runat="server" placeholder="name or description..." Columns="25" />
        </label>
        <label>Category:
          <asp:DropDownList ID="ddlCategory" runat="server" AppendDataBoundItems="true">
            <asp:ListItem Value="">All</asp:ListItem>
          </asp:DropDownList>
        </label>
        <label>Max price:
          <asp:TextBox ID="txtMaxPrice" runat="server" TextMode="Number" Columns="6" />
        </label>
        <label>Sort:
          <asp:DropDownList ID="ddlSort" runat="server">
            <asp:ListItem Value="new">Newest</asp:ListItem>
            <asp:ListItem Value="low">Price: low to high</asp:ListItem>
            <asp:ListItem Value="high">Price: high to low</asp:ListItem>
          </asp:DropDownList>
        </label>
        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="button" OnClick="btnSearch_Click" CausesValidation="false" />
        <asp:Button ID="btnReset" runat="server" Text="Show All" CssClass="button" OnClick="btnReset_Click" CausesValidation="false" />
        <asp:CompareValidator ID="cvPrice" runat="server" ControlToValidate="txtMaxPrice" Operator="DataTypeCheck"
          Type="Double" ErrorMessage="Price must be a number" CssClass="error" Display="Dynamic" />
      </asp:Panel>

      <p class="center"><asp:Literal ID="litResult" runat="server" /></p>
      <asp:Panel ID="pnlAdded" runat="server" Visible="false" CssClass="msg ok">
        <asp:Literal ID="litAdded" runat="server" /> <a href="Cart.aspx">Go to cart &rsaquo;</a>
      </asp:Panel>

      <!-- RETRIEVE: the products from the database -->
      <div class="grid">
        <asp:Repeater ID="rptProducts" runat="server" OnItemCommand="rptProducts_ItemCommand">
          <ItemTemplate>
            <div class="card">
              <img src='<%# Eval("ImageUrl") %>' alt='<%# Eval("Name") %>' onmouseover="zoomIn(this)" onmouseout="zoomOut(this)">
              <span class="tag"><%# Server.HtmlEncode(Eval("Category").ToString()) %></span>
              <h3><%# Server.HtmlEncode(Eval("Name").ToString()) %></h3>
              <p class="small"><%# Server.HtmlEncode(Eval("Description").ToString()) %></p>
              <p class="small">By <%# Server.HtmlEncode(Eval("SellerName").ToString()) %> &middot; <%# Eval("Stock") %> in stock</p>
              <p class="price"><%# Eval("Price", "{0:0.00}") %> SAR</p>
              <asp:Button ID="btnAdd" runat="server" CssClass="button" CommandName="Add"
                CommandArgument='<%# Eval("ProductId") %>' CausesValidation="false"
                Text='<%# (int)Eval("Stock") > 0 ? "Add to Cart" : "Sold Out" %>'
                Enabled='<%# (int)Eval("Stock") > 0 %>' />
            </div>
          </ItemTemplate>
        </asp:Repeater>
      </div>

      <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="box center">
        <h3>No products found</h3>
        <p>Try another word or <a href="Products.aspx">show all products</a>.</p>
      </asp:Panel>
    </div>
  </section>

</asp:Content>
