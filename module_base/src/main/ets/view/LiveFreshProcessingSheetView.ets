import { Commodity } from '../bean/ClassifyBean';
import { CartManager } from '../common/CartManager';
import { emitter } from '@kit.BasicServicesKit';

/**
 * @author weioule
 * @date 2026-11-28
 * 活鲜商品宰杀处理方式选择弹窗
 * 点击确定后自动执行加购并触发 flyToCart 事件
 */
@Component
export struct LiveFreshProcessingSheetView {
  /** 当前商品 */
  commodity: Commodity = new Commodity();
  /** 弹窗关闭回调 */
  onClose: () => void = () => {};
  /** 加购成功回调（用于触发飞行动画等） */
  onConfirm: () => void = () => {};

  @State private selectedOptionIndex: number = 0;
  @State private quantity: number = 1;

  aboutToAppear(): void {
    // 默认选第一个处理方式
    if (this.commodity.processingOptions.length > 0) {
      this.selectedOptionIndex = 0;
    }
    // 起购数量
    this.quantity = this.commodity.minBuyQuantity > 0 ? this.commodity.minBuyQuantity : 1;
  }

  private getSelectedOption(): string {
    if (this.commodity.processingOptions.length === 0) {
      return '';
    }
    const idx = Math.min(this.selectedOptionIndex, this.commodity.processingOptions.length - 1);
    return this.commodity.processingOptions[idx];
  }

  private decreaseQty(): void {
    if (this.quantity > 1) {
      this.quantity--;
    }
  }

  private increaseQty(): void {
    this.quantity++;
  }

  private doAddToCart(): void {
    const option = this.getSelectedOption();
    // 按选择的数量加购（循环调用 addCommodity，每次数量+1）
    for (let i = 0; i < this.quantity; i++) {
      CartManager.addCommodity(this.commodity, option);
    }
    this.onConfirm();
    this.onClose();
  }

  build() {
    Column() {
      // 头部标题 + 关闭
      Row() {
        Text('选择处理方式')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.txt_color'))
        Blank()
        Text('✕')
          .fontSize(16)
          .fontColor($r('[module_base].color.txt_color_999'))
          .padding({ left: 12, top: 2, bottom: 2 })
          .onClick(() => {
            this.onClose();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 22, bottom: 12 })

      // 商品信息行
      Row({ space: 10 }) {
        Image(this.commodity.commodityPic)
          .width(68)
          .height(68)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)

        Column({ space: 4 }) {
          Text(this.commodity.commodityName)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('[module_base].color.txt_color'))
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')

          Text(this.commodity.commoditySpec)
            .fontSize(11)
            .fontColor($r('[module_base].color.txt_color_999'))

          Row() {
            Text('¥' + this.commodity.price.toFixed(1))
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF3B30')
            if (this.commodity.oldPrice > this.commodity.price) {
              Text('¥' + this.commodity.oldPrice.toFixed(1))
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color_999'))
                .decoration({ type: TextDecorationType.LineThrough })
                .margin({ left: 4 })
            }
          }
          .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 16 })

      Divider()
        .color('#F0F0F0')
        .padding({ left: 16, right: 16 })

      // 购买数量
      Row() {
        Text('购买数量')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))
        Blank()
        Row({ space: 0 }) {
          Text('−')
            .fontSize(18)
            .fontColor(this.quantity > 1 ? '#333333' : '#CCCCCC')
            .width(32)
            .height(32)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.decreaseQty();
            })

          Text(`${this.quantity}`)
            .fontSize(14)
            .fontColor($r('[module_base].color.txt_color'))
            .width(40)
            .height(32)
            .textAlign(TextAlign.Center)

          Text('+')
            .fontSize(18)
            .fontColor('#333333')
            .width(32)
            .height(32)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.increaseQty();
            })
        }
        .alignItems(VerticalAlign.Center)
        .borderWidth({ left: 1, right: 1 })
        .borderColor('#E5E5E5')
        .borderRadius(4)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      // 处理方式
      Column({ space: 10 }) {
        Text('处理方式')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))
          .width('100%')
          .margin({ bottom: 2 })

        ForEach(this.commodity.processingOptions, (option: string, index: number) => {
          Row() {
            Row() {
              Stack({ alignContent: Alignment.Center }) {
                Row()
                  .width(18)
                  .height(18)
                  .borderRadius(9)
                  .borderWidth(1.5)
                  .borderColor(this.selectedOptionIndex === index ? '#019C2A' : '#CCCCCC')
                if (this.selectedOptionIndex === index) {
                  Row()
                    .width(10)
                    .height(10)
                    .borderRadius(5)
                    .backgroundColor('#019C2A')
                }
              }
              .width(18)
              .height(18)

              Text(option)
                .fontSize(13)
                .fontColor(this.selectedOptionIndex === index ? '#019C2A' : '#333333')
                .margin({ left: 10 })
            }
            .alignItems(VerticalAlign.Center)

            Blank()

            if (this.selectedOptionIndex === index) {
              Text('已选')
                .fontSize(10)
                .fontColor('#019C2A')
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .backgroundColor('#E5F7E8')
                .borderRadius(8)
            }
          }
          .width('100%')
          .padding({ left: 12, right: 12, top: 10, bottom: 10 })
          .borderRadius(8)
          .backgroundColor(this.selectedOptionIndex === index ? '#F5FBF6' : '#F7F7F7')
          .borderWidth(1)
          .borderColor(this.selectedOptionIndex === index ? '#019C2A' : 'transparent')
          .onClick(() => {
            this.selectedOptionIndex = index;
          })
        }, (option: string, index: number) => `processing_${index}_${option}`)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 16 })

      // 确定按钮
      Button('确定')
        .width('100%')
        .height(44)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.White)
        .borderRadius(22)
        .linearGradient({
          angle: 90,
          colors: [
            ['#01C335', 0.0],
            ['#019C2A', 1.0]
          ]
        })
        .margin({ left: 16, right: 16, top: 8, bottom: 16 })
        .onClick(() => {
          this.doAddToCart();
        })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius({ topLeft: 16, topRight: 16 })
  }
}
