import { emitter } from '@kit.BasicServicesKit';
import { CartManager } from '../common/CartManager';
import { Commodity } from '../bean/ClassifyBean';

/**
 * @author weioule
 * @date 2026-11-28
 * 规格选择弹窗（全局覆盖层）
 *
 * 商品同时有「多规格」和「活鲜处理」时，合并在一个弹窗里让用户选完一次确认。
 * 触发流程：
 *   AddCartButtonView 点击 → AppStorage.Set('sku_select_commodity', commodity)
 *                           → emitter.emit('showSkuSelect')
 *   SkuSelectOverlay 收到事件 → 从 AppStorage 读商品 → 显示弹窗
 *   确定后 CartManager.addCommodity(commodity, processingOption, skuOption)
 */
@Component
export struct SkuSelectOverlay {
  @State private showSheet: boolean = false;
  @State private sheetSlideIn: boolean = false;
  @State private maskFadeIn: boolean = false;
  @State private commodity: Commodity | null = null;
  @State private selectedSkuIndex: number = 0;
  @State private selectedProcessingIndex: number = 0;
  @State private quantity: number = 1;
  private static readonly EVENT_SHOW: string = 'showSkuSelect';
  private static readonly KEY_COMMODITY: string = 'sku_select_commodity';

  aboutToAppear(): void {
    emitter.on(SkuSelectOverlay.EVENT_SHOW, this.handleShow);
  }

  aboutToDisappear(): void {
    emitter.off(SkuSelectOverlay.EVENT_SHOW, this.handleShow);
  }

  private handleShow = (_data: emitter.EventData): void => {
    const commodity = AppStorage.Get<Commodity>(SkuSelectOverlay.KEY_COMMODITY);
    if (commodity == null) {
      return;
    }
    this.commodity = commodity;
    // 回显：详情页横向规格列表当前选中的下标
    const initIndex = AppStorage.Get<number>('sku_select_index') ?? 0;
    this.selectedSkuIndex = Math.max(0, Math.min(initIndex, Math.max(commodity.skuOptions.length - 1, 0)));
    this.selectedProcessingIndex = 0;
    this.quantity = commodity.minBuyQuantity > 0 ? commodity.minBuyQuantity : 1;
    this.sheetSlideIn = false;
    this.maskFadeIn = false;
    this.showSheet = true;
    setTimeout(() => {
      this.maskFadeIn = true;
      this.sheetSlideIn = true;
    }, 30);
  };

  private close(): void {
    this.maskFadeIn = false;
    this.sheetSlideIn = false;
    setTimeout(() => {
      this.showSheet = false;
    }, 250);
  }

  private getSelectedSku(): string {
    if (!this.commodity || this.commodity.skuOptions.length === 0) {
      return '';
    }
    const idx = Math.min(this.selectedSkuIndex, this.commodity.skuOptions.length - 1);
    return this.commodity.skuOptions[idx];
  }

  private getSelectedProcessing(): string {
    if (!this.commodity || this.commodity.processingOptions.length === 0) {
      return '';
    }
    const idx = Math.min(this.selectedProcessingIndex, this.commodity.processingOptions.length - 1);
    return this.commodity.processingOptions[idx];
  }

  /** 安全读取第 index 个规格的价格增量（ForEach 闭包内 this.commodity 会被判定可能为 null） */
  private skuDeltaOf(index: number): number {
    if (this.commodity == null || this.commodity.skuDeltas.length <= index) {
      return 0;
    }
    return this.commodity.skuDeltas[index];
  }

  private getCurrentPrice(): number {
    if (!this.commodity) {
      return 0;
    }
    let price = this.commodity.price;
    if (this.commodity.skuDeltas.length > this.selectedSkuIndex) {
      price += this.commodity.skuDeltas[this.selectedSkuIndex];
    }
    return price;
  }

  private doConfirm(): void {
    if (!this.commodity) {
      this.close();
      return;
    }
    const skuOption = this.getSelectedSku();
    const processingOption = this.getSelectedProcessing();
    const confirmQuantity = this.quantity;
    const img = this.commodity.commodityPic;
    const commodityId = this.commodity.commodityId;
    const sx = AppStorage.Get<number>('fly_src_x_' + commodityId) ?? 0;
    const sy = AppStorage.Get<number>('fly_src_y_' + commodityId) ?? 0;

    for (let i = 0; i < confirmQuantity; i++) {
      CartManager.addCommodity(this.commodity, processingOption, skuOption);
    }
    this.close();

    // 触发抛物线飞行动画
    if (sx > 0 && sy > 0) {
      AppStorage.SetOrCreate('fly_start_img', img);
      AppStorage.SetOrCreate('fly_start_x', sx);
      AppStorage.SetOrCreate('fly_start_y', sy);
      AppStorage.SetOrCreate('fly_start_w', AppStorage.Get<number>('fly_src_w_' + commodityId) ?? 40);
      AppStorage.SetOrCreate('fly_start_h', AppStorage.Get<number>('fly_src_h_' + commodityId) ?? 40);
      emitter.emit('flyToCart', { data: true });
    }
  }

  build() {
    if (!this.showSheet || !this.commodity) {
      Stack().width('100%').height('100%').backgroundColor(Color.Transparent).hitTestBehavior(HitTestMode.None);
    } else {
      Stack({ alignContent: Alignment.Bottom }) {
        // 蒙层：与全项目统一 rgba(0,0,0,0.3)（#4D000000）
        Column() {
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#4D000000')
        .opacity(this.maskFadeIn ? 1 : 0)
        .animation({ duration: 220, curve: Curve.EaseInOut })
        .onClick(() => {
          this.close();
        })

        Column() {
          Row() {
            Blank()
            Text('✕').fontSize(16).fontColor($r('[module_base].color.txt_color_999'))
              .padding({
                left: 12,
                right: 20,
                top: 10,
                bottom: 4
              })
              .onClick(() => {
                this.close();
              })
          }
          .width('100%')

          // 商品信息
          Row({ space: 10 }) {
            Image(this.commodity.commodityPic).width(68).height(68).borderRadius(8).objectFit(ImageFit.Cover)
            Column({ space: 4 }) {
              Text(this.commodity.commodityName)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('[module_base].color.txt_color'))
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width('100%')
              Text(this.commodity.commoditySpec).fontSize(11).fontColor($r('[module_base].color.txt_color_999'))
              Row() {
                Text('¥' + this.getCurrentPrice().toFixed(1))
                  .fontSize(16).fontWeight(FontWeight.Bold).fontColor('#FF3B30')
                if (this.commodity.oldPrice > this.getCurrentPrice()) {
                  Text('¥' + this.commodity.oldPrice.toFixed(1))
                    .fontSize(11).fontColor($r('[module_base].color.txt_color_999'))
                    .decoration({ type: TextDecorationType.LineThrough }).margin({ left: 4 })
                }
              }.margin({ top: 2 })
            }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          }
          .width('100%').padding({ left: 16, right: 16, bottom: 12 })

          Divider().color('#F0F0F0').padding({ left: 16, right: 16 })

          Scroll() {
            Column({ space: 0 }) {
              // 规格选择（活鲜商品只选处理方式，不与规格同时出现）
              if (!this.commodity.isLiveFresh && this.commodity.skuOptions.length > 0) {
                Text('规格')
                  .fontSize(14)
                  .fontColor($r('[module_base].color.txt_color'))
                  .width('100%')
                  .padding({
                    left: 16,
                    right: 16,
                    top: 16,
                    bottom: 8
                  })
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(this.commodity.skuOptions, (option: string, index: number) => {
                    Text(option + (this.skuDeltaOf(index) !== 0 ? ('  +¥' + this.skuDeltaOf(index)) : ''))
                      .fontSize(12)
                      .fontColor(this.selectedSkuIndex === index ? '#019C2A' : '#333333')
                      .padding({
                        left: 12,
                        right: 12,
                        top: 7,
                        bottom: 7
                      })
                      .margin({ right: 8, bottom: 8 })
                      .backgroundColor(this.selectedSkuIndex === index ? '#F5FBF6' : '#F7F7F7')
                      .borderRadius(6)
                      .borderWidth(1)
                      .borderColor(this.selectedSkuIndex === index ? '#019C2A' : 'transparent')
                      .onClick(() => {
                        this.selectedSkuIndex = index;
                      })
                  }, (option: string, index: number) => `sku_${index}_${option}`)
                }
                .width('100%')
                .padding({ left: 16, right: 16 })
              }

              // 活鲜处理方式
              if (this.commodity.isLiveFresh && this.commodity.processingOptions.length > 0) {
                Text('处理方式')
                  .fontSize(14)
                  .fontColor($r('[module_base].color.txt_color'))
                  .width('100%')
                  .padding({
                    left: 16,
                    right: 16,
                    top: 12,
                    bottom: 8
                  })
                Column({ space: 8 }) {
                  ForEach(this.commodity.processingOptions, (option: string, index: number) => {
                    Row() {
                      Row() {
                        Stack({ alignContent: Alignment.Center }) {
                          Row()
                            .width(18)
                            .height(18)
                            .borderRadius(9)
                            .borderWidth(1.5)
                            .borderColor(this.selectedProcessingIndex === index ? '#019C2A' : '#CCCCCC')
                          if (this.selectedProcessingIndex === index) {
                            Row().width(10).height(10).borderRadius(5).backgroundColor('#019C2A')
                          }
                        }.width(18).height(18)

                        Text(option).fontSize(13)
                          .fontColor(this.selectedProcessingIndex === index ? '#019C2A' : '#333333')
                          .margin({ left: 10 })
                      }.alignItems(VerticalAlign.Center)

                      Blank()
                      if (this.selectedProcessingIndex === index) {
                        Text('已选')
                          .fontSize(10)
                          .fontColor('#019C2A')
                          .padding({
                            left: 6,
                            right: 6,
                            top: 2,
                            bottom: 2
                          })
                          .backgroundColor('#E5F7E8')
                          .borderRadius(8)
                      }
                    }
                    .width('100%')
                    .padding({
                      left: 12,
                      right: 12,
                      top: 10,
                      bottom: 10
                    })
                    .borderRadius(8)
                    .backgroundColor(this.selectedProcessingIndex === index ? '#F5FBF6' : '#F7F7F7')
                    .borderWidth(1)
                    .borderColor(this.selectedProcessingIndex === index ? '#019C2A' : 'transparent')
                    .onClick(() => {
                      this.selectedProcessingIndex = index;
                    })
                  }, (option: string, index: number) => `proc_${index}_${option}`)
                }
                .width('100%').padding({ left: 16, right: 16 })
              }

              // 数量
              Row() {
                Text('购买数量').fontSize(14).fontColor($r('[module_base].color.txt_color'))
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
                      if (this.quantity > 1) {
                        this.quantity--;
                      }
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
                      this.quantity++;
                    })
                }
                .alignItems(VerticalAlign.Center)
                .borderWidth(1).borderColor('#E5E5E5').borderRadius(6)
              }
              .width('100%')
              .padding({
                left: 16,
                right: 16,
                top: 16,
                bottom: 16
              })
            }
          }
          .constraintSize({ maxHeight: 420 })
          .scrollBar(BarState.Off)

          // 确定按钮
          Button('确定  ¥' + (this.getCurrentPrice() * this.quantity).toFixed(1))
            .width('calc(100% - 32vp)')
            .height(44)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .borderRadius(22)
            .linearGradient({ angle: 90, colors: [['#01C335', 0.0], ['#019C2A', 1.0]] })
            .margin({ top: 8, bottom: 16 })
            .onClick(() => {
              this.doConfirm();
            })
        }
        .width('100%')
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 16, topRight: 16 })
        .transform({ translateY: this.sheetSlideIn ? 0 : 1000 })
        .animation({ duration: 260, curve: Curve.EaseOut })
      }
      .width('100%').height('100%').hitTestBehavior(HitTestMode.Default)
    }
  }
}
