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
    
    # Check article elements
    articles = page.locator("article").all()
    print(f"Found {len(articles)} articles")
    
    for i, article in enumerate(articles):
        # Get inner HTML
        html = article.inner_html()[:500]
        print(f"\n--- Article {i} ---")
        print(html[:500])
        
        # Look for links inside article
        links = article.locator("a").all()
        print(f"Links in article: {len(links)}")
        for link in links:
            href = link.get_attribute('href')
            text = link.inner_text()[:40].replace('\n', ' ').strip()
            if href:
                print(f"  {text} -> {href}")
