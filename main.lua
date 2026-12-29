-- Entry point for Project Mutsuki (《睦月》).
local game_mod = require("src.engine.game")

local app = nil

function love.load(args)
  math.randomseed(os.time())
  app = game_mod.new(args)
end

function love.update(dt)
  if app then
    app:update(dt)
  end
end

function love.draw()
  if app then
    app:draw()
  end
end

function love.keypressed(key)
  if app then
    app:keypressed(key)
  end
end

function love.gamepadpressed(_, button)
  if app then
    app:gamepadpressed(button)
  end
end

function love.resize()
  if app then
    app:resize()
  end
end

function love.focus(has_focus)
  if app then
    app:focus(has_focus)
  end
end

function love.quit()
  if app then
    return app:quit()
  end
  return false
end
