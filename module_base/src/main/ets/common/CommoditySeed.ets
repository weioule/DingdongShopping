/**
 * 生鲜商品种子数据。
 * 固定 id、固定价格，随应用发布，不随机生成，保证重启后商品、购物车和历史记录一致。
 * 需要上新或改价时直接修改本文件，并保持 id 不变。
 */
export class CommoditySeedItem {
  id: string;
  name: string;
  subName: string;
  price: number;
  oldPrice: number;
  spec: string;
  unit: string;
  image: string;
  minBuyQuantity: number;
  hasStock: boolean;
  discountTag: string;
  /** 是否为需要宰杀处理的活鲜商品 */
  isLiveFresh: boolean;
  /** 活鲜处理方式选项，如 ['宰杀处理', '不处理'] */
  processingOptions: string[];
  /** 多规格商品的规格选项名，如 ['4个', '8个 家庭装']；空数组表示无多规格 */
  skuOptions: string[];
  /** 每个规格相对于基础 price 的增量（长度与 skuOptions 对齐），[0, 6, 13] 表示 8个 比 4个 贵 6 元 */
  skuDeltas: number[];
  /** 是否为限时抢购/爆款（底部按钮显示"去抢购"，红色风格） */
  isLimitedDeal: boolean;
  /** 剩余库存件数（抢购场景用，购物车满了就没了），0 表示不限 */
  remainingStock: number;

  constructor(id: string, name: string, subName: string, price: number, oldPrice: number, spec: string,
    unit: string, image: string, minBuyQuantity: number = 0, hasStock: boolean = true,
    discountTag: string = '', isLiveFresh: boolean = false, processingOptions: string[] = [],
    skuOptions: string[] = [], skuDeltas: number[] = [], isLimitedDeal: boolean = false,
    remainingStock: number = 0) {
    this.id = id;
    this.name = name;
    this.subName = subName;
    this.price = price;
    this.oldPrice = oldPrice;
    this.spec = spec;
    this.unit = unit;
    this.image = image;
    this.minBuyQuantity = minBuyQuantity;
    this.hasStock = hasStock;
    this.discountTag = discountTag;
    this.isLiveFresh = isLiveFresh;
    this.processingOptions = processingOptions;
    this.skuOptions = skuOptions;
    this.skuDeltas = skuDeltas;
    this.isLimitedDeal = isLimitedDeal;
    this.remainingStock = remainingStock;
  }
}

/** 64 个生鲜及厨房常备商品，按蔬菜、肉禽蛋、水产、豆制品、乳品、水果、主食、调味排列 */
export function getCommoditySeeds(): CommoditySeedItem[] {
  return [
    // 蔬菜
    new CommoditySeedItem('tomato', '高山番茄', '自然成熟，酸甜多汁', 5.9, 7.9, '约500g', '份', 'vegetable'),
    new CommoditySeedItem('greens', '上海青', '鲜嫩爽口，清炒好搭档', 4.9, 4.9, '约300g', '份', 'vegetable'),
    new CommoditySeedItem('winter_melon', '本地冬瓜', '清淡爽口，适合煲汤', 6.9, 8.9, '约750g', '份', 'vegetable'),
    new CommoditySeedItem('green_pepper', '薄皮青椒', '清香脆嫩，肉丝好搭档', 4.9, 4.9, '约300g', '份', 'vegetable'),
    new CommoditySeedItem('broccoli', '新鲜西兰花', '脆嫩清甜，白灼清炒皆宜', 8.9, 10.9, '约400g', '份', 'vegetable'),
    new CommoditySeedItem('carrot', '高原胡萝卜', '清甜脆嫩，煲汤好搭档', 3.9, 3.9, '约500g', '份', 'vegetable'),
    new CommoditySeedItem('corn', '甜玉米', '颗粒饱满，清甜多汁', 6.9, 8.9, '2根', '份', 'vegetable'),
    new CommoditySeedItem('cucumber', '水果黄瓜', '清脆爽口，即食方便', 4.9, 4.9, '约400g', '份', 'vegetable'),
    new CommoditySeedItem('green_onion', '新鲜小葱', '提香增味，厨房常备', 2.9, 3.9, '约100g', '份', 'vegetable'),
    new CommoditySeedItem('garlic', '新鲜大蒜', '蒜香浓郁，炒菜必备', 3.9, 3.9, '约200g', '份', 'vegetable'),
    new CommoditySeedItem('potato', '黄心土豆', '粉糯细腻，炖炒皆宜', 3.5, 4.9, '约500g', '份', 'vegetable'),
    new CommoditySeedItem('onion', '紫皮洋葱', '辛香微甜，爆炒提味', 3.9, 5.2, '约500g', '份', 'vegetable'),
    new CommoditySeedItem('lettuce', '奶油生菜', '叶片柔嫩，沙拉清炒皆宜', 5.5, 7.2, '约300g', '份', 'vegetable'),
    new CommoditySeedItem('spinach', '鲜嫩菠菜', '叶绿根红，补铁好选择', 5.9, 7.5, '约300g', '份', 'vegetable'),
    new CommoditySeedItem('enoki', '金针菇', '菌柄脆嫩，火锅汤菜皆宜', 4.5, 5.9, '200g', '袋', 'vegetable'),
    new CommoditySeedItem('lotus_root', '洪湖莲藕', '粉糯清甜，煲汤首选', 8.9, 11.9, '约600g', '份', 'vegetable', 0, true,
      '限时特价', false, [], [], [], true, 25),
    new CommoditySeedItem('bamboo_shoot', '临安春笋', '笋香清甜，鲜嫩脆爽', 12.9, 16.9, '约500g', '份', 'vegetable', 0, true,
      '限时特价'),

    // 肉禽蛋
    new CommoditySeedItem('egg', '鲜谷物鸡蛋', '谷物喂养，蛋黄饱满', 11.9, 14.9, '10枚', '盒', 'meat', 2, true, '', false, [], ['10枚', '20枚 家庭装', '30枚 精选装'], [0, 9, 17]),
    new CommoditySeedItem('pork', '黑猪瘦肉丝', '切丝免处理，快手小炒', 18.9, 18.9, '300g', '盒', 'meat'),
    new CommoditySeedItem('chicken', '冷鲜鸡腿肉丁', '去骨切丁，嫩滑易入味', 15.9, 19.9, '400g', '盒', 'meat'),
    new CommoditySeedItem('pork_belly', '土猪五花肉', '肥瘦相间，红烧回锅皆宜', 26.9, 26.9, '400g', '盒', 'meat'),
    new CommoditySeedItem('ribs', '冷鲜肋排段', '肉质紧实，炖汤红烧皆宜', 39.9, 46.9, '500g', '盒', 'meat', 0, true,
      '第二件半价', false, [], ['500g', '1kg 家庭装', '1.5kg 精选装'], [0, 36, 52], true, 30),
    new CommoditySeedItem('beef_brisket', '原切牛腩块', '筋肉相间，慢炖更香', 45.9, 45.9, '500g', '盒', 'meat'),
    new CommoditySeedItem('chicken_wing', '冷鲜鸡翅中', '皮薄肉嫩，烤炸皆宜', 23.9, 28.9, '500g', '盒', 'meat'),

    // 水产
    new CommoditySeedItem('shrimp_skin', '淡干虾皮', '鲜香提味，煲汤常备', 9.9, 9.9, '100g', '袋', 'seafood'),
    new CommoditySeedItem('shrimp', '鲜活基围虾', '虾肉弹嫩，白灼最鲜', 36.9, 42.9, '500g', '份', 'seafood', 0, true,
      '限时特价', true, ['宰杀处理', '不处理（鲜虾烹饪）']),
    new CommoditySeedItem('bass', '鲜活鲈鱼', '肉嫩刺少，清蒸首选', 32.9, 38.9, '约600g', '条', 'seafood', 0, false,
      '', true, ['杀鱼去鳞去内脏', '不处理（自己动手）']),
    new CommoditySeedItem('basa_fillet', '冷冻龙利鱼柳', '无刺无骨，香煎便捷', 24.9, 24.9, '400g', '袋', 'seafood'),
    new CommoditySeedItem('clam', '鲜活花蛤', '吐沙干净，爆炒煮汤皆宜', 12.9, 15.9, '500g', '份', 'seafood', 0, true,
      '', true, ['吐沙处理', '不处理（需自行吐沙）']),
    new CommoditySeedItem('seaweed', '免洗紫菜', '即食免洗，蛋花汤常备', 6.9, 6.9, '50g', '袋', 'seafood'),
    new CommoditySeedItem('mantis_shrimp', '鲜活皮皮虾', '膏满肉肥，鲜甜弹牙', 39.9, 49.9, '500g', '份', 'seafood', 0, true,
      '限时特价', true, ['宰杀处理', '不处理（椒盐原味）']),

    // 豆制品
    new CommoditySeedItem('tofu', '内酯豆腐', '细腻嫩滑，凉拌煮汤皆宜', 3.9, 4.9, '350g', '盒', 'soy'),
    new CommoditySeedItem('north_tofu', '北豆腐', '豆香浓郁，煎炒炖皆宜', 4.5, 4.5, '400g', '盒', 'soy'),
    new CommoditySeedItem('dried_tofu', '五香豆干', '紧实有嚼劲，凉拌小炒皆宜', 6.9, 8.9, '200g', '袋', 'soy'),
    new CommoditySeedItem('yuba', '干腐竹', '豆香醇厚，泡发后炖煮', 9.9, 9.9, '250g', '袋', 'soy'),
    new CommoditySeedItem('tofu_sheet', '薄千张', '柔韧豆香，卷菜炒制皆宜', 5.9, 7.2, '200g', '袋', 'soy'),

    // 乳品烘焙
    new CommoditySeedItem('milk', '鲜牛奶', '低温锁鲜，早餐常备', 9.9, 12.9, '950ml', '盒', 'dairy'),
    new CommoditySeedItem('toast', '鲜奶吐司', '奶香浓郁，松软细腻', 8.9, 8.9, '400g', '袋', 'dairy'),
    new CommoditySeedItem('yogurt', '原味酸奶', '生牛乳发酵，口感顺滑', 7.9, 9.9, '4杯', '组', 'dairy'),
    new CommoditySeedItem('butter', '动物黄油', '奶香纯正，烘焙煎制皆宜', 16.9, 16.9, '200g', '盒', 'dairy'),
    new CommoditySeedItem('cheese', '原制芝士片', '奶香浓郁，早餐三明治', 15.9, 18.9, '10片', '盒', 'dairy'),
    new CommoditySeedItem('oats', '即食燕麦片', '冲泡即食，早餐好搭档', 13.9, 16.9, '500g', '袋', 'dairy'),

    // 水果
    new CommoditySeedItem('apple', '烟台红富士', '脆甜多汁，个头均匀', 15.9, 19.9, '4个', '份', 'fruit', 0, true,
      '', false, [], ['4个', '8个 家庭装', '约1.5kg 精选装', '整箱约3kg'], [0, 6, 13, 27]),
    new CommoditySeedItem('banana', '高山香蕉', '软糯香甜，自然成熟', 9.9, 9.9, '约1kg', '份', 'fruit', 0, true,
      '', false, [], ['约1kg', '约2kg 两把', '约3.5kg 家庭装', '整箱约5kg'], [0, 5, 11, 18]),
    new CommoditySeedItem('orange', '赣南脐橙', '果肉饱满，酸甜适口', 12.9, 15.9, '约1kg', '份', 'fruit', 0, true,
      '', false, [], ['约1kg', '约2kg 家庭装', '约4kg 精选装', '整箱约5kg'], [0, 5, 12, 16]),
    new CommoditySeedItem('blueberry', '云南蓝莓', '果粉完整，酸甜清香', 19.9, 19.9, '125g', '盒', 'fruit', 0, true,
      '', false, [], ['125g', '250g 两盒', '500g 家庭装', '1kg 精选装'], [0, 5, 12, 28]),
    new CommoditySeedItem('cherry_tomato', '千禧圣女果', '皮薄多汁，酸甜可口', 8.9, 10.9, '500g', '盒', 'fruit'),
    new CommoditySeedItem('grape', '阳光玫瑰葡萄', '果粒紧实，清甜带香', 29.9, 29.9, '500g', '盒', 'fruit', 0, true,
      '限时特价', false, [], ['500g', '1kg 两盒', '2kg 精选装'], [0, 28, 55], true, 18),
    new CommoditySeedItem('pear', '砀山酥梨', '汁多脆甜，润燥解腻', 9.9, 12.9, '约1kg', '份', 'fruit'),
    new CommoditySeedItem('watermelon', '麒麟西瓜', '沙瓤多汁，清甜解暑', 19.9, 19.9, '约2kg', '个', 'fruit'),
    new CommoditySeedItem('strawberry', '红颜草莓', '果香浓郁，香甜多汁', 19.9, 26.9, '250g', '盒', 'fruit', 0, true,
      '限时抢购', false, [], ['250g', '500g 家庭装'], [0, 32], true, 12),
    new CommoditySeedItem('sugar_orange', '四会砂糖橘', '皮薄易剥，清甜化渣', 9.9, 12.9, '约1kg', '份', 'fruit'),

    // 主食
    new CommoditySeedItem('noodles', '鲜面条', '爽滑筋道，快手主食', 4.9, 6.9, '400g', '袋', 'staple'),
    new CommoditySeedItem('rice', '东北长粒香米', '米粒修长，饭香浓郁', 29.9, 29.9, '5kg', '袋', 'staple'),
    new CommoditySeedItem('flour', '中筋小麦粉', '麦香纯正，包子馒头皆宜', 12.9, 15.9, '2.5kg', '袋', 'staple'),
    new CommoditySeedItem('dumpling', '三鲜水饺', '皮薄馅足，煮煎皆宜', 16.9, 16.9, '600g', '袋', 'staple', 0, false),
    new CommoditySeedItem('steamed_bun', '手工白馒头', '松软微甜，早餐主食', 5.9, 7.2, '6个', '袋', 'staple'),

    // 调味
    new CommoditySeedItem('salt', '精制食用盐', '日常调味，咸度纯正', 2.5, 2.5, '400g', '袋', 'seasoning'),
    new CommoditySeedItem('soy_sauce', '特级生抽', '鲜香提味，凉拌炒菜皆宜', 9.9, 12.9, '500ml', '瓶', 'seasoning'),
    new CommoditySeedItem('oyster_sauce', '鲜蚝油', '蚝香浓郁，炒菜提鲜', 12.9, 12.9, '510g', '瓶', 'seasoning'),
    new CommoditySeedItem('cooking_wine', '绍兴料酒', '去腥解腻，烹饪常备', 6.9, 8.9, '500ml', '瓶', 'seasoning'),
    new CommoditySeedItem('cooking_oil', '压榨花生油', '花生浓香，中式烹饪', 39.9, 39.9, '1.8L', '桶', 'seasoning'),
    new CommoditySeedItem('pepper_powder', '白胡椒粉', '辛香细腻，汤菜提味', 7.9, 9.9, '50g', '瓶', 'seasoning'),
    new CommoditySeedItem('starch', '玉米淀粉', '勾芡挂糊，细腻顺滑', 4.9, 4.9, '400g', '袋', 'seasoning')
  ];
}

/** 一商品一图，文件名与种子 id 对应；新增商品时在这里补一行映射 */
export function getCommodityPicture(id: string): Resource {
  switch (id) {
    case 'tomato': return $r('app.media.img_goods_tomato');
    case 'greens': return $r('app.media.img_goods_greens');
    case 'winter_melon': return $r('app.media.img_goods_winter_melon');
    case 'green_pepper': return $r('app.media.img_goods_green_pepper');
    case 'broccoli': return $r('app.media.img_goods_broccoli');
    case 'carrot': return $r('app.media.img_goods_carrot');
    case 'corn': return $r('app.media.img_goods_corn');
    case 'cucumber': return $r('app.media.img_goods_cucumber');
    case 'green_onion': return $r('app.media.img_goods_green_onion');
    case 'garlic': return $r('app.media.img_goods_garlic');
    case 'potato': return $r('app.media.img_goods_potato');
    case 'onion': return $r('app.media.img_goods_onion');
    case 'lettuce': return $r('app.media.img_goods_lettuce');
    case 'spinach': return $r('app.media.img_goods_spinach');
    case 'enoki': return $r('app.media.img_goods_enoki');
    case 'lotus_root': return $r('app.media.img_goods_lotus_root');
    case 'egg': return $r('app.media.img_goods_egg');
    case 'pork': return $r('app.media.img_goods_pork');
    case 'chicken': return $r('app.media.img_goods_chicken');
    case 'pork_belly': return $r('app.media.img_goods_pork_belly');
    case 'ribs': return $r('app.media.img_goods_ribs');
    case 'beef_brisket': return $r('app.media.img_goods_beef_brisket');
    case 'chicken_wing': return $r('app.media.img_goods_chicken_wing');
    case 'shrimp_skin': return $r('app.media.img_goods_shrimp_skin');
    case 'shrimp': return $r('app.media.img_goods_shrimp');
    case 'bass': return $r('app.media.img_goods_bass');
    case 'basa_fillet': return $r('app.media.img_goods_basa_fillet');
    case 'clam': return $r('app.media.img_goods_clam');
    case 'seaweed': return $r('app.media.img_goods_seaweed');
    case 'tofu': return $r('app.media.img_goods_tofu');
    case 'north_tofu': return $r('app.media.img_goods_north_tofu');
    case 'dried_tofu': return $r('app.media.img_goods_dried_tofu');
    case 'yuba': return $r('app.media.img_goods_yuba');
    case 'tofu_sheet': return $r('app.media.img_goods_tofu_sheet');
    case 'milk': return $r('app.media.img_goods_milk');
    case 'toast': return $r('app.media.img_goods_toast');
    case 'yogurt': return $r('app.media.img_goods_yogurt');
    case 'butter': return $r('app.media.img_goods_butter');
    case 'cheese': return $r('app.media.img_goods_cheese');
    case 'oats': return $r('app.media.img_goods_oats');
    case 'apple': return $r('app.media.img_goods_apple');
    case 'banana': return $r('app.media.img_goods_banana');
    case 'orange': return $r('app.media.img_goods_orange');
    case 'blueberry': return $r('app.media.img_goods_blueberry');
    case 'cherry_tomato': return $r('app.media.img_goods_cherry_tomato');
    case 'grape': return $r('app.media.img_goods_grape');
    case 'pear': return $r('app.media.img_goods_pear');
    case 'watermelon': return $r('app.media.img_goods_watermelon');
    case 'noodles': return $r('app.media.img_goods_noodles');
    case 'rice': return $r('app.media.img_goods_rice');
    case 'flour': return $r('app.media.img_goods_flour');
    case 'dumpling': return $r('app.media.img_goods_dumpling');
    case 'steamed_bun': return $r('app.media.img_goods_steamed_bun');
    case 'salt': return $r('app.media.img_goods_salt');
    case 'soy_sauce': return $r('app.media.img_goods_soy_sauce');
    case 'oyster_sauce': return $r('app.media.img_goods_oyster_sauce');
    case 'cooking_wine': return $r('app.media.img_goods_cooking_wine');
    case 'cooking_oil': return $r('app.media.img_goods_cooking_oil');
    case 'pepper_powder': return $r('app.media.img_goods_pepper_powder');
    case 'starch': return $r('app.media.img_goods_starch');
    // 首页营销位四张新图同时作为对应 SKU 主图
    case 'bamboo_shoot': return $r('app.media.img_diversion1');
    case 'strawberry': return $r('app.media.img_diversion2');
    case 'sugar_orange': return $r('app.media.img_diversion3');
    case 'mantis_shrimp': return $r('app.media.img_diversion4');
    default: return $r('app.media.img_goods_tomato');
  }
}
