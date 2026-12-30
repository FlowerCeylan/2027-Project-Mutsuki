-- Entry point for Project Mutsuki (《睦月》).
local game_mod = require("src.engine.game")
local logger_mod = require("src.core.logger")

local app = nil
local boot_logger = nil

function love.load(args)
  math.randomseed(os.time())
  if love.keyboard and love.keyboard.setTextInput then
    pcall(love.keyboard.setTextInput, false)
  end
  if love.keyboard and love.keyboard.setKeyRepeat then
    pcall(love.keyboard.setKeyRepeat, false)
  end
  boot_logger = logger_mod.new(love.filesystem)
  app = game_mod.new(args, boot_logger)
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

function love.keypressed(key, scancode, isrepeat)
  if app then
    app:keypressed(key, scancode, isrepeat)
  end
end

function love.gamepadpressed(_, button)
  if app then
    app:gamepadpressed(button)
  end
end

function love.resize(w, h)
  if app then
    app:resize(w, h)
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

local default_errorhandler = love.errorhandler

function love.errorhandler(msg)
  local err_str = tostring(msg)
  local tb = debug.traceback("", 2)
  local active_log = (app and app.log) or boot_logger or logger_mod.new(love.filesystem)
  local crash_rel = active_log:record_crash(err_str, tb) or "logs/mutsuki_crash.log"
  local save_dir = active_log:get_save_dir()
  local full_note = err_str
    .. "\n\n[睦月] 已自动保存错误日志：\n"
    .. save_dir .. "/" .. crash_rel
    .. "\n运行日志：\n"
    .. save_dir .. "/logs/mutsuki_latest.log"
  if default_errorhandler then
    return default_errorhandler(full_note)
  end
  print(full_note)
  print(tb)
end
