-- Seven-night real-world progression in Mutsuki's 1K rented apartment (Dec 25 .. Dec 31 Omisoka).
-- World stays ordinary and unchanged; subtle environmental details mark the passing days.
local reality = {}

reality.NIGHTS = {
  [1] = {
    date_label = "12月25日 · 夜一",
    calendar = "日历翻在十二月二十五日。窗外商业街的圣诞灯饰刚撤掉一半。",
    pothos = "窗台上的绿萝大多还绿着，只有靠墙一片叶尖微微发黄。",
    window = "楼下便利店的灯光白得干净。一只灰猫蹲在自动贩卖机旁边。",
    desk = "桌上放着浅灰封皮的梦日记，扉页写着「藤原睦月」。",
    phone = function()
      return {
        "扣在床头柜上的手机亮了一下。",
        "同事：「藤原さん，这周辛苦了，圣诞快乐。」",
        "父亲：「听说那边降温了，厚被子拿出来了吗？」",
      }
    end,
    diary_saved = "写下了十二月二十五日。扉页上的「藤原睦月」四个字很清晰。",
    dream_map = "childhood_bedroom",
  },

  [2] = {
    date_label = "12月26日 · 夜二",
    calendar = "日历翻在十二月二十六日。明天就是今年最后一天上班（仕事納め）。",
    pothos = "窗台上的绿萝，靠墙那几片叶子比昨天又黄了一点。",
    window = "楼下街道比平时安静，那只灰猫还蹲在原来的位置。",
    desk = "桌上放着刚从超市买回来的年越しそば，还没拆封。",
    phone = function()
      return {
        "手机开着静音，屏幕按亮时有两条未读。",
        "同事：「藤原さん，明天仕事納め辛苦了，提前祝新年好。」",
        "父亲：「天冷了，今年不回来也没关系。记得按时吃饭。」",
      }
    end,
    diary_saved = "在床边的本子上写下了今天的日期。扉页上的名字还是「藤原睦月」。",
    dream_map = "childhood_bedroom",
  },

  [3] = {
    date_label = "12月27日 · 夜三",
    calendar = "日历翻在十二月二十七日。仕事納め结束了，接下来连休到一月三日。",
    pothos = "给绿萝浇了一点水，水珠顺着盆底慢慢渗出来。",
    window = "对面公寓楼有几户拉上了窗帘，大概已经回老家过年了。",
    desk = "玄关放着通勤包。梦日记扉页上，「睦月」两字的墨迹浅了一点。",
    phone = function()
      return {
        "工作群里刷过一排整齐的「今年一年お世話になりました！」「お疲れ様です」。",
        "父亲：「放假了就多睡一会儿。」",
      }
    end,
    diary_saved = "写下了十二月二十七日。扉页上的「藤原」很清楚，「睦月」淡了一些。",
    dream_map = "adolescent_bedroom",
  },

  [4] = {
    date_label = "12月28日 · 夜四",
    calendar = "日历翻在十二月二十八日。年末休假的第一天，屋里一整天没开电视。",
    pothos = "窗边透进一点冷风，绿萝叶子轻轻晃了一下。",
    window = "马路上车很少。灰猫蜷在便利店门前的暖风口下。",
    desk = "桌上摆着吃了一半的便利店便当盒，旁边压着几张空白年贺状。",
    phone = function()
      return {
        "手机一整天都很安静，只有一条气象厅发来的年末降温提醒。",
      }
    end,
    diary_saved = "写下了十二月二十八日。笔尖划过纸面，房间里只有很轻的沙沙声。",
    dream_map = "adolescent_bedroom",
  },

  [5] = {
    date_label = "12月29日 · 夜五",
    calendar = "日历翻在十二月二十九日。离新年只剩两天。",
    pothos = "绿萝最下面两片叶子彻底枯黄了，搭在陶瓷盆边。",
    window = "天色很灰，像是要下一点细雪。楼下的灰猫抬头往楼上看了一眼。",
    desk = "便利店的白色塑料袋堆在桌角。梦日记扉页上几乎只剩工整的「藤原」。",
    phone = function()
      return {
        "群里有人发了返乡新干线的照片。",
        "父亲：「老家这边下雪了。你那边呢？」",
      }
    end,
    diary_saved = "写下了十二月二十九日。扉页上只剩清晰的「藤原」二字。",
    dream_map = "adult_bedroom",
  },

  [6] = {
    date_label = "12月30日 · 夜六",
    calendar = "日历翻在十二月三十日。日历薄得只剩最后一页。",
    pothos = "窗台摸起来冰凉。绿萝还立在那里。",
    window = "风把空塑料袋吹过马路。便利店夜班的灯照常亮着。",
    desk = "空咖啡罐立在桌角，暖气机每隔几分钟轻响一声。",
    phone = function(hs)
      if hs and hs.flags.phone_muted_in_dream then
        return {
          "扣在床头柜上的手机亮起屏幕：一通来自父亲的未接来电。",
          "下面跟着一条简短的消息：「明天就是大晦日了，记得吃面。」",
        }
      end
      return {
        "父亲发来一条简短的消息：「明天就是大晦日了，记得吃面。」",
        "界面停在输入框里，光标一闪一闪。",
      }
    end,
    diary_saved = "写下了十二月三十日。翻过这一页，本子也快写完了。",
    dream_map = "adult_bedroom",
  },

  [7] = {
    date_label = "12月31日 · 大晦日",
    calendar = "日历停在十二月三十一日。明天就是一月一日——睦月。",
    pothos = "窗玻璃上凝了一层薄薄的雾气，绿萝安静地缩在窗台一角。",
    window = "远处寺庙传来低沉的除夜钟声（除夜の鐘）。灰猫还在楼下等着。",
    desk = "那碗年越しそば已经泡开了，碗边冒着很淡的一缕热气。",
    phone = function()
      return {
        "时间走过十一点半。手机安静地扣在床头柜上，还没有新消息进来。",
      }
    end,
    diary_saved = "在最后一页写下了十二月三十一日。扉页上的名字只剩浅浅的压痕。",
    dream_map = "final_courtyard",
  },
}

function reality.get(night)
  return reality.NIGHTS[night] or reality.NIGHTS[1]
end

return reality
