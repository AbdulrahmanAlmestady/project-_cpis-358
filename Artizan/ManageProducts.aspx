<%@ Page Title="Artizan - Manage Products" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="ManageProducts.aspx.cs" Inherits="ManageProductsPage" %>

<asp:Content ID="Head" ContentPlaceHolderID="head" runat="server">
  <style type="text/css">
    .two-cols { overflow: hidden; }
    .two-cols > div { float: left; width: 48%; margin-right: 2%; }
    .form-box input[type=text], .form-box input[type=number], .form-box select, .form-box textarea { width: 90%; }
  </style>
</asp:Content>

<asp:Content ID="Main" ContentPlaceHolderID="main" runat="server">

  <section class="part">
    <div class="content">
      <h2 class="center">Seller Dashboard</h2>
      <p class="center">Welcome <strong><asp:Literal ID="litSeller" runat="server" /></strong>.
        Here you can add, edit, delete and search your products.</p>

      <!-- small numbers about the seller products -->
      <div class="stats-row">
        <div class="stat"><strong><asp:Literal ID="litCount" runat="server" Text="0" /></strong><span>Products</span></div>
        <div class="stat"><strong><asp:Literal ID="litStock" runat="server" Text="0" /></strong><span>Items in stock</span></div>
        <div class="stat"><strong><asp:Literal ID="litValue" runat="server" Text="0" /></strong><span>Stock value (SAR)</span></div>
        <div class="stat"><strong><asp:Literal ID="litSold" runat="server" Text="0" /></strong><span>Items sold</span></div>
      </div>

      <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg">
        <asp:Literal ID="litMessage" runat="server" />
      </asp:Panel>

      <!-- INSERT form -->
      <div class="box form-box wide" id="addForm">
        <h3>Add a New Product</h3>
        <div class="two-cols">
          <div>
            <p><label>Product name:<br>
              <asp:TextBox ID="txtName" runat="server" MaxLength="80" /></label>
              <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName"
                ErrorMessage="Name is required" CssClass="error" Display="Dynamic" ValidationGroup="add" /></p>

            <p><label>Category:<br>
              <asp:DropDownList ID="ddlCategory" runat="server">
                <asp:ListItem>Pottery</asp:ListItem>
                <asp:ListItem>Home Decor</asp:ListItem>
                <asp:ListItem>Textiles</asp:ListItem>
                <asp:ListItem>Food</asp:ListItem>
                <asp:ListItem>Perfumes</asp:ListItem>
                <asp:ListItem>Other</asp:ListItem>
              </asp:DropDownList></label></p>

            <p><label>Price (SAR):<br>
              <asp:TextBox ID="txtPrice" runat="server" TextMode="Number" step="0.01" /></label>
              <asp:RequiredFieldValidator ID="rfvPrice" runat="server" ControlToValidate="txtPrice"
                ErrorMessage="Price is required" CssClass="error" Display="Dynamic" ValidationGroup="add" />
              <asp:RangeValidator ID="rvPrice" runat="server" ControlToValidate="txtPrice" Type="Double"
                MinimumValue="0.5" MaximumValue="100000" ErrorMessage="Price must be more than 0"
                CssClass="error" Display="Dynamic" ValidationGroup="add" /></p>

            <p><label>Stock:<br>
              <asp:TextBox ID="txtStock" runat="server" TextMode="Number" Text="1" /></label>
              <asp:RangeValidator ID="rvStock" runat="server" ControlToValidate="txtStock" Type="Integer"
                MinimumValue="0" MaximumValue="10000" ErrorMessage="Stock must be 0 or more"
                CssClass="error" Display="Dynamic" ValidationGroup="add" /></p>
          </div>
          <div>
            <p><label>Photo (jpg or png, max 2 MB):<br>
              <asp:FileUpload ID="fuImage" runat="server" accept=".jpg,.jpeg,.png" onchange="previewPhoto(this)" /></label></p>
            <p><label>or choose a ready photo:<br>
              <asp:DropDownList ID="ddlImage" runat="server" onchange="showChosenPhoto(this)">
                <asp:ListItem Value="images/pottery.jpg">Pottery</asp:ListItem>
                <asp:ListItem Value="images/products.jpg">Products</asp:ListItem>
                <asp:ListItem Value="images/workshop.jpg">Workshop</asp:ListItem>
              </asp:DropDownList></label></p>
            <p><img id="photoPreview" src="images/pottery.jpg" alt="preview" class="preview"></p>
            <p><label>Description:<br>
              <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="3" MaxLength="300" /></label></p>
          </div>
        </div>
        <p class="center">
          <asp:Button ID="btnAdd" runat="server" Text="Add Product" CssClass="button" OnClick="btnAdd_Click" ValidationGroup="add" />
        </p>
      </div>

      <!-- SEARCH -->
      <asp:Panel ID="pnlSearch" runat="server" CssClass="box search-bar" DefaultButton="btnSearch">
        <label>Search my products:
          <asp:TextBox ID="txtSearch" runat="server" placeholder="name or category" />
        </label>
        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="button" OnClick="btnSearch_Click" CausesValidation="false" />
        <asp:Button ID="btnShowAll" runat="server" Text="Show All" CssClass="button" OnClick="btnShowAll_Click" CausesValidation="false" />
      </asp:Panel>

      <!-- RETRIEVE + UPDATE + DELETE -->
      <asp:GridView ID="gvProducts" runat="server" AutoGenerateColumns="false" DataKeyNames="ProductId"
        CssClass="grid-table" GridLines="None" EmptyDataText="You do not have products yet."
        OnRowEditing="gvProducts_RowEditing" OnRowCancelingEdit="gvProducts_RowCancelingEdit"
        OnRowUpdating="gvProducts_RowUpdating" OnRowDeleting="gvProducts_RowDeleting">
        <Columns>
          <asp:TemplateField HeaderText="Photo">
            <ItemTemplate><img src='<%# Eval("ImageUrl") %>' alt="" class="thumb"></ItemTemplate>
          </asp:TemplateField>

          <asp:TemplateField HeaderText="Name">
            <ItemTemplate><%# Server.HtmlEncode(Eval("Name").ToString()) %></ItemTemplate>
            <EditItemTemplate>
              <asp:TextBox ID="txtEditName" runat="server" Text='<%# Bind("Name") %>' MaxLength="80" />
              <asp:RequiredFieldValidator ID="rfvEditName" runat="server" ControlToValidate="txtEditName"
                Text="*" CssClass="error" ValidationGroup="edit" />
            </EditItemTemplate>
          </asp:TemplateField>

          <asp:TemplateField HeaderText="Category">
            <ItemTemplate><%# Server.HtmlEncode(Eval("Category").ToString()) %></ItemTemplate>
            <EditItemTemplate>
              <asp:TextBox ID="txtEditCategory" runat="server" Text='<%# Bind("Category") %>' MaxLength="40" Columns="10" />
            </EditItemTemplate>
          </asp:TemplateField>

          <asp:TemplateField HeaderText="Price">
            <ItemTemplate><%# Eval("Price", "{0:0.00}") %></ItemTemplate>
            <EditItemTemplate>
              <asp:TextBox ID="txtEditPrice" runat="server" Text='<%# Bind("Price", "{0:0.00}") %>' Columns="6" />
              <asp:RangeValidator ID="rvEditPrice" runat="server" ControlToValidate="txtEditPrice" Type="Double"
                MinimumValue="0.5" MaximumValue="100000" Text="!" CssClass="error" ValidationGroup="edit" />
            </EditItemTemplate>
          </asp:TemplateField>

          <asp:TemplateField HeaderText="Stock">
            <ItemTemplate><%# Eval("Stock") %></ItemTemplate>
            <EditItemTemplate>
              <asp:TextBox ID="txtEditStock" runat="server" Text='<%# Bind("Stock") %>' Columns="4" />
              <asp:RangeValidator ID="rvEditStock" runat="server" ControlToValidate="txtEditStock" Type="Integer"
                MinimumValue="0" MaximumValue="10000" Text="!" CssClass="error" ValidationGroup="edit" />
            </EditItemTemplate>
          </asp:TemplateField>

          <asp:TemplateField HeaderText="Description">
            <ItemTemplate><span class="small"><%# Server.HtmlEncode(Eval("Description").ToString()) %></span></ItemTemplate>
            <EditItemTemplate>
              <asp:TextBox ID="txtEditDescription" runat="server" Text='<%# Bind("Description") %>' TextMode="MultiLine" Rows="2" />
            </EditItemTemplate>
          </asp:TemplateField>

          <asp:TemplateField>
            <ItemTemplate>
              <asp:LinkButton ID="btnEdit" runat="server" CommandName="Edit" CausesValidation="false">Edit</asp:LinkButton> |
              <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete" CausesValidation="false"
                OnClientClick="return confirm('Delete this product?');">Delete</asp:LinkButton>
            </ItemTemplate>
            <EditItemTemplate>
              <asp:LinkButton ID="btnUpdate" runat="server" CommandName="Update" ValidationGroup="edit">Save</asp:LinkButton> |
              <asp:LinkButton ID="btnCancel" runat="server" CommandName="Cancel" CausesValidation="false">Cancel</asp:LinkButton>
            </EditItemTemplate>
          </asp:TemplateField>
        </Columns>
      </asp:GridView>

    </div>
  </section>

</asp:Content>
