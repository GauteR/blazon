TailwindLUA = TailwindLUA or {}

TailwindLUA.Config = {
  ENABLED = true, -- feature flag: false = the public API is not created (addons using it must check for it)
  ADDON_NAME = "TailwindLUA",
  VERSION = "0.1.0",
  DEMO = false, -- true = register /twdemo, a window showing the library (development aid)
  STRICT = false, -- true = report unknown class names in chat (development aid)
}

-- Short alias for the global. Only set when the name is free: another addon's global TW is never
-- overwritten. Use `local TW = TailwindLUA` in your own code to be independent of this.
if TW == nil then
  TW = TailwindLUA
end
