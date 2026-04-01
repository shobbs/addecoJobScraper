import time
from playwright.sync_api import sync_playwright

BASE_URL = "https://www.adecco.com/en-au/jobs"

with sync_playwright() as p:
    browser = p.chromium.launch(headless=True)
    context = browser.new_context()
    page = context.new_page()
    
    page.goto(BASE_URL, wait_until="networkidle", timeout=60000)
    time.sleep(5)
    
    try:
        page.locator("#onetrust-accept-btn-handler").click()
        time.sleep(2)
    except:
        pass
    
    # Check pagination structure
    print("Looking for pagination buttons...")
    
    # Try different selectors
    buttons = page.locator("button").all()
    print(f"Total buttons: {len(buttons)}")
    
    for btn in buttons:
        text = btn.inner_text().strip()
        aria = btn.get_attribute('aria-label') or ""
        classes = btn.get_attribute('class') or ""
        print(f"  Text: '{text}', aria-label: '{aria}', classes: {classes[:50]}")
    
    # Try clicking the next button
    print("\nTrying to find navigate_next...")
    next_btns = page.locator("button[aria-label='navigate_next']").all()
    print(f"Found {len(next_btns)} buttons with aria-label='navigate_next'")
    
    # Try by text
    next_by_text = page.locator("button:has-text('navigate_next')").all()
    print(f"Found {len(next_by_text)} buttons with text containing 'navigate_next'")
