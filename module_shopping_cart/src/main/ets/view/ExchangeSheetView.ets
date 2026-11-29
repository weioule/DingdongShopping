import { CartInfo } from 'module_base/src/main/ets/bean/CartBean';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { AddCartButtonView } from 'module_base/src/main/ets/view/AddCartButtonView';
import { CartMockData } from '../bean/MockData';

/**
 * @author weioule
 * @date 2026-11-21
 * 选择换购商品（凑单页顶部「去换购」打开，半模态从底部弹起）：
 * 标题栏 + 综合/价格/折扣排序 + 单列换购商品行 + 已选择/去凑单底栏
 */
@Component
export struct ExchangeSheetView {
  /** 关闭弹层 */
  onClose: () => void = () => {
  };
  /** 去凑单：关闭弹层并进入购物车 */
  onSubmit: () => void = () => {
  };

  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  private items: Commodity[] = [];
  /** 最多可换购种类数（与 ExchangeSheetView.MAX_SELECT 保持一致） */
  private static readonly MAX_SELECT: number = 10;
  /** 排序项下标：0 综合，1 价格，2 折扣 */
  private static readonly TAB_NAMES: string[] = ['综合', '价格', '折扣'];
  private static readonly TAB_PRICE: number = 1;
  private static readonly TAB_DISCOUNT: number = 2;
  @State sortType: number = 0;

  aboutToAppear(): void {
    let ids = new Set<string>();
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      ids.add(this.cartInfo.cartItems[i].commodityId);
    }
    this.items = CartMockData.getExchangeSheetItems(ids);
  }

  /** 已选择的换购商品种类数（从购物车实时派生：items 中数量 > 0 的种类数） */
  private getSelectedCount(): number {
    let count = 0;
    for (let i = 0; i < this.items.length; i++) {
      if (CartManager.getCommodityQuantity(this.cartInfo, this.items[i]) > 0) {
        count++;
      }
    }
    return count;
  }

  /** 价格排序是否选中（升序或降序） */
  private isPriceSort(): boolean {
    return this.sortType === 1 || this.sortType === 3;
  }

  /** 点击排序项：价格在升序 / 降序之间切换，其余直接选中 */
  private onTabClick(index: number): void {
    if (index === ExchangeSheetView.TAB_PRICE) {
      this.sortType = this.sortType === 1 ? 3 : 1;
      return;
    }
    this.sortType = index;
  }

  /** 当前排序项是否高亮 */
  private isTabActive(index: number): boolean {
    if (index === ExchangeSheetView.TAB_PRICE) {
      return this.isPriceSort();
    }
    return this.sortType === index;
  }

  /** 按当前排序方式返回商品（价格升降序 / 折扣由低到高） */
  private sortedItems(): Commodity[] {
    let list: Commodity[] = this.items.slice();
    if (this.sortType === 1) {
      list.sort((a: Commodity, b: Commodity) => a.price - b.price);
    } else if (this.sortType === 3) {
      list.sort((a: Commodity, b: Commodity) => b.price - a.price);
    } else if (this.sortType === ExchangeSheetView.TAB_DISCOUNT) {
      list.sort((a: Commodity, b: Commodity) => a.price / a.oldPrice - b.price / b.oldPrice);
    }
    return list;
  }

  /** 折扣文案：换购价 / 原价，如 7.31折 */
  private discountText(item: Commodity): string {
    if (item.oldPrice <= item.price) {
      return '';
    }
    let rate: number = Math.round(item.price / item.oldPrice * 1000) / 100;
    return `${rate}折`;
  }

  /** 卖点文案：用「|」分隔，与参考图一致 */
  private sellingPoint(item: Commodity): string {
    return item.commoditySubName.replace(/，/g, ' | ').replace(/,/g, ' | ');
  }

  build() {
    Column() {
      // 标题栏
      Stack({ alignContent: Alignment.End }) {
        Row() {
          Text('选择换购商品')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('[module_base].color.txt_color'))
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)

        Text('✕')
          .fontSize(20)
          .fontColor($r('[module_base].color.txt_color_666'))
          .margin({ right: 16 })
          .onClick(() => {
            this.onClose();
          })
      }
      .width('100%')
      .height(52)
      .backgroundColor(Color.White)

      // 排序栏
      Row() {
        ForEach(ExchangeSheetView.TAB_NAMES, (name: string, index: number) => {
          Row() {
            Text(name)
              .fontSize(14)
              .fontColor(this.isTabActive(index) ? '#15944B' : $r('[module_base].color.txt_color_666'))
              .fontWeight(this.isTabActive(index) ? FontWeight.Medium : FontWeight.Normal)

            if (index === ExchangeSheetView.TAB_PRICE) {
              Column({ space: 1 }) {
                Image($r('app.media.ic_arrow_down_white'))
                  .width(12)
                  .height(8)
                  .fillColor(this.sortType === 1 ? '#15944B' : '#BBBBBB')
                  .rotate({ angle: 180 })
                Image($r('app.media.ic_arrow_down_white'))
                  .width(12)
                  .height(8)
                  .fillColor(this.sortType === 3 ? '#15944B' : '#BBBBBB')
              }
              .margin({ left: 3 })
            }
          }
          .layoutWeight(1)
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.onTabClick(index);
          })
        }, (name: string) => name)
      }
      .width('100%')
      .height(40)
      .backgroundColor(Color.White)

      // 换购商品列表
      List() {
        ForEach(this.sortedItems(), (item: Commodity) => {
          ListItem() {
            this.ExchangeRow(item)
          }
        }, (item: Commodity) => `${item.commodityId}_${CartManager.getCommodityQuantity(this.cartInfo, item)}`)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .divider({ strokeWidth: 0.5, color: '#F2F2F2', startMargin: 12, endMargin: 12 })

      // 底部选择栏
      Row() {
        Row() {
          Text('已选择 ')
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color_666'))
          Text(`${this.getSelectedCount()}`)
            .fontSize(13)
            .fontColor($r('[module_base].color.red_color'))
          Text(`/${ExchangeSheetView.MAX_SELECT}件`)
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color_666'))
        }
        .layoutWeight(1)

        Row() {
          Text('去凑单')
            .fontSize(16)
            .fontColor(Color.White)
        }
        .width(160)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .borderRadius(20)
        .linearGradient({
          angle: 90,
          colors: [['#01c335', 0.0], ['#019c2a', 1.0]]
        })
        .onClick(() => {
          if (this.getSelectedCount() === 0) {
            ToastUtil.show('请先选择换购商品');
            return;
          }
          this.onSubmit();
        })
      }
      .width('100%')
      .height(64)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
    .borderRadius({ topLeft: 16, topRight: 16 })
    .clip(true)
  }

  /** 换购商品行：图 + 名称/卖点/折扣 + 换购价 + 统一加车按钮（显示数量角标） */
  @Builder
  ExchangeRow(item: Commodity) {
    Row() {
      Image(item.commodityPic)
        .width(88)
        .height(88)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
        .backgroundColor($r('[module_base].color.white_f6'))
        .onAreaChange((_old: Area, nw: Area) => {
          const gx = Number(nw.globalPosition.x);
          const gy = Number(nw.globalPosition.y);
          const w = Number(nw.width);
          const h = Number(nw.height);
          AppStorage.SetOrCreate('fly_src_x_' + item.commodityId, gx + w / 2);
          AppStorage.SetOrCreate('fly_src_y_' + item.commodityId, gy + h / 2);
          AppStorage.SetOrCreate('fly_src_w_' + item.commodityId, w);
          AppStorage.SetOrCreate('fly_src_h_' + item.commodityId, h);
        })

      Column() {
        Text(item.commodityName)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('[module_base].color.txt_color'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(this.sellingPoint(item))
          .fontSize(11)
          .fontColor('#5ABF84')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 4 })
          .width('100%')

        if (this.discountText(item).length > 0) {
          Text(this.discountText(item))
            .fontSize(10)
            .fontColor($r('[module_base].color.red_color'))
            .border({ width: 1, color: $r('[module_base].color.red_color'), radius: 3 })
            .padding({ left: 4, right: 4, top: 1, bottom: 1 })
            .margin({ top: 6 })
        }

        Row() {
          Text('换购价')
            .fontSize(11)
            .fontColor($r('[module_base].color.red_color'))
            .margin({ right: 2 })

          Text('¥')
            .fontSize(12)
            .fontColor($r('[module_base].color.red_color'))
            .fontWeight(FontWeight.Bold)

          Text(MoneyUtils.formattedAmount(item.price))
            .fontSize(16)
            .fontColor($r('[module_base].color.red_color'))
            .fontWeight(FontWeight.Bold)

          if (item.oldPrice > item.price) {
            Text('¥' + MoneyUtils.formattedAmount(item.oldPrice))
              .fontSize(11)
              .fontColor($r('[module_base].color.txt_color_999'))
              .decoration({
                color: $r('[module_base].color.txt_color_999'),
                type: TextDecorationType.LineThrough
              })
              .margin({ left: 5 })
          }
        }
        .margin({ top: 4 })
        .alignItems(VerticalAlign.Bottom)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 10 })

      // 复用项目统一的加车按钮（显示数量角标 + 抛物动画）
      Column() {
        AddCartButtonView({ commodity: item })
      }
      .height(88)
      .justifyContent(FlexAlign.End)
      .margin({ left: 8 })
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 12, bottom: 12 })
    .backgroundColor(Color.White)
  }
}
