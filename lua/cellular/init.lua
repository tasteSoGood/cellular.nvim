local game = require("cellular.game")
local window = require("cellular.window")

local M = {}

-- 局部变量存储状态，方便跨函数停止和清理
local timer = nil
local current_buf = nil
local current_win = nil

-- 将二维数组渲染为字符串数组
local function render_to_lines(grid)
    local lines = {}
    local height = #grid
    local width = #grid[1]

    -- 步长：行跳 4，列跳 2
    for r = 1, height, 4 do
        local line = ""
        for c = 1, width, 2 do
            -- 提取 4x2 小块
            local block = { {0,0}, {0,0}, {0,0}, {0,0} }
            for br = 1, 4 do
                for bc = 1, 2 do
                    local target_r = r + br - 1
                    local target_c = c + bc - 1
                    -- 确保行和列都存在
                    if grid[target_r] and grid[target_r][target_c] then
                        block[br][bc] = grid[target_r][target_c]
                    end
                end
            end
            line = line .. game.encode_braille(block)
        end
        table.insert(lines, line)
    end
    return lines
end

-- 停止游戏
function M.stop()
    if timer then
        timer:stop()
        timer:close()
        timer = nil
    end

    -- 尝试关闭窗口
    if current_win and vim.api.nvim_win_is_valid(current_win) then
        vim.api.nvim_win_close(current_win, true)
    end
end

-- 启动游戏
function M.start(opts)
    opts = opts or {}
    local ui = vim.api.nvim_list_uis()[1]
    local width = opts.width or math.floor(ui.width * 0.618)
    local height = opts.height or math.floor(ui.height * 0.618)
    local speed = opts.speed or 50

    -- 初始化数据和窗口
    local grid_h = height * 4
    local grid_w = width * 2
    local grid = game.init_grid(grid_w, grid_h)
    current_buf, current_win = window.create_window(width, height)

    -- 2. 设置缓冲区选项（防止意外编辑）
    vim.api.nvim_set_option_value('buftype', 'nofile', { buf = current_buf })

    -- 3. 绑定快捷键
    local map_opts = { buffer = current_buf, silent = true }
    vim.keymap.set('n', 'q', M.stop, map_opts)    -- q 退出
    vim.keymap.set('n', 'r', M.restart, map_opts) -- r 重启

    
    -- 4. 创建定时器
    timer = vim.uv.new_timer()
    
    timer:start(0, speed, vim.schedule_wrap(function()
        -- 检查窗口是否被用户手动关闭了 (比如按了 :q)
        if not vim.api.nvim_win_is_valid(current_win) then
            M.stop()
            return
        end

        -- 计算下一代并更新 UI
        grid = game.next_generation(grid)
        local lines = render_to_lines(grid)
        
        -- 使用 defer_fn 或 schedule_wrap 确保在主线程更新缓冲区
        vim.api.nvim_buf_set_lines(current_buf, 0, -1, false, lines)
    end))
end

-- 重置/重新开始游戏
function M.restart()
    -- 获取当前的配置快照（如果有的话）
    local last_opts = M._last_opts or {}
    
    -- 先清理旧的
    M.stop()
    
    -- 延迟一小会儿重启，防止由于异步导致的资源竞争（可选，通常 schedule 即可）
    vim.schedule(function()
        M.start(last_opts)
    end)
end

-- 设置用户命令
function M.setup()
    vim.api.nvim_create_user_command("CellularStart", function()
        M.start()
    end, {})
    
    vim.api.nvim_create_user_command("CellularStop", function()
        M.stop()
    end, {})
end

return M
