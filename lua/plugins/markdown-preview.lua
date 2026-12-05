return {
  "brianhuster/live-preview.nvim",
  cmd = "LivePreview",
  keys = {
    {
      "<leader>mp",
      function()
        local file = vim.api.nvim_buf_get_name(0)
        local inside_cwd = vim.fs.relpath(vim.uv.cwd(), file) ~= nil
        require("livepreview.config").set({ dynamic_root = not inside_cwd })
        vim.cmd("LivePreview start")
      end,
      ft = "markdown",
      desc = "Preview Markdown in browser",
    },
  },
}
