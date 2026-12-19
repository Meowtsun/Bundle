# Bundle

A lightweight ModuleScript loader for Roblox.

Load modules individually or in groups, measure initialization time, and inspect results directly through Studio's Output.

## Features

- Individual and grouped module loading
- Sequential execution in source order
- Per-module and total loading times
- Expandable diagnostics in Studio's Output
- Fail-fast execution
- Zero dependencies

## Usage

### Loading a module

```luau
local Bundle = require(path.to.Bundle)

Bundle.load(script.InventoryService)
```

```text
[Bundle]: InventoryService loaded! (1.24ms)
```

An optional label can be supplied to override the displayed name.

```luau
Bundle.load(script.InventoryService, "Inventory")
```

### Loading a group

```luau
local services = Bundle.group({
    script.DataService,
    script.InventoryService,
    script.CombatService,
}, "Services")

services.load()
```

```text
[Bundle]: group "Services" loaded! (5.32ms)
```

The group's loading results are printed alongside the summary and can be expanded in Studio's Output.

### Inspecting results

```luau
local results = services.load()

for index, info in results do
    print(index, info.source.Name, info.time)
end
```

Results are also accessible through `services.raw`.

Each entry contains the following fields.

| Field | Type | Description |
| --- | --- | --- |
| `source` | `ModuleScript` | The loaded module |
| `time` | `string` | Human-readable loading time |
| `elapsed` | `number` | Elapsed time in seconds |

## API

### `Bundle.load(source: ModuleScript, label: string?)`

Requires a module and prints its loading time.

The label defaults to the module's name.

### `Bundle.group(sources: {ModuleScript}, label: string?)`

Creates a group without loading its modules.

The label defaults to `"group"`.

### `group.load()`

Sequentially requires all modules in the group, prints a timing summary, and returns `group.raw`.

### `group.raw`

An array containing the latest loading results, indexed according to the source array.

The array is cleared and reused on each execution.

## Behavior

Bundle intentionally lets errors propagate. If a module fails during initialization, execution stops immediately.

Timing measures the elapsed duration of each `require()` call, including any dependencies or yielding during initialization.

Roblox's standard module caching behavior applies. Requiring an already loaded module will measure the cached lookup.