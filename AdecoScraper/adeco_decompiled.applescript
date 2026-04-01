-- Title: Universal Job Scraper & AI Resume Generator (Adecco PR Edition)
-- Description: Scrapes job URLs from Adecco PR, extracts descriptions using Chrome, and uses Claude to generate tailored resumes. 

-- ==========================================
-- MAIN SCRIPT EXECUTION
-- ==========================================

set csvPath to POSIX path of (path to desktop) & "Extracted_Job_Listings.csv"

-- Using the universal /tmp/ directory to prevent the -1409 permissions error
set pythonScriptPath to "/tmp/call_claude.py"
set tempJobFile to "/tmp/chrome_temp_text.txt"
set tempClaudeFile to "/tmp/claude_temp_text.txt"

-- Ask for Anthropic API Key
set claudeAPIKey to text returned of (display dialog "Enter your Anthropic (Claude) API Key:" default answer "")

-- Initialize the environment
initializeCSV(csvPath)
buildClaudePythonEngine(pythonScriptPath)

-- Set the Adecco target URL
set adeccoSearchURL to "https://www.adecco.com/en-nz/jobs"

display dialog "Starting Adecco Puerto Rico Job Scraper." & return & return & "Chrome will open, slowly scroll down the page to load the listings, and extract the jobs automatically. Please do not close the tab." buttons {"Start Scrape"} default button 1 giving up after 5

-- Extract job URLs directly from Adecco
set extractedURLs to getAdeccoJobLinks(adeccoSearchURL)

if (count of extractedURLs) is 0 then
	display dialog "No job URLs were found on the Adecco page. The page layout may have changed, or no jobs are currently listed." buttons {"OK"} default button 1
	return
end if

set successCount to 0
tell application "Google Chrome" to activate

-- Process each job link
repeat with currentURL in extractedURLs
	if currentURL starts with "http" then
		
		-- 1. Scrape the webpage text using Chrome
		set pageText to extractTextFromURL(currentURL)
		
		-- 2. Save text to a temporary file (Safely)
		saveTextToTempFile(pageText, tempJobFile)
		
		-- 3. Clean the scraped text to be CSV-safe
		set cleanText to cleanStringForCSV(tempJobFile)
		
		-- 4. Pass the text to Claude
		set claudeOutput to getClaudeResponse(pythonScriptPath, claudeAPIKey, tempJobFile)
		
		-- 5. Clean Claude's output
		saveTextToTempFile(claudeOutput, tempClaudeFile)
		set cleanClaudeText to cleanStringForCSV(tempClaudeFile)
		
		-- 6. Append to CSV
		appendToCSV(csvPath, currentURL, cleanText, cleanClaudeText)
		
		set successCount to successCount + 1
	end if
end repeat

display dialog "Scraping complete! Processed " & successCount & " jobs. 

The file 'Extracted_Job_Listings.csv' has been saved to your Desktop." buttons {"OK"} default button 1


-- ==========================================
-- FUNCTIONS & DOCUMENTATION
-- ==========================================

on getAdeccoJobLinks(hubURL)
	set collectedURLs to {}
	set logPath to "/tmp/adecco_scraper_debug.txt"
	do shell script "echo \"Scraper started at $(date)\" > " & quoted form of logPath
	
	tell application "Google Chrome"
		if (count of windows) is 0 then
			make new window
		end if
		
		set newTab to make new tab at end of tabs of window 1 with properties {URL:hubURL}
		
		-- Use JavaScript to wait for the job cards container robustly (up to 30 seconds)
		set jsWait to "
			(async function() {
				for (let i = 0; i < 60; i++) {
					let cards = document.querySelectorAll('.card.mb2, .job-cards .card, div[role=\"button\"].card');
					if (cards.length > 0) return true;
					await new Promise(r => setTimeout(r, 500));
				}
				return false;
			})();
		"
		try
			set waitSuccess to execute newTab javascript jsWait
		on error
			set waitSuccess to false
		end try
		
		if not waitSuccess then
			do shell script "echo \"Error: Timeout waiting for job cards to load.\" >> " & quoted form of logPath
		end if
		
		-- Loop through pages (up to 11 pages)
		repeat with currentPage from 1 to 11
			do shell script "echo \"Processing page " & currentPage & "...\" >> " & quoted form of logPath
			
			-- Count how many job cards are on this page (using broader selectors)
			set jsCountCards to "document.querySelectorAll('.card.mb2, div[role=\"button\"].card, .job-cards > div').length;"
			set cardCount to execute newTab javascript jsCountCards
			
			do shell script "echo \"Found " & cardCount & " cards on page " & currentPage & ".\" >> " & quoted form of logPath
			
			-- If no cards found, try to wait a bit longer or exit
			if cardCount is 0 or cardCount is "0" then
				delay 5
				set cardCount to execute newTab javascript jsCountCards
				if cardCount is 0 or cardCount is "0" then exit repeat
			end if
			
			-- Click each card to extract its detail URL
			repeat with cardIndex from 0 to (cardCount - 1)
				set jsClickCard to "
					var cards = document.querySelectorAll('.card.mb2, div[role=\"button\"].card, .job-cards > div');
					if (cards[" & cardIndex & "]) {
						cards[" & cardIndex & "].click();
						true;
					} else {
						false;
					}
				"
				try
					execute newTab javascript jsClickCard
					delay 3
				on error
					do shell script "echo \"  Failed to click card " & cardIndex & ".\" >> " & quoted form of logPath
				end try
				
				-- Extract the detail page URL from the detail panel
				set jsGetURL to "
					var detailLink = document.querySelector('.static_jobdetailpage_url a, a[class*=\"detail\"], a[href*=\"/us_en_\"], a[href*=\"/us_es_\"]');
					if (detailLink && detailLink.href.indexOf('candidate.adecco') === -1) {
						detailLink.href;
					} else {
						// Fallback: look for generic job detail links that aren't social media
						var allLinks = Array.from(document.querySelectorAll('a'));
						var pathRegex = /\\/[a-z]{2}-[a-z]{2}\\/.*\\/[a-z]{2}_[a-z]{2}_[0-9]+$/i;
						var found = allLinks.find(a => pathRegex.test(a.href) && !/twitter|facebook|linkedin|wa\\.me|candidate/.test(a.href));
						found ? found.href : '';
					}
				"
				try
					set jobURL to execute newTab javascript jsGetURL
					if jobURL is not "" and jobURL is not missing value then
						set end of collectedURLs to jobURL
						do shell script "echo \"  Captured URL: " & jobURL & "\" >> " & quoted form of logPath
					end if
				on error
					do shell script "echo \"  Failed to extract URL for card " & cardIndex & ".\" >> " & quoted form of logPath
				end try
			end repeat
			
			-- Try to click the \"Next\" button
			set jsClickNext to "
				var nextBtn = Array.from(document.querySelectorAll('button, a')).find(el => {
					var txt = (el.innerText || '').toLowerCase();
					var cls = (el.className || '').toLowerCase();
					return (txt === 'navigate_next' || txt.includes('siguiente') || txt.includes('next') || cls.includes('next')) && !el.disabled;
				});
				if (nextBtn) {
					nextBtn.click();
					true;
				} else {
					false;
				}
			"
			try
				set nextClicked to execute newTab javascript jsClickNext
				if nextClicked is false or nextClicked is "false" then exit repeat
			on error
				exit repeat
			end try
			
			delay 8 -- Page transition delay
		end repeat
		
		close newTab
	end tell
	
	if (count of collectedURLs) is 0 then
		display dialog "Error: No job links were collected." & return & return & "This could be due to a timeout or layout change. Check " & logPath & " for details." buttons {"OK"} default button 1
		return {}
	end if
	
	-- Deduplicate and return
	set AppleScript's text item delimiters to return
	set urlText to collectedURLs as text
	set AppleScript's text item delimiters to ""
	try
		return paragraphs of (do shell script "echo " & quoted form of urlText & " | sort -u")
	on error
		return collectedURLs
	end try
end getAdeccoJobLinks

on initializeCSV(csvFilePath)
	set csvHeader to "\"Job URL\",\"Page Content\",\"Custom Resume & Cover Letter\""
	do shell script "echo " & quoted form of csvHeader & " > " & quoted form of csvFilePath
end initializeCSV

on buildClaudePythonEngine(pythonPath)
	-- Fully detailed background based on your profile
	set myBackground to "Name: Steven Hobbs\\nPhone: 408-782-4204\\nEmail: mail.shobbs+ai@gmail.com\\nLocation: Carolina, PR\\nLinkedIn: https://www.linkedin.com/in/steven-hobbs/\\nEducation: B.S. Bioengineering and Biomedical Engineering, UC Santa Cruz (2010)\\n\\nCertifications:\\n- Agilent Technologies: Computer System Validation, Compliance Training ALCOA and ALCOA Plus, GxP.\\n- ISO 13485:2016 (Medical Devices QMS) & ISO 45001:2018 (Occupational Health & Safety).\\n\\nExperience:\\n- Fabrication Operator at UHV Sputtering Inc: Strict cleanroom protocols, RF components, equipment optimization.\\n- Inventory Control Specialist at Sun Basket: NAV systems, GMPs, streamlined receiving.\\n- Research Fellow & Tutor at UCSC: Bioinformatics, Python, neural networks/back propagation, network architecture (wireless/wireline).\\n- Poll Worker, County of Santa Clara (Civil Rights/Social Action)."
	
	set pythonCode to "import urllib.request, json, sys
api_key = sys.argv[1]
job_file = sys.argv[2]
with open(job_file, 'r', encoding='utf-8') as f:
    job_desc = f.read()

prompt = f'''Here is my professional background:\\n" & myBackground & "\\n\\nHere is a job description I scraped:\\n{job_desc[:15000]}\\n\\nPlease act as an expert career coach. Using your advanced capabilities, generate a highly tailored Cover Letter followed by a customized Resume for this specific job, based ONLY on my real background provided above. Output them clearly separated.'''

data = {
    'model': 'claude-3-opus-20240229',
    'max_tokens': 2500,
    'messages': [{'role': 'user', 'content': prompt}]
}

req = urllib.request.Request('https://api.anthropic.com/v1/messages', data=json.dumps(data).encode('utf-8'))
req.add_header('x-api-key', api_key)
req.add_header('anthropic-version', '2023-06-01')
req.add_header('content-type', 'application/json')

try:
    with urllib.request.urlopen(req) as response:
        res = json.loads(response.read().decode('utf-8'))
        print(res['content'][0]['text'])
except Exception as e:
    print(f'Error generating resume: {e}')
"
	saveTextToTempFile(pythonCode, pythonPath)
end buildClaudePythonEngine

on extractTextFromURL(jobURL)
	tell application "Google Chrome"
		-- Ensure there is a window open to attach the tab to
		if (count of windows) is 0 then
			make new window
		end if
		
		-- Open a new tab without trying to force active index calculation
		set newTab to make new tab at end of tabs of window 1 with properties {URL:jobURL}
		
		delay 6 -- Wait for the page to load
		
		-- Attempt to click "Show more" or "See more" buttons using Chrome's JS execution
		set jsShowMore to "
		var btns = document.querySelectorAll('button');
		for(var i=0; i<btns.length; i++){
			var btnText = btns[i].innerText.toLowerCase();
			if(btnText.includes('show more') || btnText.includes('see more')){
				btns[i].click();
			}
		}
		"
		try
			-- Target the specific new tab directly instead of the active tab
			execute newTab javascript jsShowMore
			delay 2
		end try
		
		-- Extract the text using JavaScript's innerText property directly from the specific tab
		try
			set pageText to execute newTab javascript "document.body.innerText;"
		on error
			set pageText to "Error: Could not extract webpage text. Make sure 'Allow JavaScript from Apple Events' is enabled in Chrome's View > Developer menu."
		end try
		
		-- Close the specific tab to keep Chrome clean
		close newTab
	end tell
	
	return pageText
end extractTextFromURL

on getClaudeResponse(pythonPath, apiKey, textFilePath)
	try
		set claudeCommand to "/usr/bin/python3 " & quoted form of pythonPath & " " & quoted form of apiKey & " " & quoted form of textFilePath
		set claudeOutput to do shell script claudeCommand
	on error
		set claudeOutput to "Error calling Claude API."
	end try
	return claudeOutput
end getClaudeResponse

on cleanStringForCSV(tempFilePath)
	set cleanCommand to "cat " & quoted form of tempFilePath & " | tr '\\n' ' ' | tr '\\r' ' ' | tr '\"' \"'\""
	return do shell script cleanCommand
end cleanStringForCSV

on appendToCSV(csvFilePath, jobURL, rawText, claudeText)
	set csvLine to "\"" & jobURL & "\",\"" & rawText & "\",\"" & claudeText & "\""
	do shell script "echo " & quoted form of csvLine & " >> " & quoted form of csvFilePath
end appendToCSV

on saveTextToTempFile(theText, thePath)
	try
		-- Force conversion to a standard Mac string path before attempting to open
		set macPath to POSIX file thePath as string
		set fileRef to open for access file macPath with write permission
		set eof of fileRef to 0
		write theText to fileRef as «class utf8»
		close access fileRef
	on error errMsg number errNum
		try
			set macPath to POSIX file thePath as string
			close access file macPath
		end try
		-- If it still fails, fallback to a shell echo to bypass AppleScript entirely
		try
			do shell script "echo " & quoted form of theText & " > " & quoted form of thePath
		end try
	end try
end saveTextToTempFile
