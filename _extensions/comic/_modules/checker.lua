--- MC Checker - The schema checker of the comic extension
--- @module "checker"
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil
--- @version 1.0.0

local schema = require(quarto.utils.resolve_path("_vendor/quarto-wizard/schema.lua"):gsub("%.lua$", ""))
local check = require(quarto.utils.resolve_path("_vendor/quarto-lua-modules/schema-check.lua"):gsub("%.lua$", ""))

--- `comic.lua`, `bam.lua` and `boom.lua` require this module, so the checker is
--- built once per Lua state and a broken `_schema.yml` is reported once per
--- state. Quarto 1 runs the filter and the shortcodes in one state. q2 runs
--- them in separate states, so a `comic-revealjs` document that uses `bam` or
--- `boom` reports twice under q2.
return check.new(schema, "comic")
