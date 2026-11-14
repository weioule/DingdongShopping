import { CartInfo } from 'module_base/src/main/ets/bean/CartBean';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';

/**
 * @author weioule
 * @date 2025-11-05
 * 购物车底部结算栏（叮咚买菜样式：全选 + 合计 + 红色去结算胶囊）
 * @StorageProp('cartInfo') 单向订阅全局购物车，与 AddCartButtonView 一致的可靠模式
 */
@Component
export struct CartBottomBar {
  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  @Prop isEditing: boolean = false;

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
        // 金额信息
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
              .fontSize(20)
              .fontColor($r('[module_base].color.red_color'))
              .fontWeight(FontWeight.Bold)

            Text('.' + MoneyUtils.formattedAmount(this.cartInfo.payAmount).split('.')[1])
              .fontSize(12)
              .fontColor($r('[module_base].color.red_color'))
              .fontWeight(FontWeight.Bold)
          }
          .alignItems(VerticalAlign.Bottom)

          // 配送费提示
          if (this.cartInfo.selectedItemCount === 0) {
            Text('请选择要结算的商品')
              .fontSize(10)
              .fontColor($r('[module_base].color.txt_color_999'))
              .margin({ top: 2 })
          } else if (this.cartInfo.needForFreeDelivery > 0) {
            Text(`还差 ¥${MoneyUtils.formattedAmount(this.cartInfo.needForFreeDelivery)} 免配送费`)
              .fontSize(10)
              .fontColor($r('[module_base].color.txt_color_999'))
              .margin({ top: 2 })
          } else {
            Text('已满足免配送费')
              .fontSize(10)
              .fontColor($r('[module_base].color.green_color'))
              .margin({ top: 2 })
          }
        }
        .alignItems(HorizontalAlign.End)
        .padding({ right: 10 })

        // 去结算按钮（红色胶囊）
        Stack() {
          Text(`去结算(${this.cartInfo.totalCount})`)
            .fontSize(15)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
        }
        .height(44)
        .padding({ left: 24, right: 24 })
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
    .height(56)
    .backgroundColor(Color.White)
    .alignItems(VerticalAlign.Center)
    .border({
      width: { top: 0.5 },
      color: $r('[module_base].color.line_gray')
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
