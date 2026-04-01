tell application "Google Chrome"
	if (count of windows) is 0 then
		make new window
	end if
	
	set newTab to make new tab at end of tabs of window 1 with properties {URL:"https://www.adecco.com/es-us/puerto-rico"}
	delay 15 -- Longer wait for stability
	
	set jsDebug to "
		var output = 'URL: ' + window.location.href + '\\n';
		var allDivs = document.querySelectorAll('div');
		output += 'Total divs: ' + allDivs.length + '\\n';
		
		// Find anything that looks like a job card
		var possibleCards = document.querySelectorAll('[class*=\"card\"], [id*=\"job\"], [role=\"button\"]');
		output += 'Possible cards found: ' + possibleCards.length + '\\n';
		
		for (var i = 0; i < Math.min(5, possibleCards.length); i++) {
			output += 'Card ' + i + ': tag=' + possibleCards[i].tagName + ' class=' + possibleCards[i].className + ' id=' + possibleCards[i].id + '\\n';
			output += '  text=' + possibleCards[i].innerText.substring(0, 50).replace(/\\n/g, ' ') + '\\n';
		}
		
		// Check for specific text like 'jobs' or 'empleos'
		var bodyText = document.body.innerText;
		output += 'Body contains \"empleo\": ' + bodyText.toLowerCase().includes('empleo') + '\\n';
		output += 'Body contains \"job\": ' + bodyText.toLowerCase().includes('job') + '\\n';
		
		output;
	"
	
	try
		set theResult to execute newTab javascript jsDebug
	on error errMsg
		set theResult to "JS Error: " & errMsg
	end try
	
	close newTab
	return theResult
end tell
