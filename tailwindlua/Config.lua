TailwindLUA = TailwindLUA or {}

TailwindLUA.Config = {
  ENABLED = true, -- feature flag: false = the public API is not created (addons using it must check for it)
  ADDON_NAME = "TailwindLUA",
  VERSION = "0.1.0",
  DEMO = false, -- true = register /twdemo, a window showing the library (development aid)
  STRICT = false, -- true = report unknown class names in chat (development aid)
}
