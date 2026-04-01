tell application "Google Chrome"
	if (count of windows) is 0 then
		make new window
	end if
	
	set newTab to make new tab at end of tabs of window 1 with properties {URL:"https://www.adecco.com/es-us/puerto-rico"}
	delay 12
	
	-- Extract the detail URL link that appears in the job detail panel
	set jsGetDetailLink to "
		var detailLink = document.querySelector('.static_jobdetailpage_url a, a[class*=\"detail\"]');
		if (detailLink) {
			detailLink.href;
		} else {
			// Fallback: look for any <a> tags with the job slug in them
			var allLinks = document.querySelectorAll('a');
			var found = '';
			for (var i = 0; i < allLinks.length; i++) {
				if (allLinks[i].href && allLinks[i].href.indexOf('/us_en_') > -1 && allLinks[i].href.indexOf('candidate.adecco') === -1) {
					found = allLinks[i].href;
					break;
				}
			}
			found || 'NOT_FOUND';
		}
	"
	
	-- Click card 0 first
	execute newTab javascript "document.querySelectorAll('.card.mb2')[0].click();"
	delay 3
	set link0 to execute newTab javascript jsGetDetailLink
	
	-- Click card 1
	execute newTab javascript "document.querySelectorAll('.card.mb2')[1].click();"
	delay 3
	set link1 to execute newTab javascript jsGetDetailLink
	
	-- Click card 2
	execute newTab javascript "document.querySelectorAll('.card.mb2')[2].click();"
	delay 3
	set link2 to execute newTab javascript jsGetDetailLink
	
	-- Also check: is the URL itself the job URL after clicking?
	set urlAfter to execute newTab javascript "window.location.href;"
	
	-- Also check pagination  
	set paginationCheck to execute newTab javascript "
		var pag = document.querySelectorAll('[class*=\"pagination\"], [class*=\"pager\"], nav[aria-label*=\"page\"]');
		var output3 = 'Pagination elements: ' + pag.length + '\\n';
		for (var i = 0; i < pag.length; i++) {
			output3 += pag[i].outerHTML.substring(0, 500) + '\\n';
		}
		// Also check for Load More button
		var loadMore = document.querySelectorAll('button');
		for (var i = 0; i < loadMore.length; i++) {
			var txt = loadMore[i].innerText.toLowerCase();
			if (txt.indexOf('load more') > -1 || txt.indexOf('show more') > -1 || txt.indexOf('ver m') > -1 || txt.indexOf('next') > -1 || txt.indexOf('siguiente') > -1) {
				output3 += 'BUTTON: ' + loadMore[i].innerText + ' class=' + loadMore[i].className + '\\n';
			}
		}
		output3;
	"
	
	close newTab
end tell
return "Link0: " & link0 & return & "Link1: " & link1 & return & "Link2: " & link2 & return & "URL: " & urlAfter & return & "---" & return & paginationCheck
