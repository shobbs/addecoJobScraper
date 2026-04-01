tell application "Google Chrome"
	if (count of windows) is 0 then
		make new window
	end if
	
	set newTab to make new tab at end of tabs of window 1 with properties {URL:"https://www.adecco.com/es-us/puerto-rico"}
	delay 12
	
	set jsExtract to "
		var cards = document.querySelectorAll('.card-body');
		var output = 'Total cards: ' + cards.length + '\\n\\n';
		
		if (cards.length > 0) {
			var el = cards[0];
			for (var i = 0; i < 6; i++) {
				el = el.parentElement;
				if (!el) break;
				output += 'Level ' + i + ': tag=' + el.tagName + ' class=' + (el.className || '') + ' href=' + el.getAttribute('href') + '\\n';
				var attrs = el.attributes;
				for (var j = 0; j < attrs.length; j++) {
					if (attrs[j].name.indexOf('data-') === 0 || attrs[j].name === 'onclick' || attrs[j].name === 'role' || attrs[j].name === 'tabindex') {
						output += '  attr: ' + attrs[j].name + '=' + attrs[j].value + '\\n';
					}
				}
			}
			
			var grandparent = cards[0].parentElement;
			if (grandparent) {
				var links = grandparent.querySelectorAll('a');
				output += '\\nLinks inside grandparent: ' + links.length + '\\n';
				for (var i = 0; i < links.length; i++) {
					output += '  link: ' + links[i].href + '\\n';
				}
			}

			output += '\\n--- Parent outerHTML (first 2000 chars) ---\\n';
			output += cards[0].parentElement.outerHTML.substring(0, 2000);
		}
		output;
	"
	set theResult to execute newTab javascript jsExtract
	
	close newTab
end tell
return theResult
