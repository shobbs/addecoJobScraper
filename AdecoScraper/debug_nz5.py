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
    
    # Check each page
    for pg in [1, 6, 7, 8, 10, 15]:
        page.goto(f"{BASE_URL}?pg={pg}", wait_until="domcontentloaded", timeout=60000)
        time.sleep(2)
        
        cards = page.locator("div.card").count()
        print(f"Page {pg}: {cards} cards")
        
        # Get first card title
        if cards > 0:
            first_card = page.locator("div.card").first
            try:
                title = first_card.locator(".large").inner_text() if first_card.locator(".large").count() > 0 else "?"
                print(f"  First: {title[:50]}")
            except:
                print(f"  (could not get title)")
