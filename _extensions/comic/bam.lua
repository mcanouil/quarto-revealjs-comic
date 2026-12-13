--[[
  bam.lua
  Shortcode for inline action callouts in the comic Reveal.js theme.

  Usage:
    {{< bam "POW!" colour=red >}}
    {{< bam "ZAP!" colour=blue top=10% right=8% rotate=-15 >}}
    {{< bam "POW!" colour=red top=35% right=8% rotate=12 fragment=burst >}}

  Arguments:
    args[1]        Text to display (default: "BAM!").
    kwargs.colour  One of yellow | red | blue (default: yellow).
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

  Emits a <div class="action-callout action-<colour>"> the comic theme
  renders as a skewed, ink-outlined comic burst.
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
local function bam(args, kwargs)
  checker:call("bam", args, kwargs)

  if not quarto.doc.is_format("revealjs") then
    return pandoc.Null()
  end
  local text = "BAM!"
  if args and args[1] then
    text = pandoc.utils.stringify(args[1])
  end
  local classes, style, data = callout.attributes("action-callout", "action", "yellow", kwargs)
  local html = string.format(
    '<div class="%s"%s%s>%s</div>',
    classes,
    style,
    data,
    str.escape_html(text)
  )
  return pandoc.RawBlock("html", html)
end

return {
  ["bam"] = check.shortcode(checker, bam),
}
