import { emitter } from '@kit.BasicServicesKit';
import { CartManager } from '../common/CartManager';
import { Commodity } from '../bean/ClassifyBean';

/**
 * @author weioule
 * @date 2026-11-28
 * 活鲜商品处理方式选择弹窗（全局覆盖层）
 *
 * 类似 FlyToCartOverlay 的设计：放在页面根 Stack 里，监听 emitter 事件。
 * 触发流程：
 *   AddCartButtonView 点击活鲜 → AppStorage.Set('live_fresh_commodity', commodity)
 *                                → emitter.emit('showLiveFreshSheet')
 *   LiveFreshSheetOverlay 收到事件 → 从 AppStorage 读 commodity → 显示蒙层 + Sheet
 *
 * 加购确定后发出 flyToCart 事件触发抛物线动画（复用现有飞行动画机制）
 */
@Component
export struct LiveFreshSheetOverlay {
  /** 是否显示弹窗（控制蒙层+整体可见性） */
  @State private showSheet: boolean = false;
  /** Sheet 滑入动画：true=在底部可见位置，false=在屏幕下方（滑出位置） */
  @State private sheetSlideIn: boolean = false;
  /** 蒙层渐显动画 */
  @State private maskFadeIn: boolean = false;
  /** 当前商品 */
  @State private commodity: Commodity | null = null;
  /** 选中的处理方式下标 */
  @State private selectedOptionIndex: number = 0;
  /** 购买数量 */
  @State private quantity: number = 1;

  private static readonly EVENT_SHOW: string = 'showLiveFreshSheet';
  private static readonly EVENT_FLY: string = 'flyToCart';
  private static readonly KEY_COMMODITY: string = 'live_fresh_commodity';

  aboutToAppear(): void {
    emitter.on(LiveFreshSheetOverlay.EVENT_SHOW, this.handleShow);
  }

  aboutToDisappear(): void {
    emitter.off(LiveFreshSheetOverlay.EVENT_SHOW, this.handleShow);
  }

  private handleShow = (_data: emitter.EventData): void => {
    const commodity = AppStorage.Get<Commodity>(LiveFreshSheetOverlay.KEY_COMMODITY);
    if (commodity == null) {
      return;
    }
    this.commodity = commodity;
    this.selectedOptionIndex = 0;
    this.quantity = commodity.minBuyQuantity > 0 ? commodity.minBuyQuantity : 1;
    // 先显示蒙层容器（Sheet 初始在屏幕下方），再 tick 里触发滑入+渐显动画
    this.sheetSlideIn = false;
    this.maskFadeIn = false;
    this.showSheet = true;
    setTimeout(() => {
      this.maskFadeIn = true;
      this.sheetSlideIn = true;
    }, 30);
  };

  private close(): void {
    // 先触发滑出+渐隐动画，再等动画完成后隐藏容器
    this.maskFadeIn = false;
    this.sheetSlideIn = false;
    setTimeout(() => {
      this.showSheet = false;
    }, 250);
  }

  private decreaseQty(): void {
    if (this.quantity > 1) {
      this.quantity--;
    }
  }

  private increaseQty(): void {
    this.quantity++;
  }

  private getSelectedOption(): string {
    if (!this.commodity || this.commodity.processingOptions.length === 0) {
      return '';
    }
    const idx = Math.min(this.selectedOptionIndex, this.commodity.processingOptions.length - 1);
    return this.commodity.processingOptions[idx];
  }

  private doConfirm(): void {
    if (!this.commodity) {
      this.close();
      return;
    }
    const option = this.getSelectedOption();
    const confirmQuantity = this.quantity;
    const img = this.commodity.commodityPic;
    const commodityId = this.commodity.commodityId;
    const sx = AppStorage.Get<number>('fly_src_x_' + commodityId) ?? 0;
    const sy = AppStorage.Get<number>('fly_src_y_' + commodityId) ?? 0;
    for (let i = 0; i < confirmQuantity; i++) {
      CartManager.addCommodity(this.commodity, option);
    }
    this.close();
    // 飞行动画
    if (sx > 0 && sy > 0) {
      AppStorage.SetOrCreate('fly_start_img', img);
      AppStorage.SetOrCreate('fly_start_x', sx);
      AppStorage.SetOrCreate('fly_start_y', sy);
      AppStorage.SetOrCreate('fly_start_w', AppStorage.Get<number>('fly_src_w_' + commodityId) ?? 40);
      AppStorage.SetOrCreate('fly_start_h', AppStorage.Get<number>('fly_src_h_' + commodityId) ?? 40);
      emitter.emit(LiveFreshSheetOverlay.EVENT_FLY, { data: true });
    }
  }

  build() {
    if (!this.showSheet || !this.commodity) {
      // 不显示时完全穿透，不放任何东西
      Stack()
        .width('100%')
        .height('100%')
        .backgroundColor(Color.Transparent)
        .hitTestBehavior(HitTestMode.None)
    } else {
      Stack({ alignContent: Alignment.Bottom }) {
        // 半透明蒙层（渐显动画）：与全项目统一 rgba(0,0,0,0.3)（#4D000000）
        Column() {}
          .width('100%')
          .height('100%')
          .backgroundColor('#4D000000')
          .opacity(this.maskFadeIn ? 1 : 0)
          .animation({ duration: 220, curve: Curve.EaseInOut })
          .onClick(() => {
            this.close();
          })

        // 底部 Sheet 卡片（从屏幕下方滑入）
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
                this.close();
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
                .fontSize(16)
                .fontColor(this.quantity > 1 ? '#333333' : '#CCCCCC')
                .width(30)
                .height(30)
                .textAlign(TextAlign.Center)
                .backgroundColor('#F5F5F5')
                .borderRadius({ topLeft: 6, bottomLeft: 6 })
                .onClick(() => {
                  this.decreaseQty();
                })

              Text(`${this.quantity}`)
                .fontSize(14)
                .fontColor('#222222')
                .width(40)
                .height(30)
                .textAlign(TextAlign.Center)

              Text('+')
                .fontSize(16)
                .fontColor('#333333')
                .width(30)
                .height(30)
                .textAlign(TextAlign.Center)
                .backgroundColor('#F5F5F5')
                .borderRadius({ topRight: 6, bottomRight: 6 })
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
            .width('calc(100% - 32vp)')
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
            .margin({ top: 8, bottom: 16 })
            .onClick(() => {
              this.doConfirm();
            })
        }
        .width('100%')
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 16, topRight: 16 })
        .align(Alignment.Bottom)
        .transform({ translateY: this.sheetSlideIn ? 0 : 1000 })
        .animation({ duration: 260, curve: Curve.EaseOut })
      }
      .width('100%')
      .height('100%')
      .hitTestBehavior(HitTestMode.Default)
    }
  }
}
