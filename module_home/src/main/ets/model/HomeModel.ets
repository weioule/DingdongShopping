import { ResultParams } from '../pages/HomePage';
import { HomeInfoBean } from '../bean/HomeInfoBean';
import { Observable } from 'rxjs/internal/Observable';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { PopularSearchesBean } from 'module_base/src/main/ets/bean/PopularSearchesBean';
import { CategoryBean } from 'module_base/src/main/ets/bean/CategoryBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { CategorySeedItem, getCategoryPicture, getFirstCategorySeeds } from 'module_base/src/main/ets/common/CategorySeed';

/**
 * @author weioule
 * @date 2025-10-01
 */
export class HomeModel {
  readonly pageSize: number = 20
  rx_homeInfo: Observable<HomeInfoBean>
  declare homeInfo: (data: HomeInfoBean) => void
  rx_commodityList: Observable<ResultParams>
  declare commodityList: (data: ResultParams) => void
  /** 首页 diversion + snapped 已占用的 commodityId，瀑布流所有页都要排除 */
  private usedIds: Set<string> = new Set()

  constructor() {
    this.rx_homeInfo = new Observable<HomeInfoBean>((observer) => {
      this.homeInfo = (data) => {
        observer.next(data)
      }
    })
    this.rx_commodityList = new Observable<ResultParams>((observer) => {
      this.commodityList = (data) => {
        observer.next(data)
      }
    })
  }

  refresh(): Promise<string> {
    return new Promise((resolve, reject) => {
      let categoryList: CategoryBean[] = this.getCategoryList()
      let all: Commodity[] = CommodityRepository.getAll()

      resolve('')

      // 统一互斥链：diversion → snapped → commodityList，上游用了的商品下游都排除
      let diversion = this.getDiversionBeanList()
      this.usedIds = new Set()
      // 1. diversion 的 4 个先占位
      for (let i = 0; i < diversion.length; i++) {
        for (let j = 0; j < diversion[i].length; j++) {
          this.usedIds.add(diversion[i][j].commodityId)
        }
      }
      // 2. snapped（今日疯抢）从剩余里取
      let snapped = this.getSnappedList(all, this.usedIds)
      for (let i = 0; i < snapped.length; i++) {
        this.usedIds.add(snapped[i].commodityId)
      }

      let icons = this.toColumnFirstOrder(categoryList, 2)
      let banners = this.pickRandomBanners(categoryList, icons)

      this.homeInfo({
        address: '上海市人民广场',
        msgCount: 88,
        banners: banners, //顶部 Banner 随机抽 7 个分类展示
        icons: icons,
        diversion: diversion,
        snapped: snapped,
        commodityList: this.getCommodityPage(1, all, this.usedIds)
      })
    })
  }

  loadMore(pageNo: number): Promise<string> {
    return new Promise((resolve, reject) => {
      let all: Commodity[] = CommodityRepository.getAll()

      resolve('')

      this.commodityList({
        list: this.getCommodityPage(pageNo, all, this.usedIds),
        currentPage: pageNo,
        hasNextPage: (pageNo - 1) * this.pageSize + this.pageSize < all.length - this.usedIds.size
      })
    })
  }

  getPopularSearches(): Promise<PopularSearchesBean[]> {
    return new Promise((resolve, reject) => {
      let list: PopularSearchesBean[] = []
      let bean = new PopularSearchesBean()
      bean.name = '芒果三明治，大块水仙芒0'
      bean.picUrl = $r('[module_base].media.ic_hot01')
      list.push(bean)

      let bean2 = new PopularSearchesBean()
      bean2.name = '西瓜1'
      list.push(bean2)

      let bean3 = new PopularSearchesBean()
      bean3.name = '草莓2'
      list.push(bean3)

      let bean4 = new PopularSearchesBean()
      bean4.name = '三文鱼厚切，软糯鲜甜3'
      bean4.picUrl = $r('[module_base].media.ic_hot02')
      list.push(bean4)

      let bean5 = new PopularSearchesBean()
      bean5.name = '小番茄4'
      list.push(bean5)

      let bean6 = new PopularSearchesBean()
      bean6.name = '免蒸煮青团粉，软糯香甜5'
      bean6.picUrl = $r('[module_base].media.ic_hot03')
      list.push(bean6)

      resolve(list)
    })
  }

  /** 按页取商品：排除上游 diversion + snapped 已用的，第一页顶部插入营销 Banner 卡片 */
  private getCommodityPage(pageNo: number, all: Commodity[], excludeIds: Set<string> = new Set()): Commodity[] {
    // 统一过滤：排除所有上游已占用的商品
    let pool: Commodity[] = []
    for (let i = 0; i < all.length; i++) {
      if (!excludeIds.has(all[i].commodityId)) {
        pool.push(all[i])
      }
    }

    let start = (pageNo - 1) * this.pageSize
    let end = Math.min(start + this.pageSize, pool.length)
    let list: Commodity[] = pool.slice(start, end)

    if (pageNo === 1) {
      let banner = new Commodity(8)
      let diversion = this.getDiversionBeanList()
      banner.commodityList = [...diversion[0], ...diversion[1]]
      list.unshift(banner)
    }
    return list
  }

  /** 今日疯抢优先取带折扣标签的商品，不足 8 个时用其余商品补齐；排除上游已用的 */
  private getSnappedList(all: Commodity[], excludeIds: Set<string> = new Set()): Commodity[] {
    let result: Commodity[] = []
    for (let i = 0; i < all.length && result.length < 8; i++) {
      if (all[i].discountTag.length > 0 && !excludeIds.has(all[i].commodityId)) {
        result.push(all[i])
      }
    }
    for (let i = 0; i < all.length && result.length < 8; i++) {
      if (result.indexOf(all[i]) < 0 && !excludeIds.has(all[i].commodityId)) {
        result.push(all[i])
      }
    }
    return result
  }

  /**
   * 横向滚动 Grid（只设 rowsTemplate）按列优先填充，这里预先把数组重排成列优先顺序，
   * 让界面上第一行仍按「蔬菜、肉禽蛋、水产…」连续展示。
   */
  private toColumnFirstOrder(list: CategoryBean[], rows: number): CategoryBean[] {
    let result: CategoryBean[] = []
    let cols = Math.ceil(list.length / rows)
    for (let c = 0; c < cols; c++) {
      for (let r = 0; r < rows; r++) {
        let idx = r * cols + c
        if (idx < list.length) {
          result.push(list[idx])
        }
      }
    }
    return result
  }

  /**
   * 顶部 Banner 从全部分类中随机抽 7 个展示。
   * 优先排除 HomeIconsView 第一页露出的图标（2 行 Grid，按当前屏幕宽度约一屏露出 5 列 = 10 个），
   * 若候选不足再退化为允许重叠，确保总能取到 7 个。
   */
  private pickRandomBanners(all: CategoryBean[], icons: CategoryBean[]): CategoryBean[] {
    const target = 7
    const firstPageCount = 10

    // icons 按列优先填充，第一屏露出的是前 firstPageCount 个
    let firstPageIds = new Set<string>()
    for (let i = 0; i < Math.min(firstPageCount, icons.length); i++) {
      firstPageIds.add(icons[i].categoryId)
    }

    let candidates: CategoryBean[] = []
    for (let i = 0; i < all.length; i++) {
      if (!firstPageIds.has(all[i].categoryId)) {
        candidates.push(all[i])
      }
    }
    // 候选不足时退化：允许与第一页图标重叠
    if (candidates.length < target) {
      candidates = all.slice()
    }

    // Fisher-Yates 洗牌后取前 target 个
    let pool = candidates.slice()
    for (let i = pool.length - 1; i > 0; i--) {
      let j = Math.floor(Math.random() * (i + 1))
      let tmp = pool[i]
      pool[i] = pool[j]
      pool[j] = tmp
    }
    return pool.slice(0, Math.min(target, pool.length))
  }

  private getCategoryList() {
    let categoryList: CategoryBean[] = [];
    let seeds: CategorySeedItem[] = getFirstCategorySeeds()
    for (let i = 0; i < seeds.length; i++) {
      let bean = new CategoryBean();
      bean.categoryId = seeds[i].id;
      bean.categoryName = seeds[i].name;
      bean.picUrl = getCategoryPicture(seeds[i].id);
      categoryList.push(bean);
    }
    return categoryList;
  }

  private getDiversionBeanList(): Commodity[][] {
    // 营销位使用专属四张主图对应的 SKU：食材一组（春笋、皮皮虾）、水果一组（草莓、砂糖橘）
    let products = CommodityRepository.getBySeedIds(['bamboo_shoot', 'mantis_shrimp', 'strawberry', 'sugar_orange'])
    return [
      [
        this.createMarketingCommodity(products[0], '鲜嫩脆爽', '相聚好时光', '#fc741f'),
        this.createMarketingCommodity(products[1], '膏满肉肥', '相聚好时光', '#fc741f')
      ],
      [
        this.createMarketingCommodity(products[2], '香甜多汁', '精选鲜果', '#dd312e'),
        this.createMarketingCommodity(products[3], '皮薄清甜', '精选鲜果', '#dd312e')
      ]
    ]
  }

  private createMarketingCommodity(
    source: Commodity,
    subName: string,
    tag: string,
    maskColor: string
  ): Commodity {
    let commodity = new Commodity()
    commodity.commodityId = source.commodityId
    commodity.commodityName = source.commodityName
    commodity.commoditySubName = subName
    commodity.price = source.price
    commodity.oldPrice = source.oldPrice
    commodity.commoditySpec = source.commoditySpec
    commodity.commodityUnit = source.commodityUnit
    commodity.minBuyQuantity = source.minBuyQuantity
    commodity.hasStock = source.hasStock
    commodity.discountTag = tag
    commodity.salesVolume = source.salesVolume
    commodity.commodityPic = source.commodityPic
    commodity.maskColor = maskColor
    return commodity
  }
}
