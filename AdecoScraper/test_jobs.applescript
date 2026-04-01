tell application "Google Chrome"
	set jsExtract to "
		let cards = document.querySelectorAll('.card-body');
		let output = '';
		for(let i=0; i<Math.min(3, cards.length); i++) {
			let c = cards[i];
			output += '--- CARD ' + i + ' ---\\n';
			output += c.parentElement.innerHTML + '\\n';
		}
		output;
	"
	try
		set extractedLinks to execute active tab of window 1 javascript jsExtract
	on error
		set extractedLinks to "error"
	end try
end tell
return extractedLinks
