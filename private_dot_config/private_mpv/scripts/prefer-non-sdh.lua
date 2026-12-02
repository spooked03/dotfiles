-- Pick the plain English subtitle track: skip SDH / hearing-impaired / forced ones.
-- Runs at on_preloaded priority 40, before folder-settings.lua (50), so a
-- per-folder saved choice still overrides this default.
local mp = require "mp"

local langs = { en = true, eng = true, ["en-us"] = true, ["en-gb"] = true }

local function is_english(t)
    return t.lang and langs[t.lang:lower()]
end

local function is_sdh(t)
    if t["hearing-impaired"] then return true end
    local title = (t.title or ""):lower()
    return title:find("sdh") or title:find("hearing") or title:find("deaf")
        or title:find("%f[%w]cc%f[%W]") or title:find("%f[%w]hi%f[%W]")
end

local function is_forced(t)
    if t.forced then return true end
    local title = (t.title or ""):lower()
    return title:find("forced") or title:find("signs") or title:find("songs")
end

mp.add_hook("on_preloaded", 40, function()
    local fallback
    for _, t in ipairs(mp.get_property_native("track-list", {})) do
        if t.type == "sub" and is_english(t) and not is_forced(t) then
            if not is_sdh(t) then
                mp.set_property_native("sid", t.id)
                return
            end
            fallback = fallback or t.id
        end
    end
    -- Only SDH English available: use it rather than nothing.
    if fallback then mp.set_property_native("sid", fallback) end
end)
