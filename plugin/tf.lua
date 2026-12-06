if vim.g.loaded_tf then
  return
end
vim.g.loaded_tf = true

vim.api.nvim_create_user_command("TerraformDoc", function()
  require("tf").open_doc()
end, {
  desc = "Open Terraform documentation for resource/data under cursor",
})

vim.api.nvim_create_user_command("TerraformDocCopy", function()
  require("tf").open_doc("copy")
end, {
  desc = "Copy Terraform documentation URL to clipboard",
})

vim.api.nvim_create_user_command("TerraformDocOpen", function()
  require("tf").open_doc("open")
end, {
  desc = "Open Terraform documentation in browser",
})

vim.api.nvim_create_user_command("TerraformState", function()
  require("tf").open_state()
end, {
  desc = "Open Terraform state viewer",
})

vim.api.nvim_create_user_command("TerraformValidate", function()
  require("tf").validate()
end, {
  desc = "Run terraform validate in the current project root",
})
