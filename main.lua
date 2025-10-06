
local json = require("utils.dkjson")
local quad = {}         -- 用于存放角色移动的各帧，共4帧
local currentFrame = 1
local frameDur = 0.15   -- 每帧持续时间，秒
local timer = 0
local img = {}          -- 存放所有帧图片
local moveDelay = 0.2   -- 移动间隔（秒）
local moveTimer = 0
local isMoving = false
local facing = 1 -- 1: 左, -1: 右

local moveSpeed = 80 -- 每秒像素速度
local tile = 32
local px, py = 2, 2 -- 格坐标
local targetX, targetY = px, py
local playerX, playerY = (px-1)*tile, (py-1)*tile

local map = nil
local tile_types = nil
local elements = nil


function love.load()
    love.window.setMode(1280, 720, {vsync = 0})   -- 更大窗口
    love.graphics.setDefaultFilter('nearest', 'nearest')

    -- 加载地图json
    local mapdata = love.filesystem.read('assets/map.json')
    local mapobj, _, err = json.decode(mapdata)
    if not mapobj then error('地图加载失败: '..tostring(err)) end
    map = mapobj.tiles
    elements = mapobj.elements or {}
    tile = 32
    px, py = 2, 2
    targetX, targetY = px, py
    playerX, playerY = (px-1)*tile, (py-1)*tile

    -- 加载tile类型
    local tiledata = love.filesystem.read('assets/tile_types.json')
    tile_types = json.decode(tiledata)

    -- 加载所有帧图片
    for i = 0, 3 do
        local path = string.format('assets/little-man-1/little_man_%d.png', i)
        img[i+1] = love.graphics.newImage(path)
        quad[i+1] = nil
    end
end

function love.update(dt)
    -- 检查是否在移动
    local moving = (math.abs(playerX - (targetX-1)*tile) > 1e-2) or (math.abs(playerY - (targetY-1)*tile) > 1e-2)
    isMoving = moving

    -- 动画
    if isMoving then
        timer = timer + dt
        if timer >= frameDur then
            timer = timer - frameDur
            currentFrame = currentFrame + 1
            if currentFrame > 4 then
                currentFrame = 1
            end
        end
    else
        currentFrame = 1
        timer = 0
    end

    -- 连续移动逻辑
    if not isMoving then
        local dx,dy=0,0
        if love.keyboard.isDown('left')  then dx=-1 end
        if love.keyboard.isDown('right') then dx= 1 end
        if love.keyboard.isDown('up')    then dy=-1 end
        if love.keyboard.isDown('down')  then dy= 1 end

        -- 朝向判断
        if dx == -1 then
            facing = 1
        elseif dx == 1 then
            facing = -1
        end

        -- 只在目标格是floor时设置新目标
        if (dx ~= 0 or dy ~= 0) then
            local nx, ny = px+dx, py+dy
            if map[ny] and map[ny][nx] == "floor" then
                targetX, targetY = nx, ny
            end
        end
    end

    -- 实际像素移动
    local destX, destY = (targetX-1)*tile, (targetY-1)*tile
    local dx, dy = destX - playerX, destY - playerY
    local dist = math.sqrt(dx*dx + dy*dy)
    if dist > 0 then
        local step = moveSpeed * dt
        if step >= dist then
            playerX, playerY = destX, destY
            px, py = targetX, targetY
        else
            playerX = playerX + dx/dist * step
            playerY = playerY + dy/dist * step
        end
    end
end

function love.draw()
    -- 绘制地图
    for y, row in ipairs(map) do
        for x, v in ipairs(row) do
            local t = tile_types[v] or {color={1,1,1}}
            love.graphics.setColor(t.color[1], t.color[2], t.color[3])
            love.graphics.rectangle('fill', (x-1)*tile, (y-1)*tile, tile, tile)
        end
    end
    -- 绘制元素
    for _, e in ipairs(elements) do
        local t = tile_types[e.type] or {color={1,1,1}}
        love.graphics.setColor(t.color[1], t.color[2], t.color[3])
        love.graphics.rectangle('fill', (e.x-1)*tile, (e.y-1)*tile, tile, tile)
    end
    -- player
    love.graphics.setColor(1,1,1)
    if facing == 1 then
        love.graphics.draw(img[currentFrame], playerX, playerY)
    else
        love.graphics.draw(img[currentFrame], playerX + tile, playerY, 0, -1, 1)
    end
end