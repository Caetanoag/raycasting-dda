local World = require("src.World")

return function(world)
	local C = World.Cell

	world:room(3, 3, 12, 11)
	world:fill(7, 11, 8, 11, C.FREE)

	world:room(19, 3, 28, 11)
	world:fill(22, 11, 23, 11, C.FREE)

	world:fill(13, 13, 14, 14, C.OCCUPIED)
	world:fill(17, 13, 18, 14, C.OCCUPIED)

	return world
end
