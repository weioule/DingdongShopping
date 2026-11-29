import { router } from '@kit.ArkUI';
import { pasteboard, emitter } from '@kit.BasicServicesKit';
import { call } from '@kit.TelephonyKit';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { OrderManager } from 'module_base/src/main/ets/common/OrderManager';
import {
  OrderBean,
  OrderItem,
  OrderStatus,
  OrderStatusEvent,
  orderDetailTitle
} from 'module_base/src/main/ets/bean/OrderBean';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { HeaderAndFooter } from 'module_base/src/main/ets/view/HeaderAndFooter';
import { PullToRefresh } from 'module_base/src/main/ets/refresh/MyPullToRefresh';
import { PullToRefreshConfigurator } from 'module_base/src/main/ets/refresh/MyPullToRefreshConfigurator';
import { FlyToCartOverlay } from 'module_base/src/main/ets/view/FlyToCartOverlay';
import { UserMockData } from '../bean/UserMockData';
import { UserRecommendView } from '../view/UserRecommendView';

interface DetailParams {
  orderId?: string;
}

/**
 * @author weioule
 * @date 2026-11-28
 * 订单详情页：严格对齐设计图
 * - 顶部导航常驻（吸顶），右侧「详细信息 >」点击弹出「订单状态」时间线弹框
 * - 订单数据来自 OrderManager，下单/支付后真实联动
 */
@Entry
@Component
export struct OrderDetailPage {
  @State order: OrderBean | null = null;
  @State showAllProducts: boolean = false;
  /** 余额支付密码提示条是否展示（可关闭） */
  @State showBalanceTip: boolean = true;
  /** 订单状态弹层 */
  @State showStatusSheet: boolean = false;
  @State maskOpacity: number = 0;
  @State panelOffset: number = 800;
  /** 猜你喜欢：分页数据（首页整页 20 条） */
  @State recommendList: Commodity[] = UserMockData.getRecommendCommodities(1);
  @State isLoadingMore: boolean = false;
  private orderId: string = '';
  private scroller: Scroller = new Scroller();
  private recommendPage: number = 1;
  private recommendGeneration: number = 0;
  /** 绿色推广位 4 张缩略图 */
  private promoImages: Commodity[] = CommodityRepository.getBySeedIds(['tomato', 'egg', 'apple', 'milk']);
  private refreshConfigurator: PullToRefreshConfigurator = MyApp.Refresh.configurator()
    .setHasLoadMore(UserMockData.getRecommendCommodities(2).length > 0)
    .setRefreshBackgroundColor($r('[module_base].color.bg_color'))
    .setRefreshContentBgColor($r('[module_base].color.bg_color'))
    .setLoadBackgroundColor($r('[module_base].color.bg_color'))
    .setLoadContentBgColor($r('[module_base].color.bg_color'));

  aboutToAppear(): void {
    let params = router.getParams() as DetailParams;
    if (params && params.orderId) {
      this.orderId = params.orderId;
    }
    this.order = OrderManager.getOrderById(this.orderId);
    this.updateStatusBar();
  }

  onPageShow(): void {
    this.updateStatusBar();
    // 支付/删除后返回时刷新
    this.order = OrderManager.getOrderById(this.orderId);
  }

  private updateStatusBar(): void {
    StatusBarUtils.setActivePage('order_detail');
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK,
      '#00000000', 'order_detail');
  }

  // ==================== 数据派生 ====================

  private visibleItems(): OrderItem[] {
    if (this.order === null) {
      return [];
    }
    if (this.showAllProducts || this.order.items.length <= 3) {
      return this.order.items;
    }
    return this.order.items.slice(0, 3);
  }

  private hiddenCount(): number {
    if (this.order === null) {
      return 0;
    }
    return Math.max(0, this.order.items.length - 3);
  }

  // ==================== 交互 ====================

  private openStatusSheet(): void {
    if (this.order === null) {
      return;
    }
    this.maskOpacity = 0;
    this.panelOffset = MyApp.Size.screenHeight;
    this.showStatusSheet = true;
  }

  private closeStatusSheet(): void {
    animateTo({ duration: 200, curve: Curve.EaseIn }, () => {
      this.maskOpacity = 0;
      this.panelOffset = MyApp.Size.screenHeight;
    });
    setTimeout(() => {
      this.showStatusSheet = false;
    }, 200);
  }

  private copyOrderNo(): void {
    try {
      let data = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.order?.orderNo ?? '');
      pasteboard.getSystemPasteboard().setData(data);
      ToastUtil.show('订单号已复制');
    } catch (e) {
      ToastUtil.show('复制失败');
    }
  }

  /** 待支付订单：立即支付 */
  private payOrder(): void {
    if (this.order === null) {
      return;
    }
    OrderManager.markPaid(this.order.id);
    this.order = OrderManager.getOrderById(this.order.id);
    ToastUtil.show('支付成功');
  }

  /** 待收货订单：确认收货 */
  private confirmReceive(): void {
    if (this.order === null) {
      return;
    }
    OrderManager.markReceived(this.order.id);
    this.order = OrderManager.getOrderById(this.order.id);
    ToastUtil.show('已确认收货');
  }

  /** 待评价订单：提交评价 */
  private submitReview(): void {
    if (this.order === null) {
      return;
    }
    OrderManager.markReviewed(this.order.id);
    this.order = OrderManager.getOrderById(this.order.id);
    ToastUtil.show('评价成功');
  }

  /** 待支付订单：主动取消（状态 -> 已取消） */
  private cancelOrder(): void {
    if (this.order === null) {
      return;
    }
    AlertDialog.show({
      title: '取消订单',
      message: '确定取消该订单吗？',
      primaryButton: {
        value: '再想想', action: () => {
        }
      },
      secondaryButton: {
        value: '确定取消',
        action: () => {
          OrderManager.markCancelled(this.order!.id);
          this.order = OrderManager.getOrderById(this.order!.id);
          ToastUtil.show('订单已取消');
        }
      }
    });
  }

  /** 删除 / 取消订单 */
  private removeOrder(): void {
    if (this.order === null) {
      return;
    }
    let isUnpaid = this.order.statusCode === OrderStatus.UNPAID;
    AlertDialog.show({
      title: isUnpaid ? '取消订单' : '删除订单',
      message: isUnpaid ? '确定取消该订单吗？' : '确定删除该订单吗？',
      primaryButton: {
        value: '取消', action: () => {
        }
      },
      secondaryButton: {
        value: '确定',
        action: () => {
          OrderManager.deleteOrder(this.order!.id);
          router.back();
        }
      }
    });
  }

  /** 再来一单：把订单商品重新加入购物车 */
  private buyAgain(): void {
    if (this.order === null) {
      return;
    }
    let skipped = false;
    for (let i = 0; i < this.order.items.length; i++) {
      let item = this.order.items[i];
      let commodity = CommodityRepository.getById(item.commodityId);
      if (commodity === null || !commodity.hasStock) {
        skipped = true;
        continue;
      }
      for (let c = 0; c < item.quantity; c++) {
        CartManager.addCommodity(commodity);
        this.triggerFlyFromItem(item);
      }
    }
    ToastUtil.show(skipped ? '部分商品已下架，其他商品已加入购物车' : '商品已加入购物车');
  }

  /** 单个商品加购物车 */
  private addItemToCart(item: OrderItem): void {
    let commodity = CommodityRepository.getById(item.commodityId);
    if (commodity === null || !commodity.hasStock) {
      ToastUtil.show('商品已下架');
      return;
    }
    CartManager.addCommodity(commodity);
    this.triggerFlyFromItem(item);
    ToastUtil.show('已加入购物车');
  }

  /** 触发抛物线飞入底部 Tab 购物车：起点取订单商品图的屏幕坐标 */
  private triggerFlyFromItem(item: OrderItem): void {
    const cid = item.commodityId;
    const sx = AppStorage.Get<number>('fly_src_x_' + cid) ?? 0;
    const sy = AppStorage.Get<number>('fly_src_y_' + cid) ?? 0;
    if (sx <= 0 || sy <= 0) {
      return;
    }
    AppStorage.SetOrCreate('fly_start_img', item.commodityPic);
    AppStorage.SetOrCreate('fly_start_x', sx);
    AppStorage.SetOrCreate('fly_start_y', sy);
    AppStorage.SetOrCreate('fly_start_w', AppStorage.Get<number>('fly_src_w_' + cid) ?? 60);
    AppStorage.SetOrCreate('fly_start_h', AppStorage.Get<number>('fly_src_h_' + cid) ?? 60);
    emitter.emit('flyToCart', { data: true });
  }

  /** 下拉刷新：重新加载订单与猜你喜欢首页 */
  private doRefresh(): Promise<string> {
    this.recommendGeneration += 1;
    return new Promise<string>((resolve) => {
      setTimeout(() => {
        this.order = OrderManager.getOrderById(this.orderId);
        this.recommendPage = 1;
        this.recommendList = UserMockData.getRecommendCommodities(1);
        this.refreshConfigurator.setHasLoadMore(UserMockData.getRecommendCommodities(2).length > 0);
        resolve('');
      }, 800);
    });
  }

  /** 上拉加载更多：追加猜你喜欢下一页 */
  private doLoadMore(): Promise<string> {
    return new Promise<string>((resolve) => {
      if (this.isLoadingMore || UserMockData.getRecommendCommodities(this.recommendPage + 1).length === 0) {
        resolve('');
        return;
      }
      this.isLoadingMore = true;
      let generation = this.recommendGeneration;
      setTimeout(() => {
        if (generation === this.recommendGeneration) {
          this.recommendPage += 1;
          this.recommendList = this.recommendList.concat(UserMockData.getRecommendCommodities(this.recommendPage));
          this.refreshConfigurator.setHasLoadMore(UserMockData.getRecommendCommodities(this.recommendPage + 1).length > 0);
        }
        this.isLoadingMore = false;
        resolve('');
      }, 800);
    });
  }

  // ==================== 构建 ====================

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Column() {
        // 固定标题（吸顶，不参与下拉位移）
        this.NavBar()

        // 下拉刷新 / 上拉加载容器，标题之下
        PullToRefresh({
          refreshConfigurator: this.refreshConfigurator,
          scroller: this.scroller,
          customList: () => {
            this.ContentList()
          },
          onRefresh: () => {
            return this.doRefresh();
          },
          onLoadMore: () => {
            return this.doLoadMore();
          }
        })
        .width('100%')
        .layoutWeight(1)
        .backgroundColor($r('[module_base].color.bg_color'))
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('[module_base].color.bg_color'))

      if (this.showStatusSheet) {
        this.StatusSheet()
      }

      // 抛物线飞入底部 Tab 购物车覆盖层（本页无购物车图标，pageKey 为空 → 回退主 Tab 终点）
      FlyToCartOverlay({ pageKey: '' })
    }
    .width('100%')
    .height('100%')
    .padding({ top: MyApp.Size.statusBar })
    .backgroundColor($r('[module_base].color.bg_color'))
  }

  /** PullToRefresh 内部承载的滚动列表 */
  @Builder
  ContentList() {
    List({ scroller: this.scroller }) {
      if (this.order !== null) {
        ListItem() {
          Column() {
            this.StatusBanner()
            this.PromoBanner()
            this.ContactRow()
            this.AddressCard()
            this.BenefitCard()
            this.ProductListCard()
            this.FeeCard()
            this.OrderInfoCard()
            this.GuessYouLike()
            Blank().height(24)
          }
          .width('100%')
          .padding({ left: 10, right: 10 })
        }
      }
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .backgroundColor($r('[module_base].color.bg_color'))
    // 去掉 Spring 回弹，否则边缘回弹吞掉下拉手势
    .edgeEffect(EdgeEffect.Fade)
    // 下拉时父容器（PullToRefresh）优先消费手势；上拉列表自身优先
    .nestedScroll({
      scrollForward: NestedScrollMode.PARENT_FIRST,
      scrollBackward: NestedScrollMode.SELF_FIRST
    })
    .onReachStart(() => {
      this.refreshConfigurator.setHasRefresh(true);
    })
    .onReachEnd(() => {
      this.refreshConfigurator.setHasLoadMore(UserMockData.getRecommendCommodities(this.recommendPage + 1).length > 0);
    })
  }

  /** 顶部导航（常驻吸顶）：第一行 返回 / 分享 / 客服；第二行 大标题 / 详细信息 */
  @Builder
  NavBar() {
    Column() {
      Row() {
        Image($r('app.media.ic_back'))
          .width(22)
          .height(22)
          .margin({ left: 12 })
          .onClick(() => router.back())

        Blank()

        SymbolGlyph($r('sys.symbol.share'))
          .fontSize(22)
          .fontColor([$r('[module_base].color.txt_color')])
          .margin({ right: 16 })
          .onClick(() => ToastUtil.show('分享为本地演示功能'))

        SymbolGlyph($r('sys.symbol.headphones'))
          .fontSize(22)
          .fontColor([$r('[module_base].color.txt_color')])
          .margin({ right: 14 })
          .onClick(() => ToastUtil.show('在线客服为本地演示功能'))
      }
      .width('100%')
      .height(44)

      Row() {
        Text(this.order !== null ? orderDetailTitle(this.order.statusCode) : '订单详情')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.txt_color'))

        Blank()

        Row({ space: 2 }) {
          Text('详细信息')
            .fontSize(14)
            .fontColor($r('[module_base].color.txt_color_666'))
          Image($r('app.media.ic_arrow_right_gray'))
            .width(15)
            .height(15)
        }
        .padding({
          left: 6,
          right: 4,
          top: 6,
          bottom: 6
        })
        .onClick(() => this.openStatusSheet())
      }
      .width('100%')
      .height(40)
      .padding({ left: 16, right: 12 })
    }
    .width('100%')
  }

  /** 状态横幅：状态文案 + 右侧操作按钮 */
  @Builder
  StatusBanner() {
    Column() {
      Row() {
        Text(this.bannerText())
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))
          .layoutWeight(1)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row({ space: 8 }) {
          if (this.order!.statusCode === OrderStatus.UNPAID) {
            this.BannerBtn('取消订单', false)
            this.BannerBtn('立即支付', true)
          } else if (this.order!.statusCode === OrderStatus.TO_RECEIVE) {
            this.BannerBtn('删除订单', false)
            this.BannerBtn('确认收货', true)
          } else if (this.order!.statusCode === OrderStatus.TO_REVIEW) {
            this.BannerBtn('删除订单', false)
            this.BannerBtn('去评价', true)
          } else if (this.order!.statusCode === OrderStatus.CANCELLED) {
            this.BannerBtn('删除订单', false)
            this.BannerBtn('再来一单', false)
          } else {
            this.BannerBtn('删除订单', false)
            this.BannerBtn('再来一单', false)
          }
        }
      }
      .width('100%')
      .padding({
        left: 10,
        right: 10,
        top: 16,
        bottom: 16
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(12)
    .clip(true)
    .margin({ top: 10 })
  }

  private bannerText(): string {
    if (this.order === null) {
      return '';
    }
    switch (this.order.statusCode) {
      case OrderStatus.UNPAID:
        return '请在30分钟内完成支付，超时订单将自动取消';
      case OrderStatus.TO_RECEIVE:
        return '骑手正在快马加鞭配送中，请保持电话畅通';
      case OrderStatus.CANCELLED:
        return '订单已取消';
      default:
        return '配送用时 20分钟，速度超群，赞一个';
    }
  }

  @Builder
  BannerBtn(title: string, primary: boolean) {
    Text(title)
      .fontSize(12)
      .fontColor(primary ? Color.White : $r('[module_base].color.txt_color'))
      .textAlign(TextAlign.Center)
      .width(80)
      .height(28)
      .borderRadius(15)
      .backgroundColor(primary ? $r('[module_base].color.green_color') : Color.White)
      .border({ width: primary ? 0 : 1, color: $r('[module_base].color.line_gray') })
      .onClick(() => {
        if (title === '立即支付') {
          this.payOrder();
        } else if (title === '确认收货') {
          this.confirmReceive();
        } else if (title === '去评价') {
          this.submitReview();
        } else if (title === '再来一单') {
          this.buyAgain();
        } else if (title === '取消订单') {
          this.cancelOrder();
        } else {
          this.removeOrder();
        }
      })
  }

  /** 会员专属好物推荐群（绿色推广位） */
  @Builder
  PromoBanner() {
    Row() {
      // 左侧 2x2 缩略图
      Grid() {
        ForEach(this.promoImages, (item: Commodity) => {
          GridItem() {
            Image(item.commodityPic)
              .width('100%')
              .height('100%')
              .borderRadius(4)
              .objectFit(ImageFit.Cover)
          }
        }, (item: Commodity) => item.commodityId)
      }
      .columnsTemplate('1fr 1fr')
      .rowsTemplate('1fr 1fr')
      .columnsGap(3)
      .rowsGap(3)
      .width(76)
      .height(76)
      .margin({ left: 10 })

      Column() {
        Text('会员专属好物推荐群')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
        Text('新品尝鲜 | 美味甄选 | 美食分享')
          .fontSize(11)
          .maxLines(2)
          .fontColor('#E8FFE8')
          .margin({ top: 4 })
        Text('随单送好礼 | 互动赢好物')
          .fontSize(11)
          .fontColor('#E8FFE8')
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 10 })

      Row({ space: 2 }) {
        Text('开启品质生活')
          .fontSize(12)
          .fontColor($r('[module_base].color.green_color'))
          .fontWeight(FontWeight.Medium)
        Image($r('app.media.ic_arrow_right_white'))
          .width(12)
          .height(12)
          .fillColor($r('[module_base].color.green_color'))
      }
      .padding({
        left: 10,
        right: 5,
        top: 6,
        bottom: 6
      })
      .backgroundColor(Color.White)
      .borderRadius(14)
      .margin({ right: 10 })
      .onClick(() => ToastUtil.show('入群功能为本地演示'))
    }
    .width('100%')
    .height(100)
    .alignItems(VerticalAlign.Center)
    .margin({ top: 10 })
    .borderRadius(12)
    .linearGradient({
      angle: 90,
      colors: [['#2bd166', 0.0], ['#16b05a', 1.0]]
    })
  }

  /** 联系骑手行：头像 + 在线联系 + 拨打电话 */
  @Builder
  ContactRow() {
    Row() {
      Stack() {
        SymbolGlyph($r('sys.symbol.person_fill'))
          .fontSize(20)
          .fontColor([Color.White])
      }
      .width(28)
      .height(28)
      .borderRadius(18)
      .backgroundColor('#FF7A45')

      Blank()

      Row({ space: 6 }) {
        SymbolGlyph($r('sys.symbol.message'))
          .fontSize(18)
          .fontColor([$r('[module_base].color.txt_color_666')])
        Text('在线联系')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color'))
      }
      .padding({ left: 10, right: 10 })
      .onClick(() => ToastUtil.show('在线联系为本地演示功能'))

      Row({ space: 6 }) {
        SymbolGlyph($r('sys.symbol.phone'))
          .fontSize(18)
          .fontColor([$r('[module_base].color.txt_color_666')])
        Text('拨打电话')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color'))
      }
      .padding({
        left: 10,
        right: 10,
        top: 4,
        bottom: 4
      })
      .border({ width: 0, color: Color.Transparent })
      .onClick(() => this.onCallRider())
    }
    .padding({
      left: 16,
      right: 16,
      top: 10,
      bottom: 10
    })
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(12)
    .clip(true)
    .margin({ top: 10 })
  }

  /** 调起系统拨号盘（优先骑手号码，未派单时回退到收货人电话，无需 PLACE_CALL 权限） */
  private onCallRider(): void {
    const riderPhone: string = this.order?.riderPhone ?? '';
    const receiverPhone: string = this.order?.receiverPhone ?? '';
    const phone: string = riderPhone.length > 0 ? riderPhone : receiverPhone;
    if (phone.length === 0) {
      ToastUtil.show('暂无联系电话');
      return;
    }
    try {
      call.makeCall(phone, (err) => {
        if (err) {
          ToastUtil.show('拨号调起失败');
        }
      });
    } catch (e) {
      ToastUtil.show('拨号调起失败');
    }
  }

  /** 预约时间 + 收货地址卡片 */
  @Builder
  AddressCard() {
    Column() {
      Row() {
        Text('预约时间')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_666'))
          .width(80)
        Text(this.order!.deliveryTime)
          .fontSize(13)
          .fontColor($r('[module_base].color.green_color'))
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 10,
        bottom: 10
      })

      Divider().color($r('[module_base].color.line_gray')).strokeWidth(0.5).margin({ left: 16, right: 16 })

      Row() {
        Text('收货地址')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_666'))
          .width(80)
          .alignSelf(ItemAlign.Start)
          .margin({ top: 2 })
        Column() {
          Text(this.order!.receiverAddress)
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color'))
            .width('100%')
          Text(`${this.order!.receiverName} ${this.order!.receiverPhone}`)
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color'))
            .margin({ top: 4 })
            .width('100%')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 10,
        bottom: 10
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(12)
    .clip(true)
    .margin({ top: 10 })
  }

  /** 营销/权益行：称重差额返菜金、设置余额支付密码、会员鱼塘奖励 */
  @Builder
  BenefitCard() {
    Column() {
      if (this.order!.balanceRefund > 0) {
        Row() {
          Stack() {
            Text('¥')
              .fontSize(12)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Medium)
          }
          .width(20)
          .height(20)
          .borderRadius(4)
          .backgroundColor($r('[module_base].color.green_color'))

          Text('称重差额返菜金')
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color'))
            .margin({ left: 8 })
          Blank()
          Text(`本单返${MoneyUtils.formattedAmount(this.order!.balanceRefund)}元`)
            .fontSize(13)
            .fontColor($r('[module_base].color.red_color'))
          Image($r('app.media.ic_arrow_right_gray'))
            .width(16)
            .height(16)
            .margin({ left: 2 })
        }
        .width('100%')
        .padding({
          left: 16,
          right: 16,
          top: 10
        })
      }

      if (this.showBalanceTip) {
        Row() {
          SymbolGlyph($r('sys.symbol.bell'))
            .fontSize(16)
            .fontColor(['#F5B82E'])
          Text('设置余额支付密码，支付直接抵现金')
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_666'))
            .margin({ left: 6 })
            .layoutWeight(1)
          Text('去设置')
            .fontSize(12)
            .fontColor($r('[module_base].color.green_color'))
            .backgroundColor('#E8F5E9')
            .padding({
              left: 10,
              right: 10,
              top: 4,
              bottom: 4
            })
            .borderRadius(12)
            .onClick(() => ToastUtil.show('设置功能为本地演示'))
          Text('✕')
            .fontSize(15)
            .fontColor($r('[module_base].color.txt_color_999'))
            .margin({ left: 10 })
            .onClick(() => {
              this.showBalanceTip = false;
            })
        }
        .width('100%')
        .padding({
          left: 16,
          right: 16,
          top: 10
        })
      }

      Row() {
        Stack() {
          SymbolGlyph($r('sys.symbol.fish'))
            .fontSize(15)
            .fontColor([Color.White])
        }
        .width(20)
        .height(20)
        .borderRadius(4)
        .backgroundColor('#4A90D9')

        Text('会员鱼塘奖励')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color'))
          .margin({ left: 8 })
        Blank()
        Text('0元领鱼')
          .fontSize(13)
          .fontColor($r('[module_base].color.red_color'))
        Image($r('app.media.ic_arrow_right_gray'))
          .width(16)
          .height(16)
          .margin({ left: 2 })
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 10,
        bottom: 10
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(12)
    .clip(true)
    .margin({ top: 10 })
  }

  /** 商品明细卡片（可折叠：默认展示前 3 个，「还有 N 种商品」展开） */
  @Builder
  ProductListCard() {
    Column() {
      ForEach(this.visibleItems(), (item: OrderItem, index: number) => {
        Column() {
          Row() {
            Image(item.commodityPic)
              .width(60)
              .height(60)
              .objectFit(ImageFit.Contain)
              .margin({ right: 12 })
              .onAreaChange((_old: Area, nw: Area) => {
                // 缓存订单商品图屏幕中心坐标，供「加购物车」抛物线起点使用
                const gx = Number(nw.globalPosition.x);
                const gy = Number(nw.globalPosition.y);
                const w = Number(nw.width);
                const h = Number(nw.height);
                AppStorage.SetOrCreate('fly_src_x_' + item.commodityId, gx + w / 2);
                AppStorage.SetOrCreate('fly_src_y_' + item.commodityId, gy + h / 2);
                AppStorage.SetOrCreate('fly_src_w_' + item.commodityId, w);
                AppStorage.SetOrCreate('fly_src_h_' + item.commodityId, h);
              })
              .onClick(() => AppRouter.toCommodityDetailPage(item.commodityId))

            Column() {
              Row() {
                if (item.badgeText.length > 0) {
                  Text(item.badgeText)
                    .fontSize(9)
                    .fontColor(Color.White)
                    .backgroundColor('#5BA83A')
                    .padding({
                      left: 4,
                      right: 4,
                      top: 1,
                      bottom: 1
                    })
                    .borderRadius(3)
                    .margin({ right: 4 })
                }
                Text(`${item.commodityName} ${item.commoditySpec}`)
                  .fontSize(15)
                  .fontColor($r('[module_base].color.txt_color'))
                  .layoutWeight(1)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(`实付 ¥${MoneyUtils.formattedAmount(item.price)}`)
                  .fontSize(14)
                  .fontColor($r('[module_base].color.txt_color'))
                  .margin({ left: 8 })
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)

              Row() {
                Text(`原价:¥${MoneyUtils.formattedAmount(item.originalPrice)}/${item.commodityUnit}`)
                  .fontSize(12)
                  .fontColor($r('[module_base].color.txt_color_999'))
                Blank()
                Text(`数量:${item.quantity}${item.commodityUnit}`)
                  .fontSize(12)
                  .fontColor($r('[module_base].color.txt_color_999'))
              }
              .width('100%')
              .margin({ top: 8 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)

          Row() {
            Blank()
            Text('申请退款')
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))
              .textAlign(TextAlign.Center)
              .width(80)
              .height(28)
              .borderRadius(17)
              .border({ width: 1, color: '#EEEEEE' })
              .onClick(() => ToastUtil.show('申请退款为本地演示功能'))
            Text('加购物车')
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color'))
              .textAlign(TextAlign.Center)
              .width(80)
              .height(28)
              .borderRadius(17)
              .border({ width: 1, color: '#DDDDDD' })
              .margin({ left: 8 })
              .onClick(() => this.addItemToCart(item))
          }
          .width('100%')
          .margin({ top: 14 })

          if (item.weightRefundText.length > 0) {
            Row() {
              Text('称重退差价')
                .fontSize(11)
                .fontColor($r('[module_base].color.red_color'))
              Text(item.weightRefundText)
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_666'))
                .margin({ left: 12 })
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
            .height(30)
            .padding({ left: 12, right: 12 })
            .backgroundColor('#FFF5F5')
            .borderRadius(6)
            .margin({ top: 10 })
          }
        }
        .width('100%')
        .padding({
          left: 16,
          right: 16,
          top: 16,
          bottom: 12
        })

        if (index < this.visibleItems().length - 1) {
          Divider()
            .color($r('[module_base].color.line_gray'))
            .strokeWidth(0.5)
            .margin({ left: 16, right: 16 })
        }
      }, (item: OrderItem) => item.commodityId)

      if (this.hiddenCount() > 0) {
        Row() {
          Text(this.showAllProducts ? '收起' : `还有 ${this.hiddenCount()} 种商品`)
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color_666'))
          Image($r('app.media.ic_arrow_down_white'))
            .width(12)
            .height(12)
            .fillColor($r('[module_base].color.txt_color_666'))
            .margin({ left: 4 })
            .rotate({ angle: this.showAllProducts ? 180 : 0 })
        }
        .width('100%')
        .height(40)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.showAllProducts = !this.showAllProducts;
        })
      }
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(12)
    .clip(true)
    .margin({ top: 10 })
  }

  /** 费用明细卡片 */
  @Builder
  FeeCard() {
    Column() {
      this.FeeRow('商品金额', `¥${MoneyUtils.formattedAmount(this.order!.goodsAmount)}`,
        $r('[module_base].color.txt_color'), false)
      this.FeeRow('包装费', `¥${MoneyUtils.formattedAmount(this.order!.packageFee)}`,
        $r('[module_base].color.txt_color'), false, true)
      this.FeeRow('基础包装费', `¥${MoneyUtils.formattedAmount(this.order!.basePackageFee)}`,
        $r('[module_base].color.txt_color_999'), true)
      this.FeeRow('配送费', `¥${MoneyUtils.formattedAmount(this.order!.deliveryFee)}`,
        $r('[module_base].color.txt_color'), false, true)
      this.FeeRow('基础配送费', `¥${MoneyUtils.formattedAmount(this.order!.baseDeliveryFee)}`,
        $r('[module_base].color.txt_color_999'), true)
      if (this.order!.discountAmount > 0) {
        this.FeeRow('活动立减', `-¥${MoneyUtils.formattedAmount(this.order!.discountAmount)}`,
          $r('[module_base].color.red_color'), false)
      }
      if (this.order!.balanceDeduction > 0) {
        this.FeeRow('余额抵扣', `-¥${MoneyUtils.formattedAmount(this.order!.balanceDeduction)}`,
          $r('[module_base].color.red_color'), false)
      }

      Divider().color($r('[module_base].color.line_gray')).strokeWidth(0.5).margin({ top: 4, bottom: 4 })

      Row() {
        Text('实付金额')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))
        Blank()
        Text(`¥${MoneyUtils.formattedAmount(this.order!.payAmount)}`)
          .fontSize(16)
          .fontColor($r('[module_base].color.red_color'))
          .fontWeight(FontWeight.Bold)
        if (this.order!.payDiscount > 0) {
          Text(`(含¥${MoneyUtils.formattedAmount(this.order!.payDiscount)}支付优惠)`)
            .fontSize(11)
            .fontColor($r('[module_base].color.txt_color_999'))
            .margin({ left: 2 })
        }
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 8,
        bottom: 8
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(12)
    .clip(true)
    .margin({ top: 10 })
    .padding({ top: 4, bottom: 4 })
  }

  @Builder
  FeeRow(label: string, value: string, valueColor: ResourceColor, isSub: boolean, withInfo: boolean = false) {
    if (isSub) {
      // 子项（基础包装费/基础配送费）：浅灰底、内缩，贴合设计图
      Row() {
        Row() {
          Text(label)
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_999'))
          Blank()
          Text(value)
            .fontSize(12)
            .fontColor(valueColor)
        }
        .width('100%')
        .height(30)
        .padding({ left: 12, right: 12 })
        .backgroundColor('#F7F7F7')
        .borderRadius(8)
      }.padding({ left: 16, right: 16 })
    } else {
      Row() {
        Row({ space: 3 }) {
          Text(label)
            .fontSize(14)
            .fontColor($r('[module_base].color.txt_color'))
          if (withInfo) {
            Text('ⓘ')
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_999'))
          }
        }

        Blank()
        Text(value)
          .fontSize(14)
          .fontColor(valueColor)
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 7,
        bottom: 7
      })
    }
  }

  /** 订单信息卡片 */
  @Builder
  OrderInfoCard() {
    Column() {
      Row() {
        Text('订单编号')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color_666'))
        Text('复制')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_666'))
          .padding({ left: 8, right: 8 })
          .onClick(() => this.copyOrderNo())
        Blank()
        Text(this.order!.orderNo)
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color'))
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 12,
        bottom: 8
      })

      this.InfoRow('下单时间', this.order!.createTime)
      this.InfoRow('联系不上时放指定位置', this.order!.leavePlace)
      this.InfoRow('如遇缺货时', this.order!.outOfStockWay)

      Row() {
        Text('发票')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color_666'))
        Blank()
        Text('补开发票')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color'))
        Image($r('app.media.ic_arrow_right_gray'))
          .width(13)
          .height(13)
          .margin({ left: 2 })
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 8,
        bottom: 8
      })
      .onClick(() => ToastUtil.show('补开发票为本地演示功能'))

      this.InfoRow('支付方式', this.order!.payMethodText)
      Blank().height(8)
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(12)
    .clip(true)
    .margin({ top: 10 })
  }

  @Builder
  InfoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor($r('[module_base].color.txt_color_666'))
      Blank()
      Text(value)
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color'))
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .padding({
      left: 16,
      right: 16,
      top: 8,
      bottom: 8
    })
  }

  /** 猜你喜欢 */
  @Builder
  GuessYouLike() {
    Column() {
      HeaderAndFooter({ name: '猜你喜欢' })
      UserRecommendView({ commodities: this.recommendList, contentPadding: 0 })
    }
    .width('100%')
    .margin({ top: 10 })
    .padding({ bottom: 10 })
  }

  // ==================== 订单状态弹层 ====================

  @Builder
  TimelineRow(ev: OrderStatusEvent, isLast: boolean) {
    Row() {
      Column() {
        Stack() {
          Circle({ width: 10, height: 10 })
            .fill(ev.done ? $r('[module_base].color.green_color') : '#cccccc')
        }
        .width(14)
        .height(14)

        if (!isLast) {
          Column()
            .width(1.5)
            .height(34)
            .backgroundColor(ev.done ? $r('[module_base].color.green_color') : '#eeeeee')
            .margin({ top: 2 })
        }
      }
      .width(18)
      .alignItems(HorizontalAlign.Center)

      Column() {
        Text(ev.title)
          .fontSize(14)
          .fontWeight(ev.done ? FontWeight.Medium : FontWeight.Normal)
          .fontColor(ev.done ? $r('[module_base].color.txt_color') : $r('[module_base].color.txt_color_999'))
        if (ev.desc.length > 0) {
          Text(ev.desc)
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_666'))
            .margin({ top: 4 })
        }
        if (ev.time.length > 0) {
          Text(ev.time)
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_999'))
            .margin({ top: 3 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 10, bottom: 12 })
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
  }

  @Builder
  StatusSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
        .opacity(this.maskOpacity)
        .onClick(() => this.closeStatusSheet())

      Column() {
        Row() {
          Blank()
          Text('订单状态')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('[module_base].color.txt_color'))
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          Text('✕')
            .fontSize(18)
            .fontColor($r('[module_base].color.txt_color_999'))
            .padding(6)
            .onClick(() => this.closeStatusSheet())
        }
        .width('100%')
        .height(52)
        .padding({ left: 16, right: 10 })

        Divider().color('#f0f0f0').strokeWidth(0.5)

        Scroll() {
          Column() {
            ForEach(this.order!.timeline, (ev: OrderStatusEvent, idx: number) => {
              this.TimelineRow(ev, idx === this.order!.timeline.length - 1)
            }, (ev: OrderStatusEvent, idx: number) => ev.title + idx)
          }
          .width('100%')
          .padding({
            left: 16,
            right: 16,
            top: 8,
            bottom: 24
          })
        }
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 16, topRight: 16 })
      .clip(true)
      .translate({ y: this.panelOffset })
    }
    .width('100%')
    .height('100%')
    .onAppear(() => {
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.maskOpacity = 1;
        this.panelOffset = 0;
      });
    })
  }
}
