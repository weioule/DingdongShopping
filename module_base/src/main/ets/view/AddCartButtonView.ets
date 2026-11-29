import { emitter } from '@kit.BasicServicesKit';
import { MyApp } from "../common/Application";
import { Commodity } from '../bean/ClassifyBean';
import { CartInfo } from '../bean/CartBean';
import { CartManager } from '../common/CartManager';

/**
 * @author weioule
 * @date 2025-02-02
 * 加购物车按钮（列表页通用）
 * 2026-11-28 最终版：多规格商品弹 SkuSelectOverlay（已合并活鲜处理），活鲜无多规格弹 LiveFreshSheetOverlay，
 *   抢购商品显示红色"抢购"胶囊，普通商品直接加购；统一触发 flyToCart。
 *   起点坐标从 AppStorage 读商品图的全局位置。
 */
@Component
export struct AddCartButtonView {
  @Prop commodity: Commodity = new Commodity();
  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  /**
   * 父级（列表卡片）实时计算并传入的商品图屏幕中心与尺寸。
   * 当父级能拿到本卡片商品图的实时布局（ClassifyCommodityItem / CommodityItemView 等）时，
   * 传入非 0 值，加购动画起点优先使用它，避免被其他页面（如详情页 applyDetailFlyStart /
   * 搭配购 onAreaChange）按同一 commodityId 回写的全局 fly_src_<cid> 残留坐标污染。
   * 默认 0 表示父级未传入，回退到 AppStorage 全局缓存。
   */
  @Prop srcX: number = 0;
  @Prop srcY: number = 0;
  @Prop srcW: number = 0;
  @Prop srcH: number = 0;
  static readonly EVENT_FLY: string = 'flyToCart';
  static readonly EVENT_SHOW_SKU: string = 'showSkuSelect';
  static readonly EVENT_SHOW_LIVE_FRESH: string = 'showLiveFreshSheet';

  private quantityInCart(): number {
    return CartManager.getCommodityQuantity(this.cartInfo, this.commodity);
  }

  private showMinBuyPill(): boolean {
    return this.quantityInCart() === 0 && this.commodity.minBuyQuantity > 0 && !this.commodity.isLimitedDeal;
  }

  /** 读取父级实时起点；无效则回退 AppStorage 全局缓存 */
  private getImgStartX(): number {
    if (this.srcX > 0) {
      return this.srcX;
    }
    return AppStorage.Get<number>('fly_src_x_' + this.commodity.commodityId) ?? 0;
  }

  private getImgStartY(): number {
    if (this.srcY > 0) {
      return this.srcY;
    }
    return AppStorage.Get<number>('fly_src_y_' + this.commodity.commodityId) ?? 0;
  }

  /** 加购成功后触发抛物线飞入购物车动画 */
  private triggerFly(): void {
    const sx = this.getImgStartX();
    const sy = this.getImgStartY();
    if (sx > 0 && sy > 0) {
      const cid = this.commodity.commodityId;
      AppStorage.SetOrCreate('fly_start_img', this.commodity.commodityPic);
      AppStorage.SetOrCreate('fly_start_x', sx);
      AppStorage.SetOrCreate('fly_start_y', sy);
      // 商品图片实际展示宽高：优先使用父级实时尺寸，避免沿用其他页面残留的尺寸导致起飞大小不一致
      const w = this.srcW > 0 ? this.srcW : (AppStorage.Get<number>('fly_src_w_' + cid) ?? 40);
      const h = this.srcH > 0 ? this.srcH : (AppStorage.Get<number>('fly_src_h_' + cid) ?? 40);
      AppStorage.SetOrCreate('fly_start_w', w);
      AppStorage.SetOrCreate('fly_start_h', h);
      emitter.emit(AddCartButtonView.EVENT_FLY, { data: true });
    }
  }

  private handleClick(): void {
    // 1. 活鲜商品 → 处理方式 + 规格合并弹框
    if (this.commodity.isLiveFresh && this.commodity.processingOptions.length > 0) {
      AppStorage.SetOrCreate('live_fresh_commodity', this.commodity);
      AppStorage.SetOrCreate('sku_select_commodity', this.commodity);
      emitter.emit(AddCartButtonView.EVENT_SHOW_LIVE_FRESH, { data: true });
      return;
    }
    // 2. 多规格商品 → 规格选择弹框（商品规格差异需显式选择，不再跳过重量规格）
    if (this.commodity.skuOptions.length > 1) {
      AppStorage.SetOrCreate('sku_select_commodity', this.commodity);
      AppStorage.SetOrCreate('sku_select_index', 0);
      emitter.emit(AddCartButtonView.EVENT_SHOW_SKU, { data: true });
      return;
    }
    // 3. 普通 / 抢购商品：直接加购 + 飞入动画
    CartManager.addCommodity(this.commodity);
    this.triggerFly();
  }

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      // 抢购商品 → 红色渐变圆形"抢"字徽章（与普通加车图标同尺寸同形状）
      if (this.commodity.isLimitedDeal) {
        Text('抢')
          .width(26)
          .height(26)
          .maxLines(1)
          .fontSize(13)
          .borderRadius(13)
          .fontColor(Color.White)
          .textAlign(TextAlign.Center)
          .linearGradient({ angle: 90, colors: [['#FF6B35', 0.0], ['#FF3B30', 1.0]] })
        // 角标（抢购商品有库存就直接加车，不再叠加）
        Text(this.quantityInCart() > 0 ? `${this.quantityInCart()}` : '')
          .height(13)
          .borderRadius(10)
          .fontColor(Color.White)
          .textAlign(TextAlign.Center)
          .constraintSize({ minWidth: 13 })
          .fontSize(MyApp.Font.smallTextSize)
          .minFontSize(MyApp.Font.minimumTextSize)
          .backgroundColor($r('app.color.red_color'))
          .visibility(this.quantityInCart() > 0 ? Visibility.Visible : Visibility.Hidden)
          .padding({
            top: 1,
            bottom: 1,
            left: 2,
            right: 2
          })
          .margin({ top: -6, right: -6 })
      } else if (this.showMinBuyPill()) {
        // 起购胶囊
        Text(this.commodity.minBuyQuantity + '件起购')
          .maxLines(1)
          .height(26)
          .fontSize(8)
          .borderRadius(50)
          .fontColor(Color.White)
          .textAlign(TextAlign.Center)
          .padding({ left: 5, right: 5 })
          .linearGradient({ angle: 90, colors: [['#01c335', 0.0], ['#019c2a', 1.0]] })
      } else {
        // 普通加购图标
        Image($r("app.media.ic_add_cart"))
          .width(27)
          .height(27)
          .borderRadius(30)
          .objectFit(ImageFit.Contain)
          .margin({ top: 3, right: 3 })
      }

      // 角标（非抢购商品）
      if (!this.commodity.isLimitedDeal) {
        Text(this.quantityInCart() > 99 ? "99+" : `${this.quantityInCart()}`)
          .height(13)
          .borderRadius(10)
          .fontColor(Color.White)
          .textAlign(TextAlign.Center)
          .constraintSize({ minWidth: 13 })
          .fontSize(MyApp.Font.smallTextSize)
          .minFontSize(MyApp.Font.minimumTextSize)
          .backgroundColor($r('app.color.red_color'))
          .visibility(this.quantityInCart() > 0 ? Visibility.Visible : Visibility.Hidden)
          .padding({
            top: 1,
            bottom: 1,
            left: 2,
            right: 2
          })
      }
    }
    .width(this.commodity.isLimitedDeal ? 'auto' : (this.showMinBuyPill() ? 'auto' : 30))
    .height(this.commodity.isLimitedDeal ? 26 : 30)
    .margin({ bottom: 4 })
    .onClick(() => {
      this.handleClick();
    })
  }
}
