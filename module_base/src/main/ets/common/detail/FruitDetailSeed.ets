/**
 * @author weioule
 * @date 2026-11-14
 * 水果类商品详情页专属种子数据
 */

import { CommodityDetailSeedItem, DetailAttrSeed, DetailRecipeSeed, DetailReviewSeed, DetailSkuSeed, DetailTagSeed, DetailTextSeed, RecipeStepSeed } from '../CommodityDetailSeed';

/** 水果分类 10 个 SKU 的详情页专属内容，顺序与 CommoditySeed 的水果商品一致 */
export function getFruitDetailSeeds(): CommodityDetailSeedItem[] {
  return [
    new CommodityDetailSeedItem('apple',
      '脆甜多汁 个头均匀',
      '烟台产区 · 霜降采收 · 当日直发',
      '山东烟台 · 霜降后采收 · 树上挂糖',
      '入选苹果实时热销榜',
      '脆甜多汁',
      [
        new DetailSkuSeed('4个', 0, -1),
        new DetailSkuSeed('8个 家庭装', 6, 0),
        new DetailSkuSeed('约1.5kg 精选装', 13, 1),
        new DetailSkuSeed('整箱约3kg', 27, 2)
      ],
      [
        new DetailTextSeed('烟台产区', '原料产地'),
        new DetailTextSeed('霜降采收', '推荐理由'),
        new DetailTextSeed('脆甜多汁', '口感风味'),
        new DetailTextSeed('树上挂糖', '品质保障')
      ],
      ['花青素', '果胶'],
      ['膳食纤维', '钾', '维生素C', '维生素A', '葡萄糖'],
      [
        new DetailTagSeed('脆甜多汁', 175),
        new DetailTagSeed('个头均匀', 148),
        new DetailTagSeed('很新鲜', 128),
        new DetailTagSeed('冰糖心', 106),
        new DetailTagSeed('生吃好吃', 82),
        new DetailTagSeed('会员', 58),
        new DetailTagSeed('回头客', 43),
        new DetailTagSeed('我的', 14)
      ],
      [
        new DetailReviewSeed('苹***迷', '苹果个头很均匀，皮色红润有光泽，咬下去咔嚓脆，汁水顺着手指流，甜度刚好不齁，4个当早餐啃一周。',
          '2026-09-09', '来自青岛', 39, '脆甜多汁', [0, 2], 5, true, true),
        new DetailReviewSeed('健***控', '洗干净带皮啃，果肉硬脆带果香，放两周还是脆的，比超市那种面的好吃多了，回购好几次。', '2026-09-06',
          '来自济南', 28, '个头均匀', [1]),
        new DetailReviewSeed('家***常', '给孩子切块当加餐，甜度自然不齁，冰糖心的果然更甜，冷藏之后脆度加倍，家里人都爱吃。',
          '2026-09-03', '来自烟台', 20, '冰糖心', [0], 5, true),
        new DetailReviewSeed('买***手', '分量称过是足的，网套包裹没有磕碰，蒂还是绿的，削皮后里面颜色很白很新鲜，价格比超市实惠。',
          '2026-08-30', '来自天津', 13, '很新鲜'),
        new DetailReviewSeed('匿***客', '整体不错，有一个稍微偏小一点，其余都很均匀，脆甜度也够，冷藏放了一周还是很脆，整体满意。',
          '2026-08-26', '来自石家庄', 7, '生吃好吃', [2], 4)
      ],
      [
        new DetailRecipeSeed('苹果派', '30分钟以内', '进阶挑战', '烤箱', '烘焙时光', 0,
          [
            new RecipeStepSeed('备料切丁', '苹果去皮去核切小丁，低筋面粉过筛，黄油软化备用。'),
            new RecipeStepSeed('调味腌制', '苹果丁加红糖和少许肉桂粉拌匀，静置15分钟让糖分渗出。'),
            new RecipeStepSeed('揉派面团', '面粉加黄油、盐和水揉成光滑面团，冷藏松弛20分钟。'),
            new RecipeStepSeed('组装派盘', '面团擀薄片铺入烤盘，倒入苹果馅料，表面撒杏仁片。'),
            new RecipeStepSeed('烘烤定型', '烤箱200度预热，烤25分钟至表皮金黄酥脆出炉。')
          ]),
        new DetailRecipeSeed('苹果银耳汤', '1小时以内', '进阶挑战', '汤锅', '慢炖记', 1,
          [
            new RecipeStepSeed('泡发银耳', '干银耳冷水浸泡2小时至完全发开，撕成小朵去黄根。'),
            new RecipeStepSeed('处理苹果', '苹果洗净去核切块，泡淡盐水5分钟防止氧化变色。'),
            new RecipeStepSeed('银耳起胶', '银耳加足量清水大火烧开，转小火慢炖30分钟至出胶。'),
            new RecipeStepSeed('加入苹果', '放入苹果块和红枣，继续小火炖20分钟果肉变软。'),
            new RecipeStepSeed('调味出锅', '加冰糖调味，再炖5分钟糖化即可关火出锅。')
          ]),
        new DetailRecipeSeed('糖心苹果沙拉', '15分钟以内', '新手友好', '无需厨具', '轻食记', 2,
          [
            new RecipeStepSeed('洗净沥干', '苹果、生菜、小番茄洗净，用厨房纸吸干表面水分。'),
            new RecipeStepSeed('切配食材', '苹果去核切薄片泡盐水，生菜手撕小朵，小番茄对半切。'),
            new RecipeStepSeed('组装摆盘', '碗底铺生菜，摆上苹果片和小番茄，撒蓝莓和坚果碎。'),
            new RecipeStepSeed('调制酱汁', '橄榄油加黑醋、少许盐和黑胡椒调匀，淋在沙拉上。'),
            new RecipeStepSeed('轻拌享用', '拌匀让酱汁裹满食材，冷藏10分钟风味更佳。')
          ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '4个', ''),
        new DetailAttrSeed('产地', '山东烟台', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】烟台红富士苹果，果形圆润端正，果色红润有光泽，果肉致密脆硬，咬开汁水丰盈，酸甜适口。',
        '【产地】山东烟台丘陵坡地种植，霜降后昼夜温差大，利于糖分积累，果面自然着色红亮。',
        '【保鲜】采收后立即套网分级装箱，阴凉通风处可存两到三周，冷藏存放脆度保持更久。',
        '【食用建议】洗净带皮生食口感最佳，也可切块煮汤、做苹果派或沙拉；切开后请浸泡盐水防氧化变色。'
      ],
      ['红富士苹果 · 脆甜多汁', '烟台产区 · 霜降采收', '生食煲汤 · 一果多吃'],
      ['果形圆润红润有光泽，咬开果肉致密脆硬，汁水丰盈酸甜适口。',
        '烟台丘陵坡地霜降后采收，昼夜温差大，糖分积累充分。',
        '生食脆甜，煮汤清甜，做派香糯，一果多吃家常常备。']
    ),
    new CommodityDetailSeedItem('banana',
      '软糯香甜 自然成熟',
      '高山产区 · 自然催熟 · 冷链到家',
      '云南高山种植 · 自然催熟 · 软糯香甜',
      '入选香蕉实时热销榜',
      '软糯香甜',
      [
        new DetailSkuSeed('约1kg', 0, -1),
        new DetailSkuSeed('约2kg 两把', 5, 0),
        new DetailSkuSeed('约3.5kg 家庭装', 11, 1),
        new DetailSkuSeed('整箱约5kg', 18, 2)
      ],
      [
        new DetailTextSeed('高山产区', '原料产地'),
        new DetailTextSeed('自然成熟', '推荐理由'),
        new DetailTextSeed('软糯香甜', '口感风味'),
        new DetailTextSeed('树熟采摘', '品质保障')
      ],
      ['香蕉素', '钾'],
      ['膳食纤维', '维生素B6', '维生素C', '镁', '碳水化合物'],
      [
        new DetailTagSeed('软糯香甜', 162),
        new DetailTagSeed('无涩口', 141),
        new DetailTagSeed('很新鲜', 122),
        new DetailTagSeed('自然熟', 101),
        new DetailTagSeed('即食方便', 79),
        new DetailTagSeed('会员', 56),
        new DetailTagSeed('回头客', 40),
        new DetailTagSeed('我的', 13)
      ],
      [
        new DetailReviewSeed('芭***迷', '成熟度刚好，皮黄有少量麻点，剥开来果肉饱满，入口软糯香甜没有涩味，约1kg一把够吃三四天。',
          '2026-09-08', '来自昆明', 36, '软糯香甜', [0, 1], 5, true, true),
        new DetailReviewSeed('健***练', '健身前后补充能量很方便，甜度自然不齁，比人工催熟的好吃多了，皮薄好剥，已经回购多次。',
          '2026-09-05', '来自贵阳', 26, '自然熟', [2]),
        new DetailReviewSeed('宝***妈', '给孩子当手指食物，蒸熟压泥也很好，甜度刚好不用加糖，带一把出门当零食特别方便。',
          '2026-09-02', '来自成都', 18, '即食方便', [0], 5, true),
        new DetailReviewSeed('买***手', '分量称过是足的，没有烂果，一把有六七根，表皮干爽不粘手，价格比楼下菜场便宜。',
          '2026-08-29', '来自南宁', 11, '很新鲜'),
        new DetailReviewSeed('匿***客', '整体不错，有一根稍微有点青，放两天就黄了，其余都很甜，冷藏之后口感更糯，还是很满意的。',
          '2026-08-25', '来自海口', 6, '无涩口', [1], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约1kg', ''),
        new DetailAttrSeed('产地', '云南河口', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】高山香蕉，果指修长饱满，成熟后果皮金黄带少量麻点，果肉乳白软糯，入口香甜顺滑。',
        '【产地】云南高山河谷种植，海拔高温差大，果实生长缓慢，自然成熟后采摘甜度更高。',
        '【保鲜】收到后请置于阴凉通风处，表皮自然转黄即可食用，冷藏可延缓成熟速度。',
        '【食用建议】剥皮即食最方便，也可做香蕉牛奶、烤香蕉或搭配吐司；表皮发黑斑点是自然成熟标志。'
      ],
      ['高山香蕉 · 软糯香甜', '自然催熟 · 甜度自然', '即食方便 · 百搭做法'],
      ['果指修长饱满，表皮金黄带少量麻点，果肉乳白软糯香甜。',
        '云南高山河谷自然生长，自然催熟采收，不添加催熟剂。',
        '直接剥皮即食，或做香蕉牛奶、烤香蕉，香甜百搭。']
    ),
    new CommodityDetailSeedItem('orange',
      '果肉饱满 酸甜适口',
      '赣南产区 · 树上熟采收 · 当日发货',
      '江西赣南 · 树上挂糖 · 酸甜多汁',
      '入选橙子实时热销榜',
      '',
      [
        new DetailSkuSeed('约1kg', 0, -1),
        new DetailSkuSeed('约2kg 家庭装', 5, 0),
        new DetailSkuSeed('约4kg 精选装', 12, 1),
        new DetailSkuSeed('整箱约5kg', 16, 2)
      ],
      [
        new DetailTextSeed('赣南产区', '原料产地'),
        new DetailTextSeed('树上熟采收', '推荐理由'),
        new DetailTextSeed('酸甜适口', '口感风味'),
        new DetailTextSeed('皮薄好剥', '品质保障')
      ],
      ['橙皮苷', '类黄酮'],
      ['维生素C', '膳食纤维', '钾', '钙', '果胶'],
      [
        new DetailTagSeed('酸甜适口', 168),
        new DetailTagSeed('皮薄好剥', 145),
        new DetailTagSeed('很新鲜', 126),
        new DetailTagSeed('汁水充足', 104),
        new DetailTagSeed('果肉饱满', 81),
        new DetailTagSeed('会员', 57),
        new DetailTagSeed('回头客', 42),
        new DetailTagSeed('我的', 13)
      ],
      [
        new DetailReviewSeed('橙***迷', '皮薄得像纸，一剥就整片，果肉饱满水分足，咬一口爆汁，酸甜比例刚好，约1kg四五个够吃两天。',
          '2026-09-10', '来自赣州', 37, '皮薄好剥', [0, 1], 5, true, true),
        new DetailReviewSeed('家***常', '榨汁特别好，果肉细没有渣，榨出来颜色金黄，不加糖也很甜，一两个就能榨一杯，约1kg够榨两三杯。',
          '2026-09-07', '来自南昌', 27, '汁水充足', [2]),
        new DetailReviewSeed('爱***拉', '切片泡水酸甜开胃，当水果直接吃也很好，果肉瓣分明不粘连，一口一个刚刚好，回购很多次。',
          '2026-09-04', '来自杭州', 19, '酸甜适口', [0], 5, true),
        new DetailReviewSeed('买***手', '分量称过是足的，表皮光滑有光泽，蒂还是绿的，剥皮时指甲不会脏，价格比超市便宜。',
          '2026-08-31', '来自福州', 12, '很新鲜'),
        new DetailReviewSeed('匿***客', '有一个稍微有点硬，放两天就软甜了，其余都很好剥，果肉饱满多汁，冷藏之后更甜，整体满意。',
          '2026-08-27', '来自厦门', 7, '果肉饱满', [1], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约1kg', ''),
        new DetailAttrSeed('产地', '江西赣州', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】赣南脐橙，果形端正圆形，果皮薄而亮橙色，果肉瓣分明，入口酸甜多汁，风味浓郁。',
        '【产地】江西赣南丘陵红壤种植，积温足光照长，树上完全成熟后采摘，自然挂糖风味正。',
        '【保鲜】收到后请置于阴凉通风处，避免阳光直射，冷藏可延长保鲜期，皮薄易干请尽早食用。',
        '【食用建议】剥皮直接吃最方便，也可榨汁、泡水或炖汤；用勺子刮开果皮再剥更轻松，减少汁水飞溅。'
      ],
      ['赣南脐橙 · 酸甜多汁', '树上熟采收 · 皮薄好剥', '直接吃榨汁 · 百搭做法'],
      ['果形端正圆形，果皮薄亮橙色，果肉瓣分明，入口酸甜多汁。',
        '赣南丘陵红壤种植，树上完全成熟后采摘，自然挂糖。',
        '直接剥皮吃，榨果汁，泡水炖汤，百搭做法家常美味。']
    ),
    new CommodityDetailSeedItem('blueberry',
      '果粉完整 酸甜清香',
      '云南高原 · 清晨带露采 · 冷链锁鲜',
      '云南高原种植 · 晨采带霜 · 酸甜清香',
      '入选蓝莓实时热销榜',
      '酸甜清香',
      [
        new DetailSkuSeed('125g', 0, -1),
        new DetailSkuSeed('250g 两盒', 5, 0),
        new DetailSkuSeed('500g 家庭装', 12, 1),
        new DetailSkuSeed('1kg 精选装', 28, 2)
      ],
      [
        new DetailTextSeed('云南高原', '原料产地'),
        new DetailTextSeed('晨采带霜', '品质保障'),
        new DetailTextSeed('酸甜清香', '口感风味'),
        new DetailTextSeed('小包装', '推荐理由')
      ],
      ['花青素', '熊果苷'],
      ['膳食纤维', '维生素K', '维生素C', '锰', '果胶'],
      [
        new DetailTagSeed('酸甜清香', 152),
        new DetailTagSeed('果粉完整', 134),
        new DetailTagSeed('很新鲜', 117),
        new DetailTagSeed('颗颗饱满', 97),
        new DetailTagSeed('当零食吃', 76),
        new DetailTagSeed('会员', 54),
        new DetailTagSeed('回头客', 38),
        new DetailTagSeed('我的', 11)
      ],
      [
        new DetailReviewSeed('蓝***控', '颗粒圆润饱满，表皮的白霜一层一层的，咬开爆汁酸甜，当零食一小盒很快吃完，冷藏后更清爽。',
          '2026-09-10', '来自昆明', 34, '酸甜清香', [0, 2], 5, true, true),
        new DetailReviewSeed('轻***食', '做酸奶碗撒一把，颜色紫蓝好看，酸甜刚好中和酸奶的腻，颗粒大小均匀，几乎没有坏果。',
          '2026-09-07', '来自大理', 25, '颗颗饱满', [1]),
        new DetailReviewSeed('宝***妈', '给孩子当小零食，自己会抓着吃，味道清甜不酸，颗粒小一口一个很方便，125g一人吃两餐刚好。',
          '2026-09-04', '来自丽江', 17, '果粉完整', [0], 5, true),
        new DetailReviewSeed('买***手', '分量称过是足的，冰袋到手还是凉的，盒子没有压坏，颗粒表皮有白霜很新鲜，价格比超市便宜。',
          '2026-08-31', '来自深圳', 11, '很新鲜'),
        new DetailReviewSeed('匿***客', '有一两个略小一点，其余都很饱满，整体新鲜度不错，做蓝莓酱也很好，放冰箱一周没问题。',
          '2026-08-27', '来自广州', 6, '当零食吃', [2], 4)
      ],
      [
        new DetailRecipeSeed('蓝莓酸奶碗', '15分钟以内', '新手友好', '无需厨具', '轻食记', 0,
          [
            new RecipeStepSeed('酸奶打底', '浓稠希腊酸奶倒入碗底，用勺子轻轻铺平表面。'),
            new RecipeStepSeed('摆放蓝莓', '蓝莓洗净沥干水分，均匀地铺撒在酸奶表面。'),
            new RecipeStepSeed('添加麦片', '撒上即食燕麦片和奇亚籽，增加脆感和营养。'),
            new RecipeStepSeed('淋上蜂蜜', '挤少许蜂蜜或枫糖浆，增加自然甜味。'),
            new RecipeStepSeed('轻拌享用', '轻拌均匀即可开吃，冷藏后风味更佳颜值超高。')
          ]),
        new DetailRecipeSeed('蓝莓玛芬', '30分钟以内', '进阶挑战', '烤箱', '烘焙时光', 1,
          [
            new RecipeStepSeed('预热备模', '烤箱180度预热，玛芬模具铺好纸杯托。'),
            new RecipeStepSeed('制作面糊', '面粉糖盐泡打粉拌匀，加入油、奶、鸡蛋搅拌均匀。'),
            new RecipeStepSeed('拌入蓝莓', '面糊中轻轻翻拌入蓝莓粒，注意不要压破果实。'),
            new RecipeStepSeed('装模烘烤', '面糊倒入纸杯七分满，顶部再撒几颗蓝莓装饰。'),
            new RecipeStepSeed('出炉冷却', '烤20分钟至牙签插入无湿面，稍凉即可享用。')
          ]),
        new DetailRecipeSeed('蓝莓气泡水', '15分钟以内', '新手友好', '无需厨具', '小食光', 2,
          [
            new RecipeStepSeed('冷藏杯具', '玻璃杯提前放入冰箱冷藏10分钟冰镇备用。'),
            new RecipeStepSeed('蓝莓捣碎', '取大半蓝莓加少许蜂蜜捣碎出汁。'),
            new RecipeStepSeed('组装基底', '杯中加冰块，倒入捣碎的蓝莓汁搅拌均匀。'),
            new RecipeStepSeed('注入汽水', '缓慢倒入冰镇气泡水至八分满，避免溢出。'),
            new RecipeStepSeed('装饰完成', '放整颗蓝莓和薄荷叶点缀，轻搅即可饮用。')
          ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '125g', ''),
        new DetailAttrSeed('产地', '云南蒙自', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】云南高原蓝莓，果粒圆润饱满呈深蓝紫色，表皮自然覆盖一层白霜，果肉细腻酸甜。',
        '【产地】云南高原冷凉产区种植，日照强温差大，花青素含量高，清晨带露采收保留果粉。',
        '【保鲜】收到后请直接冷藏，不要清洗果粉，食用前再用清水冲洗，开封后三天内吃完。',
        '【食用建议】洗净直接当零食，也可撒酸奶、做气泡水或烤玛芬；果粉是新鲜标志请勿去除。'
      ],
      ['高原蓝莓 · 果粉完整', '晨采带霜 · 酸甜清香', '即食百搭 · 高颜值'],
      ['果粒圆润深蓝紫色，表皮覆盖白霜，果肉细腻酸甜清香。',
        '云南高原冷凉产区清晨带露采收，保留完整果粉。',
        '即食当零食，撒酸奶碗，做气泡水，颜值口感双在线。']
    ),
    new CommodityDetailSeedItem('cherry_tomato',
      '皮薄多汁 酸甜可口',
      '千禧产区 · 自然成熟 · 冷链到家',
      '千禧圣女果 · 皮薄爆汁 · 自然成熟',
      '入选圣女果实时热销榜',
      '皮薄爆汁',
      [
        new DetailSkuSeed('500g', 0, -1),
        new DetailSkuSeed('1kg 两盒', 5, 0),
        new DetailSkuSeed('1.5kg 家庭装', 10, 1),
        new DetailSkuSeed('整箱约3kg', 22, 2)
      ],
      [
        new DetailTextSeed('千禧产区', '原料产地'),
        new DetailTextSeed('自然成熟', '推荐理由'),
        new DetailTextSeed('皮薄多汁', '口感风味'),
        new DetailTextSeed('冷链锁鲜', '品质保障')
      ],
      ['番茄红素', '维生素C'],
      ['膳食纤维', '维生素A', '钾', '叶酸', '柠檬酸'],
      [
        new DetailTagSeed('皮薄多汁', 156),
        new DetailTagSeed('酸甜可口', 138),
        new DetailTagSeed('很新鲜', 120),
        new DetailTagSeed('个头均匀', 98),
        new DetailTagSeed('当零食吃', 77),
        new DetailTagSeed('会员', 55),
        new DetailTagSeed('回头客', 39),
        new DetailTagSeed('我的', 12)
      ],
      [
        new DetailReviewSeed('千***迷', '皮薄得一咬就破，汁水一下子出来，酸甜度刚好不酸不甜，500g约二十颗，一下午当零食吃完。',
          '2026-09-09', '来自海南', 35, '皮薄多汁', [0, 2], 5, true, true),
        new DetailReviewSeed('家***常', '做沙拉特别好看，红的黄的摆一起，一口一个很方便，洗干净直接丢碗里就行，冰一下更爽口。',
          '2026-09-06', '来自海口', 26, '酸甜可口', [1]),
        new DetailReviewSeed('减***餐', '减脂期当加餐，热量低又顶饱，带一小盒放包里随时吃，颗颗饱满，几乎没有坏果。',
          '2026-09-03', '来自三亚', 18, '当零食吃', [0], 5, true),
        new DetailReviewSeed('买***手', '分量称过是足的，盒子没有压坏，蒂都是绿的，表皮光滑有光泽，价格比超市便宜不少。',
          '2026-08-30', '来自文昌', 12, '很新鲜'),
        new DetailReviewSeed('匿***客', '整体不错，有一两个稍微有点软，其余都很脆，洗干净直接吃很方便，冷藏之后更甜，整体满意。',
          '2026-08-26', '来自万宁', 6, '个头均匀', [2], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '500g', ''),
        new DetailAttrSeed('产地', '海南陵水', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】千禧圣女果，果形小巧圆润，表皮薄亮，果肉多汁，入口酸甜清爽，风味浓郁。',
        '【产地】千禧圣女果专用种植基地，阳光充足雨水充沛，自然成熟后采摘风味更正。',
        '【保鲜】收到后请冷藏存放，吃前再清洗避免吸水变软，建议三天内食用完口感最佳。',
        '【食用建议】洗净直接当零食，也可做沙拉、蜜渍或芝士串；冷藏冰镇后风味更佳，酸甜更突出。'
      ],
      ['千禧圣女果 · 皮薄爆汁', '自然成熟 · 酸甜爽口', '即食沙拉 · 百搭小食'],
      ['果形小巧圆润，表皮薄亮，一咬爆汁酸甜清爽。',
        '阳光充足的千禧基地自然成熟，带蒂采收冷链锁鲜。',
        '直接当零食，做沙拉，蜜渍冰镇，小巧百搭。']
    ),
    new CommodityDetailSeedItem('grape',
      '果粒紧实 清甜带香',
      '云南产区 · 无籽葡萄 · 当日采收',
      '阳光玫瑰葡萄 · 无籽清甜 · 带玫瑰香',
      '入选葡萄实时热销榜',
      '',
      [
        new DetailSkuSeed('500g', 0, -1),
        new DetailSkuSeed('1kg 两盒', 5, 0),
        new DetailSkuSeed('1.5kg 家庭装', 11, 1),
        new DetailSkuSeed('2.5kg 精选装', 20, 2)
      ],
      [
        new DetailTextSeed('云南产区', '原料产地'),
        new DetailTextSeed('无籽葡萄', '品质保障'),
        new DetailTextSeed('清甜带香', '口感风味'),
        new DetailTextSeed('当日采收', '推荐理由')
      ],
      ['花青素', '白藜芦醇'],
      ['膳食纤维', '维生素K', '维生素C', '钾', '葡萄糖'],
      [
        new DetailTagSeed('清甜带香', 172),
        new DetailTagSeed('无籽方便', 151),
        new DetailTagSeed('很新鲜', 131),
        new DetailTagSeed('果粒紧实', 108),
        new DetailTagSeed('玫瑰香气', 85),
        new DetailTagSeed('会员', 59),
        new DetailTagSeed('回头客', 44),
        new DetailTagSeed('我的', 14)
      ],
      [
        new DetailReviewSeed('葡***迷', '颗粒比传统葡萄大一圈，硬脆有嚼劲，甜到发腻但带一股淡淡的玫瑰香，无籽吃着特别爽，500g一串。',
          '2026-09-10', '来自弥勒', 39, '清甜带香', [0, 1], 5, true, true),
        new DetailReviewSeed('家***常', '洗干净整串啃，果肉紧实脆甜，玫瑰香气很明显，比夏黑更甜更脆，限时特价很划算，会继续买。',
          '2026-09-07', '来自建水', 29, '无籽方便', [2]),
        new DetailReviewSeed('吃***货', '切两半摆盘颜值很高，带皮吃果肉紧实，冷藏之后脆度翻倍，配点气泡水就是下午茶了，很满足。',
          '2026-09-04', '来自蒙自', 21, '果粒紧实', [0], 5, true),
        new DetailReviewSeed('买***手', '分量称过是足的，冰袋到手还是凉的，整串没有掉粒，价格比超市便宜很多，限时特价太值了。',
          '2026-08-31', '来自文山', 13, '很新鲜'),
        new DetailReviewSeed('匿***客', '有两三粒稍微有点软，其余都很脆甜，玫瑰香气明显，无籽吃着方便，整体品质还是不错的。',
          '2026-08-27', '来自楚雄', 7, '玫瑰香气', [1], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '500g', ''),
        new DetailAttrSeed('产地', '云南弥勒', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】阳光玫瑰葡萄，果粒硕大饱满，果皮翠绿带光泽，果肉硬脆无籽，入口清甜带淡淡玫瑰香。',
        '【产地】云南高原河谷种植，日照强温差大，无籽品种本身甜度高，成熟期严格控果保证颗粒均匀。',
        '【保鲜】收到后请冷藏存放，清洗后易烂请吃前再洗，带梗存放可延长保鲜期，建议三天内吃完。',
        '【食用建议】洗净直接整串吃最方便，也可做气泡水、酸奶杯或冰沙；冷藏两小时后脆度更佳香气更浓。'
      ],
      ['阳光玫瑰 · 清甜带香', '无籽葡萄 · 果粒紧实', '整串即食 · 百搭饮品'],
      ['果粒硕大翠绿有光泽，果肉硬脆无籽，清甜带淡淡玫瑰香。',
        '云南高原河谷种植，无籽品种，成熟后带梗采收直发。',
        '直接整串啃，做气泡水酸奶杯，脆甜百搭颜值高。']
    ),
    new CommodityDetailSeedItem('pear',
      '汁多脆甜 润燥解腻',
      '砀山产区 · 自然熟采收 · 当日直送',
      '砀山酥梨 · 汁多脆甜 · 润燥解腻',
      '入选酥梨实时热销榜',
      '汁多脆甜',
      [
        new DetailSkuSeed('约1kg', 0, -1),
        new DetailSkuSeed('约2kg 四个', 5, 0),
        new DetailSkuSeed('约3.5kg 家庭装', 10, 1),
        new DetailSkuSeed('整箱约5kg', 17, 2)
      ],
      [
        new DetailTextSeed('砀山产区', '原料产地'),
        new DetailTextSeed('自然熟采收', '推荐理由'),
        new DetailTextSeed('汁多脆甜', '口感风味'),
        new DetailTextSeed('润肺止咳', '品质保障')
      ],
      ['多糖类', '不溶性纤维'],
      ['膳食纤维', '维生素C', '钾', '铜', '果糖'],
      [
        new DetailTagSeed('汁多脆甜', 158),
        new DetailTagSeed('润燥解腻', 139),
        new DetailTagSeed('很新鲜', 121),
        new DetailTagSeed('皮薄肉细', 100),
        new DetailTagSeed('炖冰糖好', 78),
        new DetailTagSeed('会员', 54),
        new DetailTagSeed('回头客', 38),
        new DetailTagSeed('我的', 12)
      ],
      [
        new DetailReviewSeed('酥***梨', '皮很薄，削掉一点果肉白白嫩嫩，咬一口汁水多到顺着手指流，甜度刚好不齁，约1kg两个大的够吃两天。',
          '2026-09-08', '来自砀山', 33, '汁多脆甜', [0, 2], 5, true, true),
        new DetailReviewSeed('家***常', '炖冰糖雪梨特别润，冬天孩子咳嗽就靠它，果肉炖得软而不烂，汤清甜不腻，一个梨炖一大碗全家喝。',
          '2026-09-05', '来自宿州', 24, '炖冰糖好', [1]),
        new DetailReviewSeed('吃***货', '洗干净连皮吃也很好，皮薄没有涩味，脆甜多汁，冷藏之后更甜更脆，比超市的好吃多了。',
          '2026-09-02', '来自淮北', 16, '皮薄肉细', [0], 5, true),
        new DetailReviewSeed('买***手', '分量称过是足的，表皮光滑有光泽，蒂还是绿的，包装没有压坏，价格比菜场便宜。',
          '2026-08-29', '来自徐州', 10, '很新鲜'),
        new DetailReviewSeed('匿***客', '整体不错，有一个稍微有点硬，放两天就软甜了，其余都很好脆甜，炖冰糖也很合适，整体满意。',
          '2026-08-25', '来自南京', 5, '润燥解腻', [2], 4)
      ],
      [
        new DetailRecipeSeed('冰糖雪梨', '1小时以内', '进阶挑战', '蒸锅', '慢炖记', 0,
          [
            new RecipeStepSeed('处理雪梨', '雪梨洗净去皮，顶部切盖挖去果核成盅状。'),
            new RecipeStepSeed('填入配料', '梨盅内放入冰糖、枸杞，加少量清水至八分满。'),
            new RecipeStepSeed('上锅蒸制', '盖好梨盖，放入蒸锅大火烧开。'),
            new RecipeStepSeed('小火慢蒸', '转中小火蒸40分钟至果肉软烂透明。'),
            new RecipeStepSeed('趁热享用', '取出稍凉，果肉嫩滑汤清甜，润肺止咳好滋味。')
          ]),
        new DetailRecipeSeed('雪梨银耳汤', '1小时以内', '进阶挑战', '汤锅', '慢炖记', 1,
          [
            new RecipeStepSeed('泡发银耳', '干银耳冷水泡2小时发透，撕小朵去黄根。'),
            new RecipeStepSeed('准备雪梨', '雪梨去皮去核切小块，泡淡盐水防变色。'),
            new RecipeStepSeed('银耳起胶', '银耳加水大火烧开，转小火炖30分钟至出胶。'),
            new RecipeStepSeed('加入雪梨', '放入雪梨块、红枣、枸杞，小火再炖20分钟。'),
            new RecipeStepSeed('调味出锅', '加冰糖调甜，炖5分钟糖化即可关火出锅。')
          ]),
        new DetailRecipeSeed('雪梨气泡水', '15分钟以内', '新手友好', '无需厨具', '小食光', 2,
          [
            new RecipeStepSeed('冷藏杯具', '杯子和气泡水提前放入冰箱冰镇10分钟。'),
            new RecipeStepSeed('处理雪梨', '雪梨去皮切小块，可压出少量梨汁备用。'),
            new RecipeStepSeed('组装饮品', '杯中加冰块、雪梨块和梨汁，挤少许柠檬汁。'),
            new RecipeStepSeed('注入汽水', '缓慢倒入冰镇气泡水至八分满。'),
            new RecipeStepSeed('装饰饮用', '放薄荷叶点缀，轻搅均匀即可享用。')
          ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约1kg', ''),
        new DetailAttrSeed('产地', '安徽砀山', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】砀山酥梨，果形端正圆柱形，果皮薄而光滑，果肉洁白细嫩无渣，入口脆甜多汁。',
        '【产地】安徽砀山黄河故道沙壤土种植，光照充足温差大，自然成熟后采摘甜度更高风味更浓。',
        '【保鲜】阴凉通风处可存一到两周，冷藏存放脆度保持更久，表皮发皱是自然失水现象不影响食用。',
        '【食用建议】洗净直接吃最脆甜，也可炖冰糖雪梨、银耳汤或做气泡水；带皮吃果肉更紧实，削皮吃更细嫩。'
      ],
      ['砀山酥梨 · 汁多脆甜', '自然熟采收 · 皮薄肉细', '生吃炖汤 · 润燥解腻'],
      ['果形端正圆柱形，果皮薄亮，果肉洁白细嫩，入口脆甜多汁。',
        '黄河故道沙壤土自然成熟采收，光照充足糖分积累。',
        '生吃脆甜，炖冰糖银耳汤润喉解腻，老少皆宜。']
    ),
    new CommodityDetailSeedItem('watermelon',
      '沙瓤多汁 清甜解暑',
      '麒麟产区 · 熟度八成熟 · 当日直发',
      '麒麟西瓜 · 薄皮沙瓤 · 清甜解暑',
      '入选西瓜实时热销榜',
      '沙瓤多汁',
      [
        new DetailSkuSeed('约2kg', 0, -1),
        new DetailSkuSeed('约3.5kg', 6, 0),
        new DetailSkuSeed('约5kg 大瓜', 14, 1),
        new DetailSkuSeed('整箱约8kg', 24, 2)
      ],
      [
        new DetailTextSeed('麒麟产区', '原料产地'),
        new DetailTextSeed('薄皮沙瓤', '推荐理由'),
        new DetailTextSeed('清甜解暑', '口感风味'),
        new DetailTextSeed('八成熟采收', '品质保障')
      ],
      ['瓜氨酸', '番茄红素'],
      ['膳食纤维', '维生素C', '维生素A', '钾', '葡萄糖'],
      [
        new DetailTagSeed('沙瓤多汁', 170),
        new DetailTagSeed('皮薄好切', 147),
        new DetailTagSeed('很新鲜', 127),
        new DetailTagSeed('甜度够', 105),
        new DetailTagSeed('冰镇更爽', 83),
        new DetailTagSeed('会员', 58),
        new DetailTagSeed('回头客', 43),
        new DetailTagSeed('我的', 13)
      ],
      [
        new DetailReviewSeed('西***迷', '瓜皮薄得像纸，一切就开，沙瓤红得发亮，咬一口汁水爆出来，甜度够不齁，约2kg的瓜一家三口够吃。',
          '2026-09-10', '来自海南', 38, '沙瓤多汁', [0, 1], 5, true, true),
        new DetailReviewSeed('家***常', '冰镇两个小时再切，汁水顺着手指流，沙瓤绵密比红壤更甜，给孩子挖球吃特别方便，吃完很解暑。',
          '2026-09-07', '来自文昌', 27, '冰镇更爽', [2]),
        new DetailReviewSeed('减***控', '减脂期当水果吃，水分足又顶饱，切半放冰箱冷藏，吃的时候很冰爽，约2kg两天吃完刚刚好。',
          '2026-09-04', '来自万宁', 19, '甜度够', [0], 5, true),
        new DetailReviewSeed('买***手', '分量称过是足的，表皮光滑有光泽，蒂凹进去的说明够熟，敲起来声音清脆，价格比路边摊便宜。',
          '2026-08-31', '来自三亚', 12, '很新鲜'),
        new DetailReviewSeed('匿***客', '有一点点靠瓜皮的地方稍欠甜，其余中间都很甜，沙瓤绵密，整体品质不错，下次还会买。',
          '2026-08-27', '来自东方', 6, '皮薄好切', [1], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约2kg', ''),
        new DetailAttrSeed('产地', '海南文昌', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】麒麟西瓜，瓜形端正球形，果皮薄而硬，瓜瓤鲜红沙瓤，入口清甜爆汁，风味浓郁。',
        '【产地】海南沙壤土种植，日照长雨水足，八成熟时采收甜度正风味佳，不采生瓜避免发甜。',
        '【保鲜】收到后请冷藏存放，带蒂保存可延缓失水，切开的瓜请覆膜冷藏并一天内吃完。',
        '【食用建议】冷藏两小时后切瓜口感最佳，可切块挖球直接吃，也可做西瓜汁、冰沙或酸奶碗。'
      ],
      ['麒麟西瓜 · 沙瓤多汁', '薄皮好切 · 清甜解暑', '冰镇即食 · 夏季必备'],
      ['瓜形端正球形，皮薄硬，瓜瓤鲜红沙瓤，入口清甜爆汁。',
        '海南沙壤土种植，八成熟采收，甜度正风味佳。',
        '冷藏两小时切块挖球直接吃，或做西瓜汁冰沙消暑。']
    ),
    new CommodityDetailSeedItem('strawberry',
      '果香浓郁 香甜多汁',
      '丹东产区 · 冬春大棚 · 冷链锁鲜',
      '辽宁丹东 · 大棚现摘 · 香甜多汁',
      '入选草莓实时热销榜',
      '香甜多汁',
      [
        new DetailSkuSeed('250g', 0, -1),
        new DetailSkuSeed('500g 两盒', 15, 0),
        new DetailSkuSeed('750g 家庭装', 26, 0),
        new DetailSkuSeed('1.5kg 礼盒装', 55, 0)
      ],
      [
        new DetailTextSeed('丹东产区', '原料产地'),
        new DetailTextSeed('大棚现摘', '推荐理由'),
        new DetailTextSeed('香甜多汁', '口感风味'),
        new DetailTextSeed('单果分拣', '品质保障')
      ],
      ['花青素', '维生素C'],
      ['膳食纤维', '维生素C', '叶酸', '钾', '果胶'],
      [
        new DetailTagSeed('香甜多汁', 166),
        new DetailTagSeed('果香浓郁', 143),
        new DetailTagSeed('很新鲜', 124),
        new DetailTagSeed('颗颗饱满', 101),
        new DetailTagSeed('做甜品好', 79),
        new DetailTagSeed('会员', 56),
        new DetailTagSeed('回头客', 40),
        new DetailTagSeed('我的', 12)
      ],
      [
        new DetailReviewSeed('草***迷', '打开盒子就是一股果香，颗颗红透有光泽，咬开汁水很足，甜中带一点酸，250g一盒一次吃完刚好。',
          '2026-09-10', '来自丹东', 36, '香甜多汁', [0], 5, true, true),
        new DetailReviewSeed('家***常', '做草莓酸奶碗颜值太高了，切开里面没有空心，甜度不错，孩子当饭后水果吃得很开心。',
          '2026-09-07', '来自沈阳', 26, '做甜品好', [0], 5, true),
        new DetailReviewSeed('轻***食', '洗的时候用盐水泡一下更放心，颗粒完整没有压坏的，冷藏之后更甜更爽口，减脂期当加餐很合适。',
          '2026-09-04', '来自大连', 18, '颗颗饱满', [0], 5, true),
        new DetailReviewSeed('买***手', '分量称过是足的，包装盒有防压设计，只有一颗稍微碰软，其余都很新鲜，价格比超市便宜。',
          '2026-08-31', '来自长春', 11, '很新鲜'),
        new DetailReviewSeed('匿***客', '有两颗偏小，但香气和甜度都在线，蒂还是绿的说明很新鲜，整体品质不错，还会回购。',
          '2026-08-28', '来自哈尔滨', 6, '果香浓郁', [], 4)
      ],
      [
        new DetailRecipeSeed('草莓酸奶碗', '15分钟以内', '新手友好', '无需厨具', '轻食记', 0,
          [
            new RecipeStepSeed('酸奶打底', '浓稠希腊酸奶倒入碗底，用勺子轻轻铺平表面。'),
            new RecipeStepSeed('处理草莓', '草莓洗净去蒂，对切或切小块备用。'),
            new RecipeStepSeed('摆放草莓', '草莓块均匀摆在酸奶上，留出空隙更好看。'),
            new RecipeStepSeed('添加配料', '撒上燕麦片、蓝莓增加层次和脆感。'),
            new RecipeStepSeed('淋蜜享用', '挤少许蜂蜜提味，轻拌即可，冷藏更佳。')
          ]),
        new DetailRecipeSeed('草莓果酱', '30分钟以内', '进阶挑战', '汤锅', '小食光', 0,
          [
            new RecipeStepSeed('处理草莓', '草莓洗净去蒂切块，加白糖腌制30分钟出水。'),
            new RecipeStepSeed('小火熬煮', '草莓汁倒入汤锅，小火加热不断搅拌至浓稠。'),
            new RecipeStepSeed('调味收膏', '挤入半个柠檬汁调味，继续搅拌5分钟。'),
            new RecipeStepSeed('装瓶密封', '趁热装入消毒后的密封玻璃瓶中。'),
            new RecipeStepSeed('冷藏保存', '拧紧瓶盖倒置冷却，冷藏可保存一周。')
          ]),
        new DetailRecipeSeed('草莓气泡水', '15分钟以内', '新手友好', '无需厨具', '小食光', 0,
          [
            new RecipeStepSeed('冷藏杯具', '杯子和气泡水提前冰镇10分钟。'),
            new RecipeStepSeed('处理草莓', '草莓洗净去蒂，取几颗压出汁备用。'),
            new RecipeStepSeed('组装基底', '杯中加冰块，倒入草莓汁搅拌均匀。'),
            new RecipeStepSeed('注入汽水', '缓慢倒入冰镇气泡水至八分满。'),
            new RecipeStepSeed('装饰饮用', '放整颗草莓装饰，轻搅即可饮用。')
          ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '250g', ''),
        new DetailAttrSeed('产地', '辽宁丹东', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】红颜草莓，果形圆锥端正，果面鲜红有光泽，果肉细腻无明显空心，入口香甜多汁。',
        '【产地】辽宁丹东大棚种植，昼夜温差大，蜜蜂授粉自然坐果，冬春季现摘口感最佳。',
        '【保鲜】清晨现摘后单果放盒，冷链直达；收到请冷藏，吃前再清洗，避免泡水后变软。',
        '【食用建议】淡盐水浸泡三分钟再冲洗即可食用，也可做酸奶碗、果酱或气泡水；不宜久放。'
      ],
      ['丹东红颜 · 果香浓郁', '大棚现摘 · 冷链直达', '即食甜品 · 香甜多汁'],
      ['果形圆锥端正，果面鲜红有光泽，果肉细腻汁水充足。',
        '丹东大棚昼夜温差大，蜜蜂授粉自然坐果，现摘装箱。',
        '冷藏后直接吃香甜爽口，做酸奶碗果酱颜值高。']
    ),
    new CommodityDetailSeedItem('sugar_orange',
      '皮薄易剥 清甜化渣',
      '四会产区 · 树上熟采摘 · 当日直发',
      '广东四会 · 老树砂糖橘 · 清甜化渣',
      '入选砂糖橘实时热销榜',
      '清甜化渣',
      [
        new DetailSkuSeed('约1kg', 0, -1),
        new DetailSkuSeed('约2kg 家庭装', 8, 0),
        new DetailSkuSeed('约3kg 精选装', 15, 0),
        new DetailSkuSeed('整箱约5kg', 26, 0)
      ],
      [
        new DetailTextSeed('四会产区', '原料产地'),
        new DetailTextSeed('树上熟采摘', '推荐理由'),
        new DetailTextSeed('清甜化渣', '口感风味'),
        new DetailTextSeed('皮薄易剥', '品质保障')
      ],
      ['维生素C', '类黄酮'],
      ['膳食纤维', '维生素C', '钾', '叶酸', '果胶'],
      [
        new DetailTagSeed('清甜化渣', 161),
        new DetailTagSeed('皮薄易剥', 139),
        new DetailTagSeed('很新鲜', 121),
        new DetailTagSeed('一口一个', 99),
        new DetailTagSeed('孩子爱吃', 77),
        new DetailTagSeed('会员', 55),
        new DetailTagSeed('回头客', 39),
        new DetailTagSeed('我的', 12)
      ],
      [
        new DetailReviewSeed('橘***迷', '皮薄得指甲一划就开，果肉一瓣一瓣很饱满，入口清甜几乎没有渣，一口一个停不下来。',
          '2026-09-10', '来自肇庆', 35, '清甜化渣', [0], 5, true, true),
        new DetailReviewSeed('家***常', '孩子自己剥着吃很方便，手上不会粘满汁，甜度自然不腻，约1kg三四天就吃完了。',
          '2026-09-07', '来自广州', 26, '皮薄易剥', [0], 5, true),
        new DetailReviewSeed('爱***果', '剥开蒂部还是青的，说明很新鲜，果肉紧实多汁，酸甜比例刚好，办公室分享一箱很快见底。',
          '2026-09-04', '来自佛山', 18, '一口一个', [0], 5, true),
        new DetailReviewSeed('买***手', '分量称过是足的，只有两个稍微有点软，其余都很饱满，表皮干净没有黑斑，价格比水果店便宜。',
          '2026-08-31', '来自深圳', 11, '很新鲜'),
        new DetailReviewSeed('匿***客', '有几个略酸，但整体甜度不错，皮很薄好剥，做成橘子茶也很香，下次还会买。',
          '2026-08-28', '来自东莞', 6, '孩子爱吃', [], 4)
      ],
      [
        new DetailRecipeSeed('蜂蜜橘子茶', '15分钟以内', '新手友好', '无需厨具', '小食光', 0,
          [
            new RecipeStepSeed('准备橘子', '砂糖橘洗净去皮，果肉撕成小瓣备用。'),
            new RecipeStepSeed('捣碎出汁', '橘子瓣加蜂蜜一起捣碎，让果肉自然出汁。'),
            new RecipeStepSeed('冲泡热水', '杯中倒入80度左右的温水，避免破坏蜂蜜活性。'),
            new RecipeStepSeed('搅拌均匀', '轻搅至蜂蜜完全融化，果肉均匀散开。'),
            new RecipeStepSeed('趁热饮用', '加一片柠檬装饰，温饮最佳酸甜开胃。')
          ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约1kg', ''),
        new DetailAttrSeed('产地', '广东四会', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】四会砂糖橘，果形扁圆小巧，果皮薄而松，果肉橙红细嫩，入口清甜化渣。',
        '【产地】广东四会丘陵老树种植，日照充足雨量适中，树上自然成熟后采摘风味更浓。',
        '【保鲜】采摘后不催色不打蜡，直接分级装箱发出；阴凉通风处可存一周，冷藏风味更佳。',
        '【食用建议】洗净直接剥食最方便，也可榨汁或做蜂蜜橘子茶；一次不宜过多，避免上火。'
      ],
      ['四会砂糖橘 · 清甜化渣', '树上熟采摘 · 皮薄易剥', '一口一个 · 老少皆宜'],
      ['果形扁圆小巧，果皮薄而松，指甲一划就能剥开。',
        '四会丘陵老树自然成熟采摘，不打蜡不催色直接装箱。',
        '一口一个清甜化渣，孩子自己剥着吃也方便。']
    )
  ];
}
