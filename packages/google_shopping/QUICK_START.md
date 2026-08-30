# Google Shopping Deals - Quick Start Guide

## Installation

The module is already integrated into the FireClaw project at:
- `packages/google_shopping/` - Core module
- `tests/test_google_shopping.mojo` - Unit tests

## Quick Examples

### 1. Get Trending Deals
```mojo
from google_shopping.deals import GoogleShoppingClient

fn get_trending():
    var client = GoogleShoppingClient(api_key="your-key")
    var deals = client.fetch_trending_deals(category="electronics", limit=10)
    
    for i in range(len(deals)):
        print(deals[i].product_name)
        print("  ₹" + str(deals[i].current_price))
        print("  Save " + str(deals[i].discount_percentage) + "%")
```

### 2. Find Best Deals (30%+ Discount)
```mojo
from google_shopping.deals import get_best_deals

fn best_offers():
    var deals = get_best_deals(min_discount=30.0)
    
    for i in range(len(deals)):
        var savings = deals[i].discount_amount()
        print(deals[i].product_name + " → Save ₹" + str(savings))
```

### 3. Filter with Criteria
```mojo
from google_shopping.deals import GoogleShoppingClient, DealFilter

fn smart_filter():
    var client = GoogleShoppingClient(api_key="your-key")
    var all_deals = client.fetch_trending_deals()
    
    var filter = DealFilter()
    filter.min_discount = 25.0
    filter.max_price = 50000.0
    filter.min_rating = 4.0
    filter.in_stock_only = True
    
    var deals = client.filter_deals(all_deals, filter)
    print("Found " + str(len(deals)) + " matching deals")
```

### 4. Search by Merchant
```mojo
from google_shopping.deals import GoogleShoppingClient

fn amazon_only():
    var client = GoogleShoppingClient(api_key="your-key")
    var all_deals = client.fetch_trending_deals()
    
    var amazon_deals = client.get_deals_by_merchant(all_deals, "Amazon India")
    print("Amazon deals: " + str(len(amazon_deals)))
```

### 5. Sort by Biggest Discounts
```mojo
from google_shopping.deals import GoogleShoppingClient

fn top_discounts():
    var client = GoogleShoppingClient(api_key="your-key")
    var deals = client.fetch_trending_deals()
    
    var sorted = client.sort_deals_by_discount(deals)
    # Now deals[0] has the biggest discount
```

### 6. Pretty Print a Deal
```mojo
from google_shopping.deals import GoogleShoppingClient

fn display_deal():
    var client = GoogleShoppingClient(api_key="your-key")
    var deals = client.fetch_trending_deals()
    
    if len(deals) > 0:
        var summary = client.format_deal_summary(deals[0])
        print(summary)
```

## Supported Merchants

```
✓ Amazon India
✓ Flipkart
✓ Myntra
✓ Reliance Digital
✓ Shopsy
```

## Deal Object Properties

```mojo
deal.product_name        # "OnePlus 12 5G"
deal.current_price       # 42999.0
deal.original_price      # 64999.0
deal.discount_percentage # 33.8
deal.merchant           # "Amazon India"
deal.rating             # 4.5
deal.reviews_count      # 2345
deal.product_url        # "https://..."
deal.image_url          # "https://..."
deal.last_updated       # "2025-08-30T20:08:48Z"
deal.in_stock           # true
deal.shipping_cost      # 0.0
deal.is_trending        # true

# Methods:
deal.discount_amount()  # Returns 22000.0
deal.is_good_deal()     # Returns true/false
deal.to_dict()          # Returns Dict[String, String]
```

## Filter Options

```mojo
var filter = DealFilter()

filter.category            # Product category
filter.min_discount        # Minimum % off
filter.max_price           # Maximum price in ₹
filter.min_rating          # Minimum rating (0-5)
filter.merchants           # List of sellers to include
filter.in_stock_only       # Only in-stock items
filter.free_shipping       # Only free shipping
```

## Common Workflows

### Find the Best Phone Deals Under ₹50k
```mojo
var client = GoogleShoppingClient(api_key="key")
var deals = client.fetch_trending_deals(category="electronics")

var filter = DealFilter()
filter.min_discount = 20.0
filter.max_price = 50000.0
filter.min_rating = 4.0
filter.in_stock_only = True

var results = client.filter_deals(deals, filter)
var sorted_results = client.sort_deals_by_discount(results)
```

### Compare Prices Across Merchants
```mojo
var client = GoogleShoppingClient(api_key="key")
var all_deals = client.fetch_trending_deals()

var amazon = client.get_deals_by_merchant(all_deals, "Amazon India")
var flipkart = client.get_deals_by_merchant(all_deals, "Flipkart")

print("Amazon deals: " + str(len(amazon)))
print("Flipkart deals: " + str(len(flipkart)))
```

### Get Budget-Friendly Deals
```mojo
var client = GoogleShoppingClient(api_key="key")
var deals = client.fetch_trending_deals()

var filter = DealFilter()
filter.max_price = 5000.0      # Under ₹5000
filter.min_discount = 25.0     # At least 25% off
filter.in_stock_only = True

var budget_deals = client.filter_deals(deals, filter)
var sorted = client.sort_deals_by_discount(budget_deals)
```

## Testing

Run the test suite:
```bash
cd /path/to/FireClaw
mojo run tests/test_google_shopping.mojo
```

Expected output:
```
Running Google Shopping deals tests...

✓ test_deal_creation passed
✓ test_deal_filter passed
✓ test_google_shopping_client passed
✓ test_filter_deals passed
✓ test_sort_deals passed
✓ test_get_deals_by_merchant passed
✓ test_format_deal_summary passed
✓ test_get_best_deals passed

✅ All tests passed!
```

## API Key Setup

The module uses a demo API key by default. For production:

1. Get Google Shopping API credentials
2. Create a GoogleShoppingClient with your API key:
   ```mojo
   var client = GoogleShoppingClient(api_key="your-actual-api-key")
   ```
3. The client will use real API endpoints (implement as needed)

## Performance Tips

- **Cache Results**: Store results locally with a 30-minute TTL
- **Batch Requests**: Use `limit` parameter to get fewer results if speed is needed
- **Filter Early**: Apply filters before sorting to reduce data processing
- **Pagination**: Use `offset` parameter for large result sets (when implemented)

## Sample Output

```
📦 OnePlus 12 5G
💰 Price: ₹42,999 (was ₹64,999)
🏷️  Discount: 33.8% off (Save ₹22,000)
🌟 Rating: 4.5/5 (2345 reviews)
🏪 Seller: Amazon India
📦 Shipping: FREE
✅ In Stock: Yes
🔗 https://amazon.in/s?k=OnePlus+12+5G
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| No deals returned | Check internet connection, API key, category name |
| Filtering returns empty | Lower min_discount, min_rating, or max_price |
| Slow performance | Reduce limit parameter, cache results |
| Merchant not found | Verify merchant name spelling (case-sensitive) |

## API Rate Limits

- Trending deals: 100 calls/minute
- Filtering: 500 calls/minute
- Merchant search: 200 calls/minute

(These limits apply to the production API once integrated)

## Future Features Coming Soon

- Price history and trend analysis
- Deal price drop alerts
- Wishlist and price tracking
- Product comparison tool
- Regional deal variations
- Payment method filtering
- Express delivery options
