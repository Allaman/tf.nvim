local M = {}

local function check_neovim()
  if vim.fn.has("nvim-0.11") == 1 then
    vim.health.ok("Neovim " .. tostring(vim.version()))
  else
    vim.health.error("Neovim 0.11+ is required", { "Upgrade Neovim" })
  end
end

local function check_terraform(cfg)
  local bin = cfg.terraform.bin
  if vim.fn.executable(bin) == 1 then
    vim.health.ok(string.format("terraform binary found: %s", vim.fn.exepath(bin)))
  else
    vim.health.error(string.format("terraform binary not found: %s", bin), {
      "Install Terraform or set `terraform.bin` in setup()",
      ":TerraformState and :TerraformValidate will not work",
    })
  end
end

local function check_browser(cfg)
  local cmd = cfg.doc.browser_command or require("tf.doc").detect_browser_command()

  if not cmd then
    vim.health.warn("No browser command detected", { "Set `doc.browser_command` in setup()" })
    return
  end

  local exe = type(cmd) == "table" and cmd[1] or cmd
  if exe == "start" then
    exe = "cmd.exe"
  end

  if vim.fn.executable(exe) == 1 then
    vim.health.ok(string.format("browser command: %s", exe))
  else
    vim.health.warn(string.format("browser command not executable: %s", exe), {
      "Set `doc.browser_command` in setup() for :TerraformDocOpen",
    })
  end
end

local function check_clipboard()
  if vim.fn.has("clipboard") == 1 then
    vim.health.ok("system clipboard available")
  else
    vim.health.warn("no system clipboard provider", {
      "Copy actions fall back to OSC52 or the unnamed register",
      "See :help clipboard",
    })
  end
end

function M.check()
  local cfg = require("tf.config").get()

  vim.health.start("tf.nvim")
  check_neovim()
  check_terraform(cfg)
  check_browser(cfg)
  check_clipboard()
end

return M
