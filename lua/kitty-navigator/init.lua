local M = {}

-- Define default configuration
M.config = {
	keybindings = {
		left = "<C-h>",
		down = "<C-j>",
		up = "<C-k>",
		right = "<C-l>",
	},
	kitten_path = "navigate_kitty.py",
}

local mappings = { h = "left", j = "bottom", k = "top", l = "right" }

function M.navigate(direction)
	local left_win = vim.fn.winnr("1" .. direction)
	if vim.fn.winnr() ~= left_win then
		vim.api.nvim_command("wincmd " .. direction)
	else
		-- Non-blocking and safely handles paths with spaces
		local command = { "kitty", "@", "kitten", M.config.kitten_path, mappings[direction] }
		vim.fn.jobstart(command, { detach = true })
	end
end

function M.navigateLeft()
	M.navigate("h")
end

function M.navigateRight()
	M.navigate("l")
end
function M.navigateUp()
	M.navigate("k")
end
function M.navigateDown()
	M.navigate("j")
end

---@param options Options | nil
function M.setup(options)
	-- Safely merge user options with default config
	M.config = vim.tbl_deep_extend("force", M.config, options or {})

	local kb = M.config.keybindings
	vim.keymap.set("n", kb.left, M.navigateLeft, { silent = true })
	vim.keymap.set("n", kb.right, M.navigateRight, { silent = true })
	vim.keymap.set("n", kb.up, M.navigateUp, { silent = true })
	vim.keymap.set("n", kb.down, M.navigateDown, { silent = true })
end

vim.api.nvim_create_user_command("NavigateUp", M.navigateUp, {})
vim.api.nvim_create_user_command("NavigateDown", M.navigateDown, {})
vim.api.nvim_create_user_command("NavigateLeft", M.navigateLeft, {})
vim.api.nvim_create_user_command("NavigateRight", M.navigateRight, {})

return M
