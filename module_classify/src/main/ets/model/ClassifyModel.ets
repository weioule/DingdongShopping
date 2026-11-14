import { Classify, Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { CategorySeedItem, SubCategorySeedItem, getFirstCategorySeeds, getSubCategorySeeds, getCategoryPicture } from 'module_base/src/main/ets/common/CategorySeed';
import { PopularSearchesBean } from 'module_base/src/main/ets/bean/PopularSearchesBean';

/**
 * @author weioule
 * @date 2025-02-01
 *
 * 分类数据全部来自 CategorySeed + CommodityRepository，
 * 与首页、搜索、AI 买菜共用同一份固定商品仓库，保证跨页面商品 ID 一致。
 */
export class ClassifyModel {
  /** 一级分类列表，20 个分类按 CategorySeed 定义顺序返回 */
  getFirstClassify(): Promise<Classify[]> {
    return new Promise((resolve, reject) => {
      let seeds: CategorySeedItem[] = getFirstCategorySeeds();
      let list: Classify[] = [];
      for (let i = 0; i < seeds.length; i++) {
        let fc = new Classify();
        fc.classifyId = seeds[i].id;
        fc.classifyName = seeds[i].name;
        fc.classifyPic = getCategoryPicture(seeds[i].id);
        list.push(fc);
      }
      resolve(list);
    });
  }

  /** 搜索热词（真实商品相关） */
  getPopularSearches(): Promise<PopularSearchesBean[]> {
    return new Promise((resolve, reject) => {
      let repo = CommodityRepository.getAll();
      let list: PopularSearchesBean[] = [];
      let hotNames: string[] = ['西瓜', '草莓', '三文鱼', '小番茄', '芒果', '蓝莓'];
      for (let i = 0; i < hotNames.length; i++) {
        let bean = new PopularSearchesBean();
        bean.name = hotNames[i];
        // 尝试从仓库找匹配商品作为图
        for (let j = 0; j < repo.length; j++) {
          if (repo[j].commodityName.indexOf(hotNames[i]) >= 0) {
            bean.picUrl = repo[j].commodityPic;
            break;
          }
        }
        list.push(bean);
      }
      resolve(list);
    });
  }

  /**
   * 二级分类 + 商品列表。
   * 每个 SubCategorySeedItem 转成一个 Classify，commodityList 来自 CommodityRepository.getBySeedIds()。
   */
  getSecondClassify(firstClassifyId: string): Promise<Classify[] | string> {
    return new Promise((resolve, reject) => {
      let subSeeds: SubCategorySeedItem[] = getSubCategorySeeds(firstClassifyId);
      let list: Classify[] = [];
      for (let i = 0; i < subSeeds.length; i++) {
        let sc = new Classify();
        sc.classifyId = subSeeds[i].id;
        sc.classifyName = subSeeds[i].name;
        sc.classifyPic = getCategoryPicture(subSeeds[i].parentId);
        sc.commodityList = CommodityRepository.getBySeedIds(subSeeds[i].commodityIds);
        list.push(sc);
      }
      resolve(list);
    });
  }

  // 按销量排序
  sortBySalesVolume(classify: Classify): Classify {
    classify.commodityList.sort((c1: Commodity, c2: Commodity) => c1.salesVolume - c2.salesVolume);
    classify.sort = 1;
    return classify;
  }

  // 按价格，升序
  sortByPriceUp(classify: Classify): Classify {
    classify.commodityList.sort((c1: Commodity, c2: Commodity) => c1.price - c2.price);
    classify.sort = 2;
    return classify;
  }

  // 按价格，降序
  sortByPriceDown(classify: Classify): Classify {
    classify.commodityList.sort((c1: Commodity, c2: Commodity) => c2.price - c1.price);
    classify.sort = 3;
    return classify;
  }
}
