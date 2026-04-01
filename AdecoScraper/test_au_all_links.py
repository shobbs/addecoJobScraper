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
    
    try:
        page.locator("#onetrust-accept-btn-handler").click()
        time.sleep(2)
    except:
        pass
    
    time.sleep(3)
    
    # Find all links
    all_links = page.locator("a").all()
    print(f"Total links: {len(all_links)}")
    
    # Print all links with their hrefs
    for i, link in enumerate(all_links):
        href = link.get_attribute('href') or ""
        text = link.inner_text()[:60].replace('\n', ' ').strip()
        print(f"[{i}] {text} -> {href}")
