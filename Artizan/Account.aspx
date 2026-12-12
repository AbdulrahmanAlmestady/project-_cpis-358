<%@ Page Title="Artizan - My Account" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Account.aspx.cs" Inherits="AccountPage" %>

<asp:Content ID="Head" ContentPlaceHolderID="head" runat="server">
  <style type="text/css">
    .half-box { float: left; width: 47%; margin: 0 1.5% 25px 1.5%; box-sizing: border-box; min-height: 560px; }
    .clear { clear: both; }
  </style>
</asp:Content>

<asp:Content ID="Main" ContentPlaceHolderID="main" runat="server">

  <section class="part">
    <div class="content">
      <h2 class="center">My Account</h2>

      <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg">
        <asp:Literal ID="litMessage" runat="server" />
      </asp:Panel>

      <!-- UPDATE profile form -->
      <div class="box form-box half-box">
        <h3>My Profile</h3>
        <p><label>Full name:<br><asp:TextBox ID="txtName" runat="server" MaxLength="50" Columns="35" /></label>
          <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" Text="Required"
            CssClass="error" Display="Dynamic" ValidationGroup="profile" /></p>
        <p><label>Email:<br><asp:TextBox ID="txtEmail" runat="server" ReadOnly="true" Columns="35" /></label></p>
        <p><label>Mobile:<br><asp:TextBox ID="txtPhone" runat="server" MaxLength="10" Columns="35" /></label>
          <asp:RegularExpressionValidator ID="revPhone" runat="server" ControlToValidate="txtPhone"
            ValidationExpression="^05[0-9]{8}$" Text="Must be like 05XXXXXXXX" CssClass="error"
            Display="Dynamic" ValidationGroup="profile" /></p>
        <p><label>Region:<br>
          <asp:DropDownList ID="ddlRegion" runat="server">
            <asp:ListItem>Makkah</asp:ListItem>
            <asp:ListItem>Riyadh</asp:ListItem>
            <asp:ListItem>Eastern Province</asp:ListItem>
            <asp:ListItem>Madinah</asp:ListItem>
            <asp:ListItem>Other</asp:ListItem>
          </asp:DropDownList></label></p>
        <p>Account type: <strong><asp:Literal ID="litRole" runat="server" /></strong></p>
        <p><asp:Button ID="btnSave" runat="server" Text="Save Changes" CssClass="button"
             OnClick="btnSave_Click" ValidationGroup="profile" />
           <asp:HyperLink ID="lnkDashboard" runat="server" NavigateUrl="ManageProducts.aspx" CssClass="button"
             Visible="false">Seller Dashboard</asp:HyperLink></p>
      </div>

      <!-- what is saved in the SESSION and the COOKIES -->
      <div class="box half-box">
        <h3>My Session</h3>
        <table class="info">
          <tr><td>Session ID</td><td><asp:Literal ID="litSessionId" runat="server" /></td></tr>
          <tr><td>User ID</td><td><asp:Literal ID="litUserId" runat="server" /></td></tr>
          <tr><td>Logged in at</td><td><asp:Literal ID="litLoginTime" runat="server" /></td></tr>
          <tr><td>Pages opened</td><td><asp:Literal ID="litViews" runat="server" /></td></tr>
          <tr><td>Items in cart</td><td><asp:Literal ID="litCart" runat="server" /></td></tr>
          <tr><td>Session timeout</td><td><asp:Literal ID="litTimeout" runat="server" /> minutes</td></tr>
        </table>

        <h3>My Cookies</h3>
        <asp:Repeater ID="rptCookies" runat="server">
          <HeaderTemplate><table class="info"><tr><th>Name</th><th>Value</th></tr></HeaderTemplate>
          <ItemTemplate><tr><td><%# Eval("Key") %></td><td><%# Server.HtmlEncode(Eval("Value").ToString()) %></td></tr></ItemTemplate>
          <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
        <p><asp:Button ID="btnClearCookies" runat="server" Text="Delete My Cookies" CssClass="button"
             OnClick="btnClearCookies_Click" CausesValidation="false" /></p>
      </div>

      <div class="clear"></div>

      <!-- RETRIEVE: my orders -->
      <div class="box">
        <h3>My Orders</h3>
        <asp:GridView ID="gvOrders" runat="server" AutoGenerateColumns="false" CssClass="grid-table" GridLines="None"
          EmptyDataText="You did not order anything yet.">
          <Columns>
            <asp:BoundField DataField="OrderId" HeaderText="Order #" />
            <asp:BoundField DataField="OrderDate" HeaderText="Date" DataFormatString="{0:dd/MM/yyyy hh:mm tt}" />
            <asp:BoundField DataField="Products" HeaderText="Products" HtmlEncode="true" />
            <asp:BoundField DataField="Total" HeaderText="Total (SAR)" DataFormatString="{0:0.00}" />
          </Columns>
        </asp:GridView>
      </div>
    </div>
  </section>

</asp:Content>
