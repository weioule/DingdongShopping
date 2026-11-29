import { CartItem } from 'module_base/src/main/ets/bean/CartBean';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { QuantitySelector } from './QuantitySelector';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';

/**
 * @author weioule
 * @date 2025-11-05
 * 购物车商品条目（项目样式：圆角卡片 + 勾选框 + 图片角标 + 价格/数量）
 */
@Component
export struct CartItemView {
  @Prop item: CartItem = new CartItem();
  @Prop showCheckbox: boolean = true;
  @Prop isEditing: boolean = false;

  build() {
    Row() {
      // 复选框
      if (this.showCheckbox) {
        Stack() {
          if (this.item.checked) {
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
        .margin({ right: 10 })
        .onClick(() => {
          // 编辑模式下也允许勾选（用于选择要删除/移入收藏的商品）
          CartManager.toggleItemChecked(this.item.cartItemId);
        })
      }

      // 商品图片（带角标）
      Stack({ alignContent: Alignment.TopStart }) {
        Image(this.item.commodityPic)
          .width(90)
          .height(90)
          .borderRadius(10)
          .objectFit(ImageFit.Cover)
          .backgroundColor($r('[module_base].color.white_f6'))

        if (this.item.discountTag === '冷藏') {
          Text('冷藏')
            .fontSize(9)
            .fontColor(Color.White)
            .backgroundColor('#4a90d9')
            .padding({ left: 4, right: 4, top: 1, bottom: 1 })
            .borderRadius({ topLeft: 10, bottomRight: 10 })
        }
      }
      .width(90)
      .height(90)

      // 商品信息
      Column() {
        // 商品名称（可带红色前缀标签）
        Row() {
          if (this.showNameTag()) {
            Text(this.item.discountTag)
              .fontSize(9)
              .fontColor(Color.White)
              .backgroundColor($r('[module_base].color.red_color'))
              .padding({ left: 4, right: 4, top: 1, bottom: 1 })
              .borderRadius(3)
              .margin({ right: 4 })
          }

          Text(this.item.commodityName)
            .fontSize(15)
            .fontColor($r('[module_base].color.txt_color'))
            .fontWeight(FontWeight.Medium)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
        }
        .width('100%')

        // 副标题（如：近半年买过3次）
        if (this.item.commoditySubName.length > 0) {
          Text(this.item.commoditySubName)
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_999'))
            .margin({ top: 4 })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
        }

        // 活鲜处理方式标签（如：宰杀处理）
        if (this.item.isLiveFresh && this.item.processingOption.length > 0) {
          Text('处理方式：' + this.item.processingOption)
            .fontSize(11)
            .fontColor('#019C2A')
            .margin({ top: 3 })
            .padding({ left: 6, right: 6, top: 1, bottom: 1 })
            .backgroundColor('#E5F7E8')
            .borderRadius(4)
        }

        // 规格标签（如：8个 家庭装）——同商品不同规格各自独立，需显式区分
        if (this.item.skuOption.length > 0) {
          Text('规格：' + this.item.skuOption)
            .fontSize(11)
            .fontColor('#019C2A')
            .margin({ top: 3 })
            .padding({ left: 6, right: 6, top: 1, bottom: 1 })
            .backgroundColor('#E5F7E8')
            .borderRadius(4)
        }

        // 降价提醒（如：比加入时降价¥1）
        if (this.item.discountTag.indexOf('降价') >= 0) {
          Text(this.item.discountTag)
            .fontSize(11)
            .fontColor($r('[module_base].color.red_color'))
            .margin({ top: 3 })
            .width('100%')
        }

        Blank()

        // 价格和数量选择器
        Row() {
          this.PriceRow()

          QuantitySelector({
            item: this.item,
            isEditing: this.isEditing
          })
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom)
      }
      .layoutWeight(1)
      .height(90)
      .margin({ left: 10 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 12, bottom: 12 })
    .backgroundColor(Color.White)
    // 整卡点击进入商详；勾选框、数量步进器自身消费点击，不受影响
    .onClick(() => {
      AppRouter.toCommodityDetailPage(this.item.commodityId);
    })
  }

  /** 是否显示名称前缀红标签（如：品质之爱） */
  private showNameTag(): boolean {
    if (this.item.discountTag.length === 0) {
      return false;
    }
    if (this.item.discountTag === '冷藏') {
      return false;
    }
    if (this.item.discountTag.indexOf('降价') >= 0 || this.item.discountTag.indexOf('折') >= 0) {
      return false;
    }
    return true;
  }

  /** 价格行：¥22.8 ¥25.9 /盒 */
  @Builder
  PriceRow() {
    Row() {
      Text('¥')
        .fontSize(11)
        .fontColor($r('[module_base].color.red_color'))
        .fontWeight(FontWeight.Bold)
      Text(MoneyUtils.formattedAmount(this.item.price).split('.')[0])
        .fontSize(18)
        .fontColor($r('[module_base].color.red_color'))
        .fontWeight(FontWeight.Bold)
      Text('.' + MoneyUtils.formattedAmount(this.item.price).split('.')[1])
        .fontSize(11)
        .fontColor($r('[module_base].color.red_color'))
        .fontWeight(FontWeight.Bold)

      if (this.item.oldPrice > this.item.price) {
        Text('¥' + MoneyUtils.formattedAmount(this.item.oldPrice))
          .fontSize(10)
          .fontColor($r('[module_base].color.txt_color_999'))
          .decoration({
            color: $r('[module_base].color.txt_color_999'),
            type: TextDecorationType.LineThrough
          })
          .margin({ left: 3 })
      }

      if (this.item.commodityUnit.length > 0) {
        Text('/' + this.item.commodityUnit)
          .fontSize(10)
          .fontColor($r('[module_base].color.txt_color_999'))
      }
    }
    .layoutWeight(1)
    .alignItems(VerticalAlign.Bottom)
  }
}
