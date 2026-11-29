import { emitter } from '@kit.BasicServicesKit';
import { CartInfo } from '../bean/CartBean';
import { CartManager } from '../common/CartManager';
import { CartTargetManager } from '../common/CartTargetManager';
import { AppRouter } from '../common/AppRouter';

/**
 * 带全局购物车数量角标的购物车入口（我的、订单列表、绿卡、凑单、搜索页等复用）。
 * 2026-11-28 改造：
 * - onAreaChange 注册终点坐标到 CartTargetManager.setPageTarget（抛物线飞入目标）
 * - 监听 cartBounce 事件做弹性回弹效果（抛物线飞入后图标弹一下）
 * 2026-11-28 改造：
 * - 视觉与商品搜索页标题右侧购物车入口统一：24vp 图标 + 13vp 圆角角标，数量超过 99 显示 99+
 */
@Component
export struct CartEntryView {
  @Prop iconColor: string = '#515151';
  /** 所属页面标识：购物车终点坐标按 pageKey 隔离注册，与所在页面的 FlyToCartOverlay 对应 */
  @Prop pageKey: string = '';
  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  /** bounce 回弹缩放 */
  @State bounceScale: number = 1;

  private static readonly EVENT_BOUNCE: string = 'cartBounce';

  private totalCount(): number {
    let count = 0;
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      count += this.cartInfo.cartItems[i].quantity;
    }
    return count;
  }

  private onBounce = (_data: emitter.EventData): void => {
    animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
      this.bounceScale = 1.3;
    });
    setTimeout(() => {
      animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
        this.bounceScale = 0.9;
      });
    }, 120);
    setTimeout(() => {
      animateTo({ duration: 150, curve: Curve.EaseOut }, () => {
        this.bounceScale = 1.05;
      });
    }, 300);
    setTimeout(() => {
      animateTo({ duration: 100 }, () => {
        this.bounceScale = 1;
      });
    }, 450);
  };

  aboutToAppear(): void {
    emitter.on(CartEntryView.EVENT_BOUNCE, this.onBounce);
  }

  aboutToDisappear(): void {
    emitter.off(CartEntryView.EVENT_BOUNCE, this.onBounce);
  }

  build() {
    RelativeContainer() {
      Image($r('app.media.ic_cart'))
        .width(24)
        .height(24)
        .id('iv_cart')
        .objectFit(ImageFit.Contain)
        .fillColor(this.iconColor)
        .scale({ x: this.bounceScale, y: this.bounceScale })
        .alignRules({
          top: { anchor: '__container__', align: VerticalAlign.Top },
          bottom: { anchor: '__container__', align: VerticalAlign.Bottom }
        })

      if (this.totalCount() > 0) {
        Text(this.totalCount() > 99 ? '99+' : `${this.totalCount()}`)
          .height(13)
          .fontSize(10)
          .width('auto')
          .minFontSize(8)
          .borderRadius(6)
          .margin({ left: -10 })
          .fontColor(Color.White)
          .textAlign(TextAlign.Center)
          .constraintSize({ minWidth: 13 })
          .backgroundColor($r('app.color.red_color'))
          .padding({ top: 1, bottom: 1, left: 2, right: 2 })
          .alignRules({
            top: { anchor: '__container__', align: VerticalAlign.Top },
            left: { anchor: 'iv_cart', align: HorizontalAlign.End }
          })
      }
    }
    .width(50)
    .height(30)
    .padding({ left: 10 })
    .onAreaChange((_old: Area, nw: Area) => {
      const gx = Number(nw.globalPosition.x);
      const gy = Number(nw.globalPosition.y);
      const w = Number(nw.width);
      const h = Number(nw.height);
      // 按 pageKey 注册本页终点，只有本页的 FlyToCartOverlay 会读取，跨页面互不覆盖
      CartTargetManager.setPageTarget(this.pageKey, gx + w / 2, gy + h / 2);
    })
    .onClick(() => AppRouter.toCartPage())
  }
}
