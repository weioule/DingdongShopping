import { CartInfo } from 'module_base/src/main/ets/bean/CartBean';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { CartTargetManager } from 'module_base/src/main/ets/common/CartTargetManager';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';

/**
 * @author weioule
 * @date 2025-11-05
 * 购物车底部结算栏（项目样式：全选 + 合计 + 红色去结算胶囊）
 * @StorageProp('cartInfo') 单向订阅全局购物车，与 AddCartButtonView 一致的可靠模式
 */
@Component
export struct CartBottomBar {
  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  @Prop isEditing: boolean = false;
  /** 金额明细弹框是否打开：打开时红色箭头反转向下，关闭后回正向上。需 @Prop 才能响应父组件状态变化 */
  @Prop priceDetailOpen: boolean = false;
  /** 点击「全选与去结算中间区域」弹出金额明细 */
  onShowPriceDetail: () => void = () => {
  };

  build() {
    Row() {
      // 全选按钮
      Row() {
        this.CheckboxView()

        Text('全选')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color'))
          .margin({ left: 6 })
      }
      .alignItems(VerticalAlign.Center)
      .padding({ left: 12 })
      .onClick(() => {
        CartManager.toggleAllChecked();
      })

      Blank()

      if (!this.isEditing) {
        // 金额信息（点击「全选与去结算中间区域」弹出金额明细）
        Column() {
          Row() {
            Text('合计:')
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))

            Text('¥')
              .fontSize(11)
              .fontColor($r('[module_base].color.red_color'))
              .fontWeight(FontWeight.Bold)

            Text(MoneyUtils.formattedAmount(this.cartInfo.payAmount).split('.')[0])
              .fontSize(16)
              .fontColor($r('[module_base].color.red_color'))
              .fontWeight(FontWeight.Bold)

            Text('.' + MoneyUtils.formattedAmount(this.cartInfo.payAmount).split('.')[1])
              .fontSize(12)
              .fontColor($r('[module_base].color.red_color'))
              .fontWeight(FontWeight.Bold)

            // 已减金额（有满减优惠时显示，紧跟合计金额、箭头之前）
            if (this.cartInfo.currentFullReduction != null && this.cartInfo.currentFullReduction.reductionAmount > 0) {
              Text(`已减 ¥${MoneyUtils.formattedAmount(this.cartInfo.currentFullReduction.reductionAmount)}`)
                .fontSize(10)
                .fontColor($r('[module_base].color.red_color'))
                .margin({ left: 6, bottom: 2 })
            }

            // 红色箭头：弹框打开(priceDetailOpen)显示向下，关闭显示向上（条件渲染，不用rotate）
            Image(this.priceDetailOpen ? $r('app.media.ic_arrow_down_red') : $r('app.media.ic_arrow_up_red'))
              .width(12)
              .height(12)
              .margin({ left: 4, bottom: 2 })
          }
          .alignItems(VerticalAlign.Bottom)

          // 第二行：包装费 + 配送费状态（与叮咚结算栏一致：包装费¥0.6 | 免配送费）
          if (this.cartInfo.selectedItemCount === 0) {
            Text('请选择要结算的商品')
              .fontSize(10)
              .fontColor($r('[module_base].color.txt_color_999'))
              .margin({ top: 2 })
          } else {
            Row({ space: 4 }) {
              Text(`包装费 ¥${MoneyUtils.formattedAmount(0.6)}`)
                .fontSize(10)
                .fontColor($r('[module_base].color.txt_color_999'))
              Text('|')
                .fontSize(10)
                .fontColor($r('[module_base].color.txt_color_999'))
              if (this.cartInfo.needForFreeDelivery > 0) {
                Text(`还差 ¥${MoneyUtils.formattedAmount(this.cartInfo.needForFreeDelivery)} 免配送费`)
                  .fontSize(10)
                  .fontColor($r('[module_base].color.txt_color_999'))
              } else {
                Text('免配送费')
                  .fontSize(10)
                  .fontColor($r('[module_base].color.green_color'))
              }
            }
            .alignItems(VerticalAlign.Center)
            .margin({ top: 2 })
          }
        }
        .alignItems(HorizontalAlign.End)
        .padding({ right: 10 })
        .onClick(() => {
          if (this.cartInfo.selectedItemCount > 0) {
            this.onShowPriceDetail();
          }
        })

        // 去结算按钮（红色胶囊）
        Stack() {
          Text(`去结算(${this.cartInfo.totalCount})`)
            .fontSize(14)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
        }
        .height(35)
        .padding({ left: 5, right: 5 })
        .borderRadius(22)
        .linearGradient({
          angle: 90,
          colors: [
            ['#ff6b35', 0.0],
            ['#ff4444', 1.0],
          ]
        })
        .margin({ right: 12 })
        .opacity(this.cartInfo.selectedItemCount > 0 ? 1 : 0.5)
        .onClick(() => {
          if (this.cartInfo.selectedItemCount === 0) {
            ToastUtil.show('请选择要结算的商品');
          } else {
            AppRouter.toConfirmOrderPage();
          }
        })

      } else {
        // 管理模式：删除按钮
        Stack() {
          Text(`删除(${this.cartInfo.selectedItemCount})`)
            .fontSize(15)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
        }
        .height(44)
        .padding({ left: 24, right: 24 })
        .borderRadius(22)
        .backgroundColor($r('[module_base].color.red_color'))
        .margin({ right: 12 })
        .opacity(this.cartInfo.selectedItemCount > 0 ? 1 : 0.5)
        .onClick(() => {
          if (this.cartInfo.selectedItemCount > 0) {
            CartManager.removeChecked();
            ToastUtil.show('已删除选中商品');
          }
        })
      }
    }
    .width('100%')
    .height(50)
    .backgroundColor(Color.White)
    .alignItems(VerticalAlign.Center)
    .border({
      width: { top: 0.5 },
      color: $r('[module_base].color.line_gray')
    })
    // 注册购物车主页面抛物线终点：结算栏红色胶囊中心（视觉上的"购物车"锚点）
    .onAreaChange((_old: Area, nw: Area) => {
      const gx = Number(nw.globalPosition.x);
      const gy = Number(nw.globalPosition.y);
      const w = Number(nw.width);
      const h = Number(nw.height);
      CartTargetManager.setPageTarget('cart', gx + w - 70, gy + h / 2);
    })
  }

  /** 全选勾选框（无参 @Builder：直接读 this.cartInfo，避免按值传参不刷新的坑） */
  @Builder
  CheckboxView() {
    Stack() {
      if (this.cartInfo.isAllChecked) {
        Stack()
          .width(20)
          .height(20)
          .borderRadius(10)
          .linearGradient({
            angle: 90,
            colors: [
              ['#01c335', 0.0],
              ['#019c2a', 1.0],
            ]
          })
        Text('✓')
          .fontSize(12)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
      } else {
        Stack()
          .width(20)
          .height(20)
          .borderRadius(10)
          .backgroundColor(Color.White)
          .border({
            width: 1,
            color: $r('[module_base].color.line_gray'),
            radius: 10
          })
      }
    }
    .width(20)
    .height(20)
  }
}
