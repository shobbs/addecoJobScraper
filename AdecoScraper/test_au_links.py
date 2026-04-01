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
    
    # Filter for job-related links
    job_links = []
    for link in all_links:
        href = link.get_attribute('href') or ""
        text = link.inner_text()[:80].replace('\n', ' ').strip()
        if '/jobs/' in href or '/job/' in href or '/position/' in href:
            job_links.append((href, text))
            print(f"Job link: {text} -> {href}")
    
    print(f"\nTotal job links found: {len(job_links)}")
