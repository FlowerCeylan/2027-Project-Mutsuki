-- Seven-night real-world progression in Mutsuki's 1K rented apartment (Dec 25 .. Dec 31).
-- Written in restrained, natural Chinese second-person ("你") without design-doc labels or Japanese bracket glosses.
local reality = {}

reality.NIGHTS = {
  [1] = {
    date_label = "12月25日 · 夜",
    calendar = "墙上的月历翻在十二月二十五日。楼下商店街正在拆圣诞彩灯，折叠梯磕在路面上。",
    pothos = "窗台上的绿萝大多还绿着，只有靠墙那一片叶尖开始发黄。",
    window = "你隔着玻璃往下看。便利店的灯白得晃眼，一只左耳缺角的灰猫蹲在自动贩卖机旁边。",
    desk = "书桌上摆着浅灰封皮的梦日记。你翻开扉页，上面写着「藤原睦月」。",
    phone = function()
      return {
        "扣在床头柜上的手机震了一下，屏幕亮起两条未读消息。",
        "同事：「藤原小姐，这周辛苦了，圣诞快乐。」",
        "父亲：「看天气预报说你那边降温了，厚被子拿出来了吗？」",
      }
    end,
    diary_saved = "你在新的一页写下十二月二十五日。扉页上的「藤原睦月」四个字笔迹清楚。",
    dream_map = "childhood_bedroom",
  },

  [2] = {
    date_label = "12月26日 · 夜",
    calendar = "月历停在十二月二十六日。明天上完年末最后一天班，公司就要封门放假了。",
    pothos = "靠墙那几片绿萝叶子比昨晚又黄了一圈，叶缘有些发干。",
    window = "楼下马路比平时空旷，那只灰猫还揣着爪子蹲在贩卖机散热口边。",
    desk = "桌角放着下班顺路买回来的跨年荞麦面，塑封膜还没拆。",
    phone = function()
      return {
        "你按亮静音的手机，锁屏上停着两条新消息。",
        "同事：「藤原小姐，明天的年终收尾拜托了，提前祝新年好。」",
        "父亲：「天冷路远，今年不回来也没关系。自己记得按时吃饭。」",
      }
    end,
    diary_saved = "你在床边记下今天的日期。合上本子前看了一眼扉页，上面还是「藤原睦月」。",
    dream_map = "childhood_bedroom",
  },

  [3] = {
    date_label = "12月27日 · 夜",
    calendar = "十二月二十七日。年末最后一天班结束了，红圈一直画到一月三日。",
    pothos = "你往花盆里浇了小半杯水，多余的水顺着瓷碟边缘渗了一圈。",
    window = "对面公寓黑了好几扇窗，拉着严实的遮光帘，大概已经回老家过年了。",
    desk = "通勤包卸在桌脚边。梦日记扉页上，「睦月」两个字不知什么时候淡了一点。",
    phone = function()
      return {
        "工作群里刷过一长串整齐的「今年多谢关照」「各位辛苦了」，你没有往下翻完。",
        "父亲：「放假了就别设闹钟，多睡一会儿。」",
      }
    end,
    diary_saved = "你写下十二月二十七日。扉页上的「藤原」依然深重，「睦月」却浅得像铅笔印。",
    dream_map = "adolescent_bedroom",
  },

  [4] = {
    date_label = "12月28日 · 夜",
    calendar = "十二月二十八日。连休第一天，屋里从早到晚没开过电视。",
    pothos = "窗缝漏进一点夜风，绿萝垂下来的茎叶晃了晃。",
    window = "车道上好半天没有车灯经过。灰猫贴在便利店门前的暖风帘底下打盹。",
    desk = "桌上摆着吃剩一半的便利店便当盒，旁边压着几张还没写收件人的贺年卡。",
    phone = function()
      return {
        "手机一整天都没响过，通知栏里只有一条年末寒潮预警。",
      }
    end,
    diary_saved = "你写下十二月二十八日。笔尖划过纸页，屋里只听得见冰箱压缩机停转的声响。",
    dream_map = "adolescent_bedroom",
  },

  [5] = {
    date_label = "12月29日 · 夜",
    calendar = "十二月二十九日。离新的一年只剩最后两天。",
    pothos = "最底下两片绿萝叶子彻底枯透了，卷曲着搭在白瓷盆沿上。",
    window = "夜空低沉发灰，像是要落雪。楼下的灰猫忽然抬起头，朝你这扇窗看了一眼。",
    desk = "桌角团着两只便利店塑料袋。你翻开梦日记，扉页上几乎只看得清工整的「藤原」。",
    phone = function()
      return {
        "同事在朋友圈发了返乡列车车厢的照片。",
        "父亲：「老家下午开始下雪了。你那边冷不冷？」",
      }
    end,
    diary_saved = "你写下十二月二十九日。扉页后半截名字已经辨不出笔画，只剩「藤原」二字。",
    dream_map = "adult_bedroom",
  },

  [6] = {
    date_label = "12月30日 · 夜",
    calendar = "十二月三十日。整本月历薄得只剩贴在硬纸板上的最后一页。",
    pothos = "你碰了碰窗台，木漆冰凉。剪掉枯叶之后，绿萝还立在原处。",
    window = "夜风推着一只空塑料袋擦过斑马线。楼下便利店的灯彻夜亮着。",
    desk = "喝空的铁皮咖啡罐立在桌角，空调每隔几分钟发出一声换气轻响。",
    phone = function(hs)
      if hs and hs.flags.phone_muted_in_dream then
        return {
          "你拿起扣在床头柜上的手机，屏幕上留着一通父亲的未接来电。",
          "下面隔了十分钟发来一条消息：「明天就是除夕了，记得煮面吃。」",
        }
      end
      return {
        "父亲发来一条短消息：「明天就是除夕了，记得煮面吃。」",
        "你点开了对话框，输入栏里的光标闪动着，一个字也没打出来。",
      }
    end,
    diary_saved = "你写下十二月三十日。翻过这一页，整本日记也只剩最后一张纸了。",
    dream_map = "adult_bedroom",
  },

  [7] = {
    date_label = "12月31日 · 跨年夜",
    calendar = "十二月三十一日。翻过去就是一月一日——睦月。",
    pothos = "玻璃窗凝着一层白雾，绿萝收在窗台内侧，叶面干干净净。",
    window = "远处寺院传来跨年的钟声，一下与一下之间隔得很久。灰猫还蹲在楼下光影交界处。",
    desk = "那碗跨年荞麦面已经拿热水泡开了，纸碗边缘散着一缕淡白的热气。",
    phone = function()
      return {
        "时针走过十一点半。手机正面朝下扣在床头柜上，还没有跨年的消息进来。",
      }
    end,
    diary_saved = "你在最后一页写下十二月三十一日。扉页上的名字已经退成一道空白的纸印。",
    dream_map = "final_courtyard",
  },
}

function reality.get(night)
  return reality.NIGHTS[night] or reality.NIGHTS[1]
end

return reality
