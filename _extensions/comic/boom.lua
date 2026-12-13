--[[
  boom.lua
  Shortcode for inline explosion callouts in the comic Reveal.js theme.

  Usage:
    {{< boom "BOOM!" colour=red >}}
    {{< boom "KA-BLAM!" colour=yellow top=12% right=8% rotate=-10 size=3em >}}
    {{< boom "BLAM!" colour=yellow fragment=pop index=2 >}}

  Arguments:
    args[1]        Text to display (default: "BOOM!").
    kwargs.colour  One of yellow | red | blue (default: red).
    kwargs.top, .right, .bottom, .left
                   CSS length values (e.g. 10%, 40px, 2em). When any one
                   is supplied the callout is rendered with
                   `position: absolute` so it floats over the slide.
    kwargs.rotate  Angle (number => degrees, or `Ndeg`). Overrides the
                   default rotation.
    kwargs.size    CSS font-size value (e.g. 3em, 64px). Overrides the
                   default callout size.
    kwargs.fragment
                   true | burst | pop | splat to reveal the callout as a
                   Reveal.js fragment with the matching comic entrance
                   (true maps to burst). false / off disables it.
    kwargs.index   Non-negative integer set as `data-fragment-index` to
                   order the callout among the slide's fragments.

  Emits a <div class="boom-callout boom-<colour>"> the comic theme renders
  as a jagged spike-burst with the text clipped inside the star polygon.
]]

local str = require(quarto.utils.resolve_path("_vendor/quarto-lua-modules/string.lua"):gsub("%.lua$", ""))
local callout = require(quarto.utils.resolve_path("_modules/callout.lua"):gsub("%.lua$", ""))
local check = require(quarto.utils.resolve_path("_vendor/quarto-lua-modules/schema-check.lua"):gsub("%.lua$", ""))
local checker = require(quarto.utils.resolve_path("_modules/checker.lua"):gsub("%.lua$", ""))

--- The extension's filter is scoped to the `revealjs` format while its
--- shortcodes are not, so a document in another format expands this shortcode
--- without the filter ever loading. The check therefore runs from the
--- shortcode handler, which is the only place that sees every call.

--- `check.shortcode` checks the document options once and renders nothing when
--- `extensions.comic.enabled` is false.
local function boom(args, kwargs)
  checker:call("boom", args, kwargs)

  if not quarto.doc.is_format("revealjs") then
    return pandoc.Null()
  end
  local text = "BOOM!"
  if args and args[1] then
    text = pandoc.utils.stringify(args[1])
  end
  local classes, style, data = callout.attributes("boom-callout", "boom", "red", kwargs)
  local html = string.format(
    '<div class="%s"%s%s><span class="boom-text">%s</span></div>',
    classes,
    style,
    data,
    str.escape_html(text)
  )
  return pandoc.RawBlock("html", html)
end

return {
  ["boom"] = check.shortcode(checker, boom),
}
