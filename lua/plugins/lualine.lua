local mode_map = {
  ["n"] = "NORMAL",
  ["no"] = "O-PENDING",
  ["nov"] = "O-PENDING",
  ["noV"] = "O-PENDING",
  ["no\22"] = "O-PENDING",
  ["niI"] = "(insert)",
  ["niR"] = "(replace)",
  ["niV"] = "(vreplace)",
  ["nt"] = "(TERMINAL)",
  ["ntT"] = "(terminal)",
  ["v"] = "VISUAL",
  ["vs"] = "(visual)",
  ["V"] = "V-LINE",
  ["Vs"] = "(visual)",
  ["\22"] = "V-BLOCK",
  ["\22s"] = "(v-block)",
  ["s"] = "SELECT",
  ["S"] = "S-LINE",
  ["\19"] = "S-BLOCK",
  ["i"] = "INSERT",
  ["ic"] = "INSERT",
  ["ix"] = "INSERT",
  ["R"] = "REPLACE",
  ["Rc"] = "REPLACE",
  ["Rx"] = "REPLACE",
  ["Rv"] = "V-REPLACE",
  ["Rvc"] = "V-REPLACE",
  ["Rvx"] = "V-REPLACE",
  ["c"] = "COMMAND",
  ["cv"] = "EX",
  ["ce"] = "EX",
  ["r"] = "REPLACE",
  ["rm"] = "MORE",
  ["r?"] = "CONFIRM",
  ["!"] = "SHELL",
  ["t"] = "TERMINAL",
}

--- @param trunc_width number|nil trunctate when window width is less then trunc_width
--- @param trunc_len number truncate to trunc_len number of chars
--- @param hide_width number|nil hide component when window width is smaller then hide_width
--- @param no_ellipsis boolean whether to disable adding '…' at end after truncation
--- return function that can format the component accordingly
local function trunc(trunc_width, trunc_len, hide_width, no_ellipsis)
  return function(str)
    local win_width = vim.fn.winwidth(0)
    if hide_width ~= nil and win_width < hide_width then
      return ''
    elseif trunc_width ~= nil then
      if win_width < trunc_width and #str > trunc_len then
        return str:sub(1, trunc_len) .. (no_ellipsis and '' or '…')
      end
    end
    return str
  end
end

vim.api.nvim_set_hl(0, "TestError", { bg = "#303030", fg = "#e82424" })
vim.api.nvim_set_hl(0, "TestOk", { bg = "#303030", fg = "#98dd6c" })
vim.api.nvim_set_hl(0, "TestWarn", { bg = "#303030", fg = "#ff9e3b" })

local colorize_test_results = function(results)
  local passed = (results.running > 0 or results.passed == 0) and "%#lualine_c_normal#" or "%#TestOk#"
  local failed = (results.running > 0 or results.failed == 0) and "%#lualine_c_normal#" or "%#TestError#"
  local skipped = (results.running > 0 or results.skipped == 0) and "%#lualine_c_normal#" or "%#TestWarn#"
  local running = (results.running > 0) and "%#TestWarn#" or "%#lualine_c_normal#"

  passed = passed .. " " .. results.passed
  failed = failed .. "  " .. results.failed
  skipped = skipped .. "  " ..results.skipped
  running = running .. "  " .. results.running

  return passed .. failed .. skipped .. running
end

local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
local function mcursor_count()
  return #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, {})
end

return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons", "nvim-neotest/neotest" },
  config = function()
    local conditions = {
      window_wider_than = function(limit)
        if limit == nil then
          limit = 95
        end
        return vim.fn.winwidth(0) > limit
      end,
    }
    local neotest_status = function()
      local neotest_state = require("neotest").state
      local adapter_id = neotest_state.adapter_ids()
      if adapter_id ~= nil then
        local results = neotest_state.status_counts(adapter_id[1], {buffer=vim.api.nvim_get_current_buf()})
        if results ~= nil then
          return colorize_test_results(results)
        end
      end
      return ""
    end

    local last_refresh = os.time()
    local gitlab_extension = {
      sections = {
        lualine_a = {
          {
            function()
              if os.time() - last_refresh > 10 then
                require("gitlab").data({{ type = "mergeability", refresh = true }}, function() end)
                last_refresh = os.time()
              end
              local state = require("gitlab.state")
              if state.INFO and state.INFO.detailed_merge_status and (state.INFO.detailed_merge_status == "mergeable" or state.INFO.detailed_merge_status == "not_open") then
                return state.INFO.detailed_merge_status
              end
              if state.MERGEABILITY and state.MERGEABILITY then
                local reported = {}
                for _, check in ipairs(state.MERGEABILITY) do
                  if check.status == "FAILED" then
                    table.insert(reported, check.identifier)
                  elseif check.status == "CHECKING" then
                    table.insert(reported, check.identifier .. " 🔁")
                  end
                end
                return #reported ~= 0 and table.concat(reported, ", ") or state.INFO.detailed_merge_status
              else
                return state.INFO and state.INFO.detailed_merge_status
              end
            end,
            color = function()
              local state = require("gitlab.state")
              if state.INFO ~= nil then
                local powerline = require("lualine.themes.powerline")
                return state.INFO.detailed_merge_status == "mergable" and powerline.normal.a or powerline.visual.a
              else
                return "unknown"
              end
            end,
          }
        },
        lualine_b = {
          {
            function()
              local state = require("gitlab.state")
              return state.INFO.title
            end
          },
        },
      },
      filetypes = {'gitlab'},
    }

    -- Treat multicursor as a separate mode: recolor the outer sections (a and z)
    local theme = vim.deepcopy(require("lualine.themes.powerline"))
    local normal_a = theme.normal.a
    theme.normal.a = function()
      return mcursor_count() > 0 and { fg = "#ffffff", bg = "#875fff", gui = "bold" }
        or normal_a
    end

    require("lualine").setup({
      extensions = { gitlab_extension },
      options = {
        theme = theme,
      },
      sections = {
        lualine_a = {
          {
            function()
              local mode = mode_map[vim.api.nvim_get_mode().mode] or "__"
              if not conditions.window_wider_than(165) then
                -- Abbreviate mode indicator
                mode = mode:gsub("(%a)%a+", "%1")
              end
              local n = mcursor_count()
              return n > 0 and ("%d× %s"):format(n, mode) or mode
            end,
          },
          function() return vim.o.keymap end,
          function()
            return vim.fn.CapsLockStatusline()
          end
        },
        lualine_b = { { 'branch', fmt = trunc(265, 20, nil, false) }, 'diff', 'diagnostics' },
        lualine_c = { { 'filename', path = 1 } },
        -- Show components only when window is wide enough
        lualine_x = {
          {
            neotest_status,
            cond = function()
              return conditions.window_wider_than(75)
            end,
          },
          {
            "encoding",
            cond = function()
              return conditions.window_wider_than(120)
            end,
          },
          {
            "fileformat",
            cond = function()
              return conditions.window_wider_than(110)
            end,
          },
          {
            "filetype",
            cond = function()
              return conditions.window_wider_than(100)
            end,
          },
        },
      },
      inactive_sections = {
        lualine_c = { { 'filename', path = 1 } },
        lualine_x = { { neotest_status }, { "location" } }
      }
    })

    -- Adding/removing multicursors triggers none of lualine's default refresh events
    vim.api.nvim_create_autocmd("CmdAtom", {
      group = vim.api.nvim_create_augroup("LualineMulticursor", { clear = true }),
      callback = function()
        require("lualine").refresh({ place = { "statusline" } })
      end,
    })
  end,
}
