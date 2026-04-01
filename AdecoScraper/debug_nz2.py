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
    
    print("Checking card click behavior...")
    
    cards = page.locator("div.card").all()
    print(f"Found {len(cards)} cards")
    
    for i in range(min(5, len(cards))):
        print(f"\n--- Clicking card {i} ---")
        card = cards[i]
        card.click(force=True)
        time.sleep(1)
        
        # Look for any job-related links
        all_links = page.locator("a").all()
        job_links = []
        for link in all_links:
            href = link.get_attribute('href') or ""
            text = link.inner_text()[:60].strip()
            if '/jobs/' in href and 'adecco.com' in href:
                job_links.append((href, text))
        
        print(f"Job links after click: {len(job_links)}")
        for href, text in job_links:
            print(f"  {text} -> {href}")
        
        # Also check for button text
        buttons = page.locator("button").all()
        for btn in buttons:
            text = btn.inner_text().strip()
            if text and len(text) > 2:
                print(f"  Button: {text}")
