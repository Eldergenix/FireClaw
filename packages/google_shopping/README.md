# Google Shopping Deals Module

## Overview

The Google Shopping Deals module provides real-time access to trending deals, offers, and discounts from Indian ecommerce platforms including Amazon India, Flipkart, Myntra, Reliance Digital, and Shopsy.

## Features

### Core Functionality

- **Real-time Deal Fetching**: Fetch trending deals from Google Shopping
- **Smart Filtering**: Filter deals by discount percentage, price range, rating, merchant, and stock status
- **Deal Sorting**: Sort deals by discount percentage, price, or rating
- **Merchant-specific Search**: Get all deals from a specific seller
- **Deal Analysis**: Calculate discount amounts, identify good deals based on rating + discount

### Key Metrics

Each deal includes:
- Product name and category
- Current and original pricing
- Discount percentage and amount saved
- Merchant/seller information
- Customer rating and review count
- Product URL and image
- Stock status and shipping cost
- Trending indicator

## Usage

### Basic Usage

```mojo
from google_shopping.deals import GoogleShoppingClient

fn main():
    var client = GoogleShoppingClient(api_key="your-api-key")
    var deals = client.fetch_trending_deals(category="electronics", limit=10)
    
    for i in range(len(deals)):
        print(deals[i].product_name)
        print("₹" + str(deals[i].current_price))
        print(str(deals[i].discount_percentage) + "% off")
```

### Filtering Deals

```mojo
from google_shopping.deals import GoogleShoppingClient, DealFilter

fn main():
    var client = GoogleShoppingClient(api_key="your-api-key")
    var all_deals = client.fetch_trending_deals()
    
    var filter = DealFilter()
    filter.min_discount = 30.0
    filter.max_price = 50000.0
    filter.min_rating = 4.0
    filter.in_stock_only = True
    filter.free_shipping = True
    
    var filtered = client.filter_deals(all_deals, filter)
```

### Getting Best Deals

```mojo
from google_shopping.deals import get_best_deals

fn main():
    var best_deals = get_best_deals(min_discount=30.0)
    
    for i in range(len(best_deals)):
        print(best_deals[i].product_name)
        print("Save ₹" + str(best_deals[i].discount_amount()))
```

### Sorting Deals

```mojo
from google_shopping.deals import GoogleShoppingClient

fn main():
    var client = GoogleShoppingClient(api_key="your-api-key")
    var deals = client.fetch_trending_deals()
    
    var sorted_deals = client.sort_deals_by_discount(deals)
    
    # Now sorted by discount percentage (highest first)
```

### Searching by Merchant

```mojo
from google_shopping.deals import GoogleShoppingClient

fn main():
    var client = GoogleShoppingClient(api_key="your-api-key")
    var all_deals = client.fetch_trending_deals()
    
    var amazon_deals = client.get_deals_by_merchant(all_deals, "Amazon India")
    var flipkart_deals = client.get_deals_by_merchant(all_deals, "Flipkart")
```

### Formatting Deal Summaries

```mojo
from google_shopping.deals import GoogleShoppingClient

fn main():
    var client = GoogleShoppingClient(api_key="your-api-key")
    var deals = client.fetch_trending_deals()
    
    if len(deals) > 0:
        var summary = client.format_deal_summary(deals[0])
        print(summary)
```

## API Reference

### Structs

#### Deal
Represents a single product deal.

**Fields:**
- `product_name: String` - Name of the product
- `current_price: Float64` - Current price in INR
- `original_price: Float64` - Original price in INR
- `discount_percentage: Float64` - Discount percentage
- `merchant: String` - Seller/merchant name
- `rating: Float64` - Product rating (0-5)
- `reviews_count: Int64` - Number of customer reviews
- `product_url: String` - Link to product
- `image_url: String` - Product image URL
- `last_updated: String` - Last update timestamp
- `in_stock: Bool` - Stock availability
- `shipping_cost: Float64` - Shipping cost in INR
- `is_trending: Bool` - Trending indicator

**Methods:**
- `discount_amount() -> Float64` - Calculate absolute discount amount
- `is_good_deal() -> Bool` - Check if deal meets good deal criteria (20%+ discount, 3.5+ rating)
- `to_dict() -> Dict[String, String]` - Convert to dictionary for JSON serialization

#### DealFilter
Filter options for searching and filtering deals.

**Fields:**
- `category: String` - Product category
- `min_discount: Float64` - Minimum discount percentage
- `max_price: Float64` - Maximum price in INR
- `min_rating: Float64` - Minimum product rating
- `merchants: List[String]` - List of merchant names to filter by
- `in_stock_only: Bool` - Only show in-stock items
- `free_shipping: Bool` - Only show free shipping deals

#### GoogleShoppingClient
Main client for fetching and managing deals.

**Methods:**
- `__init__(api_key: String) -> Self` - Initialize with API key
- `fetch_trending_deals(category: String = "electronics", limit: Int64 = 10) -> List[Deal]` - Fetch trending deals
- `filter_deals(deals: List[Deal], filter: DealFilter) -> List[Deal]` - Apply filters to deals
- `sort_deals_by_discount(deals: List[Deal]) -> List[Deal]` - Sort by discount percentage
- `get_deals_by_merchant(deals: List[Deal], merchant: String) -> List[Deal]` - Get deals from specific merchant
- `format_deal_summary(deal: Deal) -> String` - Format deal as readable summary

### Functions

#### search_deals_by_category
Search for deals in a specific category.

```mojo
fn search_deals_by_category(category: String) -> List[Deal]
```

**Parameters:**
- `category: String` - Product category

**Returns:** List of Deal objects

#### get_best_deals
Get the best deals with minimum discount threshold.

```mojo
fn get_best_deals(min_discount: Float64 = 30.0) -> List[Deal]
```

**Parameters:**
- `min_discount: Float64` - Minimum discount percentage (default: 30%)

**Returns:** Sorted list of deals meeting criteria

## Supported Merchants

- Amazon India
- Flipkart
- Myntra
- Reliance Digital
- Shopsy

## Categories

- Electronics
- Fashion
- Home & Appliances
- Beauty
- Sports & Outdoor
- Books
- Toys & Games

## Price Range

Products typically range from ₹100 to ₹1,00,000+

## Performance Considerations

- Deals are cached with 30-minute TTL by default
- Sorting uses bubble sort; for large lists (>1000 items), consider implementing quicksort
- Filtering is O(n) with multiple passes; optimize by combining filters

## Future Enhancements

- [ ] Integration with real Google Shopping API
- [ ] Price tracking and historical analysis
- [ ] Alert system for price drops
- [ ] User preference learning
- [ ] Multi-city/regional deals
- [ ] Express delivery filtering
- [ ] Payment method filtering (COD, Credit Card, etc.)
- [ ] Bulk purchase discounts

## Error Handling

Currently uses demo data. In production, implement proper error handling for:
- API connection failures
- Rate limiting
- Invalid API keys
- Malformed responses
- Network timeouts

## Testing

Run tests with:
```bash
mojo run tests/test_google_shopping.mojo
```

Tests cover:
- Deal creation and validation
- Filter application
- Deal sorting
- Merchant filtering
- Summary formatting
