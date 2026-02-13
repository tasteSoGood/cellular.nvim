local M = {}

-- 初始化随机网格
-- 0 代表死亡，1 代表存活
function M.init_grid(width, height)
    local grid = {}
    math.randomseed(os.time())
    for i = 1, height do
        grid[i] = {}
        for j = 1, width do
            -- 约 20% 的概率产生初始细胞
            grid[i][j] = math.random() < 0.2 and 1 or 0
        end
    end
    return grid
end

-- 计算某个细胞周围的存活邻居数
local function count_neighbors(grid, r, c, height, width)
    local count = 0
    for i = -1, 1 do
        for j = -1, 1 do
            if not (i == 0 and j == 0) then
                local nr, nc = r + i, c + j
                -- 边界处理：采用“循环边界”（环面），即穿过右边会从左边出来
                if nr < 1 then nr = height end
                if nr > height then nr = 1 end
                if nc < 1 then nc = width end
                if nc > width then nc = 1 end
                
                count = count + (grid[nr][nc] or 0)
            end
        end
    end
    return count
end

-- 计算下一代演化
function M.next_generation(grid)
    local height = #grid
    local width = #grid[1]
    local new_grid = {}

    for r = 1, height do
        new_grid[r] = {}
        for c = 1, width do
            local neighbors = count_neighbors(grid, r, c, height, width)
            local cell = grid[r][c]

            if cell == 1 then
                -- 存活规则
                if neighbors < 2 or neighbors > 3 then
                    new_grid[r][c] = 0
                else
                    new_grid[r][c] = 1
                end
            else
                -- 复活规则
                if neighbors == 3 then
                    new_grid[r][c] = 1
                else
                    new_grid[r][c] = 0
                end
            end
        end
    end
    return new_grid
end


-- 将 2x4 的小块转换为盲文编码偏移
-- block 是一个 4x2 的二维数组
function M.encode_braille(block)
    local map = {
        {0x1, 0x8},
        {0x2, 0x10},
        {0x4, 0x20},
        {0x40, 0x80}
    }
    local code = 0
    for r = 1, 4 do
        for c = 1, 2 do
            if block[r][c] == 1 then
                code = code + map[r][c]
            end
        end
    end
    -- 0x2800 是盲文空白符的起始地址
    return vim.fn.nr2char(0x2800 + code)
end

return M

