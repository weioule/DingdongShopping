import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { AddressBean } from 'module_base/src/main/ets/bean/AddressBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { getFirstCategorySeeds, getCategoryCommodityIds } from 'module_base/src/main/ets/common/CategorySeed';
import { CommodityIdUtil } from 'module_base/src/main/ets/utils/CommodityIdUtil';

/** 跨模块共享的地址模型（原定义在此，已上移到 module_base，此处 re-export 保持旧导入兼容） */
export { AddressBean } from 'module_base/src/main/ets/bean/AddressBean';

/**
 * @author weioule
 * @date 2025-11-05
 * 失效商品（补货中/已下架）
 */
export class InvalidItem {
  name: string = '';
  price: number = 0;
  /** 补货中 / 已下架 */
  status: string = '';
  pic: Resource = $r('[module_base].media.img_product1');
  /** 点击条目跳转商详用的商品 id（失效商品本身不在售，映射到同类在售商品） */
  commodityId: string = '';
}

/** 凑单页分类 */
export class CouponCategory {
  id: string = '';
  name: string = '';
}

/** 凑单页商品数据：商品 + 所属分类（列表样式复用公共瀑布流商品卡） */
export class CouponItem {
  commodity: Commodity = new Commodity();
  category: string = '';
}

/**
 * @author weioule
 * @date 2026-11-17
 * 可用优惠券（购物车右上角「优惠券」弹框）
 */
export class CouponBean {
  id: string = '';
  /** 券面额 */
  amount: number = 0;
  /** 使用门槛：满 X 元可用 */
  threshold: number = 0;
  /** 券名称 */
  title: string = '';
  /** 有效期文案 */
  expireText: string = '';
  /** 使用限制（收起态展示首行） */
  desc: string = '';
  /** 展开后的补充说明 */
  extraDesc: string = '';
}

/**
 * @author weioule
 * @date 2026-11-17
 * 券包（优惠券弹框顶部「省钱包」）
 */
export class CouponWallet {
  /** 券包卖点 */
  title: string = '';
  /** 副标题：一单回本 | 共5张券 */
  subTitle: string = '';
  /** 售价 */
  price: number = 0;
  /** 内含小券面额 */
  amounts: number[] = [];
}

/**
 * @author weioule
 * @date 2025-11-05
 * 购物车/确认订单页 Mock 数据
 * 注意：commodityId 必须固定，否则加车联动会对不上
 */
export namespace CartMockData {

  /**
   * 购物车页 - 全场换购商品（换购商品8折）
   * 固定取全商品池前 8 个，不排除购物车已有商品：已加购的商品仍在换购区展示，可重复加购
   * 加购动画起点由各卡片 TouchDown 兜底写入，与其他列表重复展示也不会飞错
   */
  export function getExchangeCommodities(): Commodity[] {
    const DISPLAY_COUNT = 8;
    const RATES: number[] = [0.78, 0.82, 0.75, 0.8, 0.79, 0.76, 0.81, 0.77];
    let all = CommodityRepository.getAll();
    let result: Commodity[] = [];
    for (let i = 0; i < all.length && result.length < DISPLAY_COUNT; i++) {
      let source = all[i];
      let rate = RATES[i % RATES.length];
      let item = new Commodity();
      item.commodityId = source.commodityId;
      item.commodityName = source.commodityName;
      item.commoditySubName = source.commoditySubName;
      item.commodityPic = source.commodityPic;
      item.commoditySpec = source.commoditySpec;
      item.commodityUnit = source.commodityUnit;
      item.hasStock = source.hasStock;
      item.minBuyQuantity = source.minBuyQuantity;
      item.salesVolume = source.salesVolume;
      item.price = Math.round(source.price * rate * 100) / 100;
      item.oldPrice = source.price;
      item.discountTag = Math.round((1 - rate) * 100) + '折换购';
      result.push(item);
    }
    return result;
  }

  /** 凑单页「去换购」弹层商品：换购价按原价不同折扣生成，排除购物车已有 */
  export function getExchangeSheetItems(excludeIds: Set<string> = new Set()): Commodity[] {
    let products = CommodityRepository.getAll();
    let rates: number[] = [0.73, 0.83, 0.69, 0.88, 0.75, 0.81, 0.77, 0.86, 0.71, 0.84, 0.72, 0.79];
    let result: Commodity[] = [];
    let k = 0;
    for (let i = 0; i < products.length && result.length < 12; i++) {
      let source = products[i];
      if (excludeIds.has(source.commodityId)) {
        continue;
      }
      let rate = rates[k % rates.length];
      k++;
      let item = new Commodity();
      item.commodityId = source.commodityId;
      item.commodityName = source.commodityName;
      item.commoditySubName = source.commoditySubName;
      item.commodityPic = source.commodityPic;
      item.commoditySpec = source.commoditySpec;
      item.commodityUnit = source.commodityUnit;
      item.hasStock = source.hasStock;
      item.minBuyQuantity = source.minBuyQuantity;
      item.salesVolume = source.salesVolume;
      item.price = Math.round(source.price * rate * 100) / 100;
      item.oldPrice = source.price;
      item.discountTag = '换购';
      result.push(item);
    }
    return result;
  }

  /** 购物车页 - 更多商品推荐（分页，排除购物车已有 + 换购区已展示的，每页 20 个） */
  export function getRecommendCommodities(page: number = 1, excludeIds: Set<string> = new Set()): Commodity[] {
    let all = CommodityRepository.getAll();
    // 换购区固定展示的那批，推荐区也要排除，避免重复
    let exchangeIds = new Set<string>();
    let exchangeList = getExchangeCommodities();
    for (let i = 0; i < exchangeList.length; i++) {
      exchangeIds.add(exchangeList[i].commodityId);
    }
    let pool: Commodity[] = [];
    for (let i = 0; i < all.length; i++) {
      if (!excludeIds.has(all[i].commodityId) && !exchangeIds.has(all[i].commodityId)) {
        pool.push(all[i]);
      }
    }
    let start = (page - 1) * 20;
    return pool.slice(start, start + 20);
  }

  /** 购物车页 - 更多商品推荐总数（排除购物车已有 + 换购区已展示的） */
  export function getRecommendCommoditiesTotal(excludeIds: Set<string> = new Set()): number {
    let all = CommodityRepository.getAll();
    let exchangeIds = new Set<string>();
    let exchangeList = getExchangeCommodities();
    for (let i = 0; i < exchangeList.length; i++) {
      exchangeIds.add(exchangeList[i].commodityId);
    }
    let count = 0;
    for (let i = 0; i < all.length; i++) {
      if (!excludeIds.has(all[i].commodityId) && !exchangeIds.has(all[i].commodityId)) {
        count++;
      }
    }
    return count;
  }

  /** 凑单页分类：所有购物车入口共用同一页面，按入口展示对应商品场景 */
  export function getCouponCategories(source: string): CouponCategory[] {
    let names: string[] = source === 'fruit' ?
      ['全部', '水果鲜花', '粮油调味', '酒水饮料', '休闲零食'] : ['全部', '蔬菜豆制品', '肉禽蛋', '水产海鲜'];
    let ids: string[] = source === 'fruit' ?
      ['all', 'fruit', 'grocery', 'drinks', 'snacks'] : ['all', 'vegetable', 'meat', 'seafood'];
    let list: CouponCategory[] = [];
    for (let i = 0; i < names.length; i++) {
      let category = new CouponCategory();
      category.id = ids[i];
      category.name = names[i];
      list.push(category);
    }
    return list;
  }

  /** 种子 seedId → 真实一级分类 的映射表（遍历一级分类反向查找） */
  function buildSeedCategoryMap(): Map<string, string> {
    let map = new Map<string, string>();
    let firstCats = getFirstCategorySeeds();
    for (let i = 0; i < firstCats.length; i++) {
      let catId = firstCats[i].id;
      let commodityIds = getCategoryCommodityIds(catId);
      for (let j = 0; j < commodityIds.length; j++) {
        map.set(commodityIds[j], catId);
      }
    }
    return map;
  }

  /** 真实种子分类 → 凑单场景分类 的映射 */
  function mapCouponCategory(realCategory: string, source: string): string {
    if (source === 'fruit') {
      if (realCategory === 'fruit') {
        return 'fruit';
      }
      if (realCategory === 'dairy') {
        return 'drinks';
      }
      if (realCategory === 'staple' || realCategory === 'seasoning' || realCategory === 'soy') {
        return 'grocery';
      }
      return 'snacks'; // vegetable/meat/seafood 在水果场景归入休闲零食
    }
    // fresh 场景：蔬菜豆制品 / 肉禽蛋 / 水产海鲜
    if (realCategory === 'vegetable' || realCategory === 'meat' || realCategory === 'seafood') {
      return realCategory;
    }
    // soy/dairy/fruit/staple/seasoning 保留真实分类，在 fresh 场景下仅「全部」可见
    return realCategory;
  }

  /** 凑单页商品：从 CommodityRepository 真实商品池分页取，排除购物车已有，每页 20 个 */
  export function getCouponItems(source: string, page: number = 1, excludeIds: Set<string> = new Set()): CouponItem[] {
    let all = CommodityRepository.getAll();
    let catMap = buildSeedCategoryMap();
    let items: CouponItem[] = [];
    for (let i = 0; i < all.length; i++) {
      let c = all[i];
      if (excludeIds.has(c.commodityId)) {
        continue;
      }
      let seedId = c.commodityId.substring(6); // 去掉 goods_ 前缀
      let realCat = catMap.get(seedId) ?? '';
      let couponCat = mapCouponCategory(realCat, source);
      let item = new CouponItem();
      item.commodity = c;
      item.category = couponCat;
      items.push(item);
    }
    let start = (page - 1) * 20;
    return items.slice(start, start + 20);
  }

  /** 凑单页商品池总数量（排除购物车已有） */
  export function getCouponItemsTotal(excludeIds: Set<string> = new Set()): number {
    let all = CommodityRepository.getAll();
    let count = 0;
    for (let i = 0; i < all.length; i++) {
      if (!excludeIds.has(all[i].commodityId)) {
        count++;
      }
    }
    return count;
  }

  /** 购物车页 - 券包（优惠券弹框顶部「省钱包」） */
  export function getCouponWallet(): CouponWallet {
    let wallet = new CouponWallet();
    wallet.title = '0.1元购40元券包';
    wallet.subTitle = '一单回本 | 共5张券';
    wallet.price = 0.1;
    wallet.amounts = [5, 5, 8, 10, 12];
    return wallet;
  }

  /** 购物车页 - 当前可用优惠券（点击标题栏「优惠券(N)」弹框） */
  export function getCoupons(): CouponBean[] {
    let list: CouponBean[] = [];

    let c1 = new CouponBean();
    c1.id = 'coupon_01';
    c1.amount = 3;
    c1.threshold = 15;
    c1.title = '3元烘焙福利券';
    c1.expireText = '有效期至 2026-11-18 23:59';
    c1.desc = '限指定商品可用（清仓商品不可用）';
    c1.extraDesc = '部分酒类不可用';
    list.push(c1);

    let c2 = new CouponBean();
    c2.id = 'coupon_02';
    c2.amount = 5;
    c2.threshold = 5;
    c2.title = '5元火锅福利券';
    c2.expireText = '有效期至 2026-11-19 23:59';
    c2.desc = '限指定商品可用（清仓除外）';
    list.push(c2);

    let c3 = new CouponBean();
    c3.id = 'coupon_03';
    c3.amount = 2;
    c3.threshold = 2;
    c3.title = '2元蜜瓜立减券（可叠加）';
    c3.expireText = '有效期至 2026-11-19 23:59';
    c3.desc = '限部分水果商品可用（清仓商品除外）';
    list.push(c3);

    return list;
  }

  /** 确认订单页 - 顺手买一件 */
  export function getAlongsideCommodities(): Commodity[] {
    return CommodityRepository.getBySeedIds(['green_onion', 'carrot', 'orange', 'cherry_tomato', 'yogurt', 'tofu',
      'steamed_bun', 'enoki']);
  }

  /** 确认订单页 - 收货地址列表 */
  export function getMockAddresses(): AddressBean[] {
    let list: AddressBean[] = [];

    let a1 = new AddressBean();
    a1.id = 'addr_01';
    a1.address = '上海市杨浦区政立路499号国正中心2号楼1楼';
    a1.name = '垚鑫先生';
    a1.phone = '18888888888';
    a1.remark = '联系不上我时放前台';
    a1.tag = '家';
    a1.isDefault = true;
    a1.isCommon = true;
    list.push(a1);

    let a2 = new AddressBean();
    a2.id = 'addr_02';
    a2.address = '上海市杨浦区政立路499号国正中心2号楼2楼';
    a2.name = '垚鑫先生';
    a2.phone = '18888888889';
    a2.tag = '家';
    list.push(a2);

    let a3 = new AddressBean();
    a3.id = 'addr_03';
    a3.address = '上海市杨浦区政立路499号国正中心2号楼3楼';
    a3.name = '垚鑫先生';
    a3.phone = '18888888887';
    a3.tag = '家';
    list.push(a3);

    let a4 = new AddressBean();
    a4.id = 'addr_04';
    a4.address = '上海市杨浦区政立路499号国正中心2号楼5楼';
    a4.name = '兰女士';
    a4.phone = '18888888886';
    list.push(a4);

    return list;
  }

  /** 购物车页 - 失效商品：复用仓库中 hasStock=false 的缺货商品，名称/图片/价格一致且不会与在售商品重复 */
  export function getInvalidItems(): InvalidItem[] {
    let list: InvalidItem[] = [];

    let bass = CommodityRepository.getById(CommodityIdUtil.stable('goods', ['bass']));
    if (bass != null) {
      let i1 = new InvalidItem();
      i1.name = `${bass.commodityName} ${bass.commoditySpec}`;
      i1.price = bass.price;
      i1.status = '补货中';
      i1.pic = bass.commodityPic;
      i1.commodityId = bass.commodityId;
      list.push(i1);
    }

    let dumpling = CommodityRepository.getById(CommodityIdUtil.stable('goods', ['dumpling']));
    if (dumpling != null) {
      let i2 = new InvalidItem();
      i2.name = `${dumpling.commodityName} ${dumpling.commoditySpec}`;
      i2.price = dumpling.price;
      i2.status = '已下架';
      i2.pic = dumpling.commodityPic;
      i2.commodityId = dumpling.commodityId;
      list.push(i2);
    }

    return list;
  }
}
