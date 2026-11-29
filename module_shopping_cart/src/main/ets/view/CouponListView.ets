import { CouponBean, CouponWallet, CartMockData } from '../bean/MockData';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';

/**
 * @author weioule
 * @date 2026-11-21
 * 优惠券列表（购物车标题栏「优惠券(N)」打开，半模态从底部弹起）：
 * 自带「优惠券」标题栏，内容为「省钱包」券包 + 当前可用券列表（支持展开明细）
 */
@Component
export struct CouponListView {
  /** 关闭弹框 */
  onClose: () => void = () => {
  };
  /** 去凑单：关闭本弹框并打开凑单助手 */
  onGotoShopping: () => void = () => {
  };

  private coupons: CouponBean[] = CartMockData.getCoupons();
  private wallet: CouponWallet = CartMockData.getCouponWallet();
  /** 已展开「详细信息」的券 id */
  @State expandedIds: string[] = [];

  private isExpanded(id: string): boolean {
    return this.expandedIds.indexOf(id) >= 0;
  }

  private toggleExpand(id: string): void {
    let next: string[] = this.expandedIds.slice();
    let index: number = next.indexOf(id);
    if (index >= 0) {
      next.splice(index, 1);
    } else {
      next.push(id);
    }
    this.expandedIds = next;
  }

  /** 使用限制：展开后拼接补充说明 */
  private descText(coupon: CouponBean): string {
    if (!this.isExpanded(coupon.id) || coupon.extraDesc.length === 0) {
      return coupon.desc;
    }
    return `${coupon.desc}\n${coupon.extraDesc}`;
  }

  build() {
    Column() {
      // 标题栏：标题居中，关闭按钮放标题右侧
      Stack() {
        Text('优惠券')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.txt_color'))

        Row() {
          Blank()

          Text('✕')
            .fontSize(16)
            .fontColor('#4D4D4D')
            .width(32)
            .height(32)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.onClose();
            })
        }
        .width('100%')
        .height(52)
        .padding({ right: 10 })
      }
      .width('100%')
      .height(52)
      .backgroundColor('#F7F7F7')

      // 内容
      // 注意：用 List 承载，不能放在 Scroll 里——内容不足一屏时 Scroll 会把内容垂直居中（与凑单助手一致）
      List() {
        ListItem() {
          Column() {
            this.WalletCard()
            this.SectionHeader()
            ForEach(this.coupons, (coupon: CouponBean) => {
              this.CouponCard(coupon)
            }, (coupon: CouponBean) => `${coupon.id}_${this.isExpanded(coupon.id)}`)
          }
          .width('100%')
          .padding({ left: 12, right: 12, top: 10, bottom: 24 })
        }
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .borderRadius({ topLeft: 16, topRight: 16 })
    .clip(true)
  }

  /** 顶部「省钱包」券包卡片 */
  @Builder
  WalletCard() {
    Column() {
      // 券包标签
      Row() {
        Text('省钱包')
          .fontSize(10)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
          .backgroundColor('#FF4D4F')
          .borderRadius(3)
          .padding({ left: 7, right: 7, top: 3, bottom: 3 })

        Row() {
          Text(this.wallet.subTitle)
            .fontSize(10)
            .fontColor($r('[module_base].color.txt_color_666'))

          Text('ⓘ')
            .fontSize(10)
            .fontColor('#BDBDBD')
            .margin({ left: 3 })
        }
        .backgroundColor('#F5F5F5')
        .borderRadius(10)
        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        .margin({ left: 6 })
      }
      .width('100%')
      .padding({ right: 12 })

      // 券包卖点 + 价格 + 购买
      Row() {
        Text(this.wallet.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.txt_color'))

        Blank()

        Text('¥')
          .fontSize(11)
          .fontColor($r('[module_base].color.red_color'))
          .fontWeight(FontWeight.Bold)

        Text(this.formatPrice(this.wallet.price))
          .fontSize(18)
          .fontColor($r('[module_base].color.red_color'))
          .fontWeight(FontWeight.Bold)
          .margin({ left: 1 })

        Stack() {
          Text('购买')
            .fontSize(11)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
        }
        .height(24)
        .padding({ left: 12, right: 12 })
        .borderRadius(12)
        .linearGradient({ angle: 90, colors: [['#FFB03A', 0.0], ['#FF6B00', 1.0]] })
        .margin({ left: 8 })
        .onClick(() => {
          ToastUtil.show('券包购买功能开发中...');
        })
      }
      .width('100%')
      .margin({ top: 10 })
      .padding({ right: 12 })
      .alignItems(VerticalAlign.Center)

      // 内含小券：横向可左右滑动，右侧超出部分在券包边缘裁切（对齐设计稿）
      Scroll() {
        Row({ space: 6 }) {
          ForEach(this.wallet.amounts, (amount: number, index: number) => {
            Row() {
              Row() {
                Text('¥')
                  .fontSize(10)
                  .fontColor($r('[module_base].color.red_color'))
                  .fontWeight(FontWeight.Bold)
                  .margin({ top: 2 })

                Text(`${amount}`)
                  .fontSize(17)
                  .fontColor($r('[module_base].color.red_color'))
                  .fontWeight(FontWeight.Bold)
              }
              .layoutWeight(1)
              .justifyContent(FlexAlign.Center)
              .alignItems(VerticalAlign.Top)

              // 面额与券类型之间的虚线分割
              Column() {
              }
              .width(1)
              .height(30)
              .margin({ left: 2, right: 6 })
              .border({ width: { left: 1 }, color: '#FFD9D9', style: BorderStyle.Dashed })

              Text('全\n场\n券')
                .fontSize(9)
                .lineHeight(10)
                .fontColor('#FFB3B3')
            }
            .width(68)
            .height(46)
            .padding({right:10})
            .borderRadius(6)
            .linearGradient({ angle: 135, colors: [['#FFF8F8', 0.0], ['#FFEDEE', 1.0]] })
          }, (amount: number, index: number) => `${amount}_${index}`)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None)
      .width('100%')
      .height(46)
      .margin({ top: 12 })
    }
    .width('100%')
    // 右侧不留白：小券滑动到边缘时直接裁切
    .padding({ left: 10, right: 10, top: 10, bottom: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    .clip(true)
  }

  /** 「当前可用 (N)」分组标题 */
  @Builder
  SectionHeader() {
    Row() {
      Text(`当前可用 (${this.coupons.length})`)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('[module_base].color.txt_color'))

      Blank()

      Text('说明')
        .fontSize(12)
        .fontColor($r('[module_base].color.txt_color_999'))
        .onClick(() => {
          ToastUtil.show('券使用说明功能开发中...');
        })
    }
    .width('100%')
    .height(42)
    .alignItems(VerticalAlign.Center)
  }

  /** 优惠券卡片：左侧面额 + 右侧信息 + 虚线下的说明区；展开后说明移到卡底灰色区域 */
  @Builder
  CouponCard(coupon: CouponBean) {
    Column() {
      Row() {
        // 左侧面额区：白色区域全高
        Column() {
          Row() {
            Text('¥')
              .fontSize(13)
              .fontColor($r('[module_base].color.red_color'))
              .fontWeight(FontWeight.Bold)
              .margin({ top: 3 })

            Text(`${coupon.amount}`)
              .fontSize(30)
              .fontColor($r('[module_base].color.red_color'))
              .fontWeight(FontWeight.Bold)
          }
          .alignItems(VerticalAlign.Top)

          Text(`满${coupon.threshold}元使用`)
            .fontSize(11)
            .fontColor('#FF4D4F')
            .margin({ top: 4 })
        }
        .width(88)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#FFEEEE')
        // 面额区与信息区之间的虚线分割
        .border({ width: { right: 1 }, color: '#FFD9D9', style: BorderStyle.Dashed })

        // 右侧信息区：标题 64 高，下面接说明区（收起）/「详细信息」（展开）
        Column() {
          Row() {
            Column() {
              Text(coupon.title)
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('[module_base].color.txt_color'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Text(coupon.expireText)
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color_999'))
                .margin({ top: 6 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Stack() {
              Row({ space: 2 }) {
                Text('去凑单')
                  .fontSize(12)
                  .fontColor(Color.White)
                  .fontWeight(FontWeight.Medium)
                Image($r('app.media.ic_arrow_right_white'))
                  .width(12)
                  .height(12)
              }
            }
            .height(27)
            .padding({ left: 12, right: 12 })
            .borderRadius(14)
            .linearGradient({ angle: 90, colors: [['#FFB03A', 0.0], ['#FF6B00', 1.0]] })
            .margin({ left: 8 })
            .onClick(() => {
              this.onClose();
              this.onGotoShopping();
            })
          }
          .width('100%')
          .height(64)
          .padding({ left: 14, right: 12 })
          .alignItems(VerticalAlign.Center)

          // 信息区与说明区之间的横向虚线
          Row() {
          }
          .width('100%')
          .height(1)
          .border({ width: { top: 1 }, color: '#EDEDED', style: BorderStyle.Dashed })

          if (this.isExpanded(coupon.id)) {
            // 展开态：显示「详细信息 + 收起箭头」，完整说明在卡片底部灰区
            Row() {
              Text('详细信息')
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color_999'))

              Blank()

              Image($r('app.media.ic_arrow_up_gray'))
                .width(12)
                .height(12)
            }
            .width('100%')
            .height(27)
            .padding({ left: 14, right: 14 })
            .onClick(() => {
              this.toggleExpand(coupon.id);
            })
          } else {
            // 收起态：单行说明 + 展开箭头
            Row() {
              Text(coupon.desc)
                .fontSize(10)
                .fontColor($r('[module_base].color.txt_color_999'))
                .lineHeight(15)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .layoutWeight(1)

              Image($r('app.media.ic_arrow_down_gray'))
                .width(12)
                .height(12)
                .margin({ left: 6 })
            }
            .width('100%')
            .height(23)
            .padding({ left: 14, right: 14 })
            .onClick(() => {
              this.toggleExpand(coupon.id);
            })
          }
        }
        .layoutWeight(1)
        .height('100%')
      }
      .width('100%')
      .height(this.isExpanded(coupon.id) ? 92 : 88)
      .alignItems(VerticalAlign.Top)

      // 展开后的完整使用说明：卡片底部浅灰区域，宽度与卡片一致
      if (this.isExpanded(coupon.id)) {
        Text(this.descText(coupon))
          .width('100%')
          .fontSize(10)
          .fontColor($r('[module_base].color.txt_color_999'))
          .lineHeight(15)
          .padding({ left: 14, right: 14, top: 6, bottom: 8 })
          .backgroundColor('#F0F0F0')
          .onClick(() => {
            this.toggleExpand(coupon.id);
          })
      }
    }
    .width('100%')
    .margin({ bottom: 12 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    .clip(true)
  }

  /** 金额去掉多余的 0：0.10 → 0.1 */
  private formatPrice(amount: number): string {
    let text: string = amount.toFixed(2);
    let parts: string[] = text.split('.');
    let decimal: string = parts[1].replace(/0+$/, '');
    return decimal.length > 0 ? `${parts[0]}.${decimal}` : parts[0];
  }
}
