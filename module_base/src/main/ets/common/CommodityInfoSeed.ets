import { Commodity } from '../bean/ClassifyBean';

/**
 * @author weioule
 * @date 2026-11-21
 * 商品基本信息 / 日期种子数据。
 * 补充 CommodityDetailSeed 之外的「保存条件、黄金赏味期、饲养周期、原产国」，
 * 以及详情页商品名下方的「生产日期、保质期」两组字段。
 * 生产日期 / 保质期用 5 种场景循环覆盖：
 *   0 生产日期 + 保质期时长；1 生产日期 + 保质期至；2 仅生产日期；3 仅保质期；4 两者都没有。
 * id 与 CommoditySeed 的种子 id 一致（不带 goods_ 前缀）。
 */

/** 单个 SKU 的基本信息与日期种子 */
export class CommodityInfoSeedItem {
  /** 保存条件，如「冷藏 0-4℃」；空串不展示 */
  storage: string = '';
  /** 黄金赏味期，如「9月中旬-11月下旬」；空串不展示 */
  bestPeriod: string = '';
  /** 饲养周期，如「180天」；空串不展示 */
  raisingDays: string = '';
  /** 原产国（进口商品），如「新西兰」；空串不展示，此时展示产地 */
  originCountry: string = '';
  /** 生产日期展示值，如「昨日」「2026.11.12」；空串表示无生产日期 */
  produceDate: string = '';
  /** 保质期时长，如「540天」；与 shelfLifeEnd 二选一 */
  shelfLife: string = '';
  /** 保质期到期日，如「2026.11.20」；优先于 shelfLife */
  shelfLifeEnd: string = '';

  constructor(storage: string, bestPeriod: string, raisingDays: string, originCountry: string,
    produceDate: string, shelfLife: string, shelfLifeEnd: string) {
    this.storage = storage;
    this.bestPeriod = bestPeriod;
    this.raisingDays = raisingDays;
    this.originCountry = originCountry;
    this.produceDate = produceDate;
    this.shelfLife = shelfLife;
    this.shelfLifeEnd = shelfLifeEnd;
  }
}

const INFO_SEEDS: Map<string, CommodityInfoSeedItem> = new Map();

function put(ids: string[], item: CommodityInfoSeedItem): void {
  for (let i = 0; i < ids.length; i++) {
    INFO_SEEDS.set(ids[i], item);
  }
}

// ===== 蔬菜（冷藏 0-4℃）=====
put(['tomato'], new CommodityInfoSeedItem('冷藏 0-4℃', '11月-次年2月', '', '', '昨日', '3天', ''));
put(['greens'], new CommodityInfoSeedItem('冷藏 0-4℃', '11月-次年3月', '', '', '昨日', '', '2026.11.19'));
put(['winter_melon'], new CommodityInfoSeedItem('冷藏 0-4℃', '全年', '', '', '2026.11.15', '', ''));
put(['green_pepper'], new CommodityInfoSeedItem('冷藏 0-4℃', '6月-10月', '', '', '', '5天', ''));
put(['broccoli'], new CommodityInfoSeedItem('冷藏 0-4℃', '11月-次年2月', '', '', '', '', ''));
put(['carrot'], new CommodityInfoSeedItem('冷藏 0-4℃', '全年', '', '', '昨日', '7天', ''));
put(['corn'], new CommodityInfoSeedItem('冷藏 0-4℃', '6月-9月', '', '', '昨日', '', '2026.11.20'));
put(['cucumber'], new CommodityInfoSeedItem('冷藏 0-4℃', '5月-9月', '', '', '2026.11.14', '', ''));
put(['green_onion'], new CommodityInfoSeedItem('冷藏 0-4℃', '全年', '', '', '', '3天', ''));
put(['garlic'], new CommodityInfoSeedItem('常温阴凉', '全年', '', '', '', '', ''));
put(['potato'], new CommodityInfoSeedItem('常温阴凉', '全年', '', '', '2026.11.10', '30天', ''));
put(['onion'], new CommodityInfoSeedItem('常温阴凉', '全年', '', '', '2026.11.12', '', '2026.11.26'));
put(['lettuce'], new CommodityInfoSeedItem('冷藏 0-4℃', '11月-次年3月', '', '', '昨日', '', ''));
put(['spinach'], new CommodityInfoSeedItem('冷藏 0-4℃', '11月-次年3月', '', '', '', '2天', ''));
put(['enoki'], new CommodityInfoSeedItem('冷藏 0-4℃', '全年', '', '', '', '', ''));
put(['lotus_root'], new CommodityInfoSeedItem('冷藏 0-4℃', '9月-次年2月', '', '', '2026.11.13', '15天', ''));
put(['bamboo_shoot'], new CommodityInfoSeedItem('冷藏 0-4℃', '3月-5月', '', '', '昨日', '5天', ''));

// ===== 肉禽蛋 =====
put(['egg'], new CommodityInfoSeedItem('冷藏 0-4℃', '', '', '', '2026.11.12', '30天', ''));
put(['pork'], new CommodityInfoSeedItem('冷藏 0-4℃', '', '180天', '', '昨日', '', '2026.11.19'));
put(['chicken'], new CommodityInfoSeedItem('冷藏 0-4℃', '', '120天', '', '昨日', '', ''));
put(['pork_belly'], new CommodityInfoSeedItem('冷藏 0-4℃', '', '180天', '', '', '180天', ''));
put(['ribs'], new CommodityInfoSeedItem('冷藏 0-4℃', '', '180天', '', '', '', ''));
put(['beef_brisket'], new CommodityInfoSeedItem('冷冻 -18℃', '', '720天', '', '2026.09.20', '365天', ''));
put(['chicken_wing'], new CommodityInfoSeedItem('冷藏 0-4℃', '', '45天', '', '2026.11.08', '', '2027.05.08'));

// ===== 水产 =====
put(['shrimp_skin'], new CommodityInfoSeedItem('常温阴凉', '10月-次年3月', '', '', '2026.10.01', '540天', ''));
put(['shrimp'], new CommodityInfoSeedItem('鲜活', '10月-次年3月', '', '', '昨日', '', '2026.11.20'));
put(['bass'], new CommodityInfoSeedItem('鲜活', '10月-次年3月', '', '', '昨日', '', ''));
put(['basa_fillet'], new CommodityInfoSeedItem('冷冻 -18℃', '', '', '', '', '365天', ''));
put(['clam'], new CommodityInfoSeedItem('鲜活', '11月-次年4月', '', '', '', '', ''));
put(['seaweed'], new CommodityInfoSeedItem('常温阴凉', '全年', '', '', '2026.11.05', '30天', ''));
put(['mantis_shrimp'], new CommodityInfoSeedItem('鲜活', '10月-次年3月', '', '', '昨日', '', '2026.11.19'));

// ===== 豆制品 =====
put(['tofu'], new CommodityInfoSeedItem('冷藏 0-4℃', '全年', '', '', '昨日', '7天', ''));
put(['north_tofu'], new CommodityInfoSeedItem('冷藏 0-4℃', '全年', '', '', '2026.11.13', '', '2026.11.20'));
put(['dried_tofu'], new CommodityInfoSeedItem('冷藏 0-4℃', '全年', '', '', '2026.11.10', '', ''));
put(['yuba'], new CommodityInfoSeedItem('常温阴凉', '全年', '', '', '', '180天', ''));
put(['tofu_sheet'], new CommodityInfoSeedItem('冷藏 0-4℃', '全年', '', '', '', '', ''));

// ===== 乳品烘焙 =====
put(['milk'], new CommodityInfoSeedItem('冷藏 2-6℃', '', '', '', '2026.11.14', '21天', ''));
put(['toast'], new CommodityInfoSeedItem('常温阴凉', '', '', '', '昨日', '', '2026.11.25'));
put(['yogurt'], new CommodityInfoSeedItem('冷藏 2-6℃', '', '', '', '2026.11.15', '', ''));
put(['butter'], new CommodityInfoSeedItem('冷藏 2-6℃', '', '', '新西兰', '', '365天', ''));
put(['cheese'], new CommodityInfoSeedItem('冷藏 2-6℃', '', '', '新西兰', '', '', ''));
put(['oats'], new CommodityInfoSeedItem('常温阴凉', '', '', '澳大利亚', '2026.08.20', '540天', ''));

// ===== 水果 =====
put(['apple'], new CommodityInfoSeedItem('冷藏 4-8℃', '9月-次年2月', '', '', '2026.11.10', '60天', ''));
put(['banana'], new CommodityInfoSeedItem('常温阴凉', '全年', '', '', '2026.11.14', '', '2026.11.24'));
put(['orange'], new CommodityInfoSeedItem('冷藏 4-8℃', '11月-次年2月', '', '', '2026.11.12', '', ''));
put(['blueberry'], new CommodityInfoSeedItem('冷藏 4-8℃', '5月-8月', '', '', '', '15天', ''));
put(['cherry_tomato'], new CommodityInfoSeedItem('冷藏 4-8℃', '全年', '', '', '', '', ''));
put(['grape'], new CommodityInfoSeedItem('冷藏 4-8℃', '8月-10月', '', '', '2026.11.09', '30天', ''));
put(['pear'], new CommodityInfoSeedItem('冷藏 4-8℃', '9月-次年1月', '', '', '2026.11.11', '', '2026.12.05'));
put(['watermelon'], new CommodityInfoSeedItem('冷藏 4-8℃', '5月-9月', '', '', '2026.11.15', '', ''));
put(['strawberry'], new CommodityInfoSeedItem('冷藏 4-8℃', '12月-次年4月', '', '', '昨日', '3天', ''));
put(['sugar_orange'], new CommodityInfoSeedItem('常温阴凉', '11月-次年2月', '', '', '昨日', '', '2026.11.28'));

// ===== 主食速食 =====
put(['noodles'], new CommodityInfoSeedItem('常温阴凉', '', '', '', '2026.10.20', '365天', ''));
put(['rice'], new CommodityInfoSeedItem('常温阴凉', '', '', '', '2026.10.15', '', '2027.10.15'));
put(['flour'], new CommodityInfoSeedItem('常温阴凉', '', '', '', '2026.10.01', '', ''));
put(['dumpling'], new CommodityInfoSeedItem('冷冻 -18℃', '', '', '', '', '180天', ''));
put(['steamed_bun'], new CommodityInfoSeedItem('冷藏 0-4℃', '', '', '', '', '', ''));

// ===== 调味干货 =====
put(['salt'], new CommodityInfoSeedItem('常温阴凉', '', '', '', '2026.09.01', '730天', ''));
put(['soy_sauce'], new CommodityInfoSeedItem('常温阴凉', '', '', '', '2026.06.10', '', '2027.12.10'));
put(['oyster_sauce'], new CommodityInfoSeedItem('常温阴凉', '', '', '', '2026.07.15', '', ''));
put(['cooking_wine'], new CommodityInfoSeedItem('常温阴凉', '', '', '', '', '730天', ''));
put(['cooking_oil'], new CommodityInfoSeedItem('常温阴凉', '', '', '', '', '', ''));
put(['pepper_powder'], new CommodityInfoSeedItem('常温阴凉', '', '', '', '2026.05.20', '540天', ''));
put(['starch'], new CommodityInfoSeedItem('常温阴凉', '', '', '', '2026.08.08', '', '2027.08.08'));

/** 按商品 id（不带 goods_ 前缀）取基本信息种子，不存在时返回 undefined */
export function getInfoSeed(id: string): CommodityInfoSeedItem | undefined {
  return INFO_SEEDS.get(id);
}

/**
 * 列表卡片温层角标：参考图只展示「冷冻」，所以只给真正需要冷冻的商品加角标；
 * 冷藏（含青菜、冷鲜肉、豆制品、乳品等）与鲜活商品一律不展示，避免出现无意义的「冷藏」标签。
 * 各模块列表卡片共用此判断，保持温层角标规则一致。
 */
export function getStorageShortTag(commodity: Commodity): string {
  if (commodity.commodityName.indexOf('冷冻') >= 0) {
    return '冷冻';
  }
  let id = commodity.commodityId.startsWith('goods_') ? commodity.commodityId.substring(6) : commodity.commodityId;
  let info = getInfoSeed(id);
  if (info != undefined && info.storage.indexOf('冷冻') >= 0) {
    return '冷冻';
  }
  return '';
}
