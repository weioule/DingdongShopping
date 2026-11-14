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

      this.homeInfo({
        address: '上海市人民广场',
        msgCount: 88,
        banners: categoryList.slice(0, 4), //顶部 Banner 只展示前 4 个分类
        icons: this.toColumnFirstOrder(categoryList, 2),
        diversion: this.getDiversionBeanList(),
        snapped: this.getSnappedList(all),
        commodityList: this.getCommodityPage(1, all)
      })
    })
  }

  loadMore(pageNo: number): Promise<string> {
    return new Promise((resolve, reject) => {
      let all: Commodity[] = CommodityRepository.getAll()

      resolve('')

      this.commodityList({
        list: this.getCommodityPage(pageNo, all),
        currentPage: pageNo,
        hasNextPage: pageNo * this.pageSize < all.length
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

  /** 按页取商品：第一页顶部插入营销 Banner 卡片，其余全部来自商品仓库 */
  private getCommodityPage(pageNo: number, all: Commodity[]): Commodity[] {
    let start = (pageNo - 1) * this.pageSize
    let end = Math.min(start + this.pageSize, all.length)
    let list: Commodity[] = all.slice(start, end)
    if (pageNo === 1) {
      let banner = new Commodity(8)
      let diversion = this.getDiversionBeanList()
      banner.commodityList = [...diversion[0], ...diversion[1]]
      list.unshift(banner)
    }
    return list
  }

  /** 今日疯抢优先取带折扣标签的商品，不足 8 个时用其余商品补齐 */
  private getSnappedList(all: Commodity[]): Commodity[] {
    let result: Commodity[] = []
    for (let i = 0; i < all.length && result.length < 8; i++) {
      if (all[i].discountTag.length > 0) {
        result.push(all[i])
      }
    }
    for (let i = 0; i < all.length && result.length < 8; i++) {
      if (result.indexOf(all[i]) < 0) {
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
    let products = CommodityRepository.getBySeedIds(['winter_melon', 'shrimp', 'cherry_tomato', 'orange'])
    return [
      [
        this.createMarketingCommodity(products[0], '清淡爽口', '相聚好时光', '#fc741f'),
        this.createMarketingCommodity(products[1], '虾肉弹嫩', '相聚好时光', '#fc741f')
      ],
      [
        this.createMarketingCommodity(products[2], '皮薄多汁', '精选鲜果', '#dd312e'),
        this.createMarketingCommodity(products[3], '甜蜜爆汁', '精选鲜果', '#dd312e')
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
