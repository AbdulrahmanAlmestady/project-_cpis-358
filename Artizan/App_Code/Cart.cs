using System;
using System.Collections.Generic;
using System.Web;

/// <summary>
/// One product inside the shopping cart.
/// </summary>
[Serializable]
public class CartItem
{
    public int ProductId { get; set; }
    public string Name { get; set; }
    public decimal Price { get; set; }
    public int Quantity { get; set; }
    public string ImageUrl { get; set; }

    public decimal LineTotal
    {
        get { return Price * Quantity; }
    }
}

/// <summary>
/// The shopping cart is saved in the Session,
/// so every visitor has his own cart until he leaves the site.
/// </summary>
public static class Cart
{
    private const string Key = "Cart";

    public static List<CartItem> Items
    {
        get
        {
            List<CartItem> items = HttpContext.Current.Session[Key] as List<CartItem>;
            if (items == null)
            {
                items = new List<CartItem>();
                HttpContext.Current.Session[Key] = items;
            }
            return items;
        }
    }

    public static void Add(int productId, string name, decimal price, string imageUrl)
    {
        foreach (CartItem item in Items)
        {
            if (item.ProductId == productId)
            {
                item.Quantity++;
                return;
            }
        }
        Items.Add(new CartItem { ProductId = productId, Name = name, Price = price, Quantity = 1, ImageUrl = imageUrl });
    }

    public static void Remove(int productId)
    {
        Items.RemoveAll(i => i.ProductId == productId);
    }

    public static void Clear()
    {
        HttpContext.Current.Session.Remove(Key);
    }

    public static int Count
    {
        get
        {
            int count = 0;
            foreach (CartItem item in Items) count += item.Quantity;
            return count;
        }
    }

    public static decimal Total
    {
        get
        {
            decimal total = 0;
            foreach (CartItem item in Items) total += item.LineTotal;
            return total;
        }
    }
}
