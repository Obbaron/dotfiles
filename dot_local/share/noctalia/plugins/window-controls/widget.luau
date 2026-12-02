-- poll interval for the focused-window query (ms)
local POLL_MS = 400
local title = ""
local last  = nil

local function run(action)
  -- fire-and-forget niri action on the focused window
  noctalia.runAsync({ "niri", "msg", "action", action })
end

function render()
  local container = barWidget.isVertical() and ui.column or ui.row

  local children = {
    ui.label({
      text = (title ~= "" and title) or "—",
      fontWeight = "bold",
    }),
    -- "minimize": niri has none; toggle floating is the closest thing
    ui.button({
      key = "min", glyph = "remove", glyphSize = 12, variant = "ghost",
      onClick = function() run("toggle-window-floating") end,
    }),
    ui.button({
      key = "full", glyph = "fullscreen", glyphSize = 12, variant = "ghost",
      onClick = function() run("fullscreen-window") end,
    }),
    ui.button({
      key = "close", glyph = "close", glyphSize = 12, variant = "ghost",
      onClick = function() run("close-window") end,
    }),
  }

  barWidget.render(container({ gap = 6, align = "center" }, children))
end

-- update() is the periodic callback; setUpdateInterval controls its rate
function update()
  noctalia.setUpdateInterval(POLL_MS)
  noctalia.runAsync(
    { "sh", "-c", "niri msg --json focused-window | jq -r '.title // .app_id // \"\"'" },
    function(r)
      title = (r.stdout or ""):gsub("%s+$", "")
      if title ~= last then      -- only re-render when it actually changed
        last = title
        render()
      end
    end
  )
end
