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
			-- bg        = "#161616",
      bg        = "NONE",
			fg        = "#bbc2cf",
			grey      = "#262626",
			green     = "#42be65",
			orange    = "#FF8800",
			violet    = "#be95ff",
			red       = "#ee5396",
			cyan      = "#3ddbd9",
			blue      = "#33b1ff",
		}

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
				theme = "auto",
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
								return { bg = colors.bg, fg = colors.red }
							elseif vim.bo.modified then
								return { bg = colors.bg, fg = colors.cyan }
							else
								return { bg = colors.bg, fg = colors.fg }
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
						color = { bg = colors.bg, fg = colors.fg, gui = "bold" },
						cond = conditions.check_git_workspace,
						padding = { left = 0, right = 1 },
					},
				},
				lualine_x = {
					{
						noice.api.status.mode.get,
						cond = noice.api.status.mode.has,
						color = { bg = colors.bg, fg = colors.red },
						padding = 1,
					},
					{
						noice.api.status.command.get,
						cond = noice.api.status.command.has,
						icon = "",
						color = { bg = colors.bg, fg = colors.green },
						padding = 1,
					},
				},
				lualine_y = {
					{
						function()
							return #vim.diagnostic.get(0, {
								severity = vim.diagnostic.severity.WARN,
							})
						end,
						color = { bg = colors.bg, fg = colors.violet },
						padding = 0,
					},
					{
						function()
							return #vim.diagnostic.get(0, {
								severity = vim.diagnostic.severity.ERROR,
							})
						end,
						color = { bg = colors.bg, fg = colors.red },
						padding = 0,
					},
					{
						"filetype",
						icons_enabled = false,
						color = { bg = colors.bg, fg = colors.fg },
						padding = { left = 1 },
					},
					{
						"location",
						color = { bg = colors.bg, fg = colors.fg },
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
