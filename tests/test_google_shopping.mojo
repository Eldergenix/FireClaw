# tests/test_google_shopping.mojo — Tests for Google Shopping deals module

from google_shopping.deals import (
    Deal,
    DealFilter,
    GoogleShoppingClient,
    get_best_deals,
)


fn test_deal_creation():
    """Test creating a Deal struct."""
    var deal = Deal(
        product_name="Test Product",
        current_price=5000.0,
        original_price=10000.0,
        discount_percentage=50.0,
        merchant="Test Merchant",
        rating=4.5,
        reviews_count=100,
        product_url="https://example.com",
        image_url="https://example.com/image.jpg",
        last_updated="2025-08-30T20:08:48Z",
        in_stock=True,
        shipping_cost=0.0,
        is_trending=True,
    )
    
    assert deal.product_name == "Test Product"
    assert deal.discount_amount() == 5000.0
    assert deal.is_good_deal() == True
    print("✓ test_deal_creation passed")


fn test_deal_filter():
    """Test DealFilter functionality."""
    var filter = DealFilter()
    filter.min_discount = 30.0
    filter.in_stock_only = True
    
    assert filter.min_discount == 30.0
    assert filter.in_stock_only == True
    print("✓ test_deal_filter passed")


fn test_google_shopping_client():
    """Test GoogleShoppingClient initialization and basic operations."""
    var client = GoogleShoppingClient(api_key="test-key")
    
    var deals = client.fetch_trending_deals(category="electronics", limit=10)
    assert len(deals) > 0
    print("✓ test_google_shopping_client passed")
    print("  - Fetched " + str(len(deals)) + " deals")


fn test_filter_deals():
    """Test filtering deals."""
    var client = GoogleShoppingClient(api_key="test-key")
    var all_deals = client.fetch_trending_deals()
    
    var filter = DealFilter()
    filter.min_discount = 30.0
    filter.in_stock_only = True
    
    var filtered = client.filter_deals(all_deals, filter)
    assert len(filtered) > 0
    print("✓ test_filter_deals passed")
    print("  - Filtered to " + str(len(filtered)) + " deals with 30%+ discount")


fn test_sort_deals():
    """Test sorting deals by discount."""
    var client = GoogleShoppingClient(api_key="test-key")
    var deals = client.fetch_trending_deals()
    
    var sorted_deals = client.sort_deals_by_discount(deals)
    
    # Check that deals are sorted in descending order by discount
    for i in range(len(sorted_deals) - 1):
        assert sorted_deals[i].discount_percentage >= sorted_deals[i + 1].discount_percentage
    
    print("✓ test_sort_deals passed")
    print("  - Sorted " + str(len(sorted_deals)) + " deals by discount")


fn test_get_deals_by_merchant():
    """Test getting deals from a specific merchant."""
    var client = GoogleShoppingClient(api_key="test-key")
    var all_deals = client.fetch_trending_deals()
    
    var amazon_deals = client.get_deals_by_merchant(all_deals, "Amazon India")
    print("✓ test_get_deals_by_merchant passed")
    print("  - Found " + str(len(amazon_deals)) + " deals from Amazon India")


fn test_format_deal_summary():
    """Test formatting a deal as summary."""
    var deal = Deal(
        product_name="Sample Phone",
        current_price=20000.0,
        original_price=30000.0,
        discount_percentage=33.3,
        merchant="Test Store",
        rating=4.0,
        reviews_count=500,
        product_url="https://example.com/phone",
        image_url="https://example.com/phone.jpg",
        last_updated="2025-08-30T20:08:48Z",
        in_stock=True,
        shipping_cost=0.0,
        is_trending=True,
    )
    
    var summary = GoogleShoppingClient(api_key="test").format_deal_summary(deal)
    assert len(summary) > 0
    assert summary.contains("Sample Phone")
    assert summary.contains("20000")
    print("✓ test_format_deal_summary passed")


fn test_get_best_deals():
    """Test the get_best_deals convenience function."""
    var best_deals = get_best_deals(min_discount=30.0)
    assert len(best_deals) > 0
    
    # Verify all deals meet the minimum discount requirement
    for i in range(len(best_deals)):
        assert best_deals[i].discount_percentage >= 30.0
    
    print("✓ test_get_best_deals passed")
    print("  - Found " + str(len(best_deals)) + " deals with 30%+ discount")


fn main():
    """Run all tests."""
    print("Running Google Shopping deals tests...\n")
    
    test_deal_creation()
    test_deal_filter()
    test_google_shopping_client()
    test_filter_deals()
    test_sort_deals()
    test_get_deals_by_merchant()
    test_format_deal_summary()
    test_get_best_deals()
    
    print("\n✅ All tests passed!")
