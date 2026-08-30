# google_shopping/__init__.mojo — Package initialization

from .deals import (
    Deal,
    DealFilter,
    GoogleShoppingClient,
    search_deals_by_category,
    get_best_deals,
)

__all__ = [
    "Deal",
    "DealFilter", 
    "GoogleShoppingClient",
    "search_deals_by_category",
    "get_best_deals",
]
