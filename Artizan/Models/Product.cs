namespace Artizan.Models
{
    // a handmade product made by a home-based family
    public class Product
    {
        public int id { get; set; }
        public string name { get; set; }
        public string family { get; set; }
        public string category { get; set; }
        public int price { get; set; }
        public string description { get; set; }

        public Product()
        {
            name = "";
            family = "";
            category = "";
            description = "";
        }
    }
}
