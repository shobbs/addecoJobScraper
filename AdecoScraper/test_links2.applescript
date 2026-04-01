tell application "Google Chrome"
	set newTab to make new tab at end of tabs of window 1 with properties {URL:"https://www.adecco.com/es-us/puerto-rico"}
	delay 12
	set jsExtract to "Array.from(document.querySelectorAll('a')).map(a => a.href).join('\\n');"
	try
		set extractedLinks to execute newTab javascript jsExtract
	on error
		set extractedLinks to "error"
	end try
	close newTab
end tell
return extractedLinks
