-- Run with: nvim --headless -u NONE -l tests/test_complete.lua
package.path = package.path .. ";./lua/?.lua;./lua/?/init.lua"

local just = require("just")
local complete = require("just.complete")

local tasks = just.parse_justfile("tests/justfile")

local all_tasks = { "build", "clean", "count", "deploy", "greet", "lint", "publish", "reboot", "run", "test" }

local failures = 0
local function check(desc, got, expected)
  -- compare sorted to ignore order
  local g = vim.deepcopy and vim.deepcopy(got) or { table.unpack(got) }
  table.sort(g)
  table.sort(expected)
  local ok = #g == #expected
  if ok then
    for i, v in ipairs(g) do
      if v ~= expected[i] then ok = false; break end
    end
  end
  if ok then
    print("PASS  " .. desc)
  else
    print("FAIL  " .. desc)
    print("      got:      " .. table.concat(g, ", "))
    print("      expected: " .. table.concat(expected, ", "))
    failures = failures + 1
  end
end

local function c(cmdline, arg_lead)
  return complete.complete_with_tasks(arg_lead, cmdline, tasks)
end

-- task name suggestions
check(":J bd<Tab>",          c("J bd",        "bd"),     { "build" })
check(":J dp<Tab>",          c("J dp",        "dp"),     { "deploy" })
check(":J bld<Tab>",         c("J bld",       "bld"),    { "build" })
check(":J <Tab>",            c("J ",          ""),       all_tasks)

-- after completing build, next is a task name
check(":J build <Tab>",      c("J build ",    ""),       all_tasks)
check(":J build dp<Tab>",    c("J build dp",  "dp"),     { "deploy" })

-- first param of deploy: Tab shows param name as hint
check(":J deploy <Tab>",     c("J deploy ",   ""),       { "FOLDER" })
check(":J deploy abc<Tab>",  c("J deploy abc","abc"),    { "FOLDER" })
check(":J deploy fo<Tab>",   c("J deploy fo", "fo"),     { "FOLDER" })

-- after deploy FOLDER consumed, back to task name
check(":J deploy x <Tab>",   c("J deploy x ", ""),       all_tasks)

-- run has two params: TESTS, FW
check(":J run <Tab>",        c("J run ",      ""),       { "TESTS" })
check(":J run T<Tab>",       c("J run T",     "T"),      { "TESTS" })
check(":J run ON<Tab>",      c("J run ON",    "ON"),     { "TESTS" })
check(":J run x <Tab>",      c("J run x ",    ""),       { "FW" })
check(":J run x f<Tab>",     c("J run x f",   "f"),      { "FW" })

-- chained: build then deploy
check(":J build deploy a<Tab>", c("J build deploy a", "a"), { "FOLDER" })

-- param_hint tests
local function h(after_cmd)
  return complete.param_hint(after_cmd, tasks)
end

local function check_hint(desc, got, expected)
  if got == expected then
    print("PASS  " .. desc)
  else
    print("FAIL  " .. desc)
    print("      got:      " .. tostring(got))
    print("      expected: " .. tostring(expected))
    failures = failures + 1
  end
end

check_hint("hint: :J count",           h("count"),       "FROM TO STEP")
check_hint("hint: :J count 1",         h("count 1"),     "TO STEP")
check_hint("hint: :J count 1 10",      h("count 1 10"),  "STEP")
check_hint("hint: :J count 1 10 2",    h("count 1 10 2"), nil)
check_hint("hint: :J deploy",          h("deploy"),      "FOLDER")
check_hint("hint: :J deploy /tmp",     h("deploy /tmp"), nil)
check_hint("hint: :J build",           h("build"),       nil)
check_hint("hint: :J run x",           h("run x"),       "FW")

if failures > 0 then
  io.stderr:write(failures .. " test(s) failed\n")
  os.exit(1)
else
  print("All tests passed.")
end
