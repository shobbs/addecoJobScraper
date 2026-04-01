tell application "Google Chrome"
	if (count of windows) is 0 then
		make new window
	end if
	
	set newTab to make new tab at end of tabs of window 1 with properties {URL:"https://www.adecco.com/es-us/puerto-rico"}
	delay 12
	
	-- Click the first job card and see what URL we get
	set jsClick to "
		var cards = document.querySelectorAll('.card.mb2');
		var totalCards = cards.length;
		var output = 'Found ' + totalCards + ' cards\\n';
		
		// Click the first card
		if (totalCards > 0) {
			cards[0].click();
		}
		output;
	"
	set clickResult to execute newTab javascript jsClick
	
	delay 5
	
	-- Now check the current URL
	set currentURL to execute newTab javascript "window.location.href;"
	
	-- Also check if there's a detail panel that appeared with a link
	set detailCheck to execute newTab javascript "
		var output2 = 'URL after click: ' + window.location.href + '\\n';
		// Check for any new links or apply buttons
		var applyBtns = document.querySelectorAll('a[href*=\"apply\"], a[href*=\"job\"], button[class*=\"apply\"]');
		for (var i = 0; i < applyBtns.length; i++) {
			output2 += 'Apply element: tag=' + applyBtns[i].tagName + ' href=' + applyBtns[i].getAttribute('href') + ' text=' + applyBtns[i].innerText.substring(0,50) + '\\n';
		}
		// Check for job detail section or expanded panel
		var detailSections = document.querySelectorAll('.job-detail, .job-description, [class*=\"detail\"], [class*=\"description\"]');
		output2 += 'Detail sections found: ' + detailSections.length + '\\n';
		for (var i = 0; i < Math.min(3, detailSections.length); i++) {
			output2 += 'Detail ' + i + ': class=' + detailSections[i].className + ' text=' + detailSections[i].innerText.substring(0,200) + '\\n';
		}
		output2;
	"
	
	close newTab
end tell
return clickResult & return & "---" & return & currentURL & return & "---" & return & detailCheck
