import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CommodityWaterfallView } from 'module_base/src/main/ets/view/CommodityWaterfallView';

/**
 * 用户中心推荐商品列表，复用全局统一的双列瀑布流 CommodityWaterfallView。
 * 保留独立文件是为了模块归属与历史引用（订单空态页等）不破坏。
 */
@Component
export struct UserRecommendView {
  @Prop commodities: Commodity[] = [];
  @Prop contentPadding: number = 10;

  build() {
    CommodityWaterfallView({
      commodities: this.commodities,
      contentPadding: this.contentPadding
    })
  }
}
