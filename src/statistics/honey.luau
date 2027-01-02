return function()
	local lastTotal, lastChallenge, started
	local sessionGain = 0
	local times, totals = {}, {}
	local head, tail = 1, 0

	local function expire(now)
		local cutoff = now - 3600
		while head < tail and times[head + 1] <= cutoff do
			times[head] = nil
			totals[head] = nil
			head += 1
		end
	end

	local function start(total, challenge, now)
		lastTotal, lastChallenge, started = total, challenge, now
		sessionGain = 0
		table.clear(times)
		table.clear(totals)
		head, tail = 1, 1
		times[tail], totals[tail] = now, 0
	end

	local function sample(total, challenge, now)
		if lastTotal == nil then
			return
		end

		if total < lastTotal or challenge < lastChallenge then
			lastTotal, lastChallenge = total, challenge
			sessionGain = math.max(0, sessionGain)
			expire(now)
			return
		end

		sessionGain += total - lastTotal - (challenge - lastChallenge)
		lastTotal, lastChallenge = total, challenge

		local current = math.max(0, sessionGain)
		if current ~= totals[tail] then
			tail += 1
			times[tail] = now
			totals[tail] = current
		end

		expire(now)
	end

	local function snapshot(now)
		expire(now)
		local elapsed = started and math.max(0, now - started) or 0
		local current = math.max(0, sessionGain)
		local beforeHour = times[head] and times[head] <= now - 3600 and totals[head] or 0
		return {
			elapsed = elapsed,
			sessionGain = current,
			lastHour = math.max(0, current - beforeHour),
			perHour = current / math.max(elapsed, 1) * 3600,
		}
	end

	return { start = start, sample = sample, snapshot = snapshot }
end
