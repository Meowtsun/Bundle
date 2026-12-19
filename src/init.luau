
local Bundle = { }
type group = typeof(Bundle.group())


const function runAndTime(fn, ...)
	const initial = os.clock()
	const result = fn(...)
	const elapsed = os.clock() - initial
	return elapsed, result
end


const function formatTime(seconds: number)
	return if seconds > 1e-3
		then string.format('%.2fms', seconds * 1e3)
		else string.format('%dµs', seconds * 1e6)
end


const function buildLoader(source: ModuleScript, label: string?)
	return function ()
		const elapsed = runAndTime(require, source)
		const name = label or source.Name
		return name, elapsed
	end
end


function Bundle.load(source: ModuleScript, label: string?)
	const load = buildLoader(source, label)
	const name, elapsed = load()
	print(`[Bundle]: "{name}" loaded! ({formatTime(elapsed)})`)
end


const function buildBulkLoader(this: group)
	return function ()
		-- why would you do this?
		table.clear(this.raw)
		local totalElapsed = 0
		
		for index, source in this.sources do
			const load = buildLoader(source)
			const _, elapsed = load()
			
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