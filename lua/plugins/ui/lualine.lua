return {
	"nvim-lualine/lualine.nvim",
	event = "VeryLazy",
	dependencies = {
		{ "nvim-tree/nvim-web-devicons", lazy = true },
	},
	config = function()
		local lualine = require("lualine")
		local noice = require("noice")

    -- stylua: ignore
		local colors = {
			bg        = "#161616",
			fg        = "#bbc2cf",
			grey      = "#262626",
			green     = "#42be65",
			orange    = "#FF8800",
			violet    = "#be95ff",
			red       = "#ee5396",
			cyan      = "#3ddbd9",
			blue      = "#33b1ff",
		}

    local custom_theme = require("lualine.themes.auto")
    for _, section in pairs({ "b", "c", "x", "y", "z" }) do
      if custom_theme.normal and custom_theme.normal[section] then
        custom_theme.normal[section].bg = "NONE"
      end
      if custom_theme.insert and custom_theme.insert[section] then
        custom_theme.insert[section].bg = "NONE"
      end
      if custom_theme.visual and custom_theme.visual[section] then
        custom_theme.visual[section].bg = "NONE"
      end
      if custom_theme.replace and custom_theme.replace[section] then
        custom_theme.replace[section].bg = "NONE"
      end
    end

		local conditions = {
			buffer_not_empty = function()
				return vim.fn.empty(vim.fn.expand("%:t")) ~= 1
			end,
			check_git_workspace = function()
				local filepath = vim.fn.expand("%:p:h")
				local gitdir = vim.fn.finddir(".git", filepath .. ";")

				if not gitdir or #gitdir == 0 or #gitdir >= #filepath then
					return false
				end

				require("lazy").load({ plugins = { "vim-fugitive" } })
				return true
			end,
		}

		lualine.setup({
			options = {
				component_separators = " ",
				section_separators = "",
				theme = custom_theme,
			},
			sections = {
				lualine_a = {
					{
						function()
							local mode = vim.api.nvim_get_mode().mode
							local labels = {
								n = "RW",
								nt = "RW",
								i = "**",
								ic = "**",
								v = "**",
								V = "**",
								["\022"] = "**",
								o = "!!",
								no = "!!",
								s = "!!",
								R = "RA",
								c = "VIEX",
								t = "",
							}
							return " " .. (labels[mode] or mode) .. " "
						end,
            color = function()
							local mode = vim.api.nvim_get_mode().mode

							local function _ctable(color)
								return { bg = color, fg = "#161616", gui = "bold" }
							end

              local labels = {
                n = _ctable("#82cfff"),
                nt = _ctable("#82cfff"),
                i = _ctable("#ff7eb6"),
                ic = _ctable("#ff7eb6"),
                v = _ctable("#be95ff"),
                V = _ctable("#be95ff"),
                ["\022"] = _ctable("#be95ff"),
                o = _ctable("#ee5396"),
                no = _ctable("#ee5396"),
                s = _ctable("#ee5396"),
                R = _ctable("#3ddbd9"),
                c = _ctable("#42be65"),
                t = _ctable("#33b1ff"),
              }

                return labels[mode] or _ctable(colors.bg)
						end,
						padding = 0,
					},
				},
				lualine_b = {
					{
						"filename",
						file_status = false,
						symbols = false,
						color = function()
							if vim.bo.readonly then
								return { fg = colors.red }
							elseif vim.bo.modified then
								return { fg = colors.cyan }
							else
								return { fg = colors.fg }
							end
						end,
						cond = conditions.buffer_not_empty,
						padding = 1,
					},
				},
				lualine_c = {
					{
						function()
							local branch = vim.fn.FugitiveHead()
							if branch == "" then
								return ""
							end
							return string.format("(λ  #%s) ", branch)
						end,
						icon = "",
						color = { fg = colors.fg, gui = "bold" },
						cond = conditions.check_git_workspace,
						padding = { left = 0, right = 1 },
					},
				},
				lualine_x = {
					{
						noice.api.status.mode.get,
						cond = noice.api.status.mode.has,
						color = { fg = colors.red },
						padding = 1,
					},
					{
						noice.api.status.command.get,
						cond = noice.api.status.command.has,
						icon = "",
						color = { fg = colors.green },
						padding = { left = 1 },
					},
				},
				lualine_y = {
					{
						function()
							return #vim.diagnostic.get(0, {
								severity = vim.diagnostic.severity.WARN,
							})
						end,
						color = { fg = colors.violet },
						padding = { left = 1 },
					},
					{
						function()
							return #vim.diagnostic.get(0, {
								severity = vim.diagnostic.severity.ERROR,
							})
						end,
						color = { fg = colors.red },
						padding = { left = -1 },
					},
					{
						"filetype",
						icons_enabled = false,
						color = { fg = colors.fg },
						padding = -1,
					},
					{
						"location",
						color = { fg = colors.fg },
						padding = 0,
					},
				},
				lualine_z = {},
			},
			inactive_sections = {
				lualine_a = {},
				lualine_b = {},
				lualine_c = {},
				lualine_x = {},
				lualine_y = {},
				lualine_z = {},
			},
		})
	end,
}
