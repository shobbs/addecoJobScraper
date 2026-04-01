import time
from playwright.sync_api import sync_playwright

BASE_URL = "https://www.adecco.com/en-au/jobs"

with sync_playwright() as p:
    browser = p.chromium.launch(headless=True)
    context = browser.new_context()
    page = context.new_page()
    
    print(f"Navigating to {BASE_URL}...")
    page.goto(BASE_URL, wait_until="networkidle", timeout=60000)
    time.sleep(5)
    
    # Check for consent banner
    try:
        page.locator("#onetrust-accept-btn-handler").click()
        time.sleep(2)
    except:
        pass
    
    time.sleep(3)
    
    # Try different selectors for job cards
    selectors_to_try = [
        "article",
        "[class*='card']",
        "[class*='job']",
        "[class*='listing']",
        "a[href*='/en-au/jobs/']",
        "a[href*='/en-au/job/']",
    ]
    
    for sel in selectors_to_try:
        count = page.locator(sel).count()
        print(f"Selector '{sel}': {count} elements")
    
    # Try to find pagination
    pagination_selectors = [
        "button[class*='page']",
        "[class*='pagination'] a",
        "[class*='paginator']",
        "a[rel='next']",
        "a[aria-label*='next']",
    ]
    
    print("\nPagination selectors:")
    for sel in pagination_selectors:
        count = page.locator(sel).count()
        if count > 0:
            print(f"  '{sel}': {count} elements")
            for i, el in enumerate(page.locator(sel).all()[:5]):
                print(f"    [{i}]: {el.inner_text()[:50]} -> {el.get_attribute('href') or 'no href'}")
