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
    
    print("Trying to click consent button...")
    try:
        page.locator("#onetrust-accept-btn-handler").click(timeout=5000)
        print("Clicked consent button")
        time.sleep(3)
    except Exception as e:
        print(f"Consent button error: {e}")
    
    time.sleep(3)
    
    print("\nChecking page structure after consent...")
    
    # Try various selectors
    selectors = ["article", "article.card", "article.mb2", "div.card", ".card"]
    for sel in selectors:
        count = page.locator(sel).count()
        print(f"  {sel}: {count} elements")
    
    # Try to get the article content
    articles = page.locator("article").all()
    print(f"\nTotal articles: {len(articles)}")
    
    for i, art in enumerate(articles[:3]):
        print(f"  Article {i} classes: {art.get_attribute('class')}")
