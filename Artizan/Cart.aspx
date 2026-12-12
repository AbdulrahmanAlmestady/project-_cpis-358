<%@ Page Title="Artizan - Cart" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Cart.aspx.cs" Inherits="CartPage" %>

<asp:Content ID="Main" ContentPlaceHolderID="main" runat="server">

  <section class="part">
    <div class="content">
      <h2 class="center">Your Shopping Cart</h2>
      <p class="center small">The cart is saved in your Session. It stays while you move between pages.</p>

      <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg">
        <asp:Literal ID="litMessage" runat="server" />
      </asp:Panel>

      <asp:GridView ID="gvCart" runat="server" AutoGenerateColumns="false" DataKeyNames="ProductId"
        OnRowCommand="gvCart_RowCommand" CssClass="grid-table" GridLines="None">
        <Columns>
          <asp:TemplateField HeaderText="Product">
            <ItemTemplate>
              <img src='<%# Eval("ImageUrl") %>' alt="" class="thumb">
              <%# Server.HtmlEncode(Eval("Name").ToString()) %>
            </ItemTemplate>
          </asp:TemplateField>
          <asp:BoundField DataField="Price" HeaderText="Price (SAR)" DataFormatString="{0:0.00}" />
          <asp:TemplateField HeaderText="Quantity">
            <ItemTemplate>
              <asp:LinkButton ID="btnMinus" runat="server" CommandName="Minus" CommandArgument='<%# Eval("ProductId") %>' CssClass="qty">&minus;</asp:LinkButton>
              <strong><%# Eval("Quantity") %></strong>
              <asp:LinkButton ID="btnPlus" runat="server" CommandName="Plus" CommandArgument='<%# Eval("ProductId") %>' CssClass="qty">+</asp:LinkButton>
            </ItemTemplate>
          </asp:TemplateField>
          <asp:BoundField DataField="LineTotal" HeaderText="Total (SAR)" DataFormatString="{0:0.00}" />
          <asp:TemplateField>
            <ItemTemplate>
              <asp:LinkButton ID="btnRemove" runat="server" CommandName="RemoveItem" CommandArgument='<%# Eval("ProductId") %>'>Remove</asp:LinkButton>
            </ItemTemplate>
          </asp:TemplateField>
        </Columns>
      </asp:GridView>

      <asp:Panel ID="pnlTotal" runat="server" CssClass="box total-box">
        <p>Items: <strong><asp:Literal ID="litCount" runat="server" /></strong></p>
        <p>Total: <strong class="price"><asp:Literal ID="litTotal" runat="server" /> SAR</strong></p>
        <asp:Button ID="btnClear" runat="server" Text="Empty Cart" CssClass="button" OnClick="btnClear_Click"
          OnClientClick="return confirm('Empty your cart?');" />
        <asp:Button ID="btnCheckout" runat="server" Text="Place Order" CssClass="button" OnClick="btnCheckout_Click" />
      </asp:Panel>

      <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="box center">
        <h3>Your cart is empty</h3>
        <p><a class="button" href="Products.aspx">Go shopping</a></p>
      </asp:Panel>
    </div>
  </section>

</asp:Content>
