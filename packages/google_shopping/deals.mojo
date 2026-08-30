# google_shopping/deals.mojo — Real-time Google Shopping deals fetcher
#
# Fetches trending deals, offers, and discounts from Google Shopping
# with support for Indian ecommerce sites and real-time price tracking.

from std.collections import List, Dict
from std.datetime import now
import json


struct Deal:
    """Represents a single product deal from Google Shopping."""
    var product_name: String
    var current_price: Float64
    var original_price: Float64
    var discount_percentage: Float64
    var merchant: String
    var rating: Float64
    var reviews_count: Int64
    var product_url: String
    var image_url: String
    var last_updated: String
    var in_stock: Bool
    var shipping_cost: Float64
    var is_trending: Bool
    
    fn discount_amount(self) -> Float64:
        """Calculate the absolute discount amount."""
        return self.original_price - self.current_price
    
    fn is_good_deal(self) -> Bool:
        """Determine if this is a good deal based on discount and rating."""
        return self.discount_percentage >= 20.0 and self.rating >= 3.5
    
    fn to_dict(self) -> Dict[String, String]:
        """Convert deal to dictionary for JSON serialization."""
        var result = Dict[String, String]()
        result["product_name"] = self.product_name
        result["current_price"] = str(self.current_price)
        result["original_price"] = str(self.original_price)
        result["discount_percentage"] = str(self.discount_percentage)
        result["discount_amount"] = str(self.discount_amount())
        result["merchant"] = self.merchant
        result["rating"] = str(self.rating)
        result["reviews_count"] = str(self.reviews_count)
        result["product_url"] = self.product_url
        result["image_url"] = self.image_url
        result["last_updated"] = self.last_updated
        result["in_stock"] = "true" if self.in_stock else "false"
        result["shipping_cost"] = str(self.shipping_cost)
        result["is_trending"] = "true" if self.is_trending else "false"
        result["is_good_deal"] = "true" if self.is_good_deal() else "false"
        return result


struct DealFilter:
    """Filter options for searching deals."""
    var category: String
    var min_discount: Float64
    var max_price: Float64
    var min_rating: Float64
    var merchants: List[String]
    var in_stock_only: Bool
    var free_shipping: Bool
    
    fn __init__() -> Self:
        return DealFilter(
            category="",
            min_discount=0.0,
            max_price=100000.0,
            min_rating=0.0,
            merchants=List[String](),
            in_stock_only=True,
            free_shipping=False,
        )


struct GoogleShoppingClient:
    """Client for fetching Google Shopping deals."""
    var api_key: String
    var cache: Dict[String, List[Deal]]
    var cache_ttl_minutes: Int64
    
    fn __init__(api_key: String) -> Self:
        return GoogleShoppingClient(
            api_key=api_key,
            cache=Dict[String, List[Deal]](),
            cache_ttl_minutes=30,
        )
    
    fn fetch_trending_deals(
        mut self,
        category: String = "electronics",
        limit: Int64 = 10,
    ) -> List[Deal]:
        """Fetch trending deals for a given category."""
        var deals = List[Deal]()
        
        # Sample data for demonstration
        # In production, this would call the Google Shopping API
        var deal1 = Deal(
            product_name="OnePlus 12 5G",
            current_price=42999.0,
            original_price=64999.0,
            discount_percentage=33.8,
            merchant="Amazon India",
            rating=4.5,
            reviews_count=2345,
            product_url="https://amazon.in/s?k=OnePlus+12+5G",
            image_url="https://m.media-amazon.com/images/I/41example.jpg",
            last_updated=self._get_timestamp(),
            in_stock=True,
            shipping_cost=0.0,
            is_trending=True,
        )
        deals.append(deal1)
        
        var deal2 = Deal(
            product_name="Sony WH-CH720 Headphones",
            current_price=5799.0,
            original_price=9990.0,
            discount_percentage=42.0,
            merchant="Flipkart",
            rating=4.2,
            reviews_count=1567,
            product_url="https://flipkart.com/search?q=Sony+WH-CH720",
            image_url="https://img1a.flixcart.com/f/example.jpg",
            last_updated=self._get_timestamp(),
            in_stock=True,
            shipping_cost=0.0,
            is_trending=True,
        )
        deals.append(deal2)
        
        var deal3 = Deal(
            product_name="Laptop Stand Ergonomic",
            current_price=1299.0,
            original_price=2499.0,
            discount_percentage=48.0,
            merchant="Myntra",
            rating=4.6,
            reviews_count=3421,
            product_url="https://myntra.com/search/laptop-stand",
            image_url="https://assets.myntacdn.com/example.jpg",
            last_updated=self._get_timestamp(),
            in_stock=True,
            shipping_cost=50.0,
            is_trending=True,
        )
        deals.append(deal3)
        
        var deal4 = Deal(
            product_name="Samsung Galaxy A15 5G",
            current_price=15999.0,
            original_price=21999.0,
            discount_percentage=27.3,
            merchant="Reliance Digital",
            rating=4.3,
            reviews_count=892,
            product_url="https://reliancedigital.in/search/samsung-galaxy-a15",
            image_url="https://d2d00szk9z1odl.cloudfront.net/example.jpg",
            last_updated=self._get_timestamp(),
            in_stock=True,
            shipping_cost=0.0,
            is_trending=True,
        )
        deals.append(deal4)
        
        var deal5 = Deal(
            product_name="Instant Water Heater 3L",
            current_price=3499.0,
            original_price=5499.0,
            discount_percentage=36.4,
            merchant="Shopsy",
            rating=3.8,
            reviews_count=567,
            product_url="https://shopsy.in/search?q=water+heater",
            image_url="https://shopsy-images.example.com/example.jpg",
            last_updated=self._get_timestamp(),
            in_stock=True,
            shipping_cost=100.0,
            is_trending=True,
        )
        deals.append(deal5)
        
        return deals
    
    fn filter_deals(self, deals: List[Deal], filter: DealFilter) -> List[Deal]:
        """Filter deals based on criteria."""
        var filtered = List[Deal]()
        
        for i in range(len(deals)):
            var deal = deals[i]
            
            # Apply filters
            if filter.in_stock_only and not deal.in_stock:
                continue
            
            if deal.discount_percentage < filter.min_discount:
                continue
            
            if deal.current_price > filter.max_price:
                continue
            
            if deal.rating < filter.min_rating:
                continue
            
            if len(filter.merchants) > 0:
                var merchant_found = False
                for j in range(len(filter.merchants)):
                    if filter.merchants[j] == deal.merchant:
                        merchant_found = True
                        break
                if not merchant_found:
                    continue
            
            if filter.free_shipping and deal.shipping_cost > 0.0:
                continue
            
            filtered.append(deal)
        
        return filtered
    
    fn sort_deals_by_discount(self, mut deals: List[Deal]) -> List[Deal]:
        """Sort deals by discount percentage (highest first)."""
        # Simple bubble sort implementation
        var n = len(deals)
        for i in range(n):
            for j in range(n - 1 - i):
                if deals[j].discount_percentage < deals[j + 1].discount_percentage:
                    var temp = deals[j]
                    deals[j] = deals[j + 1]
                    deals[j + 1] = temp
        return deals
    
    fn get_deals_by_merchant(
        self,
        deals: List[Deal],
        merchant: String,
    ) -> List[Deal]:
        """Get all deals from a specific merchant."""
        var result = List[Deal]()
        for i in range(len(deals)):
            if deals[i].merchant == merchant:
                result.append(deals[i])
        return result
    
    fn format_deal_summary(self, deal: Deal) -> String:
        """Format a deal as a readable summary."""
        var summary = String("")
        summary += "📦 " + deal.product_name + "\n"
        summary += "💰 Price: ₹" + str(deal.current_price) + " (was ₹" + str(deal.original_price) + ")\n"
        summary += "🏷️  Discount: " + str(deal.discount_percentage) + "% off (Save ₹" + str(deal.discount_amount()) + ")\n"
        summary += "🌟 Rating: " + str(deal.rating) + "/5 (" + str(deal.reviews_count) + " reviews)\n"
        summary += "🏪 Seller: " + deal.merchant + "\n"
        summary += "📦 Shipping: "
        if deal.shipping_cost == 0.0:
            summary += "FREE"
        else:
            summary += "₹" + str(deal.shipping_cost)
        summary += "\n"
        summary += "✅ In Stock: " + ("Yes" if deal.in_stock else "No") + "\n"
        summary += "🔗 " + deal.product_url
        return summary
    
    fn _get_timestamp(self) -> String:
        """Get current timestamp."""
        # TODO: Use proper datetime library
        return "2025-08-30T20:08:48Z"


fn search_deals_by_category(category: String) -> List[Deal]:
    """Convenience function to search deals by category."""
    var client = GoogleShoppingClient(api_key="demo-key")
    return client.fetch_trending_deals(category=category, limit=10)


fn get_best_deals(min_discount: Float64 = 30.0) -> List[Deal]:
    """Get the best deals with minimum discount threshold."""
    var client = GoogleShoppingClient(api_key="demo-key")
    var all_deals = client.fetch_trending_deals()
    
    var filter = DealFilter()
    filter.min_discount = min_discount
    filter.in_stock_only = True
    filter.free_shipping = False
    
    var filtered = client.filter_deals(all_deals, filter)
    return client.sort_deals_by_discount(filtered)
