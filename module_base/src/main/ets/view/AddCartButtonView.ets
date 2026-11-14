import { MyApp } from "../common/Application";
import { Commodity } from '../bean/ClassifyBean';
import { CartInfo } from '../bean/CartBean';
import { CartManager } from '../common/CartManager';

/**
 * @author weioule
 * @date 2025-02-02
 * 加购物车按钮
 * 角标数据源：@StorageProp('cartInfo') 单向订阅全局购物车（只读不写回），
 * CartManager 每次修改都会深克隆写入 AppStorage 新引用 → 角标自动刷新，
 * 不依赖 emitter 监听生命周期，避免组件复用/回收导致的监听失效问题
 */
@Component
export struct AddCartButtonView {
  @Prop commodity: Commodity = new Commodity();
  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();

  /** 当前商品在购物车中的数量（读取 this.cartInfo 以建立响应式依赖） */
  private quantityInCart(): number {
    return CartManager.getCommodityQuantity(this.cartInfo, this.commodity);
  }

  build() {
    RelativeContainer() {
      if (this.quantityInCart() === 0 && this.commodity.minBuyQuantity > 0) {
        Text(this.commodity.minBuyQuantity + '件起购')
          .maxLines(1)
          .height(26)
          .fontSize(8)
          .borderRadius(50)
          .fontColor(Color.White)
          .textAlign(TextAlign.Center)
          .padding({ left: 5, right: 5 })
          .linearGradient({
            angle: 90,
            colors: [
              ['#01c335', 0.0],
              ['#019c2a', 1.0],
            ]
          })
      } else {
        Image($r("app.media.ic_add_cart"))
          .width(27)
          .height(27)
          .id('icon_cart')
          .borderRadius(30)
          .objectFit(ImageFit.Contain)
          .alignRules({
            bottom: { anchor: '__container__', align: VerticalAlign.Bottom }
          })
      }

      Text(this.quantityInCart() > 99 ? "99+" : `${this.quantityInCart()}`)
        .height(13)
        .width('auto')
        .borderRadius(10)
        .margin({ left: -10 })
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
        .alignRules({
          top: { anchor: '__container__', align: VerticalAlign.Top },
          left: { anchor: 'icon_cart', align: HorizontalAlign.End }
        })

    }
    .width('auto')
    .height(30)
    .margin({ bottom: 4 })
    .onClick(() => {
      CartManager.addCommodity(this.commodity);
    })
  }
}
