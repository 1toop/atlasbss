return function(seconds)
	return string.format(
		"%02i:%02i:%02i",
		math.floor(seconds / 60 / 60),
		math.floor(seconds / 60 % 60),
		math.floor(seconds % 60)
	)
end
