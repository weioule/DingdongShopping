import { CartInfo } from 'module_base/src/main/ets/bean/CartBean';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';

/** 带全局购物车数量角标的购物车入口。 */
@Component
export struct CartEntryView {
  @Prop iconColor: string = '#333333';
  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();

  private totalCount(): number {
    let count = 0;
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      count += this.cartInfo.cartItems[i].quantity;
    }
    return count;
  }

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Image($r('app.media.ic_cart'))
        .width(27)
        .height(27)
        .fillColor(this.iconColor)
        .margin({ top: 10, right: 5 })

      if (this.totalCount() > 0) {
        Text(this.totalCount() > 99 ? '99+' : `${this.totalCount()}`)
          .height(16)
          .constraintSize({ minWidth: 16 })
          .padding({ left: 4, right: 4 })
          .borderRadius(8)
          .backgroundColor('#FF4048')
          .fontColor(Color.White)
          .fontSize(10)
          .textAlign(TextAlign.Center)
      }
    }
    .width(42)
    .height(44)
    .onClick(() => AppRouter.toCartPage())
  }
}
