-- Three equal endings for 《睦月》: 「长眠」「照常」「睦月」.
-- Strictly obeys SPIRITUAL_CORE.md:
--   - Third-person ("她") epilogue perspective, contrasting with second-person ("你") daily exploration.
--   - Zero good/bad/true hierarchy, zero judgment, zero forced tears, zero summarizing preachiness.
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
    lines[#lines + 1] = "院子里的落雪停在半空，四周所有的声响一点点退远了。"
    lines[#lines + 1] = "一月一日清晨。冬天的日头斜斜照进一居室的木地板。"
    lines[#lines + 1] = "床头柜上扣放的手机震了一下，背面朝上亮起微光。"
    lines[#lines + 1] = "父亲：「新年快乐，睦月。早饭吃了吗？」"
    lines[#lines + 1] = "屏幕暗下去，隔了一会儿又亮起。始终没有人去拿。"
    lines[#lines + 1] = "同事群发的新年问候一条接一条叠在锁屏上：「藤原小姐，新的一年也请多关照。」"
    if has("umbrella") then
      lines[#lines + 1] = "玄关门后还靠着那把带樟脑味的旧伞。"
    end
    if has("hot_drink") then
      lines[#lines + 1] = "书桌角那罐便利店红茶已经凉透了。"
    end
    if has("father_note") then
      lines[#lines + 1] = "挂在墙上的外套口袋里，露出一角磨白了折痕的浅黄便签。"
    end
    lines[#lines + 1] = "窗台上的绿萝立在清冷的晨光里，叶影落在地板上。"
    lines[#lines + 1] = "楼下自动贩卖机旁边，那只灰猫蹲在太阳底下，抬头往三楼看了一会儿。"
    return lines
  end

  if ending_id == "routine" then
    lines[#lines + 1] = "指尖掐进掌心的一点疼，把旧院的雪色推开了。"
    lines[#lines + 1] = "一月一日清晨七点整，床头的电子闹钟准时响起。"
    lines[#lines + 1] = "她坐起身按掉闹钟，走到洗手台前掬起冷水洗了把脸。"
    lines[#lines + 1] = "镜子里的人和昨晚没有什么两样，眼眶干涩，一滴眼泪也没有。"
    if has("father_note") then
      lines[#lines + 1] = "经过书桌时，她把那碗冷掉的荞麦面端进了微波炉。"
    end
    if has("hot_drink") then
      lines[#lines + 1] = "出门前顺手把桌上的铁罐饮品塞进了大衣口袋。"
    end
    if has("half_earphone") then
      lines[#lines + 1] = "缠在一起的白色旧耳机还挂在通勤包侧袋边，随着步子晃动。"
    end
    if has("umbrella") then
      lines[#lines + 1] = "玄关伞桶里立着那把旧伞，她低头看了一眼，外头天色晴朗。"
    end
    if has("stray_cat") then
      lines[#lines + 1] = "下楼经过自动贩卖机时，灰猫抬起头喵了一声，她的脚步没有停。"
    end
    lines[#lines + 1] = "她在玄关穿好黑皮鞋，理平大衣领口，把印着「藤原」的工牌放进外衣兜里。"
    lines[#lines + 1] = "高架桥上第一班电车准点驶过街口，早起买年货的行人正穿过斑马线。"
    lines[#lines + 1] = "她锁好房门，沿着楼梯走下楼，汇进了新年的冷风里。"
    return lines
  end

  -- ending_id == "mutsuki"
  lines[#lines + 1] = "屋外的雪已经停了。推开木窗时，一月一日清晨的冷风迎面灌进来。"
  lines[#lines + 1] = "回到一居室醒来后，她也走过去推开了窗。楼下路面清亮，远处电车准点驶过。"
  lines[#lines + 1] = "母亲不在之后究竟是哪里不一样了，她还是说不上来；昨晚没想明白的事，今天照旧没有答案。"
  lines[#lines + 1] = "眼眶依然是干的，只是房间里换上了新年的冷空气。"
  if has("stray_cat") or has("hot_drink") then
    lines[#lines + 1] = "她披上外套下了一趟楼，在自动贩卖机旁蹲下身，灰猫慢吞吞走过来蹭了蹭她的手背。"
  end
  if has("umbrella") then
    lines[#lines + 1] = "玄关那把旧伞被她拿出来晾在门边，冬天的日头落在深色伞布上。"
  end
  if has("firefly_jar") or has("crayon") then
    lines[#lines + 1] = "公寓走廊的铁栏杆上落着一道浅黄的晨光，她停下脚步看了一会儿。"
  end
  if has("phone") then
    lines[#lines + 1] = "她从口袋里摸出手机，找到父亲昨晚的号码拨了过去。"
  else
    lines[#lines + 1] = "回到床头柜前，她按亮静音了一整夜的手机，回拨了那通未接来电。"
  end
  lines[#lines + 1] = "听筒里响了三声，那头停顿了一下，传来父亲有些生疏的声音：「……睦月？」"
  lines[#lines + 1] = "「嗯。新年好。」"
  lines[#lines + 1] = "电话那头应了一声，问她早饭吃了没有。窗外新年的第一天开始了。"
  return lines
end

return endings
