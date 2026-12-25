-- Test helper. Not a test (name does not match test_*.lua).
local M = {}

function M.new(scriptPath)
  local root = scriptPath:match("^(.*)[/\\]") or "."
  local base = root .. "/../tailwind-lua/"
  local t = { failures = 0 }

  local function report(ok, message, detail)
    if ok then
      print("PASS: " .. message)
    else
      t.failures = t.failures + 1
      print("FAIL: " .. message .. (detail and ("\n  " .. detail) or ""))
    end
  end

  function t.assert_eq(actual, expected, message)
    report(actual == expected, message,
      string.format("expected: %s\n  actual:   %s", tostring(expected), tostring(actual)))
  end

  -- Compare two {r,g,b,a} colours with a small tolerance.
  function t.assert_color(actual, expected, message)
    local ok = type(actual) == "table"
    if ok then
      for i = 1, 4 do
        if math.abs((actual[i] or -1) - expected[i]) > 0.002 then ok = false end
      end
    end
    local function fmt(c)
      if type(c) ~= "table" then return tostring(c) end
      return string.format("{%s, %s, %s, %s}", tostring(c[1]), tostring(c[2]), tostring(c[3]), tostring(c[4]))
    end
    report(ok, message, string.format("expected: %s\n  actual:   %s", fmt(expected), fmt(actual)))
  end

  -- Load addon files (relative to the nested addon folder) in TOC order, with a fresh global.
  function t.load(files)
    TailwindLUA = nil
    TW = nil
    for _, file in ipairs(files) do
      dofile(base .. file)
    end
    return TailwindLUA
  end

  function t.finish()
    if t.failures > 0 then
      print(string.format("%d test(s) failed", t.failures))
      os.exit(1)
    end
    print("All tests passed")
  end

  return t
end

return M
