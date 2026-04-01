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
    
    print("Checking page structure...")
    
    # Check what links are available
    all_links = page.locator("a").all()
    print(f"Total links on page: {len(all_links)}")
    
    # Find job-related links
    job_links = []
    for link in all_links:
        href = link.get_attribute('href') or ""
        if '/jobs/' in href and 'adecco.com' in href:
            job_links.append(href)
    
    print(f"Job links found directly: {len(job_links)}")
    for href in job_links[:10]:
        print(f"  {href}")
    
    # Try different selectors for job cards
    print("\nCard selectors:")
    for sel in ["div.card", ".card", "article", "[class*='job']"]:
        count = page.locator(sel).count()
        print(f"  {sel}: {count}")
    
    # Check if links are inside cards
    card_links = page.locator("div.card a").all()
    print(f"\nLinks inside div.card: {len(card_links)}")
    for link in card_links[:5]:
        href = link.get_attribute('href') or ""
        text = link.inner_text()[:50].strip()
        print(f"  {text} -> {href}")
