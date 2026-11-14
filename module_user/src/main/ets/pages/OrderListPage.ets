import { router } from '@kit.ArkUI';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { UserMockData, UserOrderBean, UserOrderItem } from '../bean/UserMockData';
import { CartEntryView } from '../view/CartEntryView';
import { UserRecommendView } from '../view/UserRecommendView';

interface OrderPageParams {
  selectedIndex?: number;
}

@Entry
@Component
export struct OrderListPage {
  @State selectedIndex: number = 0;
  @State keyword: string = '';
  @State orderList: UserOrderBean[] = UserMockData.getOrders();
  private tabs: string[] = ['全部', '待支付', '待收货', '待评价'];

  aboutToAppear(): void {
    let params = router.getParams() as OrderPageParams;
    if (params && params.selectedIndex !== undefined) {
      this.selectedIndex = params.selectedIndex;
    }
    this.updateStatusBar();
  }

  onPageShow(): void {
    this.updateStatusBar();
  }

  private updateStatusBar(): void {
    StatusBarUtils.setActivePage('order_list');
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK,
      '#00000000', 'order_list');
  }

  private visibleOrders(): UserOrderBean[] {
    let result: UserOrderBean[] = [];
    if (this.selectedIndex !== 0) {
      return result;
    }
    let searchKey = this.keyword.trim().toLowerCase();
    for (let i = 0; i < this.orderList.length; i++) {
      let order = this.orderList[i];
      if (searchKey.length === 0 || this.matchesKeyword(order, searchKey)) {
        result.push(order);
      }
    }
    return result;
  }

  private matchesKeyword(order: UserOrderBean, keyword: string): boolean {
    for (let i = 0; i < order.items.length; i++) {
      if (order.items[i].commodity.commodityName.toLowerCase().includes(keyword)) {
        return true;
      }
    }
    return false;
  }

  private goodsCount(order: UserOrderBean): number {
    let count = 0;
    for (let i = 0; i < order.items.length; i++) {
      count += order.items[i].quantity;
    }
    return count;
  }

  private previewItems(order: UserOrderBean): UserOrderItem[] {
    let result: UserOrderItem[] = [];
    let count = Math.min(5, order.items.length);
    for (let i = 0; i < count; i++) {
      result.push(order.items[i]);
    }
    return result;
  }

  private deleteOrder(orderId: string): void {
    let next: UserOrderBean[] = [];
    for (let i = 0; i < this.orderList.length; i++) {
      if (this.orderList[i].id !== orderId) {
        next.push(this.orderList[i]);
      }
    }
    this.orderList = next;
    ToastUtil.show('订单已删除');
  }

  private buyAgain(order: UserOrderBean): void {
    let skipped = false;
    let added = false;
    for (let i = 0; i < order.items.length; i++) {
      let item = order.items[i];
      let commodity = CommodityRepository.getById(item.commodity.commodityId);
      if (commodity === null || !commodity.hasStock) {
        skipped = true;
        continue;
      }
      for (let count = 0; count < item.quantity; count++) {
        CartManager.addCommodity(commodity);
        added = true;
      }
    }
    ToastUtil.show(skipped ? (added ? '部分商品已下架，其他商品已加入购物车' : '商品已下架') : '商品已加入购物车');
  }

  private orderAction(type: number, order: UserOrderBean): void {
    if (type === 0) {
      this.deleteOrder(order.id);
    } else if (type === 1) {
      this.buyAgain(order);
    } else {
      ToastUtil.show('订单分享为本地演示功能');
    }
  }

  build() {
    Column() {
      Column() {
        Row() {
          Image($r('app.media.ic_back'))
            .width(22)
            .height(22)
            .margin({ left: 12, right: 8 })
            .onClick(() => router.back())

          Row() {
            SymbolGlyph($r('sys.symbol.magnifyingglass'))
              .fontSize(17)
              .fontColor(['#AAAAAA'])
              .margin({ left: 12, right: 5 })
            TextInput({ placeholder: '搜索我的订单', text: this.keyword })
              .layoutWeight(1)
              .height(34)
              .fontSize(13)
              .padding(0)
              .backgroundColor(Color.Transparent)
              .placeholderColor('#AAAAAA')
              .onChange((value: string) => this.keyword = value)
          }
          .layoutWeight(1)
          .height(34)
          .borderRadius(17)
          .backgroundColor($r('[module_base].color.white_f6'))

          CartEntryView()
        }
        .width('100%')
        .height(48)
        .padding({ left: 2, right: 8 })

        Row() {
          ForEach(this.tabs, (title: string, index: number) => {
            Column() {
              Text(title)
                .fontSize(14)
                .fontWeight(this.selectedIndex === index ? FontWeight.Medium : FontWeight.Normal)
                .fontColor(this.selectedIndex === index ? '#16A653' :
                  $r('[module_base].color.txt_color'))
              Column()
                .width(36)
                .height(3)
                .borderRadius(2)
                .backgroundColor(this.selectedIndex === index ? '#20AE5B' : Color.Transparent)
                .margin({ top: 9 })
            }
            .layoutWeight(1)
            .onClick(() => this.selectedIndex = index)
          }, (title: string) => title)
        }
        .width('100%')
        .height(44)
        .padding({ top: 4 })
      }
      .width('100%')
      .padding({ top: MyApp.Size.statusBar })
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          if (this.visibleOrders().length > 0) {
            ForEach(this.visibleOrders(), (order: UserOrderBean) => {
              this.OrderCard(order)
            }, (order: UserOrderBean) => order.id)
          } else {
            this.EmptyOrders()
          }
        }
        .width('100%')
        .padding({ bottom: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
      .backgroundColor($r('[module_base].color.bg_color'))
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }

  @Builder
  OrderCard(order: UserOrderBean) {
    Column() {
      Row() {
        Text(order.time)
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color_666'))
        Blank()
        Text(order.status)
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 12 })

      Column() {
      if (order.items.length === 1) {
        Row() {
          Image(order.items[0].commodity.commodityPic)
            .width(70)
            .height(70)
            .objectFit(ImageFit.Contain)
            .borderRadius(8)
          Column() {
            Row() {
              Text(order.items[0].commodity.commodityName)
                .fontSize(14)
                .fontColor($r('[module_base].color.txt_color'))
                .layoutWeight(1)
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(`¥${MoneyUtils.formattedAmount(order.items[0].commodity.price)}`)
                .fontSize(14)
                .fontColor($r('[module_base].color.txt_color'))
                .margin({ left: 8 })
            }
            .width('100%')
            Text(`单价:¥${MoneyUtils.formattedAmount(order.items[0].commodity.price)}/${order.items[0].commodity.commodityUnit}`)
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_999'))
              .margin({ top: 5 })
            Text(`数量:${order.items[0].quantity}${order.items[0].commodity.commodityUnit}`)
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_999'))
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          .margin({ left: 10 })
        }
        .width('100%')
        .padding(10)
        .onClick(() => AppRouter.toCommodityDetailPage(order.items[0].commodity.commodityId))
      } else {
        Scroll() {
          Row() {
            ForEach(this.previewItems(order), (item: UserOrderItem) => {
              Image(item.commodity.commodityPic)
                .width(62)
                .height(62)
                .objectFit(ImageFit.Contain)
                .backgroundColor(Color.White)
                .borderRadius(8)
                .margin({ right: 8 })
                .onClick(() => AppRouter.toCommodityDetailPage(item.commodity.commodityId))
            }, (item: UserOrderItem) => item.commodity.commodityId)
            if (order.items.length > 5) {
              Text('···').fontSize(20).fontColor($r('[module_base].color.txt_color_999'))
            }
          }
          .padding(10)
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      }
    }
    .width('auto')
    .margin({ left: 10, right: 10 })
    .backgroundColor('#FAFAFA')
    .borderRadius(10)

    Row() {
      Text(`共 ${this.goodsCount(order)} 件商品  实付`)
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color_666'))
      Text(`¥${MoneyUtils.formattedAmount(order.amount)}`)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('[module_base].color.txt_color'))
      if (order.deliveryFee > 0) {
        Text(`(含配送费¥${MoneyUtils.formattedAmount(order.deliveryFee)})`)
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_666'))
      }
    }
    .width('100%')
    .justifyContent(FlexAlign.End)
    .padding({ left: 16, right: 16, top: 14 })

    Row() {
      this.OrderActionButton('删除订单', 0, order)
      this.OrderActionButton('再来一单', 1, order)
      this.OrderActionButton('分享', 2, order)
    }
    .width('100%')
    .justifyContent(FlexAlign.End)
    .padding({ left: 16, right: 16, top: 12, bottom: 14 })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .margin({ bottom: 10 })
  }

  @Builder
  OrderActionButton(title: string, type: number, order: UserOrderBean) {
    Text(title)
      .fontSize(13)
      .fontColor($r('[module_base].color.txt_color'))
      .textAlign(TextAlign.Center)
      .width(type === 2 ? 66 : 84)
      .height(32)
      .borderRadius(16)
      .border({ width: 1, color: $r('[module_base].color.line_gray') })
      .margin({ left: 10 })
      .onClick(() => this.orderAction(type, order))
  }

  @Builder
  EmptyOrders() {
    Column() {
      Image($r('app.media.img_order_empty'))
        .width(170)
        .height(124)
        .margin({ top: 58 })
      Text(this.keyword.length > 0 ? '没有找到相关订单' : '暂时还没有订单，快去下一单吧')
        .fontSize(14)
        .fontColor($r('[module_base].color.txt_color_999'))
        .margin({ top: 8 })
      Row() {
        Column().layoutWeight(1).height(1).backgroundColor($r('[module_base].color.line_gray'))
        Text('猜你喜欢')
          .fontSize(15)
          .fontColor($r('[module_base].color.txt_color_666'))
          .margin({ left: 18, right: 18 })
        Column().layoutWeight(1).height(1).backgroundColor($r('[module_base].color.line_gray'))
      }
      .width('100%')
      .padding({ left: 50, right: 50 })
      .margin({ top: 38, bottom: 16 })
      UserRecommendView({ commodities: UserMockData.getRecommendCommodities() })
    }
    .width('100%')
  }
}
