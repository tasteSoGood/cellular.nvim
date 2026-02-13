local M = {}

function M.create_window(width, height)
    local buf = vim.api.nvim_create_buf(false, true)
    local ui = vim.api.nvim_list_uis()[1]

    local opts = {
        relative = "editor",
        width = width,
        height = height,
        col = (ui.width - width) / 2.,
        row = (ui.height - height) / 2.,
        style = "minimal",
        border = "rounded",
    }

    local win = vim.api.nvim_open_win(buf, true, opts)
    return buf, win
end

return M
