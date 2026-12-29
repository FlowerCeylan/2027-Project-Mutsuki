-- Gentle, crash-proof audio manager with smooth BGM crossfade, lens ambient layering,
-- isolated source caches (prevents stop/play collisions), gentle default volume (70%),
-- and graceful focus-loss attenuation.
local audio = {}

local function safe_call(fn, ...)
  if not fn then
    return nil
  end
  local ok, res = pcall(fn, ...)
  if ok then
    return res
  end
  return nil
end

function audio.new()
  local st = {
    master_volume = 0.70,
    focus_paused = false,
    bgm_cache = {},
    amb_cache = {},
    lens_cache = {},
    sfx_cache = {},
    cur_bgm_id = nil,
    cur_bgm = nil,
    cur_bgm_gain = 0.0,
    prev_bgm = nil,
    prev_bgm_gain = 0.0,
    amb_id = nil,
    amb_source = nil,
    amb_gain = 0.0,
    lens_amb_id = nil,
    lens_amb_source = nil,
    lens_amb_gain = 0.0,
  }

  local function load_source(cache, id, mode)
    if not id then
      return nil
    end
    if cache[id] ~= nil then
      return cache[id] or nil
    end
    local path = "assets/audio/" .. id .. ".wav"
    if not love.filesystem.getInfo(path) then
      cache[id] = false
      return nil
    end
    local src = safe_call(love.audio.newSource, path, mode)
    if src then
      cache[id] = src
      return src
    end
    cache[id] = false
    return nil
  end

  function st:effective_master()
    if self.focus_paused then
      return 0.0
    end
    return self.master_volume
  end

  function st:set_master_volume(v)
    self.master_volume = math.max(0.0, math.min(1.0, v))
    return self.master_volume
  end

  function st:adjust_volume(delta)
    local stepped = math.floor((self.master_volume + delta) * 10 + 0.5) / 10
    return self:set_master_volume(stepped)
  end

  function st:set_focus_paused(paused)
    self.focus_paused = paused == true
    local m = self:effective_master()
    if self.cur_bgm then
      safe_call(self.cur_bgm.setVolume, self.cur_bgm, self.cur_bgm_gain * m)
    end
    if self.amb_source then
      safe_call(self.amb_source.setVolume, self.amb_source, self.amb_gain * m)
    end
    if self.lens_amb_source then
      safe_call(self.lens_amb_source.setVolume, self.lens_amb_source, self.lens_amb_gain * m)
    end
  end

  function st:play_bgm(id)
    if id == self.cur_bgm_id then
      return
    end
    if self.prev_bgm then
      safe_call(self.prev_bgm.stop, self.prev_bgm)
    end
    self.prev_bgm = self.cur_bgm
    self.prev_bgm_gain = self.cur_bgm_gain
    self.cur_bgm_id = id
    self.cur_bgm = load_source(self.bgm_cache, id, "stream")
    self.cur_bgm_gain = 0.0
    if self.cur_bgm then
      safe_call(self.cur_bgm.setLooping, self.cur_bgm, true)
      safe_call(self.cur_bgm.setVolume, self.cur_bgm, 0.0)
      safe_call(self.cur_bgm.play, self.cur_bgm)
    end
  end

  function st:set_room_ambient(id)
    if id == self.amb_id then
      return
    end
    if self.amb_source then
      safe_call(self.amb_source.stop, self.amb_source)
    end
    self.amb_id = id
    self.amb_source = load_source(self.amb_cache, id, "stream")
    self.amb_gain = 0.0
    if self.amb_source then
      safe_call(self.amb_source.setLooping, self.amb_source, true)
      safe_call(self.amb_source.setVolume, self.amb_source, 0.0)
      safe_call(self.amb_source.play, self.amb_source)
    end
  end

  function st:play_sfx(id, gain, pitch, reuse_base)
    if self.focus_paused then
      return
    end
    local base = load_source(self.sfx_cache, id, "static")
    if not base then
      return
    end
    local src
    if reuse_base then
      src = base
      safe_call(src.stop, src)
    else
      src = safe_call(base.clone, base) or base
    end
    safe_call(src.setVolume, src, (gain or 0.75) * self.master_volume)
    if pitch then
      safe_call(src.setPitch, src, pitch)
    end
    safe_call(src.play, src)
  end

  function st:update(dt, active_lens)
    local m = self:effective_master()
    local step = (dt or 0.016) * 0.9

    if self.cur_bgm then
      self.cur_bgm_gain = math.min(0.85, self.cur_bgm_gain + step)
      safe_call(self.cur_bgm.setVolume, self.cur_bgm, self.cur_bgm_gain * m)
    end
    if self.prev_bgm then
      self.prev_bgm_gain = math.max(0.0, self.prev_bgm_gain - step * 1.4)
      safe_call(self.prev_bgm.setVolume, self.prev_bgm, self.prev_bgm_gain * m)
      if self.prev_bgm_gain <= 0.001 then
        safe_call(self.prev_bgm.stop, self.prev_bgm)
        self.prev_bgm = nil
      end
    end

    if self.amb_source then
      local softness = (active_lens and active_lens.rain_softness) or 0.0
      local target_amb = 0.60 * (1.0 - softness * 0.62)
      self.amb_gain = self.amb_gain + (target_amb - self.amb_gain) * math.min(1.0, (dt or 0.016) * 3.0)
      safe_call(self.amb_source.setVolume, self.amb_source, self.amb_gain * m)
    end

    -- Prevent double-playing when the same track is already active as main BGM.
    local wanted_layer = active_lens and active_lens.audio_layer or nil
    if wanted_layer and wanted_layer == self.cur_bgm_id then
      wanted_layer = nil
    end

    if wanted_layer ~= self.lens_amb_id then
      if self.lens_amb_source then
        safe_call(self.lens_amb_source.stop, self.lens_amb_source)
      end
      self.lens_amb_id = wanted_layer
      self.lens_amb_source = load_source(self.lens_cache, wanted_layer, "stream")
      self.lens_amb_gain = 0.0
      if self.lens_amb_source then
        safe_call(self.lens_amb_source.setLooping, self.lens_amb_source, true)
        safe_call(self.lens_amb_source.setPitch, self.lens_amb_source, (active_lens and active_lens.audio_pitch) or 1.0)
        safe_call(self.lens_amb_source.setVolume, self.lens_amb_source, 0.0)
        safe_call(self.lens_amb_source.play, self.lens_amb_source)
      end
    elseif self.lens_amb_source then
      self.lens_amb_gain = math.min(0.55, self.lens_amb_gain + (dt or 0.016) * 0.4)
      safe_call(self.lens_amb_source.setPitch, self.lens_amb_source, (active_lens and active_lens.audio_pitch) or 1.0)
      safe_call(self.lens_amb_source.setVolume, self.lens_amb_source, self.lens_amb_gain * m)
    end
  end

  return st
end

return audio
