local function loadFamily(path)
    return {
        small = love.graphics.newFont(path, 16),
        medium = love.graphics.newFont(path, 24),
        large = love.graphics.newFont(path, 32),
    }
end
return {
    zendots = loadFamily(
        "assets/fonts/zendots/ZenDots-Regular.ttf"
    ),
    michroma = loadFamily(
        "assets/fonts/michroma/Michroma-Regular.ttf"
    ),
}
