import csv
import time
from playwright.sync_api import sync_playwright

BASE_URL = "https://www.adecco.com/en-nz/jobs"
OUTPUT_PATH = "/Users/steven/Desktop/Extracted_Job_Listings.csv"

def get_job_link(page, card):
    """Try to get job link from a card with retry logic"""
    for attempt in range(3):
        try:
            card.scroll_into_view_if_needed()
            card.click(force=True, timeout=2000)
            time.sleep(0.5)
            
            # Wait for link to appear
            page.wait_for_selector("a:has-text('GO TO JOB DETAIL PAGE')", timeout=2000)
            
            job_link = page.locator("a:has-text('GO TO JOB DETAIL PAGE')")
            if job_link.count() > 0:
                href = job_link.get_attribute("href")
                if href:
                    return href
        except:
            pass
        time.sleep(0.5)
    return None

def scrape_adecco():
    print("Starting Adecco Scraper...")
    
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        context = browser.new_context()
        page = context.new_page()
        
        print(f"Navigating to {BASE_URL}...")
        page.goto(BASE_URL, wait_until="domcontentloaded", timeout=60000)
        time.sleep(3)
        
        try:
            page.locator("#onetrust-accept-btn-handler").click(timeout=3000)
            time.sleep(1)
        except:
            pass
        
        all_job_links = []
        page_num = 1
        
        while True:
            print(f"Scanning page {page_num}...", flush=True)
            
            try:
                page.wait_for_selector("div.card", timeout=5000)
            except:
                print("  No cards found")
                break
            
            card_count = page.locator("div.card").count()
            print(f"  Found {card_count} cards", flush=True)
            
            if card_count == 0:
                break
            
            new_links = 0
            for i in range(card_count):
                card = page.locator("div.card").nth(i)
                href = get_job_link(page, card)
                if href and href not in all_job_links:
                    all_job_links.append(href)
                    new_links += 1
            
            print(f"  New links: {new_links}, Total: {len(all_job_links)}", flush=True)
            
            # Check next page
            next_btn = page.locator("button[aria-label='Navigate next']")
            if next_btn.count() > 0 and next_btn.is_enabled():
                next_btn.click(force=True)
                time.sleep(2)
                page_num += 1
            else:
                print("  No more pages.")
                break
        
        print(f"\nTotal Unique Job Links Found: {len(all_job_links)}")
        
        # Extract job details
        job_data = []
        for i, url in enumerate(all_job_links, 1):
            print(f"[{i}/{len(all_job_links)}] Extracting...", flush=True)
            try:
                page.goto(url, wait_until="domcontentloaded", timeout=20000)
                time.sleep(1)
                
                title = "Unknown"
                if page.locator("h1").count() > 0:
                    title = page.locator("h1").first.inner_text().strip()[:200]
                
                content = page.locator("body").inner_text()[:5000].replace("\n", " ").strip()

                job_data.append({
                    "Job Title": title,
                    "Job URL": url,
                    "Page Content": content,
                    "Custom Resume & Cover Letter": ""
                })
            except Exception as e:
                print(f"  Error: {e}")
                job_data.append({"Job Title": "Error", "Job URL": url, "Page Content": str(e), "Custom Resume & Cover Letter": ""})
        
        print(f"\nSaving to {OUTPUT_PATH}...", flush=True)
        with open(OUTPUT_PATH, mode='w', newline='', encoding='utf-8') as f:
            writer = csv.DictWriter(f, fieldnames=["Job Title", "Job URL", "Page Content", "Custom Resume & Cover Letter"])
            writer.writeheader()
            writer.writerows(job_data)
            
    print("Done!")

if __name__ == "__main__":
    scrape_adecco()
