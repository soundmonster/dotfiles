-- Copilot, Mac-only LSPs and their plugins are only set up on macOS
return {
  is_mac = vim.fn.has("mac") == 1,
}
