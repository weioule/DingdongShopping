import { CartInfo } from 'module_base/src/main/ets/bean/CartBean';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { CartTargetManager } from 'module_base/src/main/ets/common/CartTargetManager';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { drawTabSeam } from 'module_base/src/main/ets/utils/TabSeamUtils';
import { CommodityWaterfallView } from 'module_base/src/main/ets/view/CommodityWaterfallView';
import { CartMockData, CouponCategory, CouponItem } from '../bean/MockData';
import { PriceDetailSheetContent } from './PriceDetailSheet';

/**
 * @author weioule
 * @date 2026-11-22
 * 凑单助手（购物车底部「凑单助手」条打开，半模态从底部弹起）：
 * 「配送费 / 满3减3」两个凑单目标 + 分类 + 双列凑单商品 + 底部结算栏。
 * 与各「去凑单 >」入口不同，此弹框不跳页，只展示可凑单商品。
 */
@Component
export struct CouponSheetView {
  /** 关闭弹框 */
  onClose: () => void = () => {
  };
  /** 弹层内点击商品：默认直接跳详情（弹层是页面内 Stack 层叠，详情页自然盖在弹层上面，返回时弹层还在） */
  onCommodityClick: (commodity: Commodity) => void = (c: Commodity) => {
    AppRouter.toCommodityDetailPage(c.commodityId);
  };
  /** 凑单场景：fruit 水果鲜花，其余为蔬菜肉禽 */
  @Prop source: string = 'fresh';

  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  /** 当前选中的凑单目标：0 免配送费，1 满减 */
  @State selectedTab: number = 0;
  /** 当前选中的商品分类，all 为全部 */
  @State selectedCategory: string = 'all';
  /** 瀑布流商品（由当前分类的凑单商品派生） */
  @State displayCommodities: Commodity[] = [];
  /** 是否展示「金额明细」弹层（点击底部栏中间区域弹出） */
  @State showPriceDetail: boolean = false;

  private categories: CouponCategory[] = [];
  private allItems: CouponItem[] = [];
  /** tab 选中态 S 曲线画布 */
  private tabCanvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true));

  aboutToAppear(): void {
    this.categories = CartMockData.getCouponCategories(this.source);
    let ids = this.cartExcludeIds();
    this.allItems = CartMockData.getCouponItems(this.source, 1, ids);
    this.applyCategory();
  }

  /** 购物车已有商品 ID，排除凑单池 */
  private cartExcludeIds(): Set<string> {
    let ids = new Set<string>();
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      ids.add(this.cartInfo.cartItems[i].commodityId);
    }
    return ids;
  }

  /** 重绘 tab 选中态：右侧目标选中时曲线镜像（与详情页共用 TabSeamUtils） */
  private drawSeam(): void {
    drawTabSeam(this.tabCanvasCtx, this.tabCanvasCtx.width, this.tabCanvasCtx.height, this.selectedTab === 1);
  }

  /** 按分类过滤出瀑布流商品 */
  private applyCategory(): void {
    let list: Commodity[] = [];
    for (let i = 0; i < this.allItems.length; i++) {
      let item: CouponItem = this.allItems[i];
      if (this.selectedCategory === 'all' || item.category === this.selectedCategory) {
        list.push(item.commodity);
      }
    }
    this.displayCommodities = list;
  }

  /** 金额去掉多余的 0：11.80 → 11.8、125.00 → 125 */
  private formatPrice(amount: number): string {
    let parts: string[] = MoneyUtils.formattedAmount(amount).split('.');
    let decimal: string = parts[1].replace(/0+$/, '');
    return decimal.length > 0 ? `${parts[0]}.${decimal}` : parts[0];
  }

  /** 包装费：与确认订单页一致，有勾选商品收 0.6 元 */
  private packageFee(): number {
    return this.cartInfo.selectedItemCount > 0 ? 0.6 : 0;
  }

  /** 配送费：达到免配送门槛时为 0 */
  private deliveryFee(): number {
    if (this.cartInfo.selectedItemCount === 0) {
      return 0;
    }
    return this.cartInfo.totalAmount >= this.cartInfo.freeDeliveryThreshold ? 0 : this.cartInfo.deliveryFee;
  }

  /** 满减还差多少（满 3 减 3，与结算栏凑单助手口径一致） */
  private reductionGap(): number {
    let gap = 3 - this.cartInfo.totalAmount;
    return gap > 0 ? Math.ceil(gap * 10) / 10 : 0;
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column() {
      // 凑单目标：S 曲线分割选中态（与详情页「单品购买 / 灵感菜谱」同一效果）
      Stack() {
        // 底色：未选中侧粉色渐变，选中侧由 Canvas 覆盖为白色
        Row()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: this.selectedTab === 1 ? 90 : 270,
            colors: [['#FFF8FA', 0.0], ['#FFE7EF', 0.5]]
          })

        Canvas(this.tabCanvasCtx)
          .width('100%')
          .height('100%')
          .onReady(() => {
            this.drawSeam();
          })

        Row() {
          this.TargetTab(0, '配送费',
            this.cartInfo.needForFreeDelivery > 0 ?
              `还差${this.formatPrice(this.cartInfo.needForFreeDelivery)}元可免` : '已免配送费', false)
          this.TargetTab(1, '满3减3',
            this.reductionGap() > 0 ? `还差${this.formatPrice(this.reductionGap())}元` : '已享满减', true)
        }
        .width('100%')
        .height('100%')
      }
      .width('100%')
      .height(52)
      .clip(true)

      Divider()
        .strokeWidth(0.5)
        .color($r('[module_base].color.line_gray'))

      // 商品分类
      Scroll() {
        Row({ space: 20 }) {
          ForEach(this.categories, (category: CouponCategory) => {
            Column({ space: 4 }) {
              Text(category.name)
                .fontSize(13)
                .fontColor(this.selectedCategory === category.id ?
                  $r('[module_base].color.red_color') : $r('[module_base].color.txt_color_666'))
                .fontWeight(this.selectedCategory === category.id ? FontWeight.Bold : FontWeight.Normal)

              Stack()
                .width(16)
                .height(2)
                .borderRadius(1)
                .backgroundColor(this.selectedCategory === category.id ?
                  $r('[module_base].color.red_color') : Color.Transparent)
            }
            .onClick(() => {
              this.selectedCategory = category.id;
              this.applyCategory();
            })
          }, (category: CouponCategory) => `${category.id}_${this.selectedCategory === category.id}`)
        }
        .height(40)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .backgroundColor(Color.White)
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None)

      // 凑单商品双列瀑布流（复用商品卡片）
      // 注意：用 List 承载，不能放在 Scroll 里——内容不足一屏时 Scroll 会把内容垂直居中（与凑单页一致）
      // 不再展示弹框自身的底部结算栏，下方露出购物车自身的 CartBottomBar（与金额明细弹框一致）
      List() {
        ListItem() {
          Column() {
            if (this.displayCommodities.length > 0) {
              CommodityWaterfallView({
                commodities: this.displayCommodities,
                flyToTab: true,
                onItemClick: (c: Commodity) => {
                  this.onCommodityClick(c);
                }
              })
            } else {
              Column() {
                Text('暂无可凑单商品')
                  .fontSize(14)
                  .fontColor($r('[module_base].color.txt_color_999'))
              }
              .width('100%')
              .height(200)
              .justifyContent(FlexAlign.Center)
            }
          }
          .width('100%')
          .padding({ top: 10, bottom: 10 })
        }
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('[module_base].color.bg_color'))
      .borderRadius({ topLeft: 16, topRight: 16 })
      .clip(true)
    }
    .width('100%')
    .height('100%')
    .borderRadius({ topLeft: 16, topRight: 16 })
    .clip(true)
  }

  /** 凑单目标 tab：文字区（选中侧白底由 Canvas 绘制） */
  @Builder
  TargetTab(index: number, title: string, subtitle: string, hasCoupon: boolean) {
    Column({ space: 3 }) {
      Row() {
        Text(title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#222222')

        if (hasCoupon) {
          Text('券')
            .fontSize(9)
            .fontColor($r('[module_base].color.red_color'))
            .backgroundColor('#FFE7EF')
            .borderRadius(3)
            .padding({ left: 3, right: 3, top: 1, bottom: 1 })
            .margin({ left: 4 })
        }
      }

      Text(subtitle)
        .fontSize(11)
        .fontColor($r('[module_base].color.txt_color_999'))
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.selectedTab = index;
      this.drawSeam();
    })
  }

  /** 底部结算栏：合计 + 红色向上箭头 + 包装费/配送费 + 去结算 */
  @Builder
  SettleBar() {
    Row() {
      Blank()

      Column({ space: 2 }) {
        Row() {
          Text('合计:')
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color'))

          Text('¥')
            .fontSize(12)
            .fontColor($r('[module_base].color.red_color'))
            .fontWeight(FontWeight.Bold)
            .margin({ left: 2 })

          Text(this.formatPrice(this.cartInfo.totalAmount))
            .fontSize(19)
            .fontColor($r('[module_base].color.red_color'))
            .fontWeight(FontWeight.Bold)

          // 红色向上箭头：弹框打开时反转向下，关闭后回正向上
          Image($r('app.media.ic_arrow_up_red'))
            .width(12)
            .height(12)
            .rotate({ angle: this.showPriceDetail ? 180 : 0 })
            .margin({ left: 4, bottom: 2 })
        }
        .alignItems(VerticalAlign.Bottom)

        Row() {
          Text(`包装费 ¥${this.formatPrice(this.packageFee())}`)
            .fontSize(10)
            .fontColor($r('[module_base].color.txt_color_999'))

          Text('|')
            .fontSize(10)
            .fontColor($r('[module_base].color.line_gray'))
            .margin({ left: 6, right: 6 })

          Text(`配送费 ¥${this.formatPrice(this.deliveryFee())}`)
            .fontSize(10)
            .fontColor($r('[module_base].color.txt_color_999'))
        }
        .alignItems(VerticalAlign.Bottom)
      }
      .alignItems(HorizontalAlign.End)
      .margin({ right: 12 })
      .onClick(() => {
        if (this.cartInfo.selectedItemCount > 0) {
          this.showPriceDetail = true;
        }
      })

      Stack() {
        Text(`去结算 (${this.cartInfo.totalCount})`)
          .fontSize(15)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
      }
      .height(44)
      .padding({ left: 24, right: 24 })
      .borderRadius(22)
      .linearGradient({
        angle: 90,
        colors: [['#ff6b35', 0.0], ['#ff4444', 1.0]]
      })
      .margin({ right: 16 })
      // 弹层内抛物线终点：去结算红色胶囊中心
      .onAreaChange((_old: Area, nw: Area) => {
        const gx = Number(nw.globalPosition.x);
        const gy = Number(nw.globalPosition.y);
        const w = Number(nw.width);
        const h = Number(nw.height);
        CartTargetManager.setPageTarget('cart', gx + w / 2, gy + h / 2);
      })
      .onClick(() => {
        this.onClose();
        AppRouter.toConfirmOrderPage();
      })
    }
    .width('100%')
    .height(64)
    .backgroundColor(Color.White)
    .alignItems(VerticalAlign.Center)
    .shadow({ radius: 10, color: 'rgba(0, 0, 0, 0.06)', offsetY: -2 })
    .border({ width: { top: 0.5 }, color: $r('[module_base].color.line_gray') })
  }
}
