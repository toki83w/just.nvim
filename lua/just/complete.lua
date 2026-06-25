local M = {}

-- True if every character of `query` appears in `candidate` as a subsequence.
local function fuzzy_match(query, candidate)
  if query == "" then return true end
  local ci = 1
  for qi = 1, #query do
    local qc = query:sub(qi, qi)
    local found = false
    while ci <= #candidate do
      if candidate:sub(ci, ci):lower() == qc:lower() then
        ci = ci + 1
        found = true
        break
      end
      ci = ci + 1
    end
    if not found then return false end
  end
  return true
end

-- Pure completion logic given an explicit tasks list (testable without Neovim).
-- tasks: list of { name=string, params=[string] }
function M.complete_with_tasks(arg_lead, cmdline, tasks)
  if #tasks == 0 then return {} end

  -- Build a lookup: task name -> params list
  local task_map = {}
  for _, t in ipairs(tasks) do
    task_map[t.name] = t.params
  end

  -- Extract the tokens already typed after ":J " (excluding the current arg_lead)
  -- cmdline looks like "J token1 token2 ..." or "J token1 token2 cur"
  local after_cmd = cmdline:match("^%s*J%s+(.*)")
  if not after_cmd then after_cmd = "" end

  -- Split into completed tokens (everything except the trailing arg_lead)
  local all_tokens = {}
  for tok in after_cmd:gmatch("%S+") do
    table.insert(all_tokens, tok)
  end

  -- The last token is arg_lead (possibly empty if line ends in space).
  -- When arg_lead is empty all collected tokens are completed; otherwise drop the last.
  local completed = {}
  local drop = arg_lead == "" and 0 or 1
  for i = 1, #all_tokens - drop do
    table.insert(completed, all_tokens[i])
  end

  -- Walk completed tokens to determine what the next position expects:
  -- either a task name, or a specific parameter of a known task.
  local position_type = "task"
  local i = 1
  while i <= #completed do
    local tok = completed[i]
    local params = task_map[tok]
    if params then
      -- tokens i+1 .. i+#params are this task's arguments
      local args_available = #completed - i  -- how many tokens follow this task name
      if args_available < #params then
        -- we're inside this task's argument list
        position_type = { params = params, param_idx = args_available + 1 }
        break
      end
      i = i + 1 + #params  -- skip task name + all its args
    else
      i = i + 1
    end
  end

  local candidates = {}

  if type(position_type) == "string" and position_type == "task" then
    for _, t in ipairs(tasks) do
      if fuzzy_match(arg_lead, t.name) then
        table.insert(candidates, t.name)
      end
    end
  else
    local param_name = position_type.params[position_type.param_idx]
    if param_name then
      table.insert(candidates, param_name)
    end
  end

  return candidates
end

function M.complete(arg_lead, cmdline, _cursorpos)
  local tasks = require("just").parse_justfile()
  return M.complete_with_tasks(arg_lead, cmdline, tasks)
end

-- Returns a hint string like "FROM TO STEP" (remaining params) or nil.
-- `after_cmd` is everything after "J " on the cmdline (the full typed args so far).
function M.param_hint(after_cmd, tasks)
  local task_map = {}
  for _, t in ipairs(tasks) do task_map[t.name] = t.params end

  local tokens = {}
  for tok in after_cmd:gmatch("%S+") do table.insert(tokens, tok) end

  local i = 1
  while i <= #tokens do
    local tok = tokens[i]
    local params = task_map[tok]
    if params then
      local args_given = #tokens - i  -- tokens after task name
      if args_given < #params then
        -- inside this task's args: show remaining param names
        local remaining = {}
        for pi = args_given + 1, #params do
          table.insert(remaining, params[pi])
        end
        return table.concat(remaining, " ")
      end
      i = i + 1 + #params
    else
      i = i + 1
    end
  end
  return nil
end

return M
