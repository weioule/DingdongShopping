import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';

/**
 * @author weioule
 * @date 2025-11-05
 * 空购物车视图
 */
@Component
export struct EmptyCartView {
  build() {
    Column() {
      // 空购物车图标 - 用 Stack + Text 模拟
      Stack() {
        Column()
          .width(120)
          .height(120)
          .borderRadius(60)
          .backgroundColor($r('[module_base].color.white_f6'))
          .alignItems(HorizontalAlign.Center)
          .justifyContent(FlexAlign.Center)

        Text('🛒')
          .fontSize(48)
      }
      .width(120)
      .height(120)
      .margin({ top: 80 })

      // 提示文字
      Text('购物车空空如也')
        .fontSize(16)
        .fontColor($r('[module_base].color.txt_color_666'))
        .margin({ top: 20 })

      Text('快去挑选心仪的商品吧~')
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color_999'))
        .margin({ top: 8 })

      // 去逛逛按钮
      Stack() {
        Text('去逛逛')
          .fontSize(15)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
      }
      .width(140)
      .height(42)
      .margin({ top: 30 })
      .borderRadius(21)
      .linearGradient({
        angle: 90,
        colors: [
          ['#01c335', 0.0],
          ['#019c2a', 1.0],
        ]
      })
      .onClick(() => {
        ToastUtil.show('去逛逛功能开发中...');
      })
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
    .backgroundColor($r('[module_base].color.bg_color'))
  }
}
