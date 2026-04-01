import time
from playwright.sync_api import sync_playwright

BASE_URL = "https://www.adecco.com/en-nz/jobs"

with sync_playwright() as p:
    browser = p.chromium.launch(headless=True)
    context = browser.new_context()
    page = context.new_page()
    
    page.goto(BASE_URL, wait_until="domcontentloaded", timeout=60000)
    time.sleep(3)
    
    try:
        page.locator("#onetrust-accept-btn-handler").click(timeout=3000)
        time.sleep(1)
    except:
        pass
    
    print("Checking pagination structure...")
    
    # Get all page buttons
    page_buttons = page.locator("button.paginator-page").all()
    print(f"Page buttons: {len(page_buttons)}")
    for btn in page_buttons:
        text = btn.inner_text().strip()
        print(f"  {text}")
    
    # Check if there's an ellipsis or more pages
    print("\nAll button text:")
    buttons = page.locator("button").all()
    for btn in buttons:
        text = btn.inner_text().strip()
        if text:
            print(f"  {text}")
    
    # Check URL patterns
    print(f"\nCurrent URL: {page.url}")
    
    # Check if we can navigate to page 15 directly
    print("\nNavigating to page 15...")
    page.goto(f"{BASE_URL}?pg=15", wait_until="domcontentloaded", timeout=60000)
    time.sleep(3)
    
    page_buttons = page.locator("button.paginator-page").all()
    print(f"Page buttons on page 15: {len(page_buttons)}")
    for btn in page_buttons:
        text = btn.inner_text().strip()
        print(f"  {text}")
    
    # Check next button state
    next_btn = page.locator("button[aria-label='Navigate next']")
    print(f"\nNext button enabled: {next_btn.is_enabled() if next_btn.count() > 0 else 'N/A'}")
    
    # Count cards on page 15
    cards = page.locator("div.card").count()
    print(f"Cards on page 15: {cards}")
