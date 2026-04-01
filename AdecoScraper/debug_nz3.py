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
    
    print("Page 1 cards:")
    cards = page.locator("div.card").all()
    for i, card in enumerate(cards[:3]):
        title = card.locator(".card-header p").inner_text() if card.locator(".card-header p").count() > 0 else "?"
        print(f"  Card {i}: {title[:50]}")
    
    print("\nClicking next page...")
    next_btn = page.locator("button[aria-label='Navigate next']")
    if next_btn.is_enabled():
        next_btn.click(force=True)
        time.sleep(3)
    
    print("\nPage 2 cards:")
    cards = page.locator("div.card").all()
    for i, card in enumerate(cards[:3]):
        title = card.locator(".card-header p").inner_text() if card.locator(".card-header p").count() > 0 else "?"
        print(f"  Card {i}: {title[:50]}")
    
    # Check URL
    print(f"\nCurrent URL: {page.url}")
