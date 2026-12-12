<%@ Page Title="Artizan - Login" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Login.aspx.cs" Inherits="LoginPage" %>

<asp:Content ID="Head" ContentPlaceHolderID="head" runat="server">
  <style type="text/css">
    .banner { background-image: url(images/pottery.jpg); }
  </style>
</asp:Content>

<asp:Content ID="Main" ContentPlaceHolderID="main" runat="server">

  <!-- photo: click it to change the picture and the text -->
  <div class="banner" id="top" onclick="changeLoginBanner()">
    <div class="layer"></div>
    <div class="content banner-text">
      <h1 id="bannerTitle">Welcome Back</h1>
      <p id="bannerLine">Log in to your Artizan account.</p>
    </div>
  </div>

  <!-- form -->
  <section class="box form-box">
    <h2 class="center">Log In</h2>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg">
      <asp:Literal ID="litMessage" runat="server" />
    </asp:Panel>

    <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnLogin">
      <p>
        <label>Email:<br>
          <asp:TextBox ID="txtEmail" runat="server" ClientIDMode="Static" TextMode="Email"
            placeholder="name@example.com" Columns="40" />
        </label><br>
        <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail"
          ErrorMessage="Email is required" CssClass="error" Display="Dynamic" />
      </p>
      <p>
        <label>Password:<br>
          <asp:TextBox ID="txtPassword" runat="server" ClientIDMode="Static" TextMode="Password" Columns="40" />
        </label><br>
        <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword"
          ErrorMessage="Password is required" CssClass="error" Display="Dynamic" />
      </p>
      <p>
        <%-- if checked, the email is saved in a cookie for 7 days --%>
        <asp:CheckBox ID="chkRemember" runat="server" Text="Remember me" />
      </p>
      <p>
        <asp:Button ID="btnLogin" runat="server" Text="Log In" CssClass="button"
          OnClientClick="return validateLogin();" OnClick="btnLogin_Click" />
        <input type="reset" value="Clear" class="button">
      </p>
    </asp:Panel>

    <p class="center">New to Artizan? <a href="Signup.aspx">Create an account</a></p>
    <p class="center small">Demo seller: seller@artizan.com / Artizan123</p>
  </section>

</asp:Content>
