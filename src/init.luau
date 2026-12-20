
local Bundle = { }
type group = typeof(Bundle.group())


local function runAndTime(fn, ...)
	local initial = os.clock()
	local result = fn(...)
	local elapsed = os.clock() - initial
	return elapsed, result
end


local function formatTime(seconds: number)
	return if seconds > 1e-3
		then string.format('%.2fms', seconds * 1e3)
		else string.format('%dus', seconds * 1e6)
end


local function buildLoader(source: ModuleScript, label: string?)
	return function ()
		local elapsed = runAndTime(require, source)
		local name = label or source.Name
		return name, elapsed
	end
end


function Bundle.load(source: ModuleScript, label: string?)
	local load = buildLoader(source, label)
	local name, elapsed = load()
	print(`[Bundle]: "{name}" loaded! ({formatTime(elapsed)})`)
end


local function buildBulkLoader(this: group)
	return function ()
		-- why would you do this?
		table.clear(this.raw)
		local totalElapsed = 0
		
		for index, source in this.sources do
			local load = buildLoader(source)
			local _, elapsed = load()
			
			totalElapsed += elapsed
			this.raw[index] = {
				time = formatTime(elapsed),
				source = source,
				elapsed = elapsed,
			}
		end
		
		print(`[Bundle]: group "{this.label}" loaded! ({formatTime(totalElapsed)})`, this.raw)
		return this.raw
	end
end


function Bundle.group(sources: {ModuleScript}, label: string?)
	local this = { }
	
	this.label = label or 'group'
	this.sources = sources
	this.raw = { } :: {
		[number]: {
			source: ModuleScript,
			time: string,
			elapsed: number,
		}
	}
	
	this.load = buildBulkLoader(this)
	
	return this
end


return Bundle