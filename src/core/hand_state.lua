-- Core state machine for Mutsuki's signature mechanics across all 7 nights (Acts 1-3 + Final Night):
-- 1. Hand capacity (3 slots) & visible overload squeeze (4/3 forced burdens)
-- 2. Age-based transformation of carried心象 (Act 1 -> Act 2 -> Act 3)
-- 3. Perception lens query (changes environment perception, never hard-locks paths)
-- 4. Independent ruin registry for EVERY left-behind or set-down non-forced item (never consolidated)
-- 5. Sit / Pause Anywhere (zero penalty, zero timer, strictly decoupled from endings)
local hand_state = {}

hand_state.MAX_HAND = 3

local DEFAULT_LENS = {
  id = "none",
  tint = { 1.0, 1.0, 1.0 },
  saturation = 1.0,
  warmth = 0.0,
  vignette = 0.18,
  crowd_distance = 18,
  reveal_tag = nil,
  rain_softness = 0.0,
  audio_layer = nil,
  audio_pitch = 1.0,
}

local function copy_list(list)
  local out = {}
  for i = 1, #list do
    out[i] = list[i]
  end
  return out
end

local function copy_set(set)
  local out = {}
  for k, v in pairs(set) do
    if v then
      out[k] = true
    end
  end
  return out
end

local function list_index_of(list, value)
  for i = 1, #list do
    if list[i] == value then
      return i
    end
  end
  return nil
end

--- Create a new HandState backed by an item catalog table.
function hand_state.new(catalog)
  assert(type(catalog) == "table", "item catalog is required")

  local st = {
    catalog = catalog,
    act = 1,                  -- 1=童年, 2=少年, 3=成年, 4=终夜(大晦日)
    night = 1,                -- 1..7 (Dec 25 .. Dec 31)
    bag = {},                 -- Act 1 unlimited childhood pickups (ordered IDs)
    act2_found = {},          -- Act 2 discovered keepsakes available at Door 2
    hand = {},                -- Active carried items (up to 3 normally, >3 during visible squeeze)
    active_index = 0,         -- 0 = empty-handed / neutral perception, 1..#hand = holding that lens
    ruins = {},               -- Map<item_id, true>: EVERY left-behind/dropped memory gets its own ruin
    doors_passed = {},        -- Map<door_id, true>: irreversible doors
    forced_locked = {},       -- Map<item_id, true>: currently locked forced items
    flags = {},               -- Non-judging narrative facts only
    -- Strictly decoupled pause/rest states (SPIRITUAL_CORE.md Principle 3)
    is_sitting = false,
    is_burying_face = false,
  }

  local function current_list(self)
    if self.act == 1 and not self.doors_passed.door_1 then
      return self.bag
    end
    return self.hand
  end

  function st:get_held_ids()
    return copy_list(current_list(self))
  end

  function st:has_item(item_id)
    return list_index_of(current_list(self), item_id) ~= nil
  end

  function st:get_item_form(item_id, act_override)
    local def = self.catalog[item_id]
    if not def then
      return nil
    end
    local target_act = act_override or math.min(3, self.act)
    local form = def.forms[target_act] or def.forms[3] or def.forms[2] or def.forms[1]
    return form, def
  end

  --- Pick up an item during Act 1 (unlimited capacity before Door 1).
  function st:collect_childhood_item(item_id)
    assert(self.catalog[item_id], "unknown item_id: " .. tostring(item_id))
    if self.act ~= 1 or self.doors_passed.door_1 then
      return false, "door_1_already_passed"
    end
    if list_index_of(self.bag, item_id) then
      return false, "already_collected"
    end
    self.bag[#self.bag + 1] = item_id
    if self.active_index == 0 then
      self.active_index = #self.bag
    end
    return true
  end

  --- Discover an Act 2 keepsake (enters hand immediately, pushing to 4/3 if full so player chooses what to keep).
  function st:discover_act2_item(item_id)
    assert(self.catalog[item_id], "unknown item_id: " .. tostring(item_id))
    if self.act ~= 2 or self.doors_passed.door_2 then
      return false, "not_in_act2"
    end
    if not list_index_of(self.act2_found, item_id) then
      self.act2_found[#self.act2_found + 1] = item_id
    end
    if not list_index_of(self.hand, item_id) then
      self.hand[#self.hand + 1] = item_id
      if self.active_index == 0 then
        self.active_index = #self.hand
      end
    end
    return true
  end

  --- Return all non-forced candidate items eligible for selection at Door 2.
  function st:get_door2_candidates()
    local out = {}
    local seen = {}
    for _, id in ipairs(self.hand) do
      local def = self.catalog[id]
      if def and not def.forced and not self.ruins[id] and not seen[id] then
        seen[id] = true
        out[#out + 1] = id
      end
    end
    for _, id in ipairs(self.act2_found) do
      local def = self.catalog[id]
      if def and not def.forced and not self.ruins[id] and not seen[id] then
        seen[id] = true
        out[#out + 1] = id
      end
    end
    return out
  end

  --- Cross Door 1: select exactly MAX_HAND (3) childhood items to keep.
  --- Every other childhood item becomes its own dedicated ruin.
  function st:pass_door_1(chosen_ids, all_childhood_ids)
    if self.doors_passed.door_1 then
      return false, "door_1_already_passed"
    end
    if type(chosen_ids) ~= "table" or #chosen_ids ~= hand_state.MAX_HAND then
      return false, "must_choose_exact_three"
    end

    local chosen_set = {}
    for _, id in ipairs(chosen_ids) do
      if chosen_set[id] then
        return false, "duplicate_choice"
      end
      if not list_index_of(self.bag, id) then
        return false, "item_not_in_bag:" .. tostring(id)
      end
      chosen_set[id] = true
    end

    local left_behind = {}
    local pool = all_childhood_ids or self.bag
    for _, id in ipairs(pool) do
      if not chosen_set[id] then
        self.ruins[id] = true
        left_behind[#left_behind + 1] = id
      end
    end
    for _, id in ipairs(self.bag) do
      if not chosen_set[id] and not self.ruins[id] then
        self.ruins[id] = true
        left_behind[#left_behind + 1] = id
      end
    end

    self.hand = copy_list(chosen_ids)
    self.doors_passed.door_1 = true
    self.act = 2
    self.night = 3
    self.active_index = 1
    self.is_sitting = false
    self.is_burying_face = false

    return true, left_behind
  end

  --- Cross Door 2 (Adolescence -> Adulthood):
  --- With `report_card` occupying 1 slot during Door 2, choose up to 2 free memories to bring into Act 3.
  --- Every unchosen candidate / Act 2 non-forced memory becomes its own independent ruin.
  function st:pass_door_2(chosen_free_ids, all_act2_nonforced_ids)
    if self.doors_passed.door_2 then
      return false, "door_2_already_passed"
    end
    local candidates = self:get_door2_candidates()
    local required = math.min(2, #candidates)
    if type(chosen_free_ids) ~= "table" or #chosen_free_ids ~= required then
      return false, "must_choose_exact_two"
    end

    local chosen_set = {}
    for _, id in ipairs(chosen_free_ids) do
      if chosen_set[id] then
        return false, "duplicate_choice"
      end
      if not list_index_of(candidates, id) then
        return false, "item_not_eligible:" .. tostring(id)
      end
      chosen_set[id] = true
    end

    local left_behind = {}
    local function mark_ruin(id)
      local def = self.catalog[id]
      if def and not def.forced and not chosen_set[id] and not self.ruins[id] then
        self.ruins[id] = true
        left_behind[#left_behind + 1] = id
      end
    end
    for _, id in ipairs(candidates) do
      mark_ruin(id)
    end
    for _, id in ipairs(all_act2_nonforced_ids or {}) do
      mark_ruin(id)
    end

    -- Enter Act 3 with chosen free memories intact; report_card remains behind with high school.
    self.forced_locked.report_card = nil
    self.hand = copy_list(chosen_free_ids)
    self.doors_passed.door_2 = true
    self.act = 3
    self.night = 5
    self.active_index = (#self.hand > 0) and 1 or 0
    self.is_sitting = false
    self.is_burying_face = false

    return true, left_behind
  end

  --- Visible hand squeeze: place a forced burden (e.g., report_card, work_badge, phone) directly into hand.
  --- Does NOT silently delete existing items; pushes #hand above MAX_HAND so player experiences the squeeze.
  function st:inject_forced_item(item_id)
    local def = self.catalog[item_id]
    assert(def, "unknown item_id: " .. tostring(item_id))
    if list_index_of(self.hand, item_id) then
      return false, "already_in_hand"
    end
    self.hand[#self.hand + 1] = item_id
    self.forced_locked[item_id] = true
    return true
  end

  function st:is_overloaded()
    return self.act >= 2 and (#self.hand > hand_state.MAX_HAND)
  end

  function st:can_pass_doors()
    return not self:is_overloaded()
  end

  function st:move_speed_multiplier()
    if self.is_sitting or self.is_burying_face then
      return 0.0
    end
    if self:is_overloaded() then
      return 0.58
    end
    return 1.0
  end

  --- Player chooses an item to set down (resolving 4/3 overload or freeing space).
  --- Forced items cannot be set down until unlocked via `unlock_forced_item`.
  function st:set_down_item(item_id)
    local idx = list_index_of(self.hand, item_id)
    if not idx then
      return false, "not_in_hand"
    end
    if self.forced_locked[item_id] then
      return false, "forced_item_locked"
    end

    table.remove(self.hand, idx)
    local def = self.catalog[item_id]
    if def and not def.forced and def.ruin_map then
      self.ruins[item_id] = true
    end

    if #self.hand == 0 then
      self.active_index = 0
    elseif self.active_index > #self.hand then
      self.active_index = #self.hand
    elseif self.active_index == idx then
      self.active_index = math.min(idx, #self.hand)
    end
    return true
  end

  --- In Act 3, discovering that a burden can be laid down unlocks it so player may set it down.
  function st:unlock_forced_item(item_id)
    if not self.forced_locked[item_id] then
      return false
    end
    self.forced_locked[item_id] = nil
    return true
  end

  --- Pick up an optional Act 2/3 item (when hand has room below MAX_HAND).
  function st:pick_up_hand_item(item_id)
    assert(self.catalog[item_id], "unknown item_id: " .. tostring(item_id))
    if list_index_of(self.hand, item_id) then
      return false, "already_in_hand"
    end
    if #self.hand >= hand_state.MAX_HAND then
      return false, "hand_full"
    end
    self.hand[#self.hand + 1] = item_id
    if self.active_index == 0 then
      self.active_index = #self.hand
    end
    return true
  end

  function st:get_ruin_ids()
    local ids = {}
    for id, active in pairs(self.ruins) do
      if active then
        ids[#ids + 1] = id
      end
    end
    table.sort(ids)
    return ids
  end

  function st:has_ruin(item_id)
    return self.ruins[item_id] == true
  end

  --- Cycle currently active perception lens (includes 0 = neutral / empty hands).
  function st:cycle_active_item(delta)
    local list = current_list(self)
    local total = #list + 1
    local step = delta or 1
    self.active_index = ((self.active_index + step) % total + total) % total
    return self:get_active_item_id()
  end

  function st:select_active_item(item_id)
    if item_id == nil then
      self.active_index = 0
      return true
    end
    local idx = list_index_of(current_list(self), item_id)
    if not idx then
      return false
    end
    self.active_index = idx
    return true
  end

  function st:get_active_item_id()
    local list = current_list(self)
    if self.active_index < 1 or self.active_index > #list then
      return nil
    end
    return list[self.active_index]
  end

  function st:get_active_lens()
    local id = self:get_active_item_id()
    if not id then
      return DEFAULT_LENS
    end
    local form = self:get_item_form(id)
    if not form or not form.lens then
      return DEFAULT_LENS
    end
    local merged = {}
    for k, v in pairs(DEFAULT_LENS) do
      merged[k] = v
    end
    for k, v in pairs(form.lens) do
      merged[k] = v
    end
    merged.id = id
    return merged
  end

  -- Sit / Pause Anywhere: strictly zero counter, zero timer, zero ending influence.
  function st:toggle_sit()
    self.is_burying_face = false
    self.is_sitting = not self.is_sitting
    return self.is_sitting
  end

  function st:set_sitting(val)
    self.is_sitting = val == true
    if self.is_sitting then
      self.is_burying_face = false
    end
  end

  function st:set_burying_face(val)
    self.is_burying_face = val == true
    if self.is_burying_face then
      self.is_sitting = false
    end
  end

  function st:to_snapshot()
    return {
      act = self.act,
      night = self.night,
      bag = copy_list(self.bag),
      act2_found = copy_list(self.act2_found),
      hand = copy_list(self.hand),
      active_index = self.active_index,
      ruins = copy_set(self.ruins),
      doors_passed = copy_set(self.doors_passed),
      forced_locked = copy_set(self.forced_locked),
      flags = copy_set(self.flags),
    }
  end

  function st:load_snapshot(snap, ledger)
    if type(snap) ~= "table" then
      return false
    end
    self.act = snap.act or 1
    self.night = snap.night or 1
    self.bag = copy_list(snap.bag or {})
    self.act2_found = copy_list(snap.act2_found or {})
    self.hand = copy_list(snap.hand or {})
    self.active_index = snap.active_index or 0
    self.ruins = copy_set(snap.ruins or {})
    self.doors_passed = copy_set(snap.doors_passed or {})
    self.forced_locked = copy_set(snap.forced_locked or {})
    self.flags = copy_set(snap.flags or {})
    if ledger then
      for door_id, passed in pairs(ledger.passed_doors or {}) do
        if passed then
          self.doors_passed[door_id] = true
        end
      end
      for item_id, left in pairs(ledger.left_behind or {}) do
        if left then
          self.ruins[item_id] = true
        end
      end

      local function filter_out_ruins(list)
        local kept = {}
        for i = 1, #list do
          if not self.ruins[list[i]] then
            kept[#kept + 1] = list[i]
          end
        end
        return kept
      end
      self.bag = filter_out_ruins(self.bag)
      self.hand = filter_out_ruins(self.hand)
      self.act2_found = filter_out_ruins(self.act2_found)

      if self.doors_passed.door_2 then
        if self.act < 3 then
          self.act = 3
        end
        if self.night < 5 then
          self.night = 5
        end
        self.forced_locked.report_card = nil
        local rc_idx = list_index_of(self.hand, "report_card")
        if rc_idx then
          table.remove(self.hand, rc_idx)
        end
      elseif self.doors_passed.door_1 then
        if self.act < 2 then
          self.act = 2
        end
        if self.night < 3 then
          self.night = 3
        end
        if #self.hand == 0 and #self.bag > 0 then
          for i = 1, math.min(hand_state.MAX_HAND, #self.bag) do
            self.hand[#self.hand + 1] = self.bag[i]
          end
        end
      end
    end

    local cur = current_list(self)
    if self.active_index > #cur then
      self.active_index = #cur
    elseif self.active_index < 0 then
      self.active_index = 0
    end
    self.is_sitting = false
    self.is_burying_face = false
    return true
  end

  return st
end

return hand_state
