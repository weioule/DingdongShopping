import { Commodity } from '../bean/ClassifyBean';
import { CommodityIdUtil } from '../utils/CommodityIdUtil';
import { CommoditySeedItem, getCommodityPicture, getCommoditySeeds } from './CommoditySeed';
import { getCategoryCommodityIds, matchCategoryIds } from './CategorySeed';

/**
 * 跨业务共用的商品仓库。
 * 数据来自 CommoditySeed 的固定种子，id、价格和库存稳定，
 * 保证 AI 推荐、加购、购物车角标和历史记录始终能对上。
 */
export class CommodityRepository {
  private static commodities: Commodity[] = [];
  private static seedIdMap: Map<string, Commodity> = new Map();
  private static initialized: boolean = false;

  static getAll(): Commodity[] {
    CommodityRepository.initialize();
    return CommodityRepository.commodities.slice();
  }

  static getById(commodityId: string): Commodity | null {
    CommodityRepository.initialize();
    for (let i = 0; i < CommodityRepository.commodities.length; i++) {
      if (CommodityRepository.commodities[i].commodityId === commodityId) {
        return CommodityRepository.commodities[i];
      }
    }
    return null;
  }

  /** 按种子 id 批量取商品，顺序与入参一致，用于二级分类归组 */
  static getBySeedIds(seedIds: string[]): Commodity[] {
    CommodityRepository.initialize();
    let result: Commodity[] = [];
    for (let i = 0; i < seedIds.length; i++) {
      let commodity = CommodityRepository.seedIdMap.get(seedIds[i]);
      if (commodity !== undefined) {
        result.push(commodity);
      }
    }
    return result;
  }

  /** 按一级或二级分类取商品，首页、分类页、搜索页共用 */
  static getByCategoryId(categoryId: string): Commodity[] {
    return CommodityRepository.getBySeedIds(getCategoryCommodityIds(categoryId));
  }

  static search(keyword: string): Commodity[] {
    CommodityRepository.initialize();
    let result: Commodity[] = [];
    let key = keyword.trim();
    if (key.length === 0) {
      return result;
    }
    let added: Set<string> = new Set();
    for (let i = 0; i < CommodityRepository.commodities.length; i++) {
      let commodity = CommodityRepository.commodities[i];
      if (commodity.commodityName.indexOf(key) >= 0 || commodity.commoditySubName.indexOf(key) >= 0) {
        result.push(commodity);
        added.add(commodity.commodityId);
      }
    }
    // 商品名没命中时，再按分类名召回，例如搜索“蔬菜”“水果”
    let categoryIds = matchCategoryIds(key);
    for (let i = 0; i < categoryIds.length; i++) {
      let list = CommodityRepository.getByCategoryId(categoryIds[i]);
      for (let j = 0; j < list.length; j++) {
        if (!added.has(list[j].commodityId)) {
          result.push(list[j]);
          added.add(list[j].commodityId);
        }
      }
    }
    return result;
  }

  private static initialize(): void {
    if (CommodityRepository.initialized) {
      return;
    }
    let seeds = getCommoditySeeds();
    for (let i = 0; i < seeds.length; i++) {
      CommodityRepository.add(seeds[i], i);
    }
    CommodityRepository.initialized = true;
  }

  private static add(seed: CommoditySeedItem, index: number): void {
    let commodity = new Commodity();
    commodity.commodityId = CommodityIdUtil.stable('goods', [seed.id]);
    commodity.commodityName = seed.name;
    commodity.commoditySubName = seed.subName;
    commodity.price = seed.price;
    commodity.oldPrice = seed.oldPrice;
    commodity.commoditySpec = seed.spec;
    commodity.commodityUnit = seed.unit;
    commodity.minBuyQuantity = seed.minBuyQuantity;
    commodity.hasStock = seed.hasStock;
    commodity.discountTag = seed.discountTag;
    // 无活动文案时按售价与原价的差自动生成折扣标签（如 8.27折），保证列表卡片有折扣标签
    if (commodity.discountTag.length === 0 && commodity.oldPrice > commodity.price) {
      commodity.discountTag = (commodity.price / commodity.oldPrice * 10).toFixed(2) + '折';
    }
    commodity.salesVolume = 200 + (index * 173) % 1800;
    commodity.commodityPic = getCommodityPicture(seed.id);
    commodity.isLiveFresh = seed.isLiveFresh;
    commodity.processingOptions = seed.processingOptions;
    commodity.skuOptions = seed.skuOptions;
    commodity.skuDeltas = seed.skuDeltas;
    commodity.isLimitedDeal = seed.isLimitedDeal;
    commodity.remainingStock = seed.remainingStock;
    CommodityRepository.commodities.push(commodity);
    CommodityRepository.seedIdMap.set(seed.id, commodity);
  }
}
