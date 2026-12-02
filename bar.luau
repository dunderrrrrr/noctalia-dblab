--!nonstrict
-- dblab tunnel bar widget. Every poll interval it runs
-- `pgrep -af -- <match_pattern>` (argv form, so no shell and no self-match)
-- and shows a green database glyph + label while the tunnel process exists.

local GREEN = "#4CAF50"

local active = false
local cmdline = nil
local checking = false

local function config(key, default)
  local value = noctalia.getConfig(key)
  if value == nil then
    return default
  end
  return value
end

local function render()
  local label = config("label", "dblab")
  local hide = config("hide_when_inactive", true)

  barWidget.setGlyph("database")
  barWidget.setText(label)

  if active then
    barWidget.setVisible(true)
    barWidget.setGlyphColor(GREEN, "script")
    barWidget.setColor(GREEN, "script")
    barWidget.setTooltip(noctalia.tr("tooltip.active", { cmd = cmdline or "" }))
  else
    barWidget.setVisible(not hide)
    barWidget.setGlyphColor("on_surface_variant", "script")
    barWidget.setColor("on_surface_variant", "script")
    barWidget.setTooltip(noctalia.tr("tooltip.inactive"))
  end
end

local function check()
  if checking then
    return
  end
  local pattern = noctalia.string.trim(config("match_pattern", ""))
  if pattern == "" then
    active = false
    cmdline = nil
    render()
    return
  end

  checking = true
  noctalia.runAsync({ "pgrep", "-af", "--", pattern }, function(result)
    checking = false
    active = result.exitCode == 0
    cmdline = nil
    if active and result.stdout ~= nil then
      -- first matching line, minus the leading pid
      local line = result.stdout:match("^[^\n]+")
      cmdline = line and (line:match("^%d+%s+(.*)$") or line) or nil
    end
    render()
  end)
end

function update()
  local seconds = tonumber(config("poll_seconds", 5)) or 5
  noctalia.setUpdateInterval(math.max(1, seconds) * 1000)
  check()
end

function onClick()
  check()
end

render()
check()
