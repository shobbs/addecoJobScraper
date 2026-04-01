tell application "Google Chrome"
	if (count of windows) is 0 then
		make new window
	end if
	
	set newTab to make new tab at end of tabs of window 1 with properties {URL:"https://www.adecco.com/es-us/puerto-rico"}
	delay 15
	
	set jsDebug to "
		var container = document.querySelector('.job-cards');
		if (!container) return 'CONTAINER NOT FOUND';
		
		var children = container.children;
		var output = 'Container child count: ' + children.length + '\\n';
		for (var i = 0; i < children.length; i++) {
			var ch = children[i];
			output += 'Child ' + i + ': tag=' + ch.tagName + ' class=' + ch.className + ' id=' + ch.id + '\\n';
			output += '  HTML: ' + ch.outerHTML.substring(0, 500) + '\\n';
		}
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
