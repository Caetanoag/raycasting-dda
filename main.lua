--- ================= IMPORTS ==============================

local Vector2 = require("src.geometry.vector2")
local Rectangle = require("src.geometry.rectangle")
local Robot = require("src.Robot")
local Fonts = require("src.gui.fonts")
local Raycaster = require("src.raycaster")
local World = require("src.World")

--- ================= CONSTANTS =============================
local CELLS = 30
local VIRTUAL_WIDTH = 600
local HALF_SCREEN = Vector2:new(VIRTUAL_WIDTH / 2, VIRTUAL_WIDTH / 2)

--- ================== WORLD MAP ============================

local world = World:newSquare(CELLS, VIRTUAL_WIDTH, {
	{ 0.6, 0.6, 0.6, 1 },
	{ 0, 0, 0.7, 1 },
	{ 0, 0, 0, 1 },
})
world:fill(1, 1, 30, 30, World.Cell.FREE)

world:room(3, 3, 12, 11)
world:fill(7, 11, 8, 11, World.Cell.FREE)

world:room(19, 3, 28, 11)
world:fill(22, 11, 23, 11, World.Cell.FREE)

world:fill(13, 13, 14, 14, World.Cell.OCCUPIED)
world:fill(17, 13, 18, 14, World.Cell.OCCUPIED)

--- ================== RAYCASTER =============================

local caster = Raycaster:new(world)

--- ==================== ROBOT ================================
local robotVelocity = Vector2:new(0, 0)
local fov = 45
local rayCount = 10
local mainRobot = Robot:new(
	HALF_SCREEN:clone(),
	Rectangle:new(HALF_SCREEN:clone(), world.cellWidth * 0.6, world.cellWidth * 0.6),
	world.cellWidth * 2,
	math.rad(fov)
)
--- ============================================================
love.graphics.setBackgroundColor(0, 0, 0, 1)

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
	local virtualHeight = VIRTUAL_WIDTH + padding * 2

	local scale = math.min(width / VIRTUAL_WIDTH, height / virtualHeight)

	local offsetX = (width - VIRTUAL_WIDTH * scale) / 2
	local offsetY = (height - virtualHeight * scale) / 2

	love.graphics.push()
	love.graphics.translate(offsetX, offsetY)
	love.graphics.scale(scale, scale)

	love.graphics.translate(0, padding)
	world:draw()

	mainRobot:draw({ 0, 0, 1, 1 })

	-- Restore the original vertical offset
	love.graphics.translate(0, -padding)

	love.graphics.setColor(1, 1, 1, 1)

	local headerText =
		love.graphics.newText(Fonts.michroma.medium, string.format("Rays: %d | FOV: %d°", rayCount, fov))

	love.graphics.draw(headerText, (VIRTUAL_WIDTH - headerText:getWidth()) / 2, (padding - headerText:getHeight()) / 2)

	local footerText = love.graphics.newText(Fonts.michroma.medium, "DDA Raycasting")

	love.graphics.draw(
		footerText,
		(VIRTUAL_WIDTH - footerText:getWidth()) / 2,
		virtualHeight - padding + (padding - footerText:getHeight()) / 2
	)

	love.graphics.pop()
end
