require("config.options")
require("config.keymaps")
require("config.lazy")
require("config.cursor_focus")

-- 输入法状态切换与恢复（Linux 使用 fcitx5-remote，Windows 使用 im-select.exe）
if vim.fn.executable("fcitx5-remote") == 1 then
  local fcitx_st = "1"
  local ime_group = vim.api.nvim_create_augroup("LinuxFcitx5", { clear = true })

  vim.api.nvim_create_autocmd("InsertLeave", {
    group = ime_group,
    callback = function()
      if #vim.api.nvim_list_uis() == 0 then
        return
      end
      vim.system({ "fcitx5-remote" }, { text = true }, function(res)
        local current = vim.trim(res.stdout or "")
        if current ~= "" then
          fcitx_st = current
        end
        vim.schedule(function()
          if vim.api.nvim_get_mode().mode:sub(1, 1) ~= "i" and current == "2" then
            vim.system({ "fcitx5-remote", "-c" })
          end
        end)
      end)
    end,
  })

  vim.api.nvim_create_autocmd("InsertEnter", {
    group = ime_group,
    callback = function()
      if #vim.api.nvim_list_uis() > 0 and fcitx_st == "2" then
        vim.system({ "fcitx5-remote", "-o" })
      end
    end,
  })

  vim.api.nvim_create_autocmd("VimEnter", {
    group = ime_group,
    callback = function()
      if #vim.api.nvim_list_uis() > 0 then
        vim.system({ "fcitx5-remote", "-c" })
      end
    end,
  })
elseif vim.fn.has("win32") == 1 then
  local im_candidates = {
    vim.fn.exepath("im-select"),
    vim.fn.exepath("im-select.exe"),
    vim.fn.expand("~/scoop/apps/im-select/current/im-select.exe"),
    vim.fn.stdpath("data") .. "/tools/im-select.exe",
    "D:/001Softwares/A99Tools/im-select.exe",
  }
  local im_select = nil
  for _, candidate in ipairs(im_candidates) do
    if candidate ~= "" and vim.fn.executable(candidate) == 1 then
      im_select = candidate
      break
    end
  end

  if im_select then
    local default_im = "1033"
    local saved_im = default_im
    local ime_group = vim.api.nvim_create_augroup("WinImSelect", { clear = true })

    local function switch_im(target)
      if #vim.api.nvim_list_uis() == 0 or not target or target == "" or target == "0" then
        return
      end
      vim.system({ im_select, target })
    end

    vim.api.nvim_create_autocmd("InsertLeave", {
      group = ime_group,
      callback = function()
        if #vim.api.nvim_list_uis() == 0 then
          return
        end
        vim.system({ im_select }, { text = true }, function(res)
          local current = vim.trim(res.stdout or "")
          if current ~= "" and current ~= "0" then
            saved_im = current
          end
          vim.schedule(function()
            if vim.api.nvim_get_mode().mode:sub(1, 1) ~= "i" and current ~= default_im then
              vim.system({ im_select, default_im })
            end
          end)
        end)
      end,
    })

    vim.api.nvim_create_autocmd("InsertEnter", {
      group = ime_group,
      callback = function()
        if saved_im ~= default_im then
          switch_im(saved_im)
        end
      end,
    })

    vim.api.nvim_create_autocmd("VimEnter", {
      group = ime_group,
      callback = function()
        switch_im(default_im)
      end,
    })
  end
end
