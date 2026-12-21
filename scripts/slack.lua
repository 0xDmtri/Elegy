-- Slack imports four colours in order. It derives the sidebar and text shades
-- itself, so the mockups illustrate them with the nearest Elegy roles.
local files = require("files")
local runtime = vim.env.ELEGY_ROOT .. "/nvim/lua/elegy/"
local outputs = {}

local sidebar = [[
<svg xmlns="http://www.w3.org/2000/svg" width="400" height="284" viewBox="0 0 400 284">
  <title>Elegy $name · Slack sidebar mockup</title>
  <rect width="400" height="284" rx="12" fill="$navigation"/>
  <rect x="66" y="8" width="326" height="268" rx="9" fill="$panel"/>
  <g font-family="Helvetica, Arial, sans-serif" fill="$text">
    <rect x="15" y="19" width="36" height="36" rx="9" fill="$text"/>
    <text x="33" y="44" text-anchor="middle" font-size="21" font-weight="700" fill="$navigation">E</text>
    <g stroke="$text" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round" fill="none">
      <path d="M24 89l9-8 9 8v10h-7v-6h-4v6h-7z"/>
      <path d="M24 137h18v13H31l-5 4v-4h-2z"/>
      <path d="M25 207h16l-2-4v-5a6 6 0 0 0-12 0v5zM31 210q2 3 4 0"/>
      <path d="M150 32l4 4 4-4M361 26h-9v16h16v-9M360 34l11-11"/>
    </g>
    <g text-anchor="middle" font-size="12">
      <text x="33" y="117">Home</text>
      <text x="33" y="172">DMs</text>
      <text x="33" y="228">Activity</text>
    </g>
    <text x="85" y="40" font-size="21" font-weight="700">Elegy</text>
    <g fill="$secondary" font-size="14">
      <text x="85" y="73">Channels</text>
      <text x="85" y="201">Direct messages</text>
    </g>
    <g font-size="16">
      <text x="94" y="101" fill="$secondary">#<tspan x="118">general</tspan></text>
      <rect x="76" y="111" width="306" height="30" rx="6" fill="$selected"/>
      <text x="94" y="132" fill="$navigation" font-weight="600">#<tspan x="118">telemetry</tspan></text>
      <text x="94" y="163" font-weight="700">#<tspan x="118">track-days</tspan></text>
      <rect x="342" y="147" width="30" height="20" rx="10" fill="$badge"/>
      <text x="357" y="162" text-anchor="middle" font-weight="700" font-size="14" fill="$navigation">3</text>
      <circle cx="98" cy="224" r="5.5" fill="$presence"/>
      <text x="118" y="230">Alex</text>
      <circle cx="98" cy="253" r="4.5" stroke="$secondary" stroke-width="1.6" fill="none"/>
      <text x="118" y="259" fill="$secondary">Sam</text>
    </g>
  </g>
</svg>
]]

local function theme(name, c)
    local stem = "elegy-" .. name:lower()
    local colors = {
        name = name,
        navigation = c.bg_base,
        selected = c.func,
        presence = c.string,
        badge = c.keyword,
        panel = name == "Day" and c.bg_float or c.bg_dim,
        text = c.fg,
        secondary = c.fg_dim,
    }
    outputs[stem .. ".txt"] = table.concat({ colors.navigation, colors.selected, colors.presence, colors.badge }, ",")
        .. "\n"
    outputs[stem .. ".svg"] = sidebar:gsub("%$(%w+)", function(key)
        return assert(colors[key], "unknown Slack preview role: " .. key)
    end)
end

theme("Day", dofile(runtime .. "day.lua"))
theme("Night", dofile(runtime .. "palette.lua"))
files.generate("slack", outputs)
print("elegy: Slack imports and sidebar previews match both palettes")
