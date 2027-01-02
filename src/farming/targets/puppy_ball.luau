return function(context)
	return function(opts, tracked, autofarm)
		if
			not (
				not autofarm.farmpuppyball
				or not (
					not context.buffs().ReindeerFetch
					or context.buffs().ReindeerFetch.Text.Text ~= "x10"
					or context.buffs().ReindeerFetch.Percent.Size.Y.Scale < 0.5
				)
			)
		then
			for k in pairs(tracked.puppyball) do
				if
					not context.touchedMarks[k]
					and not (
						(not opts.ignorefield or context.getFieldAt(k.Position))
							and not (not opts.ignorefield and context.getFieldAt(k.Position) == context.currentField())
						or not (not opts.avoid or not context.isPathClear(k.Position, opts.avoid))
					)
				then
					return "Puppy Ball", k
				end
			end
		end
	end
end
