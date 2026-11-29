import { CartInfo, CartItem } from 'module_base/src/main/ets/bean/CartBean';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';

/**
 * @author weioule
 * @date 2026-11-29
 * 金额明细面板（购物车底部栏 / 凑单助手底部栏「全选与去结算中间区域」点击展开）：
 * 顶部商品缩略图左右滑动、商品金额/优惠共减/商品合计、包装费明细、配送费可展开明细。
 * 内嵌模式：直接作为面板 Column 返回，由页面底部结算栏 Column 内嵌在结算栏上方展开；
 * 结算栏本身始终白色、清晰、可点，彻底避开悬浮弹层的 hit-test 穿透问题。
 */
@Component
export struct PriceDetailSheetContent {
  /** 关闭面板 */
  onClose: () => void = () => {
  };
  /** 底部要露出的结算栏高度（实测）：遮罩只盖其上方列表区，面板停在结算栏上方 */
  bottomInset: number = 0;

  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  /** 基础包装费明细：费用 = 0 时折叠，点击主行展开；费用 > 0 时直接展示（忽略此状态） */
  @State packageExpanded: boolean = false;
  /** 基础配送费明细：费用 = 0 时折叠，点击主行展开；费用 > 0 时直接展示（忽略此状态） */
  @State deliveryExpanded: boolean = false;
  /** 面板滑入位移：初始在屏外底部（首帧即 off-screen，避免先看到固定高度再弹出） */
  @State panelOffset: number = MyApp.Size.screenHeight;
  /** 遮罩透明度 */
  @State maskOpacity: number = 0;

  /** 选中商品列表 */
  private selectedItems(): CartItem[] {
    let list: CartItem[] = [];
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      if (this.cartInfo.cartItems[i].checked) {
        list.push(this.cartInfo.cartItems[i]);
      }
    }
    return list;
  }

  /** 金额去掉多余的 0：11.80 → 11.8、125.00 → 125 */
  private formatPrice(amount: number): string {
    let parts: string[] = MoneyUtils.formattedAmount(amount).split('.');
    let decimal: string = parts[1].replace(/0+$/, '');
    return decimal.length > 0 ? `${parts[0]}.${decimal}` : parts[0];
  }

  /** 商品原价合计（划线价） */
  private originalAmount(): number {
    let total = 0;
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      let item = this.cartInfo.cartItems[i];
      if (item.checked) {
        total += item.oldPrice * item.quantity;
      }
    }
    return total;
  }

  /** 商品金额（按售价合计） */
  private goodsAmount(): number {
    return this.cartInfo.totalAmount;
  }

  /** 优惠共减（当前命中的满减） */
  private reduction(): number {
    let fr = this.cartInfo.currentFullReduction;
    return fr !== null ? fr.reductionAmount : 0;
  }

  /** 商品合计（商品金额 - 优惠共减，不含包装费、配送费） */
  private goodsTotal(): number {
    return this.goodsAmount() - this.reduction();
  }

  /** 包装费：有勾选商品收 0.6 元 */
  private packageFee(): number {
    return this.cartInfo.selectedItemCount > 0 ? 0.6 : 0;
  }

  /** 配送费：达到免配送门槛时为 0 */
  private deliveryFee(): number {
    if (this.cartInfo.selectedItemCount === 0) {
      return 0;
    }
    return this.cartInfo.totalAmount >= this.cartInfo.freeDeliveryThreshold ? 0 : this.cartInfo.deliveryFee;
  }

  build() {
    // Stack 模式（与项目成熟 BottomSheet 一致）：根 Stack 全屏，遮罩全屏压暗，面板 alignContent Bottom 从底部滑入。
    // 面板 margin bottom = bottomInset → 停在结算栏上方；结算栏在弹层之外、无覆盖物，触摸穿透可点。
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：全屏 0.3 压暗 + 点击关闭（面板以上区域）。Block 消费触摸、不穿透到下层列表
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.3)')
        .opacity(this.maskOpacity)
        .hitTestBehavior(HitTestMode.Block)
        .onClick(() => {
          this.onClose();
        })

      // 面板：白色大卡片，固定高度（不随内容撑高），内容区内部滚动
      Column() {
      // ===== 标题栏 =====
        Row() {
          Blank()
          Text('金额明细')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('[module_base].color.txt_color'))
          Blank()
          Text('✕')
            .fontSize(16)
            .fontColor($r('[module_base].color.txt_color_999'))
            .width(24)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.onClose();
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 4 })

        Text('实际金额请以确认订单页为准')
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_999'))
          .margin({ bottom: 12 })

        // ===== 内容区：直接撑开面板，高度自适应内容（展开配送费明细时面板跟着变高，不滚动） =====
        Column() {
        // ===== 卡片一：商品金额明细 =====
        Column() {
          // 顶部商品缩略图：左右滑动 + 右侧「共X件」（样式与确认订单页送达时间下方商品列表一致）
          Row() {
            // 左边：横向滚动缩略图
            Stack({ alignContent: Alignment.End }) {
              Scroll() {
                Row() {
                  ForEach(this.selectedItems(), (item: CartItem) => {
                    Stack({ alignContent: Alignment.BottomEnd }) {
                      Image(item.commodityPic)
                        .width(44)
                        .height(44)
                        .borderRadius(22)
                        .objectFit(ImageFit.Cover)
                        .backgroundColor($r('[module_base].color.white_f6'))

                      // 数量胶囊（图片右下角，红字白底浅粉）
                      Text(`x${item.quantity}`)
                        .fontSize(11)
                        .fontColor($r('[module_base].color.red_color'))
                        .backgroundColor('#ffe4ec')
                        .padding({ left: 5, right: 5, top: 1, bottom: 1 })
                        .borderRadius(8)
                        .margin({ right: 2, bottom: 2 })
                    }
                    .width(44)
                    .height(44)
                    .margin({ right: 8 })
                  }, (item: CartItem) => `${item.cartItemId.length > 0 ? item.cartItemId : item.commodityId}_${item.quantity}`)
                }
                .width('auto')
              }
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
              .width('100%')
              .height('100%')
              .align(Alignment.Start)

              // 右边缘白色渐变蒙层：滑出视口的缩略图逐渐化开成白底
              Column()
                .width(28)
                .height('100%')
                .linearGradient({
                  angle: 90,
                  colors: [
                    ['#00FFFFFF', 0.0],
                    ['#06FFFFFF', 0.2639],
                    ['#1AFFFFFF', 0.4861],
                    ['#4DFFFFFF', 0.6528],
                    ['#78FFFFFF', 0.75],
                    ['#ADFFFFFF', 0.8125],
                    ['#DEFFFFFF', 0.8611],
                    ['#FFFFFFFF', 1.0]
                  ]
                })
                .hitTestBehavior(HitTestMode.None)
            }
            .layoutWeight(1)
            .height(44)

            // 右边：共 X 件（竖排：共 / 数量 / 件，与目标图一致）
            Column({ space: 0 }) {
              Text('共')
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_999'))
              Text(String(this.cartInfo.totalCount))
                .fontSize(14)
                .fontColor($r('[module_base].color.txt_color_666'))
              Text('件')
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_999'))
            }
            .height(44)
            .justifyContent(FlexAlign.Center)
            .margin({ left: 8 })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          // 商品金额
          Row() {
            Text('商品金额')
              .fontSize(14)
              .fontColor($r('[module_base].color.txt_color'))
            Blank()
            Row({ space: 6 }) {
              if (this.originalAmount() > this.goodsAmount()) {
                Text(`¥${this.formatPrice(this.originalAmount())}`)
                  .fontSize(12)
                  .fontColor($r('[module_base].color.txt_color_999'))
                  .decoration({
                    color: $r('[module_base].color.txt_color_999'),
                    type: TextDecorationType.LineThrough
                  })
              }
              Text(`¥${this.formatPrice(this.goodsAmount())}`)
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('[module_base].color.txt_color'))
            }
            .alignItems(VerticalAlign.Bottom)
          }
          .width('100%')
          .margin({ top: 14 })

          // 优惠共减
          if (this.reduction() > 0) {
            Row() {
              Text('优惠共减')
                .fontSize(14)
                .fontColor($r('[module_base].color.txt_color'))
              Blank()
              Text(`-¥${this.formatPrice(this.reduction())}`)
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('[module_base].color.red_color'))
            }
            .width('100%')
            .margin({ top: 10 })

            // 活动立减
            Row() {
              Stack() {
                Text('惠')
                  .fontSize(10)
                  .fontColor(Color.White)
              }
              .width(16)
              .height(16)
              .borderRadius(3)
              .backgroundColor($r('[module_base].color.red_color'))
              .margin({ right: 6 })

              Text('活动立减')
                .fontSize(13)
                .fontColor($r('[module_base].color.txt_color_666'))
              Blank()
              Text(`-¥${this.formatPrice(this.reduction())}`)
                .fontSize(14)
                .fontColor($r('[module_base].color.red_color'))
            }
            .width('100%')
            .margin({ top: 8 })
          }

          Divider()
            .strokeWidth(0.5)
            .color($r('[module_base].color.line_gray'))
            .margin({ top: 12, bottom: 12 })

          // 商品合计
          Row() {
            Row() {
              Text('商品合计')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('[module_base].color.txt_color'))
              Text('（不含包装费、配送费）')
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color_999'))
                .margin({ left: 2 })
            }
            Blank()
            Text(`¥${this.formatPrice(this.goodsTotal())}`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('[module_base].color.txt_color'))
          }
          .width('100%')
          .alignItems(VerticalAlign.Bottom)
        }
        .width('100%')
        .padding(14)
        .backgroundColor(Color.White)
        .borderRadius(12)

        // ===== 卡片二：包装费 / 配送费 =====
        Column() {
          // 包装费主行：始终显示（不管费用是否为 0）。
          // 费用 > 0 → 明细直接展示，主行无箭头、不可点；
          // 费用 = 0 → 明细折叠，主行右侧箭头、可点击展开（0 元查看明细）。
          Row() {
            Row({ space: 4 }) {
              Text('包装费')
                .fontSize(14)
                .fontColor($r('[module_base].color.txt_color'))
              Text('?')
                .fontSize(9)
                .fontColor($r('[module_base].color.txt_color_999'))
                .width(12)
                .height(12)
                .textAlign(TextAlign.Center)
                .borderRadius(6)
                .border({ width: 0.5, color: $r('[module_base].color.txt_color_999') })
            }
            Blank()
            Row({ space: 4 }) {
              Text(`¥${this.formatPrice(this.packageFee())}`)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('[module_base].color.txt_color'))
              // 仅费用 = 0 时显示箭头（可展开查看明细）
              if (this.packageFee() === 0) {
                Image(this.packageExpanded ? $r('app.media.ic_arrow_up_gray') : $r('app.media.ic_arrow_down_gray'))
                  .width(14)
                  .height(14)
              }
            }
            .alignItems(VerticalAlign.Bottom)
          }
          .width('100%')
          .onClick(() => {
            // 仅费用 = 0 时可点（费用 > 0 时明细已直接展开）
            if (this.packageFee() === 0) {
              this.packageExpanded = !this.packageExpanded;
            }
          })

          // 基础包装费明细：费用 > 0 直接展示；费用 = 0 仅 packageExpanded 时展示
          if (this.packageFee() > 0 || this.packageExpanded) {
            Row() {
              Text('基础包装费')
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_666'))
              Blank()
              Text(`¥${this.formatPrice(this.packageFee())}`)
                .fontSize(13)
                .fontColor($r('[module_base].color.txt_color_666'))
            }
            .width('100%')
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .margin({ top: 10 })
            .backgroundColor($r('[module_base].color.white_f6'))
            .borderRadius(8)
          }

          // 配送费主行：始终显示（不管费用是否为 0）。
          // 费用 > 0 → 明细直接展示，主行无箭头、不可点；
          // 费用 = 0（满免配送门槛 / 无勾选）→ 明细折叠，主行右侧箭头、可点击展开。
          Row() {
            Row({ space: 4 }) {
              Text('配送费')
                .fontSize(14)
                .fontColor($r('[module_base].color.txt_color'))
              Text('?')
                .fontSize(9)
                .fontColor($r('[module_base].color.txt_color_999'))
                .width(12)
                .height(12)
                .textAlign(TextAlign.Center)
                .borderRadius(6)
                .border({ width: 0.5, color: $r('[module_base].color.txt_color_999') })
            }
            Blank()
            Row({ space: 4 }) {
              Text(`¥${this.formatPrice(this.deliveryFee())}`)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('[module_base].color.txt_color'))
              // 仅费用 = 0 时显示箭头（可展开查看明细）
              if (this.deliveryFee() === 0) {
                Image(this.deliveryExpanded ? $r('app.media.ic_arrow_up_gray') : $r('app.media.ic_arrow_down_gray'))
                  .width(14)
                  .height(14)
              }
            }
            .alignItems(VerticalAlign.Bottom)
          }
          .width('100%')
          .margin({ top: 14 })
          .onClick(() => {
            // 仅费用 = 0 时可点（费用 > 0 时明细已直接展开）
            if (this.deliveryFee() === 0) {
              this.deliveryExpanded = !this.deliveryExpanded;
            }
          })

          // 基础配送费明细：费用 > 0 直接展示；费用 = 0 仅 deliveryExpanded 时展示
          if (this.deliveryFee() > 0 || this.deliveryExpanded) {
            Row() {
              Text('基础配送费')
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_666'))
              Blank()
              Text(`¥${this.formatPrice(this.deliveryFee())}`)
                .fontSize(13)
                .fontColor($r('[module_base].color.txt_color_666'))
            }
            .width('100%')
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .margin({ top: 10 })
            .backgroundColor($r('[module_base].color.white_f6'))
            .borderRadius(8)
          }
        }
        .width('100%')
        .padding(14)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .margin({ top: 10 })
        }
        .width('100%')
    }
    .width('100%')
    // 固定高度：已把配送费明细(40)预算进去，展开时面板总高不变、仅卡片内显隐
    .height(500)
    .padding({ left: 12, right: 12, bottom: 16 })
    .backgroundColor($r('[module_base].color.bg_color'))
    // 顶部圆角与常规底部弹框一致（20）
    .borderRadius({ topLeft: 20, topRight: 20 })
    .clip(true)
    // 面板从底部上滑动画（根 Stack 已裁到结算栏上缘，面板 alignContent Bottom 自然停在结算栏上方）
    .translate({ y: this.panelOffset })
    }
    .width('100%')
    // 贴顶定位 + 高度=bottomInset（结算栏顶部全局 Y 坐标）：容器从屏顶盖到结算栏上缘，面板停在结算栏上方
    .position({ x: 0, y: 0 })
    .height(this.bottomInset)
    .clip(true)
    .onAppear(() => {
      this.maskOpacity = 0;
      this.panelOffset = MyApp.Size.screenHeight;
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.maskOpacity = 1;
        this.panelOffset = 0;
      });
    })
  }
}
