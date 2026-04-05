local MONTHS = {
	"January",
	"February",
	"March",
	"April",
	"May",
	"June",
	"July",
	"August",
	"September",
	"October",
	"November",
	"December",
}

local function formatTime(timestamp: number): string
	local now = os.time()
	local diff = now - timestamp

	if diff < 60 then
		return "just now"
	elseif diff < 3600 then
		local min = math.floor(diff / 60)
		return min .. " min ago"
	elseif diff < 86400 then
		local hr = math.floor(diff / 3600)
		return hr .. " hr ago"
	elseif diff < 604800 then
		local days = math.floor(diff / 86400)
		return days .. " days ago"
	end

	local date = os.date("*t", timestamp)
	local nowDate = os.date("*t", now)

	if date.year == nowDate.year then
		return date.day .. " " .. MONTHS[date.month]
	else
		return date.day .. " " .. MONTHS[date.month] .. " " .. date.year
	end
end

return formatTime
