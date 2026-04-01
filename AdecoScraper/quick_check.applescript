tell application "Google Chrome"
	if (count of windows) is 0 then
		return "No Chrome windows open"
	end if
	
	-- Try to get links from the active tab
	set jsTest to "
		var cards = document.querySelectorAll('.card.mb2');
		var output = 'Cards found: ' + cards.length + '\\n';
		if (cards.length > 0) {
			cards[0].click();
			output += 'Clicked first card.\\n';
		}
		var detailLink = document.querySelector('.static_jobdetailpage_url a, a[class*=\"detail\"]');
		output += 'Detail link found: ' + (detailLink ? detailLink.href : 'NONE') + '\\n';
		output;
	"
	try
		set result to execute active tab of window 1 javascript jsTest
	on error errMsg
		set result to "JS Error: " & errMsg
	end try
	return result
end tell
