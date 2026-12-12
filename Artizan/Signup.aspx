<%@ Page Title="Artizan - Sign Up" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Signup.aspx.cs" Inherits="SignupPage" %>

<asp:Content ID="Head" ContentPlaceHolderID="head" runat="server">
  <style type="text/css">
    .banner { background-image: url(images/workshop.jpg); }
    .form-box { width: 50%; margin-left: 25%; }
  </style>
</asp:Content>

<asp:Content ID="Main" ContentPlaceHolderID="main" runat="server">

  <div class="banner" id="top" onclick="changeLoginBanner()">
    <div class="layer"></div>
    <div class="content banner-text">
      <h1 id="bannerTitle">Join Artizan</h1>
      <p id="bannerLine">Create a free account as a customer or as a seller.</p>
    </div>
  </div>

  <section class="box form-box">
    <h2 class="center">Create Account</h2>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg error">
      <asp:Literal ID="litMessage" runat="server" />
    </asp:Panel>

    <asp:ValidationSummary ID="summary" runat="server" CssClass="msg error" HeaderText="Please fix these fields:" />

    <p>Account type:</p>
    <asp:RadioButtonList ID="rblRole" runat="server" ClientIDMode="Static" RepeatLayout="Flow">
      <asp:ListItem Value="Customer" Selected="True">I want to buy products</asp:ListItem>
      <asp:ListItem Value="Seller">I want to sell my products</asp:ListItem>
    </asp:RadioButtonList>

    <p>
      <label>Full name:<br>
        <asp:TextBox ID="txtName" runat="server" ClientIDMode="Static" MaxLength="50" Columns="45" />
      </label>
      <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName"
        ErrorMessage="Full name" Text="*" CssClass="error" />
    </p>
    <p>
      <label>Email:<br>
        <asp:TextBox ID="txtEmail" runat="server" ClientIDMode="Static" TextMode="Email"
          placeholder="name@example.com" MaxLength="100" Columns="45" />
      </label>
      <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail"
        ErrorMessage="Email" Text="*" CssClass="error" Display="Dynamic" />
      <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ErrorMessage="Email is not valid"
        Text="Not a valid email" CssClass="error" Display="Dynamic" />
    </p>
    <p>
      <label>Mobile number:<br>
        <asp:TextBox ID="txtPhone" runat="server" ClientIDMode="Static" placeholder="05XXXXXXXX" MaxLength="10" Columns="45" />
      </label>
      <asp:RequiredFieldValidator ID="rfvPhone" runat="server" ControlToValidate="txtPhone"
        ErrorMessage="Mobile number" Text="*" CssClass="error" Display="Dynamic" />
      <asp:RegularExpressionValidator ID="revPhone" runat="server" ControlToValidate="txtPhone"
        ValidationExpression="^05[0-9]{8}$" ErrorMessage="Mobile must be like 05XXXXXXXX"
        Text="Must be like 05XXXXXXXX" CssClass="error" Display="Dynamic" />
    </p>
    <p>
      <label>Region:<br>
        <asp:DropDownList ID="ddlRegion" runat="server">
          <asp:ListItem>Makkah</asp:ListItem>
          <asp:ListItem>Riyadh</asp:ListItem>
          <asp:ListItem>Eastern Province</asp:ListItem>
          <asp:ListItem>Madinah</asp:ListItem>
          <asp:ListItem>Other</asp:ListItem>
        </asp:DropDownList>
      </label>
    </p>
    <p>
      <label>Password:<br>
        <asp:TextBox ID="txtPassword" runat="server" ClientIDMode="Static" TextMode="Password" Columns="45"
          onkeyup="passwordStrength()" />
      </label>
      <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword"
        ErrorMessage="Password" Text="*" CssClass="error" Display="Dynamic" />
      <asp:RegularExpressionValidator ID="revPassword" runat="server" ControlToValidate="txtPassword"
        ValidationExpression="^.{6,}$" ErrorMessage="Password must be at least 6 characters"
        Text="At least 6 characters" CssClass="error" Display="Dynamic" />
      <br><span id="strength" class="small"></span>
    </p>
    <p>
      <label>Confirm password:<br>
        <asp:TextBox ID="txtPassword2" runat="server" ClientIDMode="Static" TextMode="Password" Columns="45" />
      </label>
      <asp:CompareValidator ID="cvPassword" runat="server" ControlToValidate="txtPassword2"
        ControlToCompare="txtPassword" ErrorMessage="Passwords do not match"
        Text="Passwords do not match" CssClass="error" Display="Dynamic" />
    </p>
    <p>
      <asp:CheckBox ID="chkTerms" runat="server" ClientIDMode="Static" Text="I agree to the terms" />
      <asp:CustomValidator ID="cvTerms" runat="server" ErrorMessage="You must agree to the terms"
        Text="*" CssClass="error" ClientValidationFunction="checkTerms" OnServerValidate="cvTerms_ServerValidate" />
    </p>
    <p>
      <asp:Button ID="btnSignup" runat="server" Text="Sign Up" CssClass="button"
        OnClientClick="return validateSignup();" OnClick="btnSignup_Click" />
      <input type="reset" value="Clear" class="button">
    </p>

    <p class="center">Already have an account? <a href="Login.aspx">Log in</a></p>
  </section>

</asp:Content>
