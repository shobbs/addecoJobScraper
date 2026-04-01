tell application "Google Chrome"
	set jsExtract to "Array.from(document.querySelectorAll('a')).map(a => a.href).join('\\n');"
	try
		set extractedLinks to execute active tab of window 1 javascript jsExtract
	on error
		set extractedLinks to "error"
	end try
end tell
return extractedLinks
