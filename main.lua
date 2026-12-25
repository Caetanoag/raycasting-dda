local Vector2 = require("src.geometry.vector2")
local Rectangle = require("src.geometry.rectangle")
local Robot = require("src.Robot")
local Fonts = require("src.gui.fonts")
local Raycaster = require("src.raycaster")
love.graphics.setBackgroundColor(0, 0, 0, 1)

local cells = 30
local worldMap = {}

for y = 1, cells do
	worldMap[y] = {}

	for x = 1, cells do
		worldMap[y][x] = x == 1 or x == cells or y == 1 or y == cells
	end
end

local function fill(x1, y1, x2, y2, occupied)
	for y = y1, y2 do
		for x = x1, x2 do
			worldMap[y][x] = occupied
		end
	end
end

local function room(x1, y1, x2, y2)
	fill(x1, y1, x2, y1, true)
	fill(x1, y2, x2, y2, true)
	fill(x1, y1, x1, y2, true)
	fill(x2, y1, x2, y2, true)
end

-- Northwest rooms
room(3, 3, 12, 11)
fill(7, 11, 8, 11, false)
fill(3, 7, 12, 7, true)
fill(5, 7, 6, 7, false)

-- Northeast room
room(19, 3, 28, 11)
fill(22, 11, 23, 11, false)

-- Northeast furniture
fill(21, 5, 21, 8, true)
fill(25, 5, 26, 5, true)

-- Southwest warehouse
room(3, 19, 12, 28)
fill(7, 19, 8, 19, false)

-- Storage shelves
fill(5, 21, 5, 26, true)
fill(10, 21, 10, 26, true)

-- Southeast room
room(19, 19, 28, 28)
fill(22, 19, 23, 19, false)

-- Interior obstacles
fill(21, 22, 23, 23, true)
fill(25, 25, 26, 26, true)

-- Central pillars
fill(13, 13, 14, 14, true)
fill(17, 13, 18, 14, true)
fill(13, 17, 14, 18, true)
fill(17, 17, 18, 18, true)

-- Corridor obstacles
fill(15, 4, 16, 6, true)
fill(15, 25, 16, 27, true)

local twoDimensionScreenWidth = 600
local halfScreen = Vector2:new(twoDimensionScreenWidth / 2, twoDimensionScreenWidth / 2)
local cellSize = twoDimensionScreenWidth / cells
local robotVelocity = Vector2:new(0, 0)
local fov = 45
local rayCount = 10
local mainRobot = Robot:new(
	halfScreen:clone(),
	Rectangle:new(halfScreen:clone(), cellSize * 0.6, cellSize * 0.6),
	cellSize * 2,
	math.rad(fov)
)

local caster = Raycaster:new(worldMap, cellSize)

function love.update(dt)
	if love.keyboard.isDown("q") then
		fov = math.max(15, fov - 5)
	end
	if love.keyboard.isDown("e") then
		fov = math.min(360, fov + 5)
	end
	mainRobot.fov = math.rad(fov)
	if love.keyboard.isDown("f") then
		rayCount = math.min(200, rayCount + 3)
	end
	if love.keyboard.isDown("g") then
		rayCount = math.max(10, rayCount - 3)
	end
	if love.keyboard.isDown("a") then
		robotVelocity.x = -1
	end
	if love.keyboard.isDown("d") then
		robotVelocity.x = 1
	end
	if love.keyboard.isDown("s") then
		robotVelocity.y = 1
	end
	if love.keyboard.isDown("w") then
		robotVelocity.y = -1
	end
	if not (robotVelocity.x == 0 and robotVelocity.y == 0) then
		mainRobot:move(robotVelocity, dt)
	end
	local rayAngleStep = mainRobot.fov / (rayCount - 1)
	local rays = {}
	local dir = mainRobot:getDirection()
	local startingAngle = dir - mainRobot.fov / 2
	for i = 0, rayCount - 1 do
		local angle = startingAngle + i * rayAngleStep

		rays[#rays + 1] = caster:getFirstCollisionPoint(mainRobot.hitbox:center(), angle)
	end
	mainRobot.rays = rays
	robotVelocity = Vector2:new(0, 0)
end

function love.draw()
	local width, height = love.graphics.getDimensions()

	local padding = 40
	local virtualWidth = twoDimensionScreenWidth
	local virtualHeight = twoDimensionScreenWidth + padding * 2

	local scale = math.min(width / virtualWidth, height / virtualHeight)

	local offsetX = (width - virtualWidth * scale) / 2
	local offsetY = (height - virtualHeight * scale) / 2

	love.graphics.push()
	love.graphics.translate(offsetX, offsetY)
	love.graphics.scale(scale, scale)

	love.graphics.translate(0, padding)

	for y, row in ipairs(worldMap) do
		for x, cell in ipairs(row) do
			if cell then
				love.graphics.setColor(0, 0, 0, 1)
			else
				love.graphics.setColor(0.7, 0.7, 0.7, 1)
			end

			love.graphics.rectangle("fill", (x - 1) * cellSize, (y - 1) * cellSize, cellSize, cellSize)
		end
	end

	mainRobot:draw({ 0, 0, 1, 1 })

	-- Restore the original vertical offset
	love.graphics.translate(0, -padding)

	love.graphics.setColor(1, 1, 1, 1)

	local headerText =
		love.graphics.newText(Fonts.michroma.medium, string.format("Rays: %d | FOV: %d°", rayCount, fov))

	love.graphics.draw(headerText, (virtualWidth - headerText:getWidth()) / 2, (padding - headerText:getHeight()) / 2)

	local footerText = love.graphics.newText(Fonts.michroma.medium, "DDA Raycasting")

	love.graphics.draw(
		footerText,
		(virtualWidth - footerText:getWidth()) / 2,
		virtualHeight - padding + (padding - footerText:getHeight()) / 2
	)

	love.graphics.pop()
end
