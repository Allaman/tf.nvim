--- Shared job execution module for terraform commands
local M = {}

local util = require("tf.util")
local Config = require("tf.config")

local function strip_ansi(text)
  if not text or text == "" then
    return text
  end
  return text:gsub("\27%[[0-9;]*m", "")
end

local function drop_empty_lines(text)
  local lines = {}
  for _, line in ipairs(vim.split(text or "", "\n", { plain = true })) do
    if line ~= "" then
      lines[#lines + 1] = line
    end
  end
  return table.concat(lines, "\n")
end

--- Execute a terraform command asynchronously
--- The on_complete callback is invoked on the main loop.
--- @param args table Command arguments
--- @param opts table Options including on_complete, start_path, bufnr, job_name, strip_ansi_codes
--- @return vim.SystemObj|nil job handle that can be killed, or nil on failure
function M.execute(args, opts)
  opts = opts or {}
  local callback = opts.on_complete
  local start_path = opts.start_path

  local root = util.find_root({ start_path = start_path, bufnr = opts.bufnr })

  if not root then
    if callback then
      callback(false, nil, "Terraform root not found", { root = nil })
    end
    return nil
  end

  local command = { Config.get().terraform.bin }
  vim.list_extend(command, args)

  local ok, obj = pcall(
    vim.system,
    command,
    { cwd = root, text = true },
    vim.schedule_wrap(function(result)
      if not callback then
        return
      end

      local out = drop_empty_lines(result.stdout)
      local err = drop_empty_lines(result.stderr)

      -- Optionally strip ANSI codes (default: true)
      if opts.strip_ansi_codes ~= false then
        out = strip_ansi(out)
        err = strip_ansi(err)
      end

      local success = result.code == 0 and result.signal == 0
      local ctx = {
        root = root,
        code = result.code,
        signal = result.signal,
        command = command,
        job_name = opts.job_name,
      }

      -- Wrap callback in pcall to prevent uncaught errors from breaking the job system
      local cb_ok, callback_err = pcall(callback, success, out, err, ctx)
      if not cb_ok then
        util.notify(string.format("Error in terraform job callback: %s", tostring(callback_err)), "error")
      end
    end)
  )

  if not ok then
    if callback then
      callback(false, nil, "Failed to start terraform job", { root = root })
    end
    return nil
  end

  return obj
end

--- Stop a running job started by M.execute
--- @param obj vim.SystemObj|nil
function M.kill(obj)
  if obj and not obj:is_closing() then
    obj:kill("sigterm")
  end
end

return M
