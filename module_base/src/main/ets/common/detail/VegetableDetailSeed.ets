/**
 * @author weioule
 * @date 2026-11-14
 * 蔬菜类商品详情页专属种子数据
 */

import { CommodityDetailSeedItem, DetailAttrSeed, DetailRecipeSeed, DetailReviewSeed, DetailSkuSeed, DetailTagSeed, DetailTextSeed, RecipeStepSeed } from '../CommodityDetailSeed';

/** 蔬菜分类 17 个 SKU 的详情页专属内容，顺序与 CommoditySeed 的蔬菜商品一致 */
export function getVegetableDetailSeeds(): CommodityDetailSeedItem[] {
  return [
    new CommodityDetailSeedItem('tomato',
      '自然成熟 沙瓤多汁',
      '高山产区 · 自然成熟 · 冷链锁鲜',
      '高山种植 · 枝头自然熟 · 当日鲜采',
      '入选番茄实时热销榜',
      '沙瓤多汁',
      [
        new DetailSkuSeed('约500g', 0, -1),
        new DetailSkuSeed('约1kg', 4, 0),
        new DetailSkuSeed('约2kg 家庭装', 11, 1),
        new DetailSkuSeed('整箱约5kg', 26, 2)
      ],
      [
        new DetailTextSeed('高山种植', '原料产地'),
        new DetailTextSeed('自然成熟', '推荐理由'),
        new DetailTextSeed('沙瓤多汁', '口感风味'),
        new DetailTextSeed('当日鲜采', '品质保障')
      ],
      ['番茄红素', '维生素C'],
      ['膳食纤维', '钾', '维生素A', '叶酸', '柠檬酸'],
      [
        new DetailTagSeed('沙瓤多汁', 168),
        new DetailTagSeed('酸甜适口', 143),
        new DetailTagSeed('个头均匀', 121),
        new DetailTagSeed('很新鲜', 98),
        new DetailTagSeed('炒菜好吃', 76),
        new DetailTagSeed('会员', 54),
        new DetailTagSeed('回头客', 41),
        new DetailTagSeed('我的', 12)
      ],
      [
        new DetailReviewSeed('番***迷', '番茄个头均匀，切开沙瓤满满，酸甜度刚好，生吃炒菜都合适，比超市买的番茄味浓多了，会回购。', '2026-09-08',
          '来自上海', 28, '沙瓤多汁', [0, 2], 5, true, true),
        new DetailReviewSeed('家***常', '做番茄炒蛋特别出沙，汤汁浓稠不用额外加水，孩子连吃两碗饭，约500g刚好一顿，网套完好。', '2026-09-06',
          '来自杭州', 19, '炒菜好吃', [1]),
        new DetailReviewSeed('爱***拉', '洗净直接当水果吃，酸里带甜很开胃，冰镇一下更爽口，蒂还是绿的，网套包裹没有磕碰。', '2026-09-03',
          '来自北京', 12, '酸甜适口', [0], 5, true),
        new DetailReviewSeed('买***手', '收到时新鲜度不错，放两天更软沙，做番茄牛腩汤色红亮，价格比菜场便宜不少，会继续回购。', '2026-08-30',
          '来自广州', 7, '很新鲜'),
        new DetailReviewSeed('匿***客', '个头均匀没有畸形果，分量称过是足的，冷链送到手还是凉的，做汤颜色红亮，整体满意。', '2026-08-26',
          '来自深圳', 3, '个头均匀', [2])
      ],
      [
        new DetailRecipeSeed('番茄炒蛋', '15分钟以内', '新手友好', '炒锅', '家常味', 0, [
          new RecipeStepSeed('准备食材', '番茄切块去蒂，鸡蛋三枚打散加少许盐搅匀备用。'),
          new RecipeStepSeed('滑散鸡蛋', '热锅冷油倒入蛋液，大火快速滑散成块盛出备用。'),
          new RecipeStepSeed('炒出沙汁', '留底油下番茄翻炒，加白糖少许盐炒出浓稠汤汁。'),
          new RecipeStepSeed('混合出锅', '倒回鸡蛋翻炒均匀，撒葱花淋香油即可装盘。')
        ]),
        new DetailRecipeSeed('番茄牛腩煲', '1小时以内', '进阶挑战', '汤锅', '慢炖记', 1, [
          new RecipeStepSeed('处理主料', '牛腩切方块冷水下锅焯水去血沫，番茄切块备用。'),
          new RecipeStepSeed('煸炒番茄', '热锅热油下番茄炒软出沙，加八角姜片炒香。'),
          new RecipeStepSeed('炖煮入味', '放入牛腩加开水没过，小火慢炖四十五分钟至软烂。'),
          new RecipeStepSeed('调味出锅', '加盐生抽少许糖调味，大火收汁撒香菜即可上桌。')
        ]),
        new DetailRecipeSeed('糖拌番茄', '15分钟以内', '新手友好', '无需厨具', '小食光', 2, [
          new RecipeStepSeed('挑选番茄', '选成熟透的沙瓤番茄两三个，洗净擦干表面水分。'),
          new RecipeStepSeed('去皮切块', '番茄顶部划十字烫去皮，切均匀小块或厚片装盘。'),
          new RecipeStepSeed('撒糖冷藏', '按口味撒上白砂糖拌匀，封保鲜膜冷藏十分钟更入味。'),
          new RecipeStepSeed('装盘享用', '取出后翻拌让糖汁均匀裹住，淋少许柠檬汁提味更佳。')
        ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约500g', ''),
        new DetailAttrSeed('产地', '山东寿光', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】高山番茄，自然成熟采收，果形圆润饱满，沙瓤多汁，酸甜风味浓郁有番茄香。',
        '【产地】高山产区种植，昼夜温差大、光照充足，利于糖分与风味物质充分积累。',
        '【保鲜】清晨采收后立即预冷分拣，全程冷链配送，锁住枝头刚摘下的新鲜口感。',
        '【食用建议】生食、凉拌、炒蛋或做汤皆宜；常温存放风味更佳，切开后请冷藏并尽快食用完。'
      ],
      ['沙瓤番茄 · 酸甜多汁', '高山种植 · 自然成熟', '家常做法 · 一果多吃'],
      ['果形圆润饱满，切开沙瓤满满，酸甜适口，生吃炒菜都合适。',
        '高山产区昼夜温差大，光照充足，自然成熟后当日鲜采。',
        '番茄炒蛋、番茄牛腩、糖拌凉拌，一果多吃，家常常备。']
    ),
    new CommodityDetailSeedItem('greens',
      '叶片鲜嫩 清炒爽口',
      '本地基地 · 清晨采收 · 冷链到家',
      '本地大棚 · 清晨带露采收 · 当日直送',
      '上海青叶菜热销榜',
      '鲜嫩爽口',
      [
        new DetailSkuSeed('约300g', 0, -1),
        new DetailSkuSeed('约600g', 3, 0),
        new DetailSkuSeed('约1kg 家庭装', 7, 1),
        new DetailSkuSeed('整箱约2.5kg', 15, 2)
      ],
      [
        new DetailTextSeed('本地基地', '原料产地'),
        new DetailTextSeed('清晨采收', '品质保障'),
        new DetailTextSeed('叶嫩梗脆', '口感风味'),
        new DetailTextSeed('快手清炒', '推荐理由')
      ],
      ['叶绿素', '维生素K'],
      ['膳食纤维', '维生素C', '钙', '胡萝卜素', '叶酸'],
      [
        new DetailTagSeed('叶片鲜嫩', 152),
        new DetailTagSeed('梗脆清甜', 131),
        new DetailTagSeed('分量足', 118),
        new DetailTagSeed('很新鲜', 96),
        new DetailTagSeed('清炒好吃', 74),
        new DetailTagSeed('会员', 52),
        new DetailTagSeed('回头客', 38),
        new DetailTagSeed('我的', 11)
      ],
      [
        new DetailReviewSeed('青***党', '上海青叶子很嫩，梗也是脆的，蒜蓉清炒两分钟就出锅，一点都不塞牙，约300g两人吃刚好，冰袋还凉着。',
          '2026-09-09', '来自成都', 32, '叶片鲜嫩', [0, 2], 5, true, true),
        new DetailReviewSeed('家***厨', '早上送到还很挺，叶子没有黄边，焯水后凉拌也好吃，做汤下面条抓一把很香，回购好几次了。', '2026-09-07',
          '来自武汉', 24, '很新鲜', [1]),
        new DetailReviewSeed('吃***货', '梗子清脆带一点甜，做香菇青菜很搭，洗的时候几乎没有泥沙，切掉根部就能直接下锅，省不少事。',
          '2026-09-04', '来自南京', 16, '梗脆清甜', [0], 5, true),
        new DetailReviewSeed('面***客', '分量称过是足秤的，叶子挺括没有打蔫，做汤下面条抓一把就很香，价格比菜市场划算，会回购。',
          '2026-08-31', '来自西安', 9, '分量足'),
        new DetailReviewSeed('匿***名', '整体不错，有两片叶子边缘略微被压到，不影响食用，焯水后颜色很绿，孩子也愿意吃，分量足。',
          '2026-08-27', '来自长沙', 4, '清炒好吃', [2], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约300g', ''),
        new DetailAttrSeed('产地', '上海崇明', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】本地上海青，株型小巧紧实，叶片墨绿鲜嫩，梗部白皙脆爽，清炒后回口带甜。',
        '【产地】来自本地叶菜种植基地，土壤疏松、灌溉充足，采收前控水让叶片更紧实。',
        '【保鲜】清晨带露采收后立即预冷，去掉黄叶烂叶，冷链配送锁住脆嫩口感。',
        '【食用建议】蒜蓉清炒、做汤、下面条皆宜；大火快炒三十秒即可出锅，根部泥沙需冲洗干净。'
      ],
      ['鲜嫩上海青 · 梗脆叶绿', '本地基地 · 清晨采收', '蒜蓉清炒 · 快手家常菜'],
      ['叶片墨绿挺括，梗部白皙脆嫩，洗净即可下锅快炒，回口带甜。',
        '本地基地清晨带露采收，去黄叶后立即预冷装筐发出。',
        '蒜蓉爆香后大火快炒三十秒，梗脆叶绿，出锅前加盐即可。']
    ),
    new CommodityDetailSeedItem('winter_melon',
      '肉厚清淡 煲汤首选',
      '本地藤架 · 老熟采收 · 当日直送',
      '本地露天种植 · 藤蔓老熟采收 · 切块锁鲜',
      '冬瓜煲汤人气榜',
      '',
      [
        new DetailSkuSeed('约750g', 0, -1),
        new DetailSkuSeed('约1.5kg', 5, 0),
        new DetailSkuSeed('半个约2.5kg', 12, 1),
        new DetailSkuSeed('整个约5kg', 24, 2)
      ],
      [
        new DetailTextSeed('本地藤架', '原料产地'),
        new DetailTextSeed('老熟采收', '推荐理由'),
        new DetailTextSeed('肉厚籽少', '口感风味'),
        new DetailTextSeed('切面覆膜', '品质保障')
      ],
      ['丙醇二酸', '钾'],
      ['膳食纤维', '维生素C', '镁', '钙', '胡萝卜素'],
      [
        new DetailTagSeed('肉厚籽少', 146),
        new DetailTagSeed('煲汤清甜', 128),
        new DetailTagSeed('很新鲜', 112),
        new DetailTagSeed('分量足', 95),
        new DetailTagSeed('耐存放', 72),
        new DetailTagSeed('会员', 49),
        new DetailTagSeed('回头客', 35),
        new DetailTagSeed('我的', 10)
      ],
      [
        new DetailReviewSeed('冬***汤', '切开来肉很厚，籽少，用来煲薏米冬瓜汤特别清甜，煮半小时也不散，约750g一家三口够喝两顿。',
          '2026-09-10', '来自重庆', 36, '肉厚籽少', [0, 1], 5, true, true),
        new DetailReviewSeed('家***常', '表皮白霜完整，说明是老瓜，做红烧冬瓜很入味，剩下的用保鲜膜包好放冰箱三天没问题。', '2026-09-07',
          '来自天津', 25, '很新鲜', [2]),
        new DetailReviewSeed('汤***控', '清淡不抢味，和排骨一起炖汤很鲜，切块大小均匀，处理起来不费劲，价格比菜场便宜不少。', '2026-09-05',
          '来自苏州', 17, '煲汤清甜', [0], 5, true),
        new DetailReviewSeed('买***手', '收到时瓜皮没有磕伤，分量称过是足的，夏天做冬瓜茶也合适，冰镇后喝很解暑，包装结实。',
          '2026-09-01', '来自郑州', 10, '分量足'),
        new DetailReviewSeed('匿***客', '瓜肉洁白紧实，煮汤后呈半透明状，口感清爽，就是切的时候需要一点力气，整体还是很满意。',
          '2026-08-28', '来自合肥', 5, '耐存放', [1], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约750g', ''),
        new DetailAttrSeed('产地', '江苏南通', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】本地老熟冬瓜，表皮带白霜，瓜肉洁白厚实，籽少纤维细，久煮不散且回口清甜。',
        '【产地】本地露天藤架种植，光照足、生长期长，成熟后采摘，耐储运且风味更稳定。',
        '【保鲜】整瓜放阴凉通风处可存多日，切开后请覆保鲜膜冷藏，建议两到三天内吃完。',
        '【食用建议】煲汤、红烧、做冬瓜茶皆宜；去皮去籽切块，冷水下锅与排骨同炖汤更鲜。'
      ],
      ['厚肉冬瓜 · 白霜老熟', '本地藤架 · 老熟采收', '冬瓜排骨汤 · 清甜'],
      ['瓜皮覆白霜，切开肉厚籽少，瓜肉洁白紧实有光泽。',
        '露天藤架自然生长，成熟后带霜采收，直接分拣装箱。',
        '与排骨冷水下锅同炖一小时，汤色清亮，瓜肉半透明清甜。']
    ),
    new CommodityDetailSeedItem('green_pepper',
      '皮薄脆嫩 微辣清香',
      '本地大棚 · 现摘现发 · 冷链锁鲜',
      '大棚现摘 · 皮薄籽少 · 微辣清香',
      '青椒小炒热销榜',
      '皮薄微辣',
      [
        new DetailSkuSeed('约300g', 0, -1),
        new DetailSkuSeed('约600g', 4, 0),
        new DetailSkuSeed('约1kg 家庭装', 9, 1),
        new DetailSkuSeed('整箱约3kg', 20, 2)
      ],
      [
        new DetailTextSeed('大棚现摘', '原料产地'),
        new DetailTextSeed('皮薄籽少', '口感风味'),
        new DetailTextSeed('微辣开胃', '推荐理由'),
        new DetailTextSeed('冷链锁鲜', '品质保障')
      ],
      ['辣椒素', '维生素C'],
      ['膳食纤维', '维生素B6', '钾', '胡萝卜素', '叶酸'],
      [
        new DetailTagSeed('皮薄脆嫩', 158),
        new DetailTagSeed('微辣够香', 137),
        new DetailTagSeed('很新鲜', 119),
        new DetailTagSeed('炒肉好吃', 96),
        new DetailTagSeed('个头均匀', 73),
        new DetailTagSeed('会员', 51),
        new DetailTagSeed('回头客', 36),
        new DetailTagSeed('我的', 12)
      ],
      [
        new DetailReviewSeed('辣***控', '皮真的薄，切的时候咔嚓响，配肉丝爆炒十几秒就出锅，微辣带清香，特别下饭，约300g够炒两盘。',
          '2026-09-09', '来自贵阳', 34, '皮薄脆嫩', [0, 2], 5, true, true),
        new DetailReviewSeed('家***厨', '青椒籽很少，处理起来省事，做虎皮青椒一煎就起皮，蒜末酱油一淋特别香，家人都爱吃。', '2026-09-06',
          '来自长沙', 26, '微辣够香', [1]),
        new DetailReviewSeed('吃***货', '辣度温和不冲，孩子也能吃一点，炒鸡蛋或者配香干都不错，收到时椒身硬挺没有软塌，很新鲜。',
          '2026-09-03', '来自昆明', 18, '很新鲜', [0], 5, true),
        new DetailReviewSeed('买***手', '大小比较均匀，一次用三四个刚好，做青椒肉丝不用切太多，价格实惠，包装也没有压坏，会继续买。',
          '2026-08-30', '来自南昌', 11, '个头均匀'),
        new DetailReviewSeed('匿***名', '有两个椒尖略微干了一点，切掉不影响食用，其余都很脆，做虎皮青椒一样香，整体新鲜度可以接受。',
          '2026-08-26', '来自福州', 6, '炒肉好吃', [2], 4)
      ],
      [
        new DetailRecipeSeed('青椒肉丝', '15分钟以内', '新手友好', '炒锅', '家常味', 0, [
          new RecipeStepSeed('准备食材', '青椒去籽切丝，猪里脊切丝用生抽淀粉抓匀腌十分钟。'),
          new RecipeStepSeed('爆炒肉丝', '热锅热油下肉丝大火滑炒至变色发白盛出备用。'),
          new RecipeStepSeed('下椒翻炒', '留底油下青椒丝大火快炒十几秒至微断生。'),
          new RecipeStepSeed('调味出锅', '倒回肉丝加生抽盐翻炒均匀，淋明油即可装盘。')
        ]),
        new DetailRecipeSeed('虎皮青椒', '15分钟以内', '新手友好', '平底锅', '小食光', 1, [
          new RecipeStepSeed('处理青椒', '青椒洗净擦干，去蒂去籽切成约五厘米长的段。'),
          new RecipeStepSeed('煎出虎皮', '平底锅不放油下青椒，中小火慢煎至表皮起皱呈虎皮色。'),
          new RecipeStepSeed('调汁配料', '蒜末小米辣末混合，加生抽陈醋白糖少许盐调成料汁。'),
          new RecipeStepSeed('淋汁出锅', '锅留底油下蒜末爆香，倒入料汁烧开淋在青椒上即可。')
        ]),
        new DetailRecipeSeed('青椒炒蛋', '15分钟以内', '新手友好', '炒锅', '家常味', 2, [
          new RecipeStepSeed('准备食材', '青椒去籽切丁或斜切薄片，鸡蛋打散加少许盐搅匀。'),
          new RecipeStepSeed('滑散鸡蛋', '热锅冷油倒入蛋液，大火快速滑散成块盛出备用。'),
          new RecipeStepSeed('爆香青椒', '留底油下青椒大火快炒至边缘微微焦香出辣香。'),
          new RecipeStepSeed('混合出锅', '倒回鸡蛋加少许盐生抽翻炒均匀，撒葱花即可。')
        ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约300g', ''),
        new DetailAttrSeed('产地', '云南保山', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】本地薄皮青椒，椒身修长挺直，果皮薄而脆，籽少筋细，辣度温和带清香。',
        '【产地】大棚控温种植，昼夜温差适中，椒肉厚实水分足，现摘现发不入库久放。',
        '【保鲜】采收后预冷装筐，全程冷链配送，收到请擦干表面水分，冷藏可放三到五天。',
        '【食用建议】爆炒肉丝、做虎皮青椒或青椒炒蛋皆宜；大火快炒十几秒，保持脆嫩口感。'
      ],
      ['薄皮青椒 · 修长挺括', '大棚现摘 · 微辣清香', '青椒肉丝 · 快手小炒'],
      ['椒身修长挺直，果皮薄亮翠绿，切开后籽少筋细脆嫩。',
        '大棚控温种植，成熟后现摘装筐，当日预冷直发到家。',
        '热锅快炒肉丝与青椒十几秒，椒香微辣，脆嫩特别下饭。']
    ),
    new CommodityDetailSeedItem('broccoli',
      '花球紧实 脆嫩清甜',
      '高原冷凉 · 手工采收 · 冰鲜直送',
      '高原冷凉产区 · 花球紧实 · 手工采收',
      '西兰花轻食热销榜',
      '花球紧实',
      [
        new DetailSkuSeed('约400g', 0, -1),
        new DetailSkuSeed('约800g 两颗', 5, 0),
        new DetailSkuSeed('约1.5kg 家庭装', 11, 1),
        new DetailSkuSeed('整箱约4kg', 23, 2)
      ],
      [
        new DetailTextSeed('高原冷凉', '原料产地'),
        new DetailTextSeed('花球紧实', '推荐理由'),
        new DetailTextSeed('脆嫩清甜', '口感风味'),
        new DetailTextSeed('手工采收', '品质保障')
      ],
      ['萝卜硫素', '维生素K'],
      ['膳食纤维', '维生素C', '叶酸', '钾', '胡萝卜素'],
      [
        new DetailTagSeed('花球紧实', 161),
        new DetailTagSeed('脆嫩清甜', 139),
        new DetailTagSeed('很新鲜', 124),
        new DetailTagSeed('白灼好吃', 101),
        new DetailTagSeed('分量足', 78),
        new DetailTagSeed('会员', 55),
        new DetailTagSeed('回头客', 39),
        new DetailTagSeed('我的', 11)
      ],
      [
        new DetailReviewSeed('轻***食', '花球特别紧实，颗粒密不发黄，焯水一分钟还是脆的，蘸点蚝油就很清甜，约400g一个人吃两餐刚好。',
          '2026-09-10', '来自上海', 38, '花球紧实', [0, 1], 5, true, true),
        new DetailReviewSeed('健***练', '健身餐常备，切小朵焯水后配鸡胸肉，热量低又有嚼头，梗削皮后炒着吃也很脆，一点都不浪费。',
          '2026-09-07', '来自北京', 27, '脆嫩清甜', [2], 5, true),
        new DetailReviewSeed('家***厨', '颜色深绿很新鲜，做蒜蓉西兰花孩子也愿意吃，先用淡盐水泡十分钟能泡出小虫，处理起来很干净。',
          '2026-09-04', '来自广州', 19, '很新鲜', [0]),
        new DetailReviewSeed('汤***控', '梗部厚实清甜，削皮后切片清炒口感脆嫩，冰袋到手还是凉的，包装没有压坏，分量称过是足的。',
          '2026-08-31', '来自深圳', 12, '分量足'),
        new DetailReviewSeed('匿***客', '整体不错，花球边缘有一点点散开，焯水后不影响口感，白灼蘸蚝油依然很脆，分量称过是足的。',
          '2026-08-27', '来自杭州', 6, '白灼好吃', [1], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约400g', ''),
        new DetailAttrSeed('产地', '云南曲靖', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】高原西兰花，花球圆润紧实，颗粒细密呈深绿色，梗部厚实脆嫩，入口清甜无渣。',
        '【产地】高原冷凉产区种植，日照强、温差大，生长缓慢使花球更致密，风味更清甜。',
        '【保鲜】手工采收后带冰预冷，全程冷链配送，收到请用保鲜膜包裹冷藏并三天内吃完。',
        '【食用建议】白灼、蒜蓉清炒或做轻食沙拉皆宜；先用淡盐水浸泡，沸水加油焯一分钟更翠绿。'
      ],
      ['紧实花球 · 深绿细密', '高原冷凉 · 手工采收', '白灼蒜蓉 · 脆嫩清甜'],
      ['花球圆润紧实，颗粒细密呈深绿色，梗部厚实脆嫩清甜。',
        '高原冷凉产区日照充足温差大，成熟后由人工带冰采收装箱。',
        '沸水加油焯一分钟捞出，淋蒜蓉蚝油，翠绿脆嫩清甜。']
    ),
    new CommodityDetailSeedItem('carrot',
      '芯细清甜 脆嫩多汁',
      '高原沙土 · 现挖现发 · 冷链到家',
      '高原沙土种植 · 芯细色艳 · 现挖直发',
      '胡萝卜炖汤热销榜',
      '',
      [
        new DetailSkuSeed('约500g', 0, -1),
        new DetailSkuSeed('约1kg', 3, 0),
        new DetailSkuSeed('约2kg 家庭装', 8, 1),
        new DetailSkuSeed('整箱约5kg', 18, 2)
      ],
      [
        new DetailTextSeed('高原沙土', '原料产地'),
        new DetailTextSeed('芯细色艳', '推荐理由'),
        new DetailTextSeed('清甜脆嫩', '口感风味'),
        new DetailTextSeed('现挖直发', '品质保障')
      ],
      ['胡萝卜素', '叶黄素'],
      ['膳食纤维', '维生素K', '钾', '维生素B6', '生物素'],
      [
        new DetailTagSeed('清甜脆嫩', 155),
        new DetailTagSeed('芯细色艳', 133),
        new DetailTagSeed('很新鲜', 117),
        new DetailTagSeed('炖汤好喝', 94),
        new DetailTagSeed('个头均匀', 71),
        new DetailTagSeed('会员', 48),
        new DetailTagSeed('回头客', 34),
        new DetailTagSeed('我的', 12)
      ],
      [
        new DetailReviewSeed('胡***丝', '切开芯很细，颜色橙红漂亮，生吃脆甜没有土腥味，切丝凉拌孩子当零食啃，约500g一周刚好用完。',
          '2026-09-08', '来自兰州', 33, '清甜脆嫩', [0, 2], 5, true, true),
        new DetailReviewSeed('家***常', '和排骨一起炖两小时，软糯带甜汤色也好看，泥少好洗，削皮时不掉渣，切滚刀块很顺手。',
          '2026-09-05', '来自西安', 24, '炖汤好喝', [1]),
        new DetailReviewSeed('宝***妈', '给娃做辅食常用，蒸熟压泥很细腻，甜味自然不用加糖，个头均匀好切配，已经回购很多次。',
          '2026-09-02', '来自成都', 16, '芯细色艳', [0], 5, true),
        new DetailReviewSeed('买***手', '表皮光滑没有开裂，分量称过是足的，切丝炒肉很脆，价格比超市便宜不少，包装也结实。',
          '2026-08-29', '来自太原', 10, '个头均匀'),
        new DetailReviewSeed('匿***名', '有两根偏细，其余的都不错，做咖喱炖得很入味，冷藏放了一周依然是脆的，整体还是挺满意。', '2026-08-25',
          '来自银川', 5, '很新鲜', [2], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约500g', ''),
        new DetailAttrSeed('产地', '甘肃张掖', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】高原胡萝卜，条形顺直表皮光滑，芯细色艳，肉质致密脆嫩，生食清甜无土腥。',
        '【产地】高原沙壤土种植，日照充足温差大，糖分积累充分，现挖现发保留脆嫩口感。',
        '【保鲜】带泥采收后轻刷去土，阴凉通风处可存多日，冷藏时请用纸包裹避免受潮变软。',
        '【食用建议】炖汤、炒丝、做辅食泥皆宜；与少量油脂同烹更利于胡萝卜素吸收，去皮后切配。'
      ],
      ['橙红胡萝卜 · 芯细脆甜', '高原沙土 · 现挖现发', '炖汤炒丝 · 一味多搭'],
      ['条形顺直表皮光滑，切开芯细色艳，肉质致密脆甜多汁。',
        '高原沙壤土种植现挖采收，轻刷去土后当日装箱发出。',
        '与排骨同炖至软糯，或切丝快炒，清甜脆嫩都很合适。']
    ),
    new CommodityDetailSeedItem('corn',
      '颗粒饱满 清甜爆汁',
      '东北黑土 · 带皮锁鲜 · 当日现摘',
      '黑土地种植 · 乳熟期现摘 · 带皮锁鲜',
      '甜玉米鲜食热销榜',
      '清甜爆汁',
      [
        new DetailSkuSeed('2根', 0, -1),
        new DetailSkuSeed('4根', 4, 0),
        new DetailSkuSeed('8根 家庭装', 9, 1),
        new DetailSkuSeed('整箱12根', 16, 2)
      ],
      [
        new DetailTextSeed('黑土种植', '原料产地'),
        new DetailTextSeed('乳熟现摘', '推荐理由'),
        new DetailTextSeed('清甜爆汁', '口感风味'),
        new DetailTextSeed('带皮锁鲜', '品质保障')
      ],
      ['玉米黄质', '叶黄素'],
      ['膳食纤维', '维生素B1', '镁', '钾', '碳水化合物'],
      [
        new DetailTagSeed('颗粒饱满', 172),
        new DetailTagSeed('清甜爆汁', 149),
        new DetailTagSeed('很新鲜', 126),
        new DetailTagSeed('蒸煮好吃', 103),
        new DetailTagSeed('带皮完整', 82),
        new DetailTagSeed('会员', 57),
        new DetailTagSeed('回头客', 42),
        new DetailTagSeed('我的', 13)
      ],
      [
        new DetailReviewSeed('玉***迷', '带皮送来很新鲜，剥开颗粒齐整饱满，水开蒸十二分钟咬一口就爆汁，甜味自然不齁，两根当早餐刚好。',
          '2026-09-09', '来自哈尔滨', 39, '颗粒饱满', [0, 1], 5, true, true),
        new DetailReviewSeed('健***练', '当主食替代米饭很合适，膳食纤维足又顶饱，煮完晾凉也能吃，颗粒不会发硬，甜味依然明显。',
          '2026-09-06', '来自长春', 28, '清甜爆汁', [2], 5, true),
        new DetailReviewSeed('家***常', '给孩子切段拿着啃，甜味明显没有添加，剩下的剥粒炒饭颜色金黄，特别香，两根分量正好。',
          '2026-09-03', '来自沈阳', 20, '蒸煮好吃', [0]),
        new DetailReviewSeed('买***手', '两根个头差不多，苞叶还是绿的，煮的时候满屋玉米香，价格比楼下菜场便宜，会继续回购。',
          '2026-08-30', '来自北京', 13, '带皮完整'),
        new DetailReviewSeed('匿***客', '有一根尖端颗粒稍稀，其余的都很饱满，蒸熟后甜度足够，炖汤也很鲜，整体还是可以接受。', '2026-08-24',
          '来自大连', 7, '很新鲜', [1], 4)
      ],
      [
        new DetailRecipeSeed('清蒸甜玉米', '15分钟以内', '新手友好', '蒸锅', '小食光', 0, [
          new RecipeStepSeed('处理玉米', '剥去外层苞叶留最内层两层，洗净苞叶与玉米须备用。'),
          new RecipeStepSeed('上笼蒸制', '蒸锅加水烧开，玉米带苞叶放入蒸锅中大火蒸十二分钟。'),
          new RecipeStepSeed('关火焖熟', '蒸好后关火焖两三分钟，让玉米进一步吸收蒸汽更甜嫩。'),
          new RecipeStepSeed('剥皮享用', '取出放凉片刻，剥去苞叶即可啃食或切段摆盘。')
        ]),
        new DetailRecipeSeed('玉米排骨汤', '1小时以内', '进阶挑战', '汤锅', '慢炖记', 1, [
          new RecipeStepSeed('准备食材', '排骨冷水下锅焯水去血沫，玉米切三四厘米滚刀段。'),
          new RecipeStepSeed('冷水开炖', '排骨玉米生姜片入锅加开水，大火烧开转小火慢炖四十分钟。'),
          new RecipeStepSeed('调味炖煮', '加盐调味继续炖十分钟，让玉米甜香与肉香充分融合。'),
          new RecipeStepSeed('出锅装盘', '关火撒葱花或枸杞点缀，汤色清亮、玉米清甜即可上桌。')
        ]),
        new DetailRecipeSeed('玉米粒蛋炒饭', '15分钟以内', '新手友好', '炒锅', '家常味', 2, [
          new RecipeStepSeed('准备食材', '玉米剥粒备用，鸡蛋打散加少许盐，隔夜米饭抓松。'),
          new RecipeStepSeed('滑散鸡蛋', '热锅冷油倒入蛋液，大火快速滑散成小块盛出备用。'),
          new RecipeStepSeed('爆香玉米', '留底油下玉米粒翻炒至微微爆汁出甜味香。'),
          new RecipeStepSeed('炒饭出锅', '倒入米饭鸡蛋翻炒均匀，加盐生抽调味即可出锅。')
        ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '2根', ''),
        new DetailAttrSeed('产地', '黑龙江绥化', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】鲜食甜玉米，穗型匀称，颗粒金黄饱满排列整齐，皮薄汁多，入口清甜脆嫩。',
        '【产地】东北黑土地种植，积温足、昼夜温差大，糖分积累充分，乳熟期采收最甜。',
        '【保鲜】带苞叶现摘后预冷，苞叶能锁住水分与甜味，收到请冷藏并两天内食用完。',
        '【食用建议】整根蒸或水煮十二分钟最原味，也可切段炖汤、剥粒炒饭；不宜久煮以免甜味流失。'
      ],
      ['金黄玉米 · 颗粒饱满', '黑土现摘 · 带皮锁鲜', '清蒸煮食 · 原味清甜'],
      ['穗型匀称，剥开苞叶后颗粒金黄饱满，排列整齐有光泽。',
        '东北黑土地乳熟期现摘，带苞叶预冷后立即装箱发出。',
        '整根水开蒸十二分钟，皮薄汁多，咬一口清甜爆汁。']
    ),
    new CommodityDetailSeedItem('cucumber',
      '顶花带刺 清脆爽口',
      '本地温室 · 晨摘现发 · 冷链锁脆',
      '温室栽培 · 顶花带刺 · 晨摘现发',
      '水果黄瓜即食榜',
      '即食清甜',
      [
        new DetailSkuSeed('约400g', 0, -1),
        new DetailSkuSeed('约800g', 4, 0),
        new DetailSkuSeed('约1.5kg 家庭装', 9, 1),
        new DetailSkuSeed('整箱约3kg', 19, 2)
      ],
      [
        new DetailTextSeed('温室栽培', '原料产地'),
        new DetailTextSeed('顶花带刺', '品质保障'),
        new DetailTextSeed('清脆多汁', '口感风味'),
        new DetailTextSeed('洗净即食', '推荐理由')
      ],
      ['葫芦素', '丙醇二酸'],
      ['膳食纤维', '维生素C', '钾', '维生素K', '镁'],
      [
        new DetailTagSeed('清脆爽口', 166),
        new DetailTagSeed('顶花带刺', 141),
        new DetailTagSeed('很新鲜', 123),
        new DetailTagSeed('即食方便', 99),
        new DetailTagSeed('瓜味清香', 77),
        new DetailTagSeed('会员', 53),
        new DetailTagSeed('回头客', 37),
        new DetailTagSeed('我的', 10)
      ],
      [
        new DetailReviewSeed('减***餐', '个头小很好拿，洗净直接啃，咬下去咔嚓一声，汁水多还带清香，减脂期当零食没负担，约400g三四根。',
          '2026-09-10', '来自上海', 37, '清脆爽口', [0, 2], 5, true, true),
        new DetailReviewSeed('凉***菜', '拍碎拌蒜末香醋特别开胃，瓜肉厚实不空心，切条蘸酱也脆，夏天冰镇后更好吃，清爽解腻。',
          '2026-09-07', '来自青岛', 26, '瓜味清香', [1]),
        new DetailReviewSeed('家***厨', '顶花还带着，说明摘得不久，做黄瓜炒蛋清爽不出水，孩子放学回来自己洗了当水果吃，很放心。',
          '2026-09-04', '来自济南', 18, '顶花带刺', [0], 5, true),
        new DetailReviewSeed('买***手', '瓜身挺直没有弯，表皮刺手很新鲜，分量称过是足的，做三明治切片大小正合适，会再买。',
          '2026-08-31', '来自天津', 11, '很新鲜'),
        new DetailReviewSeed('匿***名', '有一根稍软，其余都脆，包装用了气泡膜没有磕伤，做拍黄瓜依然爽口，整体新鲜度还行。',
          '2026-08-26', '来自石家庄', 6, '即食方便', [2], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约400g', ''),
        new DetailAttrSeed('产地', '河北唐山', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】水果型小黄瓜，瓜条短直匀称，表皮青绿带细刺，肉厚籽少，入口清脆多汁带清香。',
        '【产地】本地温室控温控湿栽培，不打蜡不催熟，成熟度一致，晨摘后直接分级装箱。',
        '【保鲜】清晨采收后立即预冷，全程冷链配送，收到请冷藏存放，表皮发蔫前食用口感最佳。',
        '【食用建议】洗净可整根即食，拍拌、蘸酱、切片入沙拉或做汤皆宜；不宜久放，两天内吃完更脆。'
      ],
      ['青翠小黄瓜 · 顶花带刺', '温室栽培 · 晨摘现发', '拍拌即食 · 清脆多汁'],
      ['瓜条短直匀称，表皮青绿带细刺，切开肉厚籽少多汁。',
        '温室控温栽培，清晨采收后立即预冷分级装箱发出。',
        '洗净拍碎拌蒜末香醋，或整根即食，清脆多汁解腻。']
    ),
    new CommodityDetailSeedItem('green_onion',
      '葱香浓郁 提味必备',
      '本地菜田 · 带根采收 · 当日直送',
      '菜田带根采收 · 葱白紧实 · 当日鲜到',
      '小葱厨房常备榜',
      '',
      [
        new DetailSkuSeed('约100g', 0, -1),
        new DetailSkuSeed('约200g', 2, 0),
        new DetailSkuSeed('约400g 家庭装', 5, 1),
        new DetailSkuSeed('整把约800g', 9, 2)
      ],
      [
        new DetailTextSeed('本地菜田', '原料产地'),
        new DetailTextSeed('带根采收', '品质保障'),
        new DetailTextSeed('葱香浓郁', '口感风味'),
        new DetailTextSeed('提香增味', '推荐理由')
      ],
      ['大蒜素', '葱蒜辣素'],
      ['膳食纤维', '维生素C', '维生素K', '钾', '叶酸'],
      [
        new DetailTagSeed('葱香浓郁', 144),
        new DetailTagSeed('带根新鲜', 127),
        new DetailTagSeed('叶片挺括', 113),
        new DetailTagSeed('分量合适', 91),
        new DetailTagSeed('提味好用', 69),
        new DetailTagSeed('会员', 46),
        new DetailTagSeed('回头客', 33),
        new DetailTagSeed('我的', 10)
      ],
      [
        new DetailReviewSeed('面***客', '带根送来叶子还挺，切葱花撒在汤面上香气一下就出来了，约100g用一周刚好，不浪费也不发蔫。',
          '2026-09-09', '来自兰州', 30, '葱香浓郁', [0, 1], 5, true, true),
        new DetailReviewSeed('家***厨', '葱白部分爆锅特别香，做葱油拌面熬出来颜色金黄，洗净沥干切段冷冻起来也能用，很方便。',
          '2026-09-06', '来自苏州', 22, '提味好用', [2]),
        new DetailReviewSeed('汤***控', '叶子嫩没有黄尖，煮汤起锅前放一把味道立刻提起来，根部泥少好清洗，冷藏三天还是很绿。',
          '2026-09-02', '来自杭州', 15, '叶片挺括', [0], 5, true),
        new DetailReviewSeed('买***手', '分量刚好一小把，包装透气不闷，放冰箱三天还是很绿，做葱花蛋汤很香，价格实惠常买。',
          '2026-08-29', '来自南京', 10, '分量合适'),
        new DetailReviewSeed('匿***客', '有两三根叶片稍被压伤，切掉就好，整体葱味足，做小葱拌豆腐很合适，根部还带泥很新鲜。',
          '2026-08-25', '来自宁波', 5, '带根新鲜', [1], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约100g', ''),
        new DetailAttrSeed('产地', '山东潍坊', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】本地鲜嫩小葱，葱白短而紧实，叶片细长翠绿，纤维细嫩，葱香浓郁不辛辣。',
        '【产地】本地菜田露地种植，带根采收保留水分与香气，去黄叶后当日分级直发。',
        '【保鲜】根部微湿用纸包裹后冷藏，可放三到五天；切好的葱花装盒冷冻能存更久。',
        '【食用建议】切葱花撒汤面、做葱油拌面、拌豆腐或爆锅皆宜；起锅前放香气更足，久煮会发黄。'
      ],
      ['翠绿小葱 · 葱香浓郁', '带根采收 · 当日直发', '葱花提香 · 一撒就鲜'],
      ['葱白紧实叶片翠绿，带根整齐扎成一把，几乎无黄叶。',
        '本地菜田带根采收，去黄叶后当日分级装袋直发。',
        '起锅前撒一把葱花，香气立现，汤面拌菜都提味。']
    ),
    new CommodityDetailSeedItem('garlic',
      '蒜瓣饱满 蒜香浓郁',
      '沙土产区 · 新蒜现挖 · 干爽直发',
      '沙土新蒜 · 蒜瓣紧实 · 干爽耐存',
      '大蒜厨房常备榜',
      '蒜香浓郁',
      [
        new DetailSkuSeed('约200g', 0, -1),
        new DetailSkuSeed('约500g', 3, 0),
        new DetailSkuSeed('约1kg 家庭装', 8, 1),
        new DetailSkuSeed('整箱约2.5kg', 17, 2)
      ],
      [
        new DetailTextSeed('沙土产区', '原料产地'),
        new DetailTextSeed('新蒜现挖', '推荐理由'),
        new DetailTextSeed('蒜瓣饱满', '口感风味'),
        new DetailTextSeed('干爽耐存', '品质保障')
      ],
      ['大蒜素', '硒'],
      ['膳食纤维', '维生素B6', '维生素C', '钾', '锰'],
      [
        new DetailTagSeed('蒜瓣饱满', 149),
        new DetailTagSeed('蒜香浓郁', 132),
        new DetailTagSeed('很新鲜', 115),
        new DetailTagSeed('干爽耐存', 93),
        new DetailTagSeed('好剥皮', 70),
        new DetailTagSeed('会员', 47),
        new DetailTagSeed('回头客', 32),
        new DetailTagSeed('我的', 11)
      ],
      [
        new DetailReviewSeed('炒***锅', '新蒜水分足，剥开蒜瓣白白胖胖，拍碎下锅爆香满屋都是蒜味，约200g三四头，炒菜天天用很划算。',
          '2026-09-08', '来自成都', 31, '蒜瓣饱满', [0, 2], 5, true, true),
        new DetailReviewSeed('家***厨', '做蒜蓉粉丝全靠它，剁碎后辛香不冲鼻，剩下的编成串挂在阳台通风处，放很久也不发芽。',
          '2026-09-05', '来自武汉', 23, '蒜香浓郁', [1]),
        new DetailReviewSeed('腌***手', '拿来腌糖蒜正好，蒜瓣紧实脆生，泡两周酸甜入味，表皮干燥没有霉点，品质一直很稳定。',
          '2026-09-02', '来自西安', 16, '干爽耐存', [0], 5, true),
        new DetailReviewSeed('买***手', '个头均匀好剥皮，做蒜泥白肉很香，包装透气不闷，冷藏半个月依然饱满，价格比超市实惠。',
          '2026-08-29', '来自重庆', 10, '好剥皮'),
        new DetailReviewSeed('匿***名', '有一头稍小，其余都不错，蒜味浓但不刺鼻，做蘸水很够味，表皮干燥没有发霉，整体满意会回购。',
          '2026-08-24', '来自昆明', 5, '很新鲜', [2], 4)
      ],
      [
        new DetailRecipeSeed('蒜蓉粉丝虾', '30分钟以内', '进阶挑战', '蒸锅', '家常味', 0, [
          new RecipeStepSeed('处理虾只', '鲜虾剪须开背去虾线，用盐料酒姜片腌十分钟。'),
          new RecipeStepSeed('泡软粉丝', '龙口粉丝用温水泡软剪断，铺在盘底摆上腌好的虾。'),
          new RecipeStepSeed('制蒜蓉酱', '大蒜多量切末，热油浇入大半蒜末爆香，加生抽盐糖搅匀。'),
          new RecipeStepSeed('蒸制出锅', '蒜蓉酱淋在虾上大火蒸八分钟，撒葱花淋热油激香即可。')
        ]),
        new DetailRecipeSeed('蒜泥白肉', '30分钟以内', '进阶挑战', '煮锅', '小食光', 1, [
          new RecipeStepSeed('煮制白肉', '五花肉冷水下锅加料酒姜片葱段，小火煮二十分钟至断生。'),
          new RecipeStepSeed('冰镇切片', '捞出用冰水浸泡让肉皮紧缩，切薄片越薄越好摆盘。'),
          new RecipeStepSeed('调蒜汁', '大蒜捣成蒜泥加生抽香醋辣椒油白糖少许盐拌匀。'),
          new RecipeStepSeed('蘸汁享用', '白肉片蘸调好的蒜汁食用，蒜香浓郁肉嫩皮弹。')
        ]),
        new DetailRecipeSeed('腌糖蒜', '1小时以内', '新手友好', '无需厨具', '慢炖记', 2, [
          new RecipeStepSeed('处理新蒜', '新蒜剥外层干皮留嫩皮，切去蒜蒂洗净晾干水分。'),
          new RecipeStepSeed('浸泡去辣', '清水没过蒜浸泡两天，每天换水两次减轻辛辣味。'),
          new RecipeStepSeed('调糖醋汁', '白醋冰糖盐按十比五比一比例熬化放凉，加少许生抽。'),
          new RecipeStepSeed('装瓶腌制', '控干水的蒜放入无油玻璃罐，倒入醋汁没过密封冷藏两周。')
        ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约200g', ''),
        new DetailAttrSeed('产地', '山东金乡', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】当季新鲜大蒜，蒜头圆整外皮薄脆，蒜瓣饱满紧实，辛香浓郁而不刺鼻。',
        '【产地】沙壤土产区种植，疏松透气利于蒜头膨大，成熟后现挖晾晒再分级。',
        '【保鲜】干爽通风处悬挂可存较久，避免潮湿闷热；剥好的蒜瓣请冷藏并尽快用完。',
        '【食用建议】爆锅、做蒜蓉、剁蒜泥或腌糖蒜皆宜；拍碎静置几分钟再下锅，蒜香更充分。'
      ],
      ['饱满蒜头 · 蒜香浓郁', '沙土新蒜 · 现挖晾晒', '蒜蓉爆香 · 提味百搭'],
      ['蒜头圆整外皮薄脆，剥开后蒜瓣饱满紧实白皙。',
        '沙壤土现挖后自然晾晒去湿，分级挑选干爽装箱。',
        '拍碎剁成蒜末下锅爆香，辛香浓郁，炒菜更够味。']
    ),
    new CommodityDetailSeedItem('potato',
      '黄心粉糯 炖炒皆宜',
      '高原沙土 · 现挖窖藏 · 干爽直发',
      '高原沙土种植 · 黄心粉糯 · 现挖直发',
      '黄心土豆炖煮榜',
      '粉糯细腻',
      [
        new DetailSkuSeed('约500g', 0, -1),
        new DetailSkuSeed('约1kg', 3, 0),
        new DetailSkuSeed('约2.5kg 家庭装', 8, 1),
        new DetailSkuSeed('整箱约5kg', 16, 2)
      ],
      [
        new DetailTextSeed('高原沙土', '原料产地'),
        new DetailTextSeed('黄心粉糯', '口感风味'),
        new DetailTextSeed('现挖窖藏', '推荐理由'),
        new DetailTextSeed('干爽无芽', '品质保障')
      ],
      ['抗性淀粉', '钾'],
      ['膳食纤维', '维生素C', '维生素B6', '镁', '碳水化合物'],
      [
        new DetailTagSeed('粉糯细腻', 157),
        new DetailTagSeed('黄心好看', 136),
        new DetailTagSeed('很新鲜', 120),
        new DetailTagSeed('炖煮好吃', 97),
        new DetailTagSeed('无芽无青', 75),
        new DetailTagSeed('会员', 50),
        new DetailTagSeed('回头客', 35),
        new DetailTagSeed('我的', 12)
      ],
      [
        new DetailReviewSeed('土***丝', '切开是明显的黄心，炖牛腩二十分钟就粉了，入口细腻不噎，约500g四五个大小合适，削皮不费劲。',
          '2026-09-09', '来自兰州', 35, '粉糯细腻', [0, 1], 5, true, true),
        new DetailReviewSeed('家***常', '做土豆泥压一下就成泥，加牛奶黄油很顺滑，孩子当辅食吃完一整碗，表皮干净泥少好洗。',
          '2026-09-06', '来自沈阳', 26, '黄心好看', [2]),
        new DetailReviewSeed('炒***锅', '切丝泡水后炒酸辣土豆丝，脆生不回软，淀粉不多不少火候好掌握，回购好几次了，很推荐。',
          '2026-09-03', '来自贵阳', 18, '回头客', [0], 5, true),
        new DetailReviewSeed('买***手', '个头均匀没有发芽变绿，分量称过是足的，做咖喱炖得软糯，价格比超市便宜不少，还会再买。',
          '2026-08-30', '来自太原', 11, '无芽无青'),
        new DetailReviewSeed('匿***客', '有一个表皮轻微擦伤，削掉就好，其余的都很新鲜，避光放了一周没有变绿，炖汤依旧粉糯。',
          '2026-08-26', '来自西宁', 6, '很新鲜', [1], 4)
      ],
      [],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约500g', ''),
        new DetailAttrSeed('产地', '甘肃定西', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】高原黄心土豆，薯形圆润表皮光滑，切面金黄，淀粉适中，炖煮粉糯细腻不噎喉。',
        '【产地】高原沙壤土种植，昼夜温差大利于干物质积累，现挖后自然窖藏，风味更稳定。',
        '【保鲜】请置于阴凉避光通风处，避免受潮与阳光直射；发芽或表皮变绿的土豆请勿食用。',
        '【食用建议】炖牛腩、做土豆泥、炒土豆丝皆宜；切丝后用清水泡去表面淀粉，口感更脆爽。'
      ],
      ['黄心土豆 · 粉糯细腻', '高原沙土 · 现挖窖藏', '炖炒皆宜 · 一薯多吃'],
      ['薯形圆润表皮光滑，切开薯肉金黄，质地紧实细腻。',
        '高原沙壤土种植，现挖后自然晾晒窖藏再分级发出。',
        '炖牛腩粉糯，压泥顺滑，切丝脆爽，怎么做都合适。']
    ),
    new CommodityDetailSeedItem('onion',
      '紫皮脆甜 辛香提味',
      '沙地产区 · 老熟采收 · 干爽直发',
      '沙地老熟采收 · 紫皮脆嫩 · 辛香微甜',
      '紫皮洋葱爆炒榜',
      '辛香微甜',
      [
        new DetailSkuSeed('约500g', 0, -1),
        new DetailSkuSeed('约1kg', 3, 0),
        new DetailSkuSeed('约2kg 家庭装', 7, 1),
        new DetailSkuSeed('整箱约5kg', 15, 2)
      ],
      [
        new DetailTextSeed('沙地产区', '原料产地'),
        new DetailTextSeed('老熟采收', '推荐理由'),
        new DetailTextSeed('脆嫩微甜', '口感风味'),
        new DetailTextSeed('干爽耐存', '品质保障')
      ],
      ['花青素', '槲皮素'],
      ['膳食纤维', '维生素C', '钾', '维生素B6', '叶酸'],
      [
        new DetailTagSeed('辛香微甜', 151),
        new DetailTagSeed('脆嫩多汁', 130),
        new DetailTagSeed('很新鲜', 116),
        new DetailTagSeed('爆炒好吃', 92),
        new DetailTagSeed('个头均匀', 72),
        new DetailTagSeed('会员', 49),
        new DetailTagSeed('回头客', 34),
        new DetailTagSeed('我的', 10)
      ],
      [
        new DetailReviewSeed('洋***圈', '紫皮颜色很深，切圈后一层层分明，爆炒牛肉十几秒就出香，脆嫩带甜不辣口，约500g三个大小均匀。',
          '2026-09-10', '来自兰州', 34, '辛香微甜', [0, 2], 5, true, true),
        new DetailReviewSeed('沙***拉', '生吃也不冲，切丝拌沙拉脆甜爽口，做汉堡圈厚度也正合适，冷藏之后更脆，已经在回购中。', '2026-09-06',
          '来自上海', 25, '脆嫩多汁', [1]),
        new DetailReviewSeed('家***厨', '和牛肉一起爆炒特别香，煮咖喱放两个能让汤汁变甜，外皮干燥好剥，切前冷藏一下不呛眼。',
          '2026-09-03', '来自北京', 17, '爆炒好吃', [0], 5, true),
        new DetailReviewSeed('买***手', '个头饱满没有软塌，切的时候不怎么呛眼，网袋包装透气，放一周还是脆的，价格实惠。',
          '2026-08-30', '来自西安', 11, '个头均匀'),
        new DetailReviewSeed('匿***名', '有一个外层皮略干，剥掉里面很好，辛香味足，做洋葱圈炸着吃很香，整体满意。', '2026-08-27',
          '来自乌鲁木齐', 5, '很新鲜', [2], 4)
      ],
      [
        new DetailRecipeSeed('洋葱炒牛肉', '15分钟以内', '进阶挑战', '炒锅', '家常味', 0, [
          new RecipeStepSeed('腌牛肉片', '牛肉逆纹切薄片，用生抽淀粉蚝油抓匀腌十分钟。'),
          new RecipeStepSeed('处理洋葱', '紫皮洋葱冷藏后切丝，这样切的时候不呛眼。'),
          new RecipeStepSeed('爆炒牛肉', '热锅热油下牛肉大火快炒至变色发香盛出备用。'),
          new RecipeStepSeed('混合出锅', '留底油下洋葱大火炒至半透明，倒回牛肉翻炒调味即可。')
        ]),
        new DetailRecipeSeed('紫洋葱沙拉', '15分钟以内', '新手友好', '无需厨具', '轻食记', 1, [
          new RecipeStepSeed('处理洋葱', '紫皮洋葱冷藏后切极薄的圈，泡冰水去呛味。'),
          new RecipeStepSeed('准备配料', '生菜洗净撕片，小番茄对半切，牛油果切块备用。'),
          new RecipeStepSeed('沥干装盘', '洋葱圈沥干水分，连同配料一起摆盘堆成小山状。'),
          new RecipeStepSeed('淋油醋汁', '橄榄油柠檬汁盐黑胡椒调成油醋汁淋匀即可享用。')
        ]),
        new DetailRecipeSeed('咖喱洋葱鸡', '30分钟以内', '进阶挑战', '炒锅', '慢炖记', 2, [
          new RecipeStepSeed('腌制鸡块', '鸡腿肉切块用盐料酒姜片腌十分钟，洋葱切大块。'),
          new RecipeStepSeed('煎香鸡块', '热锅热油下鸡块煎至金黄两面，逼出多余油脂。'),
          new RecipeStepSeed('加洋葱炒', '下洋葱块翻炒至边缘微焦，放入咖喱块加热水化开。'),
          new RecipeStepSeed('炖煮收汁', '小火煮十五分钟至浓稠，加盐调味即可盛饭上桌。')
        ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约500g', ''),
        new DetailAttrSeed('产地', '甘肃酒泉', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】紫皮洋葱，鳞茎圆整外皮紫红，肉质脆嫩多汁，层次分明，辛香中带明显甜味。',
        '【产地】西北沙地产区种植，日照长温差大，老熟后采收晾晒，花青素与糖分积累更足。',
        '【保鲜】网袋装置于阴凉通风干燥处即可存放较久，切开的半个请覆膜冷藏两天内用完。',
        '【食用建议】爆炒、做咖喱、生拌沙拉或炸洋葱圈皆宜；切前冷藏十分钟可减轻呛眼刺激。'
      ],
      ['紫皮洋葱 · 层次分明', '沙地老熟 · 晾晒采收', '爆炒生拌 · 辛香微甜'],
      ['外皮紫红紧实，切开后层层分明，肉质脆嫩多汁清甜。',
        '沙地产区老熟采收，田间自然晾晒去湿后装网袋。',
        '大火快炒牛肉十几秒，脆嫩出香，汤汁带自然甜味。']
    ),
    new CommodityDetailSeedItem('lettuce',
      '叶片柔嫩 清甜无渣',
      '水培基地 · 活棵采收 · 冷链锁鲜',
      '水培无土栽培 · 活棵采收 · 当日鲜到',
      '奶油生菜沙拉榜',
      '柔嫩清甜',
      [
        new DetailSkuSeed('约300g', 0, -1),
        new DetailSkuSeed('约600g', 4, 0),
        new DetailSkuSeed('约1kg 家庭装', 9, 1),
        new DetailSkuSeed('整箱约2kg', 18, 2)
      ],
      [
        new DetailTextSeed('水培基地', '原料产地'),
        new DetailTextSeed('活棵采收', '品质保障'),
        new DetailTextSeed('柔嫩清甜', '口感风味'),
        new DetailTextSeed('洗净即食', '推荐理由')
      ],
      ['叶绿素', '莴苣素'],
      ['膳食纤维', '维生素C', '维生素K', '叶酸', '钾'],
      [
        new DetailTagSeed('叶片柔嫩', 163),
        new DetailTagSeed('清甜无渣', 142),
        new DetailTagSeed('很新鲜', 125),
        new DetailTagSeed('沙拉好吃', 102),
        new DetailTagSeed('免洗方便', 79),
        new DetailTagSeed('会员', 56),
        new DetailTagSeed('回头客', 40),
        new DetailTagSeed('我的', 13)
      ],
      [
        new DetailReviewSeed('沙***党', '叶子薄得像纸，入口即化没有纤维感，拌点油醋汁就是一盘沙拉，约300g一大颗两个人分刚好。',
          '2026-09-09', '来自上海', 36, '叶片柔嫩', [0, 1], 5, true, true),
        new DetailReviewSeed('轻***食', '做三明治夹两层，脆嫩带甜不抢味，洗净甩干就能用，根部还带着水分，一看就很新鲜。',
          '2026-09-06', '来自深圳', 27, '清甜无渣', [2], 5, true),
        new DetailReviewSeed('家***厨', '蒜蓉清炒三十秒就出锅，梗还是脆的，孩子当青菜吃很配合，几乎没有苦味，这一点特别好。',
          '2026-09-03', '来自广州', 19, '很新鲜', [0]),
        new DetailReviewSeed('买***手', '包装透气叶子没有压烂，做蚝油生菜很嫩，焯水十秒即可，分量称过是足的，会继续买。',
          '2026-08-30', '来自杭州', 12, '免洗方便'),
        new DetailReviewSeed('匿***客', '外层有一两片略有折痕，里面都很好，冰镇后更脆，拌沙拉口感柔嫩，整体新鲜度不错。',
          '2026-08-25', '来自成都', 6, '沙拉好吃', [1], 4)
      ],
      [
        new DetailRecipeSeed('油醋沙拉', '15分钟以内', '新手友好', '无需厨具', '轻食记', 0, [
          new RecipeStepSeed('洗净生菜', '生菜用清水冲洗根部泥沙，撕叶后泡淡盐水十分钟捞起。'),
          new RecipeStepSeed('沥干装碗', '生菜叶手撕大块，用厨房纸吸干水分装大碗备用。'),
          new RecipeStepSeed('调油醋汁', '橄榄油红酒醋盐黑胡椒少许蜂蜜，按比例调匀乳化。'),
          new RecipeStepSeed('拌匀享用', '将油醋汁淋入快速翻匀，撒烤香的面包丁坚果碎即可。')
        ]),
        new DetailRecipeSeed('蚝油生菜', '15分钟以内', '新手友好', '煮锅', '家常味', 1, [
          new RecipeStepSeed('清洗生菜', '生菜剥开洗净，根部用小刀划十字方便入味。'),
          new RecipeStepSeed('焯水烫熟', '沸水加盐加油下生菜，快速烫十几秒捞出沥干摆入盘中。'),
          new RecipeStepSeed('制蚝油汁', '热锅下蚝油生抽糖清水烧开，加少许水淀粉勾薄芡。'),
          new RecipeStepSeed('淋汁出锅', '勾芡好的蚝油汁趁热淋在生菜上，撒蒜末和红椒末即可。')
        ]),
        new DetailRecipeSeed('生菜包饭', '15分钟以内', '新手友好', '无需厨具', '小食光', 2, [
          new RecipeStepSeed('准备生菜', '生菜叶逐片剥下洗净，擦干水分放入冰水泡十分钟更脆。'),
          new RecipeStepSeed('炒好馅料', '肉末或鸡蛋炒饭加胡萝卜丁玉米粒炒好放凉不烫手。'),
          new RecipeStepSeed('调蘸酱汁', '甜辣酱或花生酱加少许水调稀，加葱花蒜末提香。'),
          new RecipeStepSeed('包裹上桌', '生菜叶摊开舀一勺馅料，卷成筒状蘸酱即可大口享用。')
        ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约300g', ''),
        new DetailAttrSeed('产地', '上海浦东', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】奶油型生菜，叶球松散叶片薄嫩，色泽浅绿带黄，质地柔滑清甜，几乎无纤维渣感。',
        '【产地】水培无土栽培，营养液循环控温，叶片洁净少泥沙，活棵采收保留根部水分。',
        '【保鲜】根部包湿纸后装袋冷藏，可放两到三天；叶片遇水易烂，请食用前再清洗。',
        '【食用建议】生拌沙拉、夹三明治、做蚝油生菜或包烤肉皆宜；手撕比刀切更不易氧化发黑。'
      ],
      ['奶油生菜 · 叶片薄嫩', '水培活棵 · 洁净采收', '沙拉清炒 · 柔嫩清甜'],
      ['叶球松散叶片薄嫩，浅绿带黄，质地柔滑几无渣感。',
        '水培基地活棵采收，根部带水直接装袋冷链发出。',
        '手撕拌油醋汁或蒜蓉快炒，柔嫩清甜，入口即化。']
    ),
    new CommodityDetailSeedItem('spinach',
      '叶绿根红 鲜嫩清甜',
      '本地菜田 · 带根采收 · 当日鲜到',
      '菜田带根采收 · 叶绿根红 · 鲜嫩无渣',
      '菠菜补铁热销榜',
      '鲜嫩补铁',
      [
        new DetailSkuSeed('约300g', 0, -1),
        new DetailSkuSeed('约600g', 4, 0),
        new DetailSkuSeed('约1kg 家庭装', 8, 1),
        new DetailSkuSeed('整箱约2.5kg', 17, 2)
      ],
      [
        new DetailTextSeed('本地菜田', '原料产地'),
        new DetailTextSeed('带根采收', '品质保障'),
        new DetailTextSeed('叶绿根红', '推荐理由'),
        new DetailTextSeed('鲜嫩清甜', '口感风味')
      ],
      ['铁', '叶黄素'],
      ['膳食纤维', '维生素C', '维生素K', '叶酸', '钾'],
      [
        new DetailTagSeed('叶绿根红', 154),
        new DetailTagSeed('鲜嫩无渣', 134),
        new DetailTagSeed('很新鲜', 118),
        new DetailTagSeed('焯拌好吃', 95),
        new DetailTagSeed('分量足', 74),
        new DetailTagSeed('会员', 51),
        new DetailTagSeed('回头客', 36),
        new DetailTagSeed('我的', 11)
      ],
      [
        new DetailReviewSeed('补***妈', '根部是漂亮的红色，叶子厚实墨绿，焯水后凉拌芝麻酱很香，约300g给孩子一周吃两次刚好。',
          '2026-09-10', '来自北京', 38, '叶绿根红', [0, 2], 5, true, true),
        new DetailReviewSeed('家***厨', '做菠菜猪肝汤很嫩，焯十秒捞出没有涩味，根部泥少清洗方便，不用摘太多黄叶，省事。',
          '2026-09-07', '来自南京', 26, '鲜嫩无渣', [1]),
        new DetailReviewSeed('面***客', '切碎拌进面条里颜色翠绿，孩子吃不出菜味，也可以焯水后挤团冷冻，随取随用很方便。',
          '2026-09-04', '来自武汉', 18, '很新鲜', [0], 5, true),
        new DetailReviewSeed('买***手', '叶片挺括没有打蔫，分量称过是足的，做上汤菠菜很清甜，价格实惠，包装透气不闷。',
          '2026-08-31', '来自西安', 11, '分量足'),
        new DetailReviewSeed('匿***名', '有两三根叶片略小，其余都新鲜，焯水后颜色好看，涩味不重，拌蒜泥很爽口，满意。',
          '2026-08-27', '来自郑州', 6, '焯拌好吃', [2], 4)
      ],
      [
        new DetailRecipeSeed('凉拌菠菜', '15分钟以内', '新手友好', '煮锅', '小食光', 0, [
          new RecipeStepSeed('处理菠菜', '菠菜去黄叶和老根，清水冲洗根部多遍洗去泥沙。'),
          new RecipeStepSeed('焯水去涩', '沸水加少许盐和油，下菠菜焯十秒捞出过凉冰水锁绿。'),
          new RecipeStepSeed('挤干切段', '挤去菠菜多余水分，切三四厘米段码在盘中备用。'),
          new RecipeStepSeed('调汁拌匀', '蒜末生抽香醋芝麻酱白糖调成汁，淋入拌匀撒花生碎即可。')
        ]),
        new DetailRecipeSeed('菠菜猪肝汤', '30分钟以内', '进阶挑战', '汤锅', '慢炖记', 1, [
          new RecipeStepSeed('处理猪肝', '猪肝切薄片，用清水泡十五分钟去血水，沥干待用。'),
          new RecipeStepSeed('焯水菠菜', '菠菜去根洗净切段，沸水焯十秒过凉备用去草酸。'),
          new RecipeStepSeed('煮汤滚肝', '姜片加水烧开，猪肝片逐片下锅滚煮至变色。'),
          new RecipeStepSeed('加菠菜调味', '加菠菜煮一分钟，加盐胡椒枸杞调味即可关火。')
        ]),
        new DetailRecipeSeed('上汤菠菜', '15分钟以内', '新手友好', '炒锅', '家常味', 2, [
          new RecipeStepSeed('处理菠菜', '菠菜去根洗净整棵，用沸水加少许油盐焯烫捞出摆盘。'),
          new RecipeStepSeed('爆香配料', '咸蛋或皮蛋切丁，蒜末姜丝下锅炒出香味。'),
          new RecipeStepSeed('煮上鲜汤', '加热水烧开，放入配料煮一分钟让汤变浓白。'),
          new RecipeStepSeed('浇淋菠菜', '将煮好的上汤连同配料一起浇在菠菜上即可享用。')
        ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约300g', ''),
        new DetailAttrSeed('产地', '河北保定', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】鲜嫩菠菜，叶片厚实墨绿，根部呈胭脂红色，茎秆短嫩，焯水后清甜无明显涩味。',
        '【产地】本地菜田露地种植，昼夜温差大使叶片糖分与铁积累更足，带根采收保留鲜嫩度。',
        '【保鲜】根部包湿纸装袋冷藏可放两到三天，焯水后挤干分装冷冻能保存更长时间。',
        '【食用建议】凉拌、做汤、炒食或切碎拌面皆宜；沸水焯十秒可去除大部分草酸，口感更清爽。'
      ],
      ['墨绿菠菜 · 根红叶厚', '菜田带根 · 当日采收', '焯拌煮汤 · 鲜嫩清甜'],
      ['叶片厚实墨绿，根部呈胭脂红，茎秆短嫩无黄叶。',
        '菜田露地种植，带根采收后去黄叶当日预冷发出。',
        '沸水焯十秒捞出过凉，拌芝麻酱或煮汤都清甜。']
    ),
    new CommodityDetailSeedItem('enoki',
      '菌柄脆嫩 火锅绝配',
      '无菌菇房 · 整簇鲜采 · 冷链直发',
      '无菌菇房培育 · 整簇鲜采 · 冷链锁脆',
      '金针菇火锅热销榜',
      '火锅绝配',
      [
        new DetailSkuSeed('200g', 0, -1),
        new DetailSkuSeed('400g 两袋', 4, 0),
        new DetailSkuSeed('800g 家庭装', 9, 1),
        new DetailSkuSeed('整箱约2kg', 19, 2)
      ],
      [
        new DetailTextSeed('无菌菇房', '原料产地'),
        new DetailTextSeed('整簇鲜采', '品质保障'),
        new DetailTextSeed('菌柄脆嫩', '口感风味'),
        new DetailTextSeed('火锅绝配', '推荐理由')
      ],
      ['真菌多糖', '赖氨酸'],
      ['膳食纤维', '钾', '维生素B1', '维生素D', '锌'],
      [
        new DetailTagSeed('菌柄脆嫩', 167),
        new DetailTagSeed('新鲜完整', 145),
        new DetailTagSeed('火锅绝配', 128),
        new DetailTagSeed('分量足', 104),
        new DetailTagSeed('干净无杂', 81),
        new DetailTagSeed('会员', 58),
        new DetailTagSeed('回头客', 43),
        new DetailTagSeed('我的', 12)
      ],
      [
        new DetailReviewSeed('火***党', '一簇簇很完整没有断碎，涮火锅三十秒就熟，菌柄脆爽挂汁，约200g一袋刚好一顿，根部切掉省事。',
          '2026-09-09', '来自重庆', 40, '菌柄脆嫩', [0, 1], 5, true, true),
        new DetailReviewSeed('烤***手', '用培根卷起来烤，菌菇汁水渗进肉里特别香，袋子干净没有异味，做便当也合适，孩子爱吃。',
          '2026-09-06', '来自长沙', 29, '新鲜完整', [2], 5, true),
        new DetailReviewSeed('汤***控', '煮汤或做酸汤都很提鲜，菌盖小而嫩，煮久了也不烂，冷藏放三天依然挺括，很推荐。', '2026-09-03',
          '来自成都', 20, '火锅绝配', [0]),
        new DetailReviewSeed('买***手', '包装完整冰袋还凉，菇体洁白没有发黄，做凉拌金针菇脆爽，分量称过足，会继续买。', '2026-08-30',
          '来自武汉', 13, '分量足'),
        new DetailReviewSeed('匿***客', '有少量菌柄偏细，整体新鲜干净，煮汤鲜味足，涮火锅也不散，价格比超市便宜，满意。',
          '2026-08-26', '来自西安', 7, '干净无杂', [1], 4)
      ],
      [
        new DetailRecipeSeed('酸汤金针菇', '30分钟以内', '进阶挑战', '汤锅', '慢炖记', 0, [
          new RecipeStepSeed('处理金针菇', '金针菇切去老根分开小簇，清水冲洗干净沥干。'),
          new RecipeStepSeed('炒香配料', '蒜末泡椒姜片下锅炒香出红油，倒入野山椒水。'),
          new RecipeStepSeed('煮汤入菇', '加水烧开放入金针菇，加少许白醋盐保持菇脆煮五分钟。'),
          new RecipeStepSeed('调味出锅', '加黄瓜丝红辣椒圈点缀，淋香油关火即可上桌。')
        ]),
        new DetailRecipeSeed('培根金针菇卷', '30分钟以内', '进阶挑战', '烤箱', '小食光', 1, [
          new RecipeStepSeed('准备食材', '金针菇切去老根分小簇，培根片从中间切为两条。'),
          new RecipeStepSeed('卷金针菇', '每条培根卷起一簇金针菇，用牙签从中间固定住。'),
          new RecipeStepSeed('刷酱入炉', '表面刷蜂蜜或烤肉酱，烤箱两百度预热烤十五分钟。'),
          new RecipeStepSeed('出炉撒料', '表面焦黄金针菇脆嫩，撒黑芝麻和葱花即可享用。')
        ]),
        new DetailRecipeSeed('凉拌金针菇', '15分钟以内', '新手友好', '煮锅', '家常味', 2, [
          new RecipeStepSeed('处理金针菇', '金针菇切去老根分开小簇，清水冲洗干净。'),
          new RecipeStepSeed('沸水煮熟', '沸水煮金针菇三分钟彻底熟透，捞出过凉沥干水分。'),
          new RecipeStepSeed('调拌料汁', '蒜末小米辣末加生抽香醋白糖少许盐调成料汁。'),
          new RecipeStepSeed('拌匀装盘', '料汁淋入金针菇翻匀，撒香菜末淋少许辣椒油即可。')
        ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '200g', ''),
        new DetailAttrSeed('产地', '福建漳州', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】白色金针菇，菌盖小而圆，菌柄细长洁白且脆嫩，质地紧实有嚼劲，鲜味清甜不腻。',
        '【产地】无菌菇房恒温培育，培养基洁净可控，出菇整齐一致，采收时整簇切下不碎不散。',
        '【保鲜】全程冷链配送，收到请原袋冷藏，勿水洗后久放；菇体发黄发黏或有酸味请勿食用。',
        '【食用建议】涮火锅、烤培根卷、煮汤或凉拌皆宜；必须彻底加热煮熟，根部硬结切除后再烹调。'
      ],
      ['洁白金针菇 · 菌柄脆嫩', '无菌菇房 · 整簇鲜采', '火锅凉拌 · 鲜脆百搭'],
      ['菌盖小而圆，菌柄细长洁白，一簇簇完整挺括不散。',
        '无菌菇房恒温培育，出菇整齐后整簇切下装箱发出。',
        '火锅涮三十秒即熟，菌柄脆爽挂汁，鲜味十足。']
    ),
    new CommodityDetailSeedItem('lotus_root',
      '洪湖粉藕 拉丝清甜',
      '洪湖湖区 · 带泥现挖 · 冷链直发',
      '洪湖深水塘 · 九孔粉藕 · 带泥现挖',
      '洪湖莲藕煲汤榜',
      '粉糯煲汤',
      [
        new DetailSkuSeed('约600g', 0, -1),
        new DetailSkuSeed('约1.2kg', 5, 0),
        new DetailSkuSeed('约2.5kg 家庭装', 12, 1),
        new DetailSkuSeed('整箱约5kg', 25, 2)
      ],
      [
        new DetailTextSeed('洪湖湖区', '原料产地'),
        new DetailTextSeed('九孔粉藕', '推荐理由'),
        new DetailTextSeed('粉糯拉丝', '口感风味'),
        new DetailTextSeed('带泥现挖', '品质保障')
      ],
      ['黏液蛋白', '鞣质'],
      ['膳食纤维', '维生素C', '钾', '维生素B6', '碳水化合物'],
      [
        new DetailTagSeed('粉糯拉丝', 162),
        new DetailTagSeed('藕香清甜', 140),
        new DetailTagSeed('很新鲜', 122),
        new DetailTagSeed('煲汤好喝', 98),
        new DetailTagSeed('节段完整', 76),
        new DetailTagSeed('会员', 52),
        new DetailTagSeed('回头客', 38),
        new DetailTagSeed('我的', 10)
      ],
      [
        new DetailReviewSeed('藕***汤', '切开能看到细丝，炖排骨一小时就粉糯了，藕香清甜汤也变浓白，约600g两节半，带泥送来很新鲜。',
          '2026-09-10', '来自武汉', 39, '粉糯拉丝', [0, 2], 5, true, true),
        new DetailReviewSeed('家***常', '洪湖藕确实粉，做桂花糯米藕蒸出来软糯不硬，孔大好看，切片摆盘颜值高，已经回购好几次。',
          '2026-09-07', '来自荆州', 28, '藕香清甜', [1]),
        new DetailReviewSeed('炒***锅', '切薄片清炒很脆，焯水后凉拌加点醋更爽口，和粉藕炖汤是两种口感，泥少好洗，很推荐。',
          '2026-09-04', '来自长沙', 19, '很新鲜', [0], 5, true),
        new DetailReviewSeed('买***手', '节段完整没有断口，表皮光滑无黑斑，做莲藕排骨汤很鲜，泡沫箱包装没有磕伤，满意。',
          '2026-08-31', '来自深圳', 12, '节段完整'),
        new DetailReviewSeed('匿***名', '有一节偏细，其余都不错，炖汤粉糯藕香足，生吃略微涩口建议熟食，整体还是很满意的。',
          '2026-08-27', '来自南京', 6, '煲汤好喝', [1], 4)
      ],
      [
        new DetailRecipeSeed('莲藕排骨汤', '1小时以内', '进阶挑战', '汤锅', '慢炖记', 0, [
          new RecipeStepSeed('处理主料', '排骨冷水下锅焯水去血沫，莲藕切滚刀块泡清水防氧化。'),
          new RecipeStepSeed('冷水下锅', '排骨莲藕姜片枸杞入锅加足量冷水，大火烧开。'),
          new RecipeStepSeed('小火慢炖', '转小火慢炖一小时至莲藕用筷子能轻松戳透。'),
          new RecipeStepSeed('调味出锅', '加少许盐调味，撒葱花或胡椒粉即可关火上桌。')
        ]),
        new DetailRecipeSeed('桂花糯米藕', '1小时以内', '进阶挑战', '蒸锅', '小食光', 1, [
          new RecipeStepSeed('准备原料', '糯米提前泡三小时沥干，选粗壮孔洞大的莲藕两节。'),
          new RecipeStepSeed('灌入糯米', '莲藕一端切开作盖，将糯米塞入孔中压实，盖上盖用牙签固定。'),
          new RecipeStepSeed('蒸制软糯', '冰糖红糖加水放莲藕，小火煮四十分钟或蒸五十分钟。'),
          new RecipeStepSeed('切片淋汁', '取出放凉切厚片，淋糖桂花或熬浓的糖汁即可享用。')
        ]),
        new DetailRecipeSeed('清炒藕片', '15分钟以内', '新手友好', '炒锅', '家常味', 2, [
          new RecipeStepSeed('处理藕片', '莲藕去皮切薄片，立即泡清水换两三遍水去淀粉。'),
          new RecipeStepSeed('焯水捞出', '沸水下藕片焯十秒，迅速捞出过凉水保持脆爽。'),
          new RecipeStepSeed('热锅翻炒', '热锅冷油下藕片大火快炒，加蒜末少许盐醋翻炒。'),
          new RecipeStepSeed('出锅装盘', '加少许水淀粉勾薄芡，淋香油即可清脆爽口装盘。')
        ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约600g', ''),
        new DetailAttrSeed('产地', '湖北洪湖', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】洪湖九孔粉藕，节段粗壮表皮浅黄，孔洞均匀，切开可见细丝，炖煮后粉糯清甜。',
        '【产地】湖北洪湖深水湖塘种植，淤泥肥沃水质清澈，生长期长，淀粉积累足故口感粉糯。',
        '【保鲜】带泥采收后不水洗直接装箱，阴凉处可放数日；切开的藕段请覆膜冷藏并泡水防氧化。',
        '【食用建议】煲汤、做糯米藕、清炒或凉拌皆宜；炖汤冷水下锅小火慢煨一小时，藕更粉汤更浓。'
      ],
      ['洪湖粉藕 · 拉丝清甜', '深水湖塘 · 带泥现挖', '排骨煲汤 · 粉糯浓香'],
      ['节段粗壮表皮浅黄，切开孔洞均匀，可见细丝相连。',
        '洪湖深水塘淤泥肥沃，人工带泥挖出后直接装箱发出。',
        '与排骨冷水下锅慢煨一小时，藕粉糯汤色浓白。']
    ),
    new CommodityDetailSeedItem('bamboo_shoot',
      '鲜嫩脆爽 笋香清甜',
      '临安竹林 · 雨后现挖 · 冷链到家',
      '浙江临安天目山 · 春笋现挖直发',
      '入选春笋实时热销榜',
      '鲜嫩脆爽',
      [
        new DetailSkuSeed('约500g', 0, -1),
        new DetailSkuSeed('约1kg 家庭装', 11, 0),
        new DetailSkuSeed('约2kg 精选装', 23, 1),
        new DetailSkuSeed('整箱约3kg', 36, 2)
      ],
      [
        new DetailTextSeed('临安产区', '原料产地'),
        new DetailTextSeed('雨后现挖', '推荐理由'),
        new DetailTextSeed('鲜嫩脆爽', '口感风味'),
        new DetailTextSeed('剥壳净笋', '品质保障')
      ],
      ['膳食纤维', '植物蛋白'],
      ['膳食纤维', '钾', '维生素B1', '维生素B2', '烟酸'],
      [
        new DetailTagSeed('鲜嫩脆爽', 158),
        new DetailTagSeed('笋香清甜', 137),
        new DetailTagSeed('很新鲜', 119),
        new DetailTagSeed('切片均匀', 96),
        new DetailTagSeed('油焖好吃', 75),
        new DetailTagSeed('会员', 54),
        new DetailTagSeed('回头客', 38),
        new DetailTagSeed('我的', 11)
      ],
      [
        new DetailReviewSeed('笋***迷', '笋壳还带着泥，剥开笋肉白嫩，切滚刀块油焖半小时，脆嫩带甜一点不涩，约500g炒一盘刚好。',
          '2026-09-10', '来自杭州', 34, '鲜嫩脆爽', [0], 5, true, true),
        new DetailReviewSeed('家***常', '和咸肉一起炖汤，汤色清亮，笋吸了肉香还是脆的，根部稍微老一点要削掉，整体很鲜。',
          '2026-09-07', '来自绍兴', 25, '笋香清甜', [0], 5, true),
        new DetailReviewSeed('爱***厨', '笋质很嫩，切丝清炒加一点雪菜，脆爽下饭，几乎没有老根，处理起来也干净，回购。',
          '2026-09-04', '来自宁波', 17, '切片均匀', [0], 5, false, true),
        new DetailReviewSeed('买***手', '分量称过是足的，四根个头都很匀，笋尖完整没有烂，价格比菜场实惠，就是壳占了不少重量。',
          '2026-08-31', '来自上海', 11, '很新鲜'),
        new DetailReviewSeed('匿***客', '有一根稍微细一点，其余都很嫩，焯水后几乎没有涩味，做油焖笋很香，整体满意。',
          '2026-08-27', '来自苏州', 6, '油焖好吃', [], 4)
      ],
      [
        new DetailRecipeSeed('油焖春笋', '30分钟以内', '进阶挑战', '炒锅', '家常味', 0, [
          new RecipeStepSeed('剥壳切笋', '春笋带壳剥去硬皮，切滚刀块，根部老段削掉不用。'),
          new RecipeStepSeed('焯水去涩', '沸水加少许盐下笋块煮三分钟去涩味，捞出沥干备用。'),
          new RecipeStepSeed('焖煮入味', '热锅放油下笋块略煎香，加生抽老抽糖八角热水小火焖二十分钟。'),
          new RecipeStepSeed('收汁出锅', '大火收汁撒葱花淋香油，色泽红亮脆嫩带甜即可装盘。')
        ]),
        new DetailRecipeSeed('春笋咸肉汤', '1小时以内', '进阶挑战', '汤锅', '慢炖记', 0, [
          new RecipeStepSeed('准备食材', '咸肉切厚片泡淡半小时去咸，春笋剥壳切滚刀块。'),
          new RecipeStepSeed('焯水去涩', '春笋块沸水焯两分钟去涩味，咸肉冷水下锅焯水去浮沫。'),
          new RecipeStepSeed('同炖煮汤', '咸肉春笋葱姜入锅加足量冷水，小火慢炖四十分钟让咸味融合。'),
          new RecipeStepSeed('调味出锅', '尝味后加盐或糖调整，撒枸杞或葱花即可上桌。')
        ]),
        new DetailRecipeSeed('雪菜炒笋丝', '15分钟以内', '新手友好', '炒锅', '小食光', 0, [
          new RecipeStepSeed('切笋丝', '春笋剥壳削去老根，先切薄片再切细丝，沸水焯一分钟。'),
          new RecipeStepSeed('处理雪菜', '雪菜洗净切小段或粗丁，挤出多余水分备用。'),
          new RecipeStepSeed('爆香炒笋', '热锅冷油下笋丝快速翻炒至断生出笋香盛出备用。'),
          new RecipeStepSeed('加雪菜炒', '留底油下雪菜炒香，倒入笋丝加盐糖生抽翻炒均匀即可。')
        ])
      ],
      [
        new DetailAttrSeed('生产日期', '昨日', '(时间以实物为准)'),
        new DetailAttrSeed('净含量', '约500g', ''),
        new DetailAttrSeed('产地', '浙江临安', '具体产地以实际购买商品批次为准')
      ],
      [
        '【品种】临安春笋，笋体修长饱满，笋壳浅黄带绒毛，笋肉洁白细嫩，入口脆爽清甜无渣。',
        '【产地】浙江临安天目山竹林，春雨后破土即采，海拔高气温低，笋肉紧实甜度高。',
        '【保鲜】带壳现挖后不水洗直接装箱，冷藏可存三到五天；剥壳后请尽快烹饪，避免久放发苦。',
        '【食用建议】油焖、炖汤、清炒皆宜，根部老段建议削除；焯水一到两分钟可去涩味，口感更清甜。'
      ],
      ['临安春笋 · 鲜嫩脆爽', '雨后现挖 · 带壳锁鲜', '油焖炖汤 · 清甜无渣'],
      ['笋体修长饱满，笋壳浅黄带绒，剥开笋肉洁白细嫩。',
        '天目山竹林春雨后现挖，带壳装箱锁住水分与甜味。',
        '油焖半小时脆嫩带甜，与咸肉同炖汤色清亮鲜香。']
    )
  ];
}
