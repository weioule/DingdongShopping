import { emitter } from '@kit.BasicServicesKit';
import { router } from '@kit.ArkUI';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { OrderManager } from 'module_base/src/main/ets/common/OrderManager';
import { OrderBean, OrderItem, OrderStatus } from 'module_base/src/main/ets/bean/OrderBean';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { PullToRefresh } from 'module_base/src/main/ets/refresh/MyPullToRefresh';
import { PullToRefreshConfigurator } from 'module_base/src/main/ets/refresh/MyPullToRefreshConfigurator';
import { HeaderAndFooter } from 'module_base/src/main/ets/view/HeaderAndFooter';
import { CartEntryView } from 'module_base/src/main/ets/view/CartEntryView';
import { FlyToCartOverlay } from 'module_base/src/main/ets/view/FlyToCartOverlay';
import { AddCartButtonView } from 'module_base/src/main/ets/view/AddCartButtonView';
import { SkuSelectOverlay } from 'module_base/src/main/ets/view/SkuSelectOverlay';
import { LiveFreshSheetOverlay } from 'module_base/src/main/ets/view/LiveFreshSheetOverlay';
import PreferencesUtils, { PreferencesKey } from 'module_base/src/main/ets/utils/PreferencesUtils';
import { UserMockData } from '../bean/UserMockData';
import { UserRecommendView } from '../view/UserRecommendView';

interface OrderPageParams {
  selectedIndex?: number;
}

@Entry
@Component
export struct OrderListPage {
  @State selectedIndex: number = 0;
  /** 订单数据统一来自 OrderManager（下单/支付/删除后在 onPageShow 重新拉取，实现真实联动） */
  @State orderList: OrderBean[] = OrderManager.getOrders();
  /** 页面是否在前台：后台时卸载 FlyToCartOverlay，防止 emitter 同时响应 */
  @State overlayActive: boolean = true;
  /** 「更多商品」推荐列表（4 个 tab 共用一份，下拉刷新统一重置） */
  @State recommendList: Commodity[] = UserMockData.getRecommendCommodities();
  /** 推荐列表当前页码 */
  private recommendPage: number = 1;
  /** 推荐列表是否正在加载下一页（防止重复触发） */
  @State recommendLoading: boolean = false;
  /** 推荐列表是否还有下一页 */
  @State recommendHasMore: boolean = UserMockData.getRecommendCommodities(2).length > 0;
  private tabs: string[] = ['全部', '待支付', '待收货', '待评价'];
  private swiperController: SwiperController = new SwiperController();
  /** 每个 tab 独立的滚动器与刷新配置（Swiper 内 4 页并存，不能共用一个 scroller） */
  private scrollers: Scroller[] = [new Scroller(), new Scroller(), new Scroller(), new Scroller()];
  private refreshConfigurators: PullToRefreshConfigurator[] = [
    this.buildConfigurator(), this.buildConfigurator(), this.buildConfigurator(), this.buildConfigurator()
  ];

  // ==================== 订单搜索 ====================
  /** 是否处于搜索态：隐藏 tab 与常购行，展示历史搜索/搜索结果 */
  @State searchMode: boolean = false;
  /** 搜索关键词：实时过滤订单（商品名称 / 订单编号） */
  @State keyword: string = '';
  /** 本地历史搜索词 */
  @State searchHistory: string[] = [];
  private searchController: TextInputController = new TextInputController();
  private searchScroller: Scroller = new Scroller();

  // ==================== 常购清单 ====================
  @State showFrequentSheet: boolean = false;
  @State frequentList: Commodity[] = [];
  @State maskOpacity: number = 0;
  @State panelOffset: number = 800;

  private buildConfigurator(): PullToRefreshConfigurator {
    return MyApp.Refresh.configurator()
      .setRefreshTopInset(0)
      .setHasLoadMore(UserMockData.getRecommendCommodities(2).length > 0)
      .setRefreshBackgroundColor($r('[module_base].color.bg_color'))
      .setRefreshContentBgColor($r('[module_base].color.bg_color'))
      .setLoadBackgroundColor($r('[module_base].color.bg_color'))
      .setLoadContentBgColor($r('[module_base].color.bg_color'));
  }

  aboutToAppear(): void {
    let params = router.getParams() as OrderPageParams;
    if (params && params.selectedIndex !== undefined) {
      this.selectedIndex = params.selectedIndex;
    }
    this.updateStatusBar();
    PreferencesUtils.get(PreferencesKey.orderSearchRecordsLocallyKey, []).then((value) => {
      this.searchHistory = value as string[];
    });
  }

  onPageShow(): void {
    this.overlayActive = true;
    this.updateStatusBar();
    // 从详情页支付/删除返回后，重新拉取最新订单数据
    this.orderList = OrderManager.getOrders();
  }

  onPageHide(): void {
    this.overlayActive = false;
  }

  private updateStatusBar(): void {
    StatusBarUtils.setActivePage('order_list');
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK,
      '#00000000', 'order_list');
  }

  /** 按 tab 过滤：0 全部 / 1 待支付 / 2 待收货 / 3 待评价 */
  private visibleOrders(tabIndex: number): OrderBean[] {
    let all = this.orderList;
    if (tabIndex === 0) {
      return all.slice();
    }
    let result: OrderBean[] = [];
    for (let i = 0; i < all.length; i++) {
      let code = all[i].statusCode;
      if (tabIndex === 1 && code === OrderStatus.UNPAID) {
        result.push(all[i]);
      } else if (tabIndex === 2 && code === OrderStatus.TO_RECEIVE) {
        result.push(all[i]);
      } else if (tabIndex === 3 && code === OrderStatus.TO_REVIEW) {
        result.push(all[i]);
      }
    }
    return result;
  }

  private goodsCount(order: OrderBean): number {
    let count = 0;
    for (let i = 0; i < order.items.length; i++) {
      count += order.items[i].quantity;
    }
    return count;
  }

  private previewItems(order: OrderBean): OrderItem[] {
    let result: OrderItem[] = [];
    let count = Math.min(5, order.items.length);
    for (let i = 0; i < count; i++) {
      result.push(order.items[i]);
    }
    return result;
  }

  private openDetail(order: OrderBean): void {
    AppRouter.toOrderDetailPage(order.id);
  }

  private deleteOrder(orderId: string): void {
    OrderManager.deleteOrder(orderId);
    this.orderList = OrderManager.getOrders();
    ToastUtil.show('订单已删除');
  }

  private buyAgain(order: OrderBean): void {
    let skipped = false;
    let added = false;
    for (let i = 0; i < order.items.length; i++) {
      let item = order.items[i];
      let commodity = CommodityRepository.getById(item.commodityId);
      if (commodity === null || !commodity.hasStock) {
        skipped = true;
        continue;
      }
      for (let count = 0; count < item.quantity; count++) {
        CartManager.addCommodity(commodity);
        // 再来一单：历史订单商品大概率不在屏幕上，坐标为 0 时 FlyOverlay 会静默跳过
        const oid = commodity.commodityId;
        AppStorage.SetOrCreate('fly_start_img', item.commodityPic);
        AppStorage.SetOrCreate('fly_start_x', AppStorage.Get<number>('fly_src_x_' + oid) ?? 0);
        AppStorage.SetOrCreate('fly_start_y', AppStorage.Get<number>('fly_src_y_' + oid) ?? 0);
        AppStorage.SetOrCreate('fly_start_w', AppStorage.Get<number>('fly_src_w_' + oid) ?? 40);
        AppStorage.SetOrCreate('fly_start_h', AppStorage.Get<number>('fly_src_h_' + oid) ?? 40);
        emitter.emit('flyToCart', { data: true });
        added = true;
      }
    }
    ToastUtil.show(skipped ? (added ? '部分商品已下架，其他商品已加入购物车' : '商品已下架') : '商品已加入购物车');
  }

  private orderAction(type: number, order: OrderBean): void {
    if (type === 0) {
      this.deleteOrder(order.id);
    } else if (type === 1) {
      this.buyAgain(order);
    } else if (type === 3) {
      this.cancelOrder(order);
    } else if (type === 4) {
      OrderManager.markPaid(order.id);
      this.orderList = OrderManager.getOrders();
      ToastUtil.show('支付成功');
    } else if (type === 5) {
      OrderManager.markReceived(order.id);
      this.orderList = OrderManager.getOrders();
      ToastUtil.show('已确认收货');
    } else if (type === 6) {
      OrderManager.markReviewed(order.id);
      this.orderList = OrderManager.getOrders();
      ToastUtil.show('评价成功');
    } else {
      ToastUtil.show('订单分享为本地演示功能');
    }
  }

  /** 待支付订单：取消（状态 -> 已取消） */
  private cancelOrder(order: OrderBean): void {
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
          OrderManager.markCancelled(order.id);
          this.orderList = OrderManager.getOrders();
          ToastUtil.show('订单已取消');
        }
      }
    });
  }

  /** 主操作按钮文案：仅对可推进状态返回非空 */
  private primaryActionTitle(order: OrderBean): string {
    if (order.statusCode === OrderStatus.UNPAID) {
      return '去支付';
    }
    if (order.statusCode === OrderStatus.TO_RECEIVE) {
      return '确认收货';
    }
    if (order.statusCode === OrderStatus.TO_REVIEW) {
      return '去评价';
    }
    return '';
  }

  /** 主操作按钮对应的 type */
  private primaryActionType(order: OrderBean): number {
    if (order.statusCode === OrderStatus.UNPAID) {
      return 4;
    }
    if (order.statusCode === OrderStatus.TO_RECEIVE) {
      return 5;
    }
    return 6;
  }

  // ==================== 搜索逻辑 ====================

  /** 退出搜索态：清空关键词、收起键盘、恢复订单列表 */
  private exitSearch(): void {
    this.searchController.stopEditing();
    this.keyword = '';
    this.searchMode = false;
  }

  /** 记录搜索词（去重、置顶、最多 10 条）并持久化 */
  private insertSearchHistory(key: string): void {
    let text = key.trim();
    if (text.length === 0) {
      return;
    }
    let next: string[] = [text];
    for (let i = 0; i < this.searchHistory.length; i++) {
      if (this.searchHistory[i] !== text) {
        next.push(this.searchHistory[i]);
      }
    }
    if (next.length > 10) {
      next = next.slice(0, 10);
    }
    this.searchHistory = next;
    PreferencesUtils.save(PreferencesKey.orderSearchRecordsLocallyKey, next);
  }

  /** 按关键词过滤订单：匹配商品名称或订单编号 */
  private searchedOrders(): OrderBean[] {
    let key = this.keyword.trim();
    let result: OrderBean[] = [];
    if (key.length === 0) {
      return result;
    }
    for (let i = 0; i < this.orderList.length; i++) {
      let order = this.orderList[i];
      let matched = order.orderNo.indexOf(key) >= 0;
      if (!matched) {
        for (let j = 0; j < order.items.length; j++) {
          if (order.items[j].commodityName.indexOf(key) >= 0) {
            matched = true;
            break;
          }
        }
      }
      if (matched) {
        result.push(order);
      }
    }
    return result;
  }

  /** 猜你想找：按关键词召回商品，最多展示 6 个 */
  private guessCommodities(): Commodity[] {
    let key = this.keyword.trim();
    if (key.length === 0) {
      return [];
    }
    let list = CommodityRepository.search(key);
    return list.length > 6 ? list.slice(0, 6) : list;
  }

  /** 该商品在历史订单中的购买件数 */
  private boughtTimes(commodityId: string): number {
    let count = 0;
    for (let i = 0; i < this.orderList.length; i++) {
      let items = this.orderList[i].items;
      for (let j = 0; j < items.length; j++) {
        if (items[j].commodityId === commodityId) {
          count += items[j].quantity;
        }
      }
    }
    return count;
  }

  /** 常购清单：按历史订单购买件数降序，最多 20 个商品 */
  private buildFrequentList(): Commodity[] {
    let ids: string[] = [];
    let times: number[] = [];
    for (let i = 0; i < this.orderList.length; i++) {
      let items = this.orderList[i].items;
      for (let j = 0; j < items.length; j++) {
        let idx = ids.indexOf(items[j].commodityId);
        if (idx >= 0) {
          times[idx] += items[j].quantity;
        } else {
          ids.push(items[j].commodityId);
          times.push(items[j].quantity);
        }
      }
    }
    // 插入排序：购买件数从多到少
    let order: number[] = [];
    for (let i = 0; i < ids.length; i++) {
      order.push(i);
    }
    for (let i = 1; i < order.length; i++) {
      let current = order[i];
      let j = i - 1;
      while (j >= 0 && times[order[j]] < times[current]) {
        order[j + 1] = order[j];
        j--;
      }
      order[j + 1] = current;
    }
    let result: Commodity[] = [];
    for (let i = 0; i < order.length && result.length < 20; i++) {
      let commodity = CommodityRepository.getById(ids[order[i]]);
      if (commodity !== null) {
        result.push(commodity);
      }
    }
    return result;
  }

  private openFrequentSheet(): void {
    this.searchController.stopEditing();
    this.frequentList = this.buildFrequentList();
    this.maskOpacity = 0;
    this.panelOffset = 800;
    // 阻止后台推荐列表覆盖常购商品图的动画起点
    AppStorage.SetOrCreate('cover_active', 'order_frequent_sheet');
    this.showFrequentSheet = true;
  }

  private closeFrequentSheet(): void {
    animateTo({
      duration: 200,
      curve: Curve.EaseIn,
      onFinish: () => {
        this.showFrequentSheet = false;
        AppStorage.SetOrCreate('cover_active', '');
      }
    }, () => {
      this.maskOpacity = 0;
      this.panelOffset = 800;
    });
  }

  /** 下拉刷新：重置订单列表 + 「更多商品」回第 1 页 */
  private doRefresh(tabIndex: number): Promise<string> {
    return new Promise<string>((resolve) => {
      setTimeout(() => {
        this.orderList = OrderManager.getOrders();
        this.recommendPage = 1;
        this.recommendList = [...UserMockData.getRecommendCommodities()];
        this.recommendHasMore = UserMockData.getRecommendCommodities(2).length > 0;
        this.recommendLoading = false;
        this.refreshConfigurators[tabIndex].setHasLoadMore(this.recommendHasMore);
        resolve('');
      }, 600);
    });
  }

  /** 上拉加载更多：追加「更多商品」下一页 */
  private doLoadMore(tabIndex: number): Promise<string> {
    return new Promise<string>((resolve) => {
      if (this.recommendLoading || !this.recommendHasMore) {
        resolve('');
        return;
      }
      this.recommendLoading = true;
      setTimeout(() => {
        const nextPage = this.recommendPage + 1;
        const items = UserMockData.getRecommendCommodities(nextPage);
        if (items.length > 0) {
          this.recommendPage = nextPage;
          this.recommendList = this.recommendList.concat(items);
        }
        this.recommendHasMore = UserMockData.getRecommendCommodities(nextPage + 1).length > 0;
        this.refreshConfigurators[tabIndex].setHasLoadMore(this.recommendHasMore);
        this.recommendLoading = false;
        resolve('');
      }, 600);
    });
  }

  build() {
    Stack() {
      Column() {
        // 顶部：返回 + 搜索框 + 购物车（与设计图一致，标题换成搜索输入框）
        Row() {
          Image($r('app.media.ic_back'))
            .width(22)
            .height(22)
            .onClick(() => {
              if (this.searchMode) {
                this.exitSearch();
              } else {
                router.back();
              }
            })

          Row() {
            Image($r('[module_base].media.ic_search'))
              .width(16)
              .height(16)
              .margin({ left: 10, right: 6 })

            TextInput({
              text: $$this.keyword,
              placeholder: '搜索我的订单',
              controller: this.searchController
            })
              .layoutWeight(1)
              .height('100%')
              .fontSize(13)
              .borderRadius(0)
              .backgroundColor(Color.Transparent)
              .fontColor($r('[module_base].color.txt_color'))
              .placeholderColor($r('[module_base].color.txt_color_999'))
              .placeholderFont({ size: 13 })
              .enterKeyType(EnterKeyType.Search)
              .padding({ left: 0, right: 0, top: 2, bottom: 0 })
              .onEditChange((isEditing: boolean) => {
                if (isEditing && !this.searchMode) {
                  this.searchMode = true;
                }
              })
              .onSubmit((enterKey: EnterKeyType) => {
                if (enterKey === EnterKeyType.Search) {
                  this.insertSearchHistory(this.keyword);
                  this.searchController.stopEditing();
                }
              })
          }
          .layoutWeight(1)
          .height(32)
          .borderRadius(16)
          .backgroundColor($r('[module_base].color.white_f6'))
          .margin({ left: 10, right: 6 })
          .onClick(() => {
            if (!this.searchMode) {
              this.searchMode = true;
            }
          })

          CartEntryView({ pageKey: 'order_list' })
        }
        .width('100%')
        .height(48)
        .padding({ left: 12, right: 8 })

        if (this.searchMode) {
          this.SearchContent()
        } else {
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
              .onClick(() => {
                if (this.selectedIndex !== index) {
                  this.selectedIndex = index
                  this.swiperController.changeIndex(index, true)
                }
              })
            }, (title: string) => title)
          }
          .width('100%')
          .height(44)
          .padding({ top: 4 })

          // 内容区：Swiper 左右滑动切换 tab 页，与顶部 tab 联动
          Swiper(this.swiperController) {
            ForEach(this.tabs, (_title: string, index: number) => {
              this.OrderPageContent(index)
            }, (title: string) => title)
          }
          .index(this.selectedIndex)
          .layoutWeight(1)
          .width('100%')
          .loop(false)
          .duration(250)
          .indicator(false)
          .onChange((index: number) => {
            this.selectedIndex = index
          })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ top: MyApp.Size.statusBar })
      .backgroundColor(Color.White)

      // 常购清单打开时，动画与规格弹层挂载到 contentCover 内，避免被遮挡或重复响应
      if (this.overlayActive && !this.showFrequentSheet) {
        FlyToCartOverlay({ pageKey: 'order_list' })
        LiveFreshSheetOverlay()
        SkuSelectOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
    // 常购清单半模态：自建蒙层 + 白面板分层，顶部圆角、占屏高 60%
    .bindContentCover($$this.showFrequentSheet, this.FrequentSheet(), {
      modalTransition: ModalTransition.NONE,
      backgroundColor: Color.Transparent
    })
  }

  // ==================== 搜索态内容 ====================

  @Builder
  SearchContent() {
    if (this.keyword.trim().length === 0) {
      this.SearchHistoryView()
    } else {
      List({ scroller: this.searchScroller }) {
        if (this.guessCommodities().length > 0) {
          ListItem() {
            this.GuessSection()
          }
        }

        ForEach(this.searchedOrders(), (order: OrderBean) => {
          ListItem() {
            this.OrderCard(order)
          }
        }, (order: OrderBean) => order.id)

        if (this.searchedOrders().length === 0) {
          ListItem() {
            this.SearchEmptyView()
          }
        }
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Fade)
      .backgroundColor($r('[module_base].color.bg_color'))
    }
  }

  /** 未输入关键词时的历史搜索 */
  @Builder
  SearchHistoryView() {
    Column() {
      if (this.searchHistory.length > 0) {
        Row() {
          Text('历史搜索')
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color_666'))
          Blank()
          Image($r('app.media.ic_delete_btn'))
            .width(20)
            .height(20)
            .onClick(() => {
              this.searchHistory = [];
              PreferencesUtils.save(PreferencesKey.orderSearchRecordsLocallyKey, this.searchHistory);
            })
        }
        .width('100%')
        .height(46)
        .padding({ left: 12, right: 12 })

        Flex({ direction: FlexDirection.Row, wrap: FlexWrap.Wrap }) {
          ForEach(this.searchHistory, (item: string) => {
            Text(item)
              .height(28)
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))
              .backgroundColor($r('[module_base].color.white_f6'))
              .borderRadius(4)
              .padding({ left: 12, right: 12 })
              .margin({ right: 8, bottom: 8 })
              .onClick(() => {
                this.keyword = item;
                this.insertSearchHistory(item);
              })
          }, (item: string) => item)
        }
        .width('100%')
        .padding({ left: 12, right: 12 })
      }
    }
    .width('100%')
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(Color.White)
  }

  @Builder
  GuessSection() {
    Column() {
      Text('猜你想找')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('[module_base].color.txt_color'))
        .width('100%')
        .padding({ left: 12, top: 12, bottom: 10 })

      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.guessCommodities(), (item: Commodity) => {
            this.GuessCard(item)
          }, (item: Commodity) => item.commodityId)
        }
        .padding({ left: 12, right: 12 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
    }
    .width('100%')
    .backgroundColor(Color.White)
    .padding({ bottom: 12 })
  }

  @Builder
  GuessCard(item: Commodity) {
    Column() {
      Image(item.commodityPic)
        .width('100%')
        .aspectRatio(1)
        .objectFit(ImageFit.Contain)
        .borderRadius(6)
        .interpolation(ImageInterpolation.None)
        .onAreaChange((_old: Area, nw: Area) => {
          // 记录商品图屏幕坐标，供加购抛物线动画取起点
          const gx = Number(nw.globalPosition.x);
          const gy = Number(nw.globalPosition.y);
          const w = Number(nw.width);
          const h = Number(nw.height);
          const cid = item.commodityId;
          AppStorage.SetOrCreate('fly_src_x_' + cid, gx + w / 2);
          AppStorage.SetOrCreate('fly_src_y_' + cid, gy + h / 2);
          AppStorage.SetOrCreate('fly_src_w_' + cid, w);
          AppStorage.SetOrCreate('fly_src_h_' + cid, h);
        })

      Text(this.boughtTimes(item.commodityId) > 0 ? '近半年买过' : '为你推荐')
        .fontSize(10)
        .fontColor($r('[module_base].color.txt_color_999'))
        .maxLines(1)
        .margin({ top: 5 })

      Row() {
        Text(`¥${MoneyUtils.formattedAmount(item.price)}`)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('[module_base].color.red_color'))
        Text(`/${item.commodityUnit}`)
          .fontSize(10)
          .fontColor($r('[module_base].color.txt_color_999'))
          .margin({ left: 1 })
        Blank()
        AddCartButtonView({ commodity: item })
      }
      .width('100%')
      .alignItems(VerticalAlign.Bottom)
      .margin({ top: 2 })
    }
    .width((MyApp.Size.screenWidth - 24 - 16) / 3)
    .padding(6)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .alignItems(HorizontalAlign.Start)
    .onClick(() => AppRouter.toCommodityDetailPage(item.commodityId))
  }

  @Builder
  SearchEmptyView() {
    Column() {
      Image($r('app.media.img_order_empty'))
        .width(130)
        .height(95)
        .margin({ top: 40 })
      Text('没有找到相关订单')
        .fontSize(14)
        .fontColor($r('[module_base].color.txt_color_999'))
        .margin({ top: 8 })
    }
    .width('100%')
    .padding({ bottom: 40 })
  }

  // ==================== 最近常买 / 常购清单 ====================

  @Builder
  RecentSection() {
    Row() {
      Text('最近常买的商品')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('[module_base].color.txt_color'))
      Blank()
      Text('常购清单')
        .fontSize(12)
        .fontColor(Color.White)
        .height(26)
        .borderRadius(13)
        .padding({ left: 12, right: 12 })
        .backgroundColor('#20AE5B')
        .onClick(() => this.openFrequentSheet())
    }
    .width('100%')
    .height(46)
    .padding({ left: 12, right: 12 })
    .backgroundColor(Color.White)
    .margin({ top: 8, bottom: 8 })
  }

  @Builder
  FrequentSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：全屏固定，只做透明度淡入（不位移），点击关闭
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
        .opacity(this.maskOpacity)
        .onClick(() => this.closeFrequentSheet())

      // 白色面板：顶部圆角 16，占屏高 60%，从底部滑入
      Column() {
        Row() {
          Text('常购清单')
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('[module_base].color.txt_color'))
          Blank()
          Text('根据历史订单推荐')
            .fontSize(11)
            .fontColor($r('[module_base].color.txt_color_999'))
        }
        .width('100%')
        .height(52)
        .padding({ left: 16, right: 16 })

        Divider()
          .color($r('[module_base].color.line_gray'))
          .strokeWidth(0.5)

        if (this.frequentList.length === 0) {
          Column() {
            Text('暂无购买记录')
              .fontSize(14)
              .fontColor($r('[module_base].color.txt_color_999'))
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List() {
            ForEach(this.frequentList, (item: Commodity) => {
              ListItem() {
                this.FrequentRow(item)
              }
            }, (item: Commodity) => item.commodityId)
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .padding({ top: 4, bottom: 20 })
        }
      }
      .width('100%')
      .height('60%')
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 16, topRight: 16 })
      .clip(true)
      .translate({ y: this.panelOffset })

      // 半模态内独立处理规格选择与加购动画，终点仍为右上角购物车
      LiveFreshSheetOverlay()
      SkuSelectOverlay()
      FlyToCartOverlay({ pageKey: 'order_list' })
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

  @Builder
  FrequentRow(item: Commodity) {
    Row() {
      Image(item.commodityPic)
        .width(52)
        .height(52)
        .objectFit(ImageFit.Contain)
        .borderRadius(8)
        .backgroundColor('#FAFAFA')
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
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row() {
          Text(`¥${MoneyUtils.formattedAmount(item.price)}`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('[module_base].color.red_color'))
          Text(`已购 ${this.boughtTimes(item.commodityId)} 次`)
            .fontSize(11)
            .fontColor($r('[module_base].color.txt_color_999'))
            .margin({ left: 8 })
        }
        .margin({ top: 6 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 10 })

      AddCartButtonView({ commodity: item })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 10, bottom: 10 })
  }

  @Builder
  OrderPageContent(tabIndex: number) {
    PullToRefresh({
      refreshConfigurator: this.refreshConfigurators[tabIndex],
      scroller: this.scrollers[tabIndex],
      customList: () => {
        this.TabContentList(tabIndex)
      },
      onRefresh: () => {
        return this.doRefresh(tabIndex)
      },
      onLoadMore: () => {
        return this.doLoadMore(tabIndex)
      }
    })
    .width('100%')
    .height('100%')
    .backgroundColor($r('[module_base].color.bg_color'))
  }

  @Builder
  TabContentList(tabIndex: number) {
    List({ scroller: this.scrollers[tabIndex] }) {
      ListItem() {
        this.RecentSection()
      }
      if (this.visibleOrders(tabIndex).length > 0) {
        ForEach(this.visibleOrders(tabIndex), (order: OrderBean) => {
          ListItem() {
            this.OrderCard(order)
          }
        }, (order: OrderBean) => order.id)
        // 全部 tab 有订单时：订单列表底部接「更多商品」
        ListItem() {
          this.RecommendSection()
        }
      } else {
        ListItem() {
          this.EmptyOrders()
        }
      }
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    // 去掉 Spring 回弹，否则边缘回弹吞掉手势，PullToRefresh 收不到位移
    .edgeEffect(EdgeEffect.Fade)
    // 下拉时父容器（PullToRefresh）优先消费手势；上拉列表自身优先
    .nestedScroll({
      scrollForward: NestedScrollMode.PARENT_FIRST,
      scrollBackward: NestedScrollMode.SELF_FIRST
    })
    .onReachStart(() => {
      // 到达顶部，开启下拉刷新
      this.refreshConfigurators[tabIndex].setHasRefresh(true)
    })
    .onReachEnd(() => {
      // 到达底部，若还有下一页则允许上拉加载
      this.refreshConfigurators[tabIndex].setHasLoadMore(this.recommendHasMore)
    })
  }

  /** 「更多商品」区：公共分割线标题 + 公共双列瀑布流 + 加载 footer（与首页/搜索页/详情页同款） */
  @Builder
  RecommendSection() {
    Column() {
      HeaderAndFooter({ name: '更多商品' })

      UserRecommendView({ commodities: this.recommendList })

      // 加载中动画统一由 PullToRefresh 的 footer 展示，避免双份加载效果
      if (!this.recommendLoading && !this.recommendHasMore) {
        Text('— 没有更多了 —')
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_999'))
          .width('100%')
          .height(36)
          .textAlign(TextAlign.Center)
      }
    }
    .width('100%')
    .padding({ bottom: 16 })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  OrderCard(order: OrderBean) {
    Column() {
      // 头部：下单时间 + 订单状态
      Row() {
        Text(order.createTime)
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))
        Blank()
        Text(order.statusText)
          .fontSize(13)
          .fontColor(this.statusColor(order.statusCode))
      }
      .width('100%')
      .padding({ top: 14, bottom: 10 })

      // 商品区域：浅灰圆角卡片
      Column() {
        if (order.items.length === 1) {
          Row() {
            Image(order.items[0].commodityPic)
              .width(72)
              .height(72)
              .objectFit(ImageFit.Contain)
              .borderRadius(8)
            Column() {
              Row() {
                Text(order.items[0].commodityName)
                  .fontSize(14)
                  .fontColor($r('[module_base].color.txt_color'))
                  .layoutWeight(1)
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(`¥${MoneyUtils.formattedAmount(order.items[0].price)}`)
                  .fontSize(15)
                  .fontColor($r('[module_base].color.txt_color'))
                  .margin({ left: 8 })
              }
              .width('100%')
              Text(`单价:¥${MoneyUtils.formattedAmount(order.items[0].price)}/${order.items[0].commodityUnit}`)
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_999'))
                .margin({ top: 6 })
              Text(`数量:${order.items[0].quantity}${order.items[0].commodityUnit}`)
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_999'))
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 10 })
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
        } else {
          Scroll() {
            Row() {
              ForEach(this.previewItems(order), (item: OrderItem) => {
                Image(item.commodityPic)
                  .width(58)
                  .height(58)
                  .objectFit(ImageFit.Contain)
                  .borderRadius(8)
                  .margin({ right: 8 })
              }, (item: OrderItem) => item.commodityId)
              if (order.items.length > 5) {
                Text('···')
                  .fontSize(18)
                  .fontColor($r('[module_base].color.txt_color_999'))
              }
            }
            .alignItems(VerticalAlign.Center)
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .align(Alignment.Start)
        }
      }
      .width('100%')
      .padding(10)
      .backgroundColor('#FAFAFA')
      .borderRadius(10)

      // 合计：共 N 件商品 实付
      Row() {
        Text(`共 ${this.goodsCount(order)} 件商品  实付`)
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_666'))
        Text(`¥${MoneyUtils.formattedAmount(order.payAmount)}`)
          .fontSize(16)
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
      .padding({ top: 14 })

      // 操作按钮：主操作（去支付/确认收货/去评价） + 取消/删除 + 再来一单 + 分享
      Row() {
        if (this.primaryActionTitle(order).length > 0) {
          this.OrderPrimaryActionButton(this.primaryActionTitle(order), this.primaryActionType(order), order)
        }
        this.OrderActionButton(this.leftActionTitle(order), this.leftActionType(order), order)
        this.OrderActionButton('再来一单', 1, order)
        this.OrderActionButton('分享', 2, order)
      }
      .width('100%')
      .justifyContent(FlexAlign.End)
      .padding({ top: 12, bottom: 14 })
    }
    .width('100%')
    .padding({ left: 12, right: 12 })
    .backgroundColor(Color.White)
    .margin({ bottom: 8 })
    // 整张卡片点击进入订单详情（操作按钮自身消费点击事件，不受影响）
    .onClick(() => this.openDetail(order))
  }

  /** 订单列表左侧操作：待支付显示「取消订单」，其余显示「删除订单」 */
  private leftActionTitle(order: OrderBean): string {
    return order.statusCode === OrderStatus.UNPAID ? '取消订单' : '删除订单';
  }

  /** 订单列表左侧操作对应的 type：待支付走取消(3)，其余走删除(0) */
  private leftActionType(order: OrderBean): number {
    return order.statusCode === OrderStatus.UNPAID ? 3 : 0;
  }

  private statusColor(code: number): ResourceColor {
    if (code === OrderStatus.UNPAID) {
      return '#ff0000';
    }
    if (code === OrderStatus.CANCELLED) {
      return $r('[module_base].color.txt_color_999');
    }
    return $r('[module_base].color.txt_color');
  }

  @Builder
  OrderActionButton(title: string, type: number, order: OrderBean) {
    Text(title)
      .fontSize(12)
      .fontColor($r('[module_base].color.txt_color'))
      .textAlign(TextAlign.Center)
      .height(28)
      .padding({ left: 12, right: 12 })
      .borderRadius(16)
      .border({ width: 1, color: $r('[module_base].color.line_gray') })
      .margin({ left: 10 })
      .onClick(() => this.orderAction(type, order))
  }

  /** 主操作按钮（去支付 / 确认收货 / 去评价）：绿色填充，与次要按钮区分 */
  @Builder
  OrderPrimaryActionButton(title: string, type: number, order: OrderBean) {
    Text(title)
      .fontSize(12)
      .fontColor(Color.White)
      .textAlign(TextAlign.Center)
      .height(28)
      .padding({ left: 14, right: 14 })
      .borderRadius(16)
      .backgroundColor($r('[module_base].color.green_color'))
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
      Text('暂无订单')
        .fontSize(14)
        .fontColor($r('[module_base].color.txt_color_999'))
        .margin({ top: 8 })
      Row() {
        Text('查看三个月以前订单')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color_666'))
        Image($r('app.media.ic_arrow_down_white'))
          .width(12)
          .height(12)
          .fillColor($r('[module_base].color.txt_color_999'))
          .margin({ left: 6 })
          .rotate({ angle: 180 })
      }
      .height(44)
      .padding({ left: 24, right: 24 })
      .borderRadius(22)
      .backgroundColor(Color.White)
      .margin({ top: 40 })
      .onClick(() => ToastUtil.show('暂无可查看的历史订单'))
      // 「更多商品」标题：统一复用公共 HeaderAndFooter（分割线 + 矢量菱形），与全部 tab/首页/搜索页/购物车页一致
      HeaderAndFooter({ name: '更多商品' })
        .margin({ top: 38 })

      UserRecommendView({ commodities: this.recommendList })

      // 加载中动画统一由 PullToRefresh 的 footer 展示，避免双份加载效果
      if (!this.recommendLoading && !this.recommendHasMore) {
        Text('— 没有更多了 —')
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_999'))
          .width('100%')
          .height(36)
          .textAlign(TextAlign.Center)
          .margin({ bottom: 16 })
      }
    }
    .width('100%')
  }
}
