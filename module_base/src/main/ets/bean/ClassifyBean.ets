import { CategoryBean } from "./CategoryBean";

/**
 * @author weioule
 * @date 2025-02-02
 * 数据bean
 */
export class Classify {
  sort: number = 0;
  classifyId: string = '';
  classifyName: string = '';
  groupPosition: number = 0;
  commodityList: Commodity[] = [];
  secondaryClassifyId: string = '';
  classifyPic: Resource = $r("app.media.img_product1")
}

@Observed
export class Commodity {
  constructor(itemType: number = 0) {
    this.itemType = itemType;
    this.commodityId = Date.now() + Math.random().toString();
  }

  heat: number = 0
  price: number = 0
  oldPrice: number = 0
  //本地标记  0：正常商品，  1：搜索空页面，  2：猜你喜欢组件，  3：品类列表，  4：我是有底线的，  5：商品列表顶尾部的外边距控件，  6: 热搜榜，  7：首页头部地址+搜索框+首页banners+首页图标列表+首页营销引流+首页抢购商品列表   8：商品列表banner
  itemType: number = 0
  salesVolume: number = 0
  commodityId: string = ''
  discountTag: string = ''
  hasStock: boolean = true
  minBuyQuantity: number = 0
  commodityName: string = ''
  commodityUnit: string = ''
  commoditySpec: string = ''
  commoditySubName: string = ''
  commodityPic: Resource = $r("app.media.img_product1")
  commodityList: Commodity[] = [] //首页抢购商品列表、商品列表
  categoryList: CategoryBean[] = [] //首页banners、图标列表、营销引流
  maskColor: string = ''
  /** 是否为需要宰杀处理的活鲜商品 */
  isLiveFresh: boolean = false
  /** 活鲜处理方式选项 */
  processingOptions: string[] = []
  /** 多规格商品的规格选项名，如 ['4个', '8个 家庭装']；空数组表示无多规格 */
  skuOptions: string[] = []
  /** 每个规格相对于基础 price 的增量（长度与 skuOptions 对齐） */
  skuDeltas: number[] = []
  /** 是否为限时抢购/爆款（底部按钮显示"去抢购"红色风格） */
  isLimitedDeal: boolean = false
  /** 剩余库存件数（抢购场景用），0 表示不限 */
  remainingStock: number = 0

  /** 规格是否为重量/体积类计量（如 约500g、1kg、950ml）：此类商品为固定计量单品，加购无需再选规格 */
  isWeightSpec(): boolean {
    return /\d+(\.\d+)?\s*(kg|g|ml|l|升|毫升|克|千克|公斤|斤|两)/i.test(this.commoditySpec)
  }
}



