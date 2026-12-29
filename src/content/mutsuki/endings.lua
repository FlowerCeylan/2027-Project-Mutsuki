-- Three equal endings for 《睦月》: 「长眠」「照常」「睦月」.
-- Strictly obeys SPIRITUAL_CORE.md:
--   - Zero good/bad/true hierarchy, zero judgment, zero forced tears, contradictions stay honest.
--   - Zero depiction of self-harm methods, tools, or heights.
--   - Held items color 2-4 concrete details in every ending without locking any ending out.
local endings = {}

endings.META = {
  sleep = {
    id = "sleep",
    title = "长眠",
    mark_label = "· 静音的窗台 ·",
    bgm = "bgm_apartment",
  },
  routine = {
    id = "routine",
    title = "照常",
    mark_label = "· 七点的闹钟 ·",
    bgm = "bgm_apartment",
  },
  mutsuki = {
    id = "mutsuki",
    title = "睦月",
    mark_label = "· 一月一日的窗 ·",
    bgm = "bgm_morning",
  },
}

function endings.build_sequence(ending_id, hs)
  local lines = {}
  local has = function(id)
    return hs and hs:has_item(id)
  end

  if ending_id == "sleep" then
    lines[#lines + 1] = "梦里的雪停在了半空，四周渐渐静下来。"
    lines[#lines + 1] = "一月一日清晨。冬日的阳光斜斜照进一居室的木地板。"
    lines[#lines + 1] = "床头柜上静音扣放的手机屏幕亮了起来。"
    lines[#lines + 1] = "父亲：「新年快乐，睦月。有好好吃饭吗」"
    lines[#lines + 1] = "屏幕暗下去，又再次亮起。没有人回复。"
    lines[#lines + 1] = "同事们的群发新年问候一条接一条叠在上面：「藤原さん、あけましておめでとうございます。」"
    if has("umbrella") then
      lines[#lines + 1] = "玄关门后还靠着那把带樟脑味的旧伞。"
    end
    if has("hot_drink") then
      lines[#lines + 1] = "桌上那罐便利店热饮已经彻底凉透了。"
    end
    if has("father_note") then
      lines[#lines + 1] = "外套口袋露出一角折旧的浅黄便签。"
    end
    lines[#lines + 1] = "窗台上的绿萝静静立在晨光里。"
    lines[#lines + 1] = "楼下自动贩卖机旁边，那只灰猫蹲着，等了一会儿。"
    return lines
  end

  if ending_id == "routine" then
    lines[#lines + 1] = "指尖传来一点清晰的痛感，雪景从眼底退开了。"
    lines[#lines + 1] = "一月一日清晨，床头的闹钟在七点整响起来。"
    lines[#lines + 1] = "她坐起身，关掉闹钟，走到洗脸池边用冷水洗了脸。"
    lines[#lines + 1] = "镜子里的人和昨天一样，眼睛干干的。"
    if has("father_note") then
      lines[#lines + 1] = "路过餐桌时，她把那碗凉掉的面端进了微波炉。"
    end
    if has("hot_drink") then
      lines[#lines + 1] = "顺手把桌上的罐装饮品放进了外套口袋。"
    end
    if has("half_earphone") then
      lines[#lines + 1] = "缠结的旧耳机还挂在包带上，一摇一晃。"
    end
    if has("umbrella") then
      lines[#lines + 1] = "门后靠着那把带樟脑味的旧伞，她看了一眼，今天没有下雨。"
    end
    if has("stray_cat") then
      lines[#lines + 1] = "下楼路过自动贩卖机时，灰猫抬头看了她一眼，她脚步没停。"
    end
    lines[#lines + 1] = "她站在玄关，整理好衣领，手里握着写有「藤原」的工牌。"
    lines[#lines + 1] = "外面的街道照常运转，大家照常吃饭、出门、过新年。"
    lines[#lines + 1] = "什么也没有彻底解开，她继续照常过着这一天。"
    return lines
  end

  -- ending_id == "mutsuki"
  lines[#lines + 1] = "屋里的雪已经停了。推开窗时，一月一日清晨的冷空气迎面吹进来。"
  lines[#lines + 1] = "一居室里，她也推开了窗。楼下马路很清亮，远处电车准点开过。"
  lines[#lines + 1] = "母亲走后究竟哪里变了，她还是说不上来；昨天没想通的事，今天也依然没想通。"
  lines[#lines + 1] = "依然没有眼泪。只是屋里透进了新年的冷风。"
  if has("stray_cat") or has("hot_drink") then
    lines[#lines + 1] = "她披上外套下楼，在自动贩卖机旁边蹲下来，灰猫慢吞吞地蹭了过来。"
  end
  if has("umbrella") then
    lines[#lines + 1] = "出门前顺手拿上了玄关那把旧伞，冬天的太阳照在伞面上很淡。"
  end
  if has("firefly_jar") or has("crayon") then
    lines[#lines + 1] = "楼梯间的扶手上落着一条暖黄色的晨光，她站着看了一会儿。"
  end
  if has("phone") then
    lines[#lines + 1] = "她拿起手机，回拨了那通未接来电。"
  else
    lines[#lines + 1] = "回到床头柜前，她按亮静音的手机，回拨了那通未接来电。"
  end
  lines[#lines + 1] = "响了三声，电话那头安静了一下，传来父亲略显笨拙的声音：「……睦月？」"
  lines[#lines + 1] = "「嗯。新年好。」"
  lines[#lines + 1] = "一月一日，睦月。平凡的一天照常开始了。"
  return lines
end

return endings
