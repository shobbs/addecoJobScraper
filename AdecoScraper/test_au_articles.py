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
    
    # Check article structure
    articles = page.locator("article").all()
    print(f"Found {len(articles)} articles")
    
    for i, article in enumerate(articles[:3]):
        print(f"\n--- Article {i} ---")
        print(f"Classes: {article.get_attribute('class')}")
        
        # Find links in article
        links = article.locator("a").all()
        for link in links[:5]:
            href = link.get_attribute('href')
            text = link.inner_text()[:80].replace('\n', ' ')
            print(f"  Link: {text} -> {href}")
