tell application "Google Chrome"
	if (count of windows) is 0 then
		make new window
	end if
	
	set newTab to make new tab at end of tabs of window 1 with properties {URL:"https://www.adecco.com/en-nz/jobs"}
	delay 12
	
	set jsDebug to "
		var output = 'URL: ' + window.location.href + '\\n';
		var cards = document.querySelectorAll('[class*=\"card\"], [id*=\"job\"], [role=\"button\"]');
		output += 'Cards found: ' + cards.length + '\\n';
		for (var i = 0; i < Math.min(3, cards.length); i++) {
			output += 'Card ' + i + ': tag=' + cards[i].tagName + ' class=' + cards[i].className + ' id=' + cards[i].id + '\\n';
			output += '  text=' + cards[i].innerText.substring(0, 50).replace(/\\n/g, ' ') + '\\n';
		}
		output;
	"
	
	try
		set res to execute newTab javascript jsDebug
	on error errMsg
		set res to "JS Error: " & errMsg
	end try
	
	close newTab
	return res
end tell
