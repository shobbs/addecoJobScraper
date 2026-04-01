# Adecco Job Scraper & AI Resume Generator

An automated job application and resume generation tool designed to navigate Adecco job portals, visually scrape job listings, and pass the text to an AI engine (Anthropic Claude, OpenAI, Google Gemini, or Local Models) to formulate tailored resumes and cover letters in bulk.

## Features
- **Automated Paginator:** Connects to Chrome via AppleScript/Playwright to automatically navigate through Adecco structure, expanding tabs and loading dynamic SPA cards.
- **Smart Data Extraction:** Intelligently finds job metadata (wage, location, ID) without relying on unstable `href` elements.
- **AI Automation:** Extracts the job content and injects it along with a user background profile into a local runtime script to call LLM APIs.
- **CSV Export:** Aggregates everything into a clean CSV format (`Extracted_Job_Listings.csv`) ready for downstream processing.

## Prerequisites
- macOS (for AppleScript compatibility)
- Google Chrome
- Python 3.x with Playwright (`pip install playwright` & `playwright install`)

## Usage
Run the main script via AppleScript or terminal:
```bash
osascript adeco.scpt
```

For the newer Python-only scraping implementations, run:
```bash
python3 test_adecco.py
```
