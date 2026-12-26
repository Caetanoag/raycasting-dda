--- ================= IMPORTS ==============================

local Vector2 = require("src.geometry.vector2")
local Rectangle = require("src.geometry.rectangle")
local Robot = require("src.Robot")
local Fonts = require("src.gui.fonts")
local Raycaster = require("src.raycaster")
local World = require("src.World")
local Viewport = require("src.gui.viewport")
--- ================= CONSTANTS =============================
local CELLS = 30
local WORLD_SIZE = 600
local PADDING = 40

local viewport = Viewport:new(WORLD_SIZE, WORLD_SIZE + PADDING * 2)
--- ================== TEXT OBJECTS ========================
local headerText = love.graphics.newText(Fonts.michroma.medium)

local footerText = love.graphics.newText(Fonts.michroma.medium, "DDA Raycasting")
--- ================== WORLD MAP ============================

local world = World:newSquare(CELLS, viewport.width, {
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
	viewport:center():clone(),
	Rectangle:new(viewport:center():clone(), world.cellWidth * 0.6, world.cellWidth * 0.6),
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
	viewport:begin()

	love.graphics.push()
	love.graphics.translate(0, PADDING)

	world:draw()
	mainRobot:draw({ 0, 0, 1, 1 })

	love.graphics.pop()

	love.graphics.setColor(1, 1, 1, 1)

	headerText:set(string.format("Rays: %d | FOV: %d°", rayCount, fov))

	love.graphics.draw(headerText, (viewport.width - headerText:getWidth()) / 2, (PADDING - headerText:getHeight()) / 2)

	love.graphics.draw(
		footerText,
		(viewport.width - footerText:getWidth()) / 2,
		viewport.height - PADDING + (PADDING - footerText:getHeight()) / 2
	)

	viewport:finish()
end
