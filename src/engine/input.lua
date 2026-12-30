-- Frictionless dual keyboard + plug-and-play SDL2 gamepad input adapter.
-- Supports Arrows & WASD, Z/Enter/Space, X/Escape, C (sit), Q/E/Tab (lens), F4 & Alt+Enter (fullscreen).
local input = {}

local KEY_MAP = {
  up = { "up", "w" },
  down = { "down", "s" },
  left = { "left", "a" },
  right = { "right", "d" },
  confirm = { "z", "return", "kpenter", "space" },
  cancel = { "x", "escape" },
  sit = { "c" },
  lens_prev = { "q" },
  lens_next = { "e", "tab" },
  vol_down = { "-", "kp-" },
  vol_up = { "=", "kp+" },
  run = { "lshift", "rshift" },
}

local PAD_MAP = {
  up = "dpup",
  down = "dpdown",
  left = "dpleft",
  right = "dpright",
  confirm = "a",
  cancel = "b",
  sit = "y",
  lens_prev = "leftshoulder",
  lens_next = "rightshoulder",
  menu = "start",
}

function input.new()
  local st = {
    pressed = {},
  }

  function st:begin_frame()
    self.pressed = {}
  end

  function st:keypressed(key, scancode, isrepeat)
    if isrepeat then
      return
    end
    local k = key or ""
    local sc = scancode or ""
    -- Alt+Enter or F4 triggers desktop fullscreen cleanly.
    if k == "f4" or sc == "f4" or ((k == "return" or k == "kpenter" or sc == "return" or sc == "kpenter")
        and (love.keyboard.isDown("lalt") or love.keyboard.isDown("ralt"))) then
      self.pressed.fullscreen = true
      return
    end
    for action, keys in pairs(KEY_MAP) do
      for i = 1, #keys do
        if keys[i] == k or keys[i] == sc then
          self.pressed[action] = true
        end
      end
    end
  end

  function st:gamepadpressed(button)
    for action, pad_btn in pairs(PAD_MAP) do
      if pad_btn == button then
        if action == "menu" then
          self.pressed.cancel = true
        else
          self.pressed[action] = true
        end
      end
    end
  end

  function st:was_pressed(action)
    return self.pressed[action] == true
  end

  function st:is_down(action)
    local keys = KEY_MAP[action]
    if keys then
      local has_sc = love.keyboard and love.keyboard.isScancodeDown ~= nil
      for i = 1, #keys do
        if love.keyboard.isDown(keys[i]) then
          return true
        end
        if has_sc and love.keyboard.isScancodeDown(keys[i]) then
          return true
        end
      end
    end

    local pad_btn = PAD_MAP[action]
    if pad_btn and love.joystick then
      local pads = love.joystick.getJoysticks()
      for i = 1, #pads do
        local j = pads[i]
        if j:isGamepad() then
          if j:isGamepadDown(pad_btn) then
            return true
          end
          -- Analog stick fallback for smooth movement.
          if action == "left" and j:getGamepadAxis("leftx") < -0.45 then
            return true
          elseif action == "right" and j:getGamepadAxis("leftx") > 0.45 then
            return true
          elseif action == "up" and j:getGamepadAxis("lefty") < -0.45 then
            return true
          elseif action == "down" and j:getGamepadAxis("lefty") > 0.45 then
            return true
          end
        end
      end
    end
    return false
  end

  function st:get_move_vector()
    local dx, dy = 0, 0
    if self:is_down("left") then
      dx = dx - 1
    end
    if self:is_down("right") then
      dx = dx + 1
    end
    if self:is_down("up") then
      dy = dy - 1
    end
    if self:is_down("down") then
      dy = dy + 1
    end
    if dx ~= 0 and dy ~= 0 then
      local inv = 0.70710678
      dx = dx * inv
      dy = dy * inv
    end
    return dx, dy
  end

  return st
end

return input
