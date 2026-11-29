import { Commodity } from '../bean/ClassifyBean';
import { AppRouter } from '../common/AppRouter';
import { MyApp } from '../common/Application';
import { CommodityItemView } from './CommodityItemView';

/**
 * 双列商品瀑布流，供首页、搜索、购物车、用户中心等页面统一复用。
 * 使用 WaterFlow 实现真正的瀑布流：短卡片下方的空间由下一张卡片填补，不会留白。
 * 内部不滚动，高度按条目实际坐标量测后自适应，嵌入任意 Scroll/List 都能跟随页面滚动。
 */
@Component
export struct CommodityWaterfallView {
  @Prop @Watch('onDataChanged') commodities: Commodity[] = [];
  @Prop contentPadding: number = 10;
  /** 两列之间的间距 */
  @Prop columnGap: number = 10;
  /** 卡片底部间距 */
  @Prop rowGap: number = 10;
  /** 透传给 CommodityItemView，用于刷新/加载状态下屏蔽点击 */
  @Prop state: number = 0;
  /** 标记本瀑布流位于 bottomSheet/contentCover 弹层内：onAreaChange 忽略 cover_active 拦截，始终写抛物线起点 */
  @Prop flyToTab: boolean = false;
  /** 卡片点击回调：透传给 CommodityItemView；默认跳详情，弹层内由父级接管（先隐藏弹层再跳详情） */
  onItemClick: (commodity: Commodity) => void = (c: Commodity) => {
    AppRouter.toCommodityDetailPage(c.commodityId);
  };

  @State sections: WaterFlowSections = new WaterFlowSections();
  @State contentHeight: number = 0;
  /** 已量测到的最大条目底部坐标 */
  private measuredBottom: number = 0;
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    this.resetLayout();
  }

  /** 商品数量变化时重建 sections 并重新量测高度 */
  private onDataChanged(): void {
    this.resetLayout();
  }

  private resetLayout(): void {
    this.sections.splice(0, this.sections.length());
    this.sections.push({
      itemsCount: this.commodities.length,
      crossCount: 2
    });
    this.measuredBottom = 0;
    // 先给足高度，保证所有条目都参与布局并上报坐标；量测完成后收敛到真实高度
    this.contentHeight = this.commodities.length === 0 ? 0 : this.commodities.length * 420;
  }

  private onItemMeasured(bottom: number): void {
    if (bottom > this.measuredBottom) {
      this.measuredBottom = bottom;
    }
    // 全部条目在同一轮布局中上报，最终收敛到最深条目的底部
    if (Math.abs(this.contentHeight - this.measuredBottom) > 0.5) {
      this.contentHeight = this.measuredBottom;
    }
  }

  build() {
    WaterFlow({ scroller: this.scroller, sections: this.sections }) {
      ForEach(this.commodities, (item: Commodity) => {
        FlowItem() {
          CommodityItemView({ commodity: item, state: this.state, flyToTab: this.flyToTab, onItemClick: this.onItemClick })
        }
        .onAreaChange((oldValue: Area, newValue: Area) => {
          this.onItemMeasured((newValue.position.y as number) + (newValue.height as number));
        })
      }, (item: Commodity) => item.commodityId)
    }
    .columnsGap(this.columnGap)
    .rowsGap(this.rowGap)
    .width('100%')
    .height(this.contentHeight)
    .padding({ left: this.contentPadding, right: this.contentPadding })
    // 禁用自身滚动，交给外层页面容器统一滚动
    .enableScrollInteraction(false)
    .scrollBar(BarState.Off)
  }
}
