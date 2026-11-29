import { router } from '@kit.ArkUI';
import { CartInfo } from 'module_base/src/main/ets/bean/CartBean';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { CommodityWaterfallView } from 'module_base/src/main/ets/view/CommodityWaterfallView';
import { CartEntryView } from 'module_base/src/main/ets/view/CartEntryView';
import { FlyToCartOverlay } from 'module_base/src/main/ets/view/FlyToCartOverlay';
import { LiveFreshSheetOverlay } from 'module_base/src/main/ets/view/LiveFreshSheetOverlay';
import { SkuSelectOverlay } from 'module_base/src/main/ets/view/SkuSelectOverlay';
import { PullToRefresh } from 'module_base/src/main/ets/refresh/MyPullToRefresh';
import { PullToRefreshConfigurator } from 'module_base/src/main/ets/refresh/MyPullToRefreshConfigurator';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { CartMockData, CouponCategory, CouponItem } from '../bean/MockData';
import { ExchangeSheetView } from '../view/ExchangeSheetView';

interface CouponPageParams {
  source: string;
}

/** 购物车各「去凑单」入口共用的促销商品页。 */
@Entry
@Component
export struct CouponPage {
  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  @State categories: CouponCategory[] = [];
  @State displayItems: CouponItem[] = [];
  /** 瀑布流展示用商品（由 displayItems 派生） */
  @State displayCommodities: Commodity[] = [];
  @State selectedCategory: string = 'all';
  @State keyword: string = '';
  @State showCategoryPanel: boolean = false;
  @State showExchangeSheet: boolean = false;
  @State showSortPanel: boolean = false;
  @State showPricePanel: boolean = false;
  /** 换购弹层自建动画状态：与确认订单页地址弹层同一套模式——遮罩只做透明度淡入，面板从屏外 translate 滑入 */
  @State exchangeMaskOpacity: number = 0;
  @State exchangePanelOffset: number = 0;
  @State sortType: number = 0;
  @State priceRange: number = 0;
  /** 页面是否可见：不可见时卸载全局弹层，避免后台页面同时响应 emitter 出现重复弹框 */
  @State overlayActive: boolean = true;
  /** 排序选项：综合/折扣/价格升序/价格降序 */
  private sortOptions: string[] = ['综合', '折扣', '价格升序', '价格降序'];
  /** 价格区间选项 */
  private priceRanges: string[] = ['不限', '0-5元', '5-10元', '10-20元', '20-50元', '50-100元', '100元以上'];
  private source: string = 'fresh';
  private allItems: CouponItem[] = [];
  private listScroller: Scroller = new Scroller();
  /** 当前已加载页码（上拉加载更多） */
  private page: number = 1;
  /** 加载更多进行中，防止重复触发 */
  private isLoadingMore: boolean = false;
  // 与购物车页一致：开启上拉加载，刷新/加载区域背景跟随页面灰底
  private refreshConfigurator: PullToRefreshConfigurator = MyApp.Refresh.configurator()
    .setHasLoadMore(true)
    .setRefreshBackgroundColor($r('[module_base].color.bg_color'))
    .setRefreshContentBgColor($r('[module_base].color.bg_color'))
    .setLoadBackgroundColor($r('[module_base].color.bg_color'))
    .setLoadContentBgColor($r('[module_base].color.bg_color'));

  aboutToAppear(): void {
    const params = router.getParams() as CouponPageParams;
    this.source = params?.source === 'fruit' ? 'fruit' : 'fresh';
    this.categories = CartMockData.getCouponCategories(this.source);
    let ids = this.cartExcludeIds();
    this.allItems = CartMockData.getCouponItems(this.source, 1, ids);
    this.applyFilters();
    this.refreshConfigurator.setHasLoadMore(this.hasMore());
  }

  onPageShow(): void {
    this.overlayActive = true;
    // 与购物车页一致：透明状态栏 + 深色图标，白色由页面内状态栏占位 Column 覆盖。
    // 不设白底，弹层遮罩才能把状态栏区域一起压暗，不会在顶部留一条高亮白边
    StatusBarUtils.setActivePage('coupon');
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK, '#00000000', 'coupon');
  }

  /** 离开本页时卸载全局弹层，防止后台页面与目标页同时响应 emitter 出现重复弹框 */
  onPageHide(): void {
    this.overlayActive = false;
  }

  onBackPress(): boolean {
    if (this.showCategoryPanel) {
      this.showCategoryPanel = false;
      return true;
    }
    if (this.showSortPanel) {
      this.showSortPanel = false;
      return true;
    }
    if (this.showPricePanel) {
      this.showPricePanel = false;
      return true;
    }
    return false;
  }

  private sortText(): string {
    return this.sortOptions[this.sortType] ?? '综合';
  }

  private priceText(): string {
    return this.priceRange === 0 ? '价格区间' : (this.priceRanges[this.priceRange] ?? '价格区间');
  }

  private categoryPanelHeight(): number {
    let rows = Math.ceil(this.categories.length / 3);
    return rows * 36 + Math.max(0, rows - 1) * 10;
  }

  /** 按搜索词、分类、价格区间与排序派生列表；resetScroll 为 false 时保持当前滚动位置（加载更多） */
  private applyFilters(resetScroll: boolean = true): void {
    let key = this.keyword.trim();
    let result: CouponItem[] = [];
    for (let i = 0; i < this.allItems.length; i++) {
      let item = this.allItems[i];
      if (this.selectedCategory !== 'all' && item.category !== this.selectedCategory) {
        continue;
      }
      if (key.length > 0 && !item.commodity.commodityName.includes(key) &&
        !item.commodity.commoditySubName.includes(key)) {
        continue;
      }
      // 价格区间筛选：index 0=不限, 1=0-5元, 2=5-10元, 3=10-20元, 4=20-50元, 5=50-100元, 6=100元以上
      let price = item.commodity.price;
      let skip = false;
      switch (this.priceRange) {
        case 1: skip = price < 0 || price > 5; break;
        case 2: skip = price < 5 || price > 10; break;
        case 3: skip = price < 10 || price > 20; break;
        case 4: skip = price < 20 || price > 50; break;
        case 5: skip = price < 50 || price > 100; break;
        case 6: skip = price <= 100; break;
        default: skip = false;
      }
      if (skip) {
        continue;
      }
      result.push(item);
    }
    if (this.sortType === 1) { // 折扣优先（暂用原价高低代替）
      result.sort((a: CouponItem, b: CouponItem) => (b.commodity.oldPrice ?? 0) - (a.commodity.oldPrice ?? 0));
    } else if (this.sortType === 2) { // 价格升序
      result.sort((a: CouponItem, b: CouponItem) => a.commodity.price - b.commodity.price);
    } else if (this.sortType === 3) { // 价格降序
      result.sort((a: CouponItem, b: CouponItem) => b.commodity.price - a.commodity.price);
    }
    this.displayItems = result;
    let commodities: Commodity[] = [];
    for (let i = 0; i < result.length; i++) {
      commodities.push(result[i].commodity);
    }
    this.displayCommodities = commodities;
    if (resetScroll) {
      this.listScroller.scrollEdge(Edge.Top);
    }
  }

  /** 关闭所有顶部下拉面板（点击顶部其他按钮时收起已展开的弹框） */
  private closeAllPanels(): void {
    this.showCategoryPanel = false;
    this.showSortPanel = false;
    this.showPricePanel = false;
  }

  private selectCategory(id: string): void {
    this.selectedCategory = id;
    this.closeAllPanels();
    this.applyFilters();
  }

  /** 下拉刷新：回到第一页商品（重新排除购物车已有） */
  private doRefresh(): Promise<string> {
    return new Promise<string>((resolve) => {
      setTimeout(() => {
        this.page = 1;
        let ids = this.cartExcludeIds();
        this.allItems = CartMockData.getCouponItems(this.source, 1, ids);
        this.applyFilters();
        this.refreshConfigurator.setHasLoadMore(this.hasMore());
        resolve('');
      }, 800);
    });
  }

  /** 上拉加载更多：追加下一页商品，到商品池末尾后不再加载 */
  private doLoadMore(): Promise<string> {
    return new Promise<string>((resolve) => {
      if (this.isLoadingMore || !this.hasMore()) {
        resolve('');
        return;
      }
      this.isLoadingMore = true;
      setTimeout(() => {
        this.page += 1;
        let ids = this.cartExcludeIds();
        this.allItems = this.allItems.concat(CartMockData.getCouponItems(this.source, this.page, ids));
        this.applyFilters(false);
        this.isLoadingMore = false;
        resolve('');
      }, 800);
    });
  }

  /** 购物车已有商品 ID，排除凑单池 */
  private cartExcludeIds(): Set<string> {
    let ids = new Set<string>();
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      ids.add(this.cartInfo.cartItems[i].commodityId);
    }
    return ids;
  }

  /** 是否还有下一页 */
  private hasMore(): boolean {
    return this.page * 20 < this.totalItems();
  }

  /** 凑单商品池总数（排除购物车已有） */
  private totalItems(): number {
    return CartMockData.getCouponItemsTotal(this.cartExcludeIds());
  }

  /** 商品列表（PullToRefresh 的 customList，下拉时整体下移） */
  @Builder
  CouponList() {
    if (this.displayCommodities.length > 0) {
      // 用 List 承载瀑布流（与购物车推荐区一致）：内容不足一屏时仍顶部对齐
      List({ scroller: this.listScroller }) {
        ListItem() {
          Column() {
            CommodityWaterfallView({ commodities: this.displayCommodities })
          }
          .width('100%')
          .padding({ top: 10, bottom: MyApp.Size.safeArea })
        }
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .onReachEnd(() => {
        // 到底自动加载下一页（无限滑动感知），保留 PullToRefresh.onLoadMore 作为手动兜底
        if (!this.isLoadingMore && this.hasMore()) {
          this.page += 1;
          let ids = this.cartExcludeIds();
          this.allItems = this.allItems.concat(CartMockData.getCouponItems(this.source, this.page, ids));
          this.applyFilters(false);
          this.refreshConfigurator.setHasLoadMore(this.hasMore());
        }
      })
    } else {
      Column() {
        Text('暂无符合条件的促销商品')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color_999'))
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column() {
        Column() {
        }
        .width('100%')
        .height(MyApp.Size.statusBar)
        .backgroundColor(Color.White)

        this.NavigationBar()
        this.PromotionBar()
        this.CategoryBar()
        this.FilterBar()

        PullToRefresh({
          refreshConfigurator: this.refreshConfigurator,
          scroller: this.listScroller,
          customList: () => {
            this.CouponList();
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

      if (this.showCategoryPanel) {
        this.CategoryOverlay()
      }

      if (this.showSortPanel) {
        this.SortPanelOverlay()
      }

      if (this.showPricePanel) {
        this.PricePanelOverlay()
      }

      if (this.showExchangeSheet) {
        this.ExchangeOverlay()
      }

      // 抛物线飞入购物车动画覆盖层（Z 轴最高，全屏透明）
      // 换购弹层打开时卸载主页面动画层，避免与弹层内动画层同时响应 emitter 造成重复飞行/起点错乱
      if (this.overlayActive && !this.showExchangeSheet) {
        FlyToCartOverlay({ pageKey: 'coupon' })
        LiveFreshSheetOverlay()
        SkuSelectOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }

  /** 打开换购弹层：置 cover_active 拦截后台瀑布流写 fly_src_ 起点，与购物车页/订单页半模态同一套模式 */
  private openExchangeSheet(): void {
    AppStorage.SetOrCreate('cover_active', 'coupon_exchange_sheet');
    this.showExchangeSheet = true;
  }

  /** 关闭换购弹层：蒙层淡出、面板下滑，动画结束后再置 showExchangeSheet=false 销毁并清空 cover_active */
  private closeExchangeSheet(): void {
    animateTo({
      duration: 200,
      curve: Curve.EaseIn,
      onFinish: () => {
        this.showExchangeSheet = false;
        AppStorage.SetOrCreate('cover_active', '');
      }
    }, () => {
      this.exchangeMaskOpacity = 0;
      this.exchangePanelOffset = MyApp.Size.screenHeight;
    });
  }

  /** 选择换购商品浮层：上方保留可见的促销页头部并压暗，下方白色圆角弹层；蒙层淡入 + 面板从屏外上滑 */
  @Builder
  ExchangeOverlay() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：全屏固定，只做透明度淡入（不位移），点击关闭
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.3)')
        .opacity(this.exchangeMaskOpacity)
        .onClick(() => {
          this.closeExchangeSheet();
        })

      // 白色面板：单独从底部滑入（translateY），避免遮罩跟着一起滑
      ExchangeSheetView({
        onClose: () => {
          this.closeExchangeSheet();
        },
        onSubmit: () => {
          this.closeExchangeSheet();
          AppRouter.toCartPage();
        }
      })
        .width('100%')
        .height('86%')
        .translate({ y: this.exchangePanelOffset })

      // 弹层内独立处理加购动画：挂在遮罩/白面板之上（Z 轴最高），终点仍为右上角 pageKey='coupon' 购物车
      // 与主页面动画层互斥（弹层打开时主页面层已卸载），不会重复响应 emitter
      FlyToCartOverlay({ pageKey: 'coupon' })
    }
    .width('100%')
    .height('100%')
    .onAppear(() => {
      // 打开时先复位到屏外/全透明，再 260ms EaseOut 滑入，保证每次都有从下往上的入场动画
      this.exchangeMaskOpacity = 0;
      this.exchangePanelOffset = MyApp.Size.screenHeight;
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.exchangeMaskOpacity = 1;
        this.exchangePanelOffset = 0;
      });
    })
  }

  @Builder
  NavigationBar() {
    Row() {
      Image($r('[module_base].media.ic_back'))
        .width(40)
        .height(48)
        .padding(11)
        .objectFit(ImageFit.Contain)
        .onClick(() => {
          router.back();
        })

      Row() {
        SymbolGlyph($r('sys.symbol.magnifyingglass'))
          .fontSize(17)
          .fontColor(['#AAAAAA'])
          .margin({ left: 12, right: 6 })

        TextInput({ text: $$this.keyword, placeholder: '搜索促销商品' })
          .layoutWeight(1)
          .height(32)
          .fontSize(12)
          .padding(0)
          .backgroundColor(Color.Transparent)
          .placeholderColor('#AAAAAA')
          .placeholderFont({ size: 12 })
          .onChange(() => {
            this.applyFilters();
          })
      }
      .layoutWeight(1)
      .height(32)
      .borderRadius(16)
      .backgroundColor('#F7F7F7')

      // 购物车入口复用公共 CartEntryView（图标、角标、跳转与其他页面一致）
      CartEntryView({ pageKey: 'coupon' })
        .margin({ left: 5 })
    }
    .width('100%')
    .height(48)
    .padding({ left: 2, right: 8 })
    .backgroundColor(Color.White)
  }

  @Builder
  PromotionBar() {
    Row() {
      Text('换购')
        .fontSize(10)
        .fontColor($r('[module_base].color.red_color'))
        .border({ width: 1, color: $r('[module_base].color.red_color'), radius: 3 })
        .padding({
          left: 4,
          right: 4,
          top: 1,
          bottom: 1
        })

      Text('满1件，享超值换购，还差1件')
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color'))
        .margin({ left: 6 })
        .layoutWeight(1)

      Row({ space: 2 }) {
        Text('去换购')
          .fontSize(13)
          .fontColor('#20A768')
        Image($r('app.media.ic_arrow_right_green'))
          .width(13)
          .height(13)
      }
        .onClick(() => {
          this.closeAllPanels();
          this.openExchangeSheet();
        })
    }
    .width('100%')
    .height(42)
    .padding({ left: 12, right: 12 })
    .backgroundColor(Color.White)
  }

  @Builder
  CategoryBar() {
    Row() {
      Scroll() {
        Row({ space: 14 }) {
          ForEach(this.categories, (category: CouponCategory) => {
            Text(category.name)
              .fontSize(13)
              .fontColor(this.selectedCategory === category.id ? '#15944B' :
                $r('[module_base].color.txt_color'))
              .fontWeight(this.selectedCategory === category.id ? FontWeight.Medium : FontWeight.Normal)
              .onClick(() => {
                this.selectCategory(category.id);
              })
          }, (category: CouponCategory) => category.id)
        }
        .padding({ left: 12, right: 10 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .height(46)

      Divider()
        .vertical(true)
        .height(18)
        .color($r('[module_base].color.line_gray'))

      Column({ space: 4 }) {
        Stack().width(16).height(1.5).backgroundColor('#666666')
        Stack().width(16).height(1.5).backgroundColor('#666666')
        Stack().width(16).height(1.5).backgroundColor('#666666')
      }
      .width(46)
      .height(46)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.closeAllPanels();
        this.showCategoryPanel = true;
      })
    }
    .width('100%')
    .height(46)
    .backgroundColor(Color.White)
  }

  @Builder
  FilterBar() {
    Row({ space: 10 }) {
      // 综合排序按钮
      Row() {
        Text(this.sortText())
          .fontSize(13)
          .fontColor(this.showSortPanel ? '#15944B' : $r('[module_base].color.txt_color_666'))
        Image($r('app.media.ic_arrow_down_white'))
          .width(12)
          .height(12)
          .fillColor(this.showSortPanel ? '#15944B' : '#999999')
          .rotate({ angle: this.showSortPanel ? 180 : 0 })
          .margin({ left: 3 })
      }
      .layoutWeight(1)
      .height(32)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(Color.White)
      .borderRadius(8)
      .border({
        width: this.showSortPanel ? 1 : 0.5,
        color: this.showSortPanel ? '#15944B' : '#E8E8E8'
      })
      .onClick(() => {
        this.showSortPanel = !this.showSortPanel;
        this.showPricePanel = false;
        this.showCategoryPanel = false;
      })

      // 价格区间按钮
      Row() {
        Text(this.priceText())
          .fontSize(13)
          .fontColor(this.showPricePanel ? '#15944B' : $r('[module_base].color.txt_color_666'))
        Image($r('app.media.ic_arrow_down_white'))
          .width(12)
          .height(12)
          .fillColor(this.showPricePanel ? '#15944B' : '#999999')
          .rotate({ angle: this.showPricePanel ? 180 : 0 })
          .margin({ left: 3 })
      }
      .layoutWeight(1)
      .height(32)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(Color.White)
      .borderRadius(8)
      .border({
        width: this.showPricePanel ? 1 : 0.5,
        color: this.showPricePanel ? '#15944B' : '#E8E8E8'
      })
      .onClick(() => {
        this.showPricePanel = !this.showPricePanel;
        this.showSortPanel = false;
        this.showCategoryPanel = false;
      })
    }
    .width('100%')
    .height(44)
    .padding({ left: 12, right: 12 })
    .backgroundColor(Color.White)
  }

  @Builder
  CategoryOverlay() {
    // 根容器自身只覆盖面板以下区域：上方顶部栏不在容器边界内，点击事件自然落到页面内容上
    Column() {
      // 白色面板
      Column() {
        Row() {
          Text('全部分类')
            .fontSize(15)
            .fontColor($r('[module_base].color.txt_color'))
            .layoutWeight(1)

          Text('×')
            .fontSize(24)
            .fontColor('#666666')
            .width(32)
            .height(32)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.showCategoryPanel = false;
            })
        }
        .width('100%')
        .height(36)

        Grid() {
          ForEach(this.categories, (category: CouponCategory) => {
            GridItem() {
              Text(category.name)
                .fontSize(13)
                .fontColor(this.selectedCategory === category.id ? '#15944B' :
                  $r('[module_base].color.txt_color'))
                .textAlign(TextAlign.Center)
                .width('100%')
                .height(36)
                .backgroundColor(this.selectedCategory === category.id ? '#EAF8EE' : '#F7F7F7')
                .borderRadius(6)
                .onClick(() => {
                  this.selectCategory(category.id);
                })
            }
          }, (category: CouponCategory) => category.id)
        }
        .width('100%')
        .height(this.categoryPanelHeight())
        .columnsTemplate('1fr 1fr 1fr')
        .columnsGap(10)
        .rowsGap(10)
        .margin({ top: 10 })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 10, bottom: 16 })
      .backgroundColor(Color.White)
      .borderRadius({ bottomLeft: 16, bottomRight: 16 })

      // 半透明遮罩（点击关闭面板）：layoutWeight 撑满面板以下剩余区域
      Column()
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('rgba(0, 0, 0, 0.3)')
        .onClick(() => {
          this.showCategoryPanel = false;
        })
    }
    .width('100%')
    .height(MyApp.Size.screenHeight - (MyApp.Size.statusBar + 90))
    .position({ x: 0, y: MyApp.Size.statusBar + 90 })
  }

  /** 顶部所有栏高度合计（statusBar + NavigationBar + PromotionBar + CategoryBar + FilterBar） */
  private static readonly TOP_BARS_HEIGHT: number = MyApp.Size.statusBar + 48 + 42 + 46 + 44;

  /** 综合排序下拉面板（从顶部 FilterBar 下沿展开，全宽，带半透明遮罩，状态栏区域不遮挡） */
  @Builder
  SortPanelOverlay() {
    // 根容器自身只覆盖 FilterBar 以下区域：上方顶部栏不在容器边界内，点击事件自然落到页面内容上
    Stack({ alignContent: Alignment.TopStart }) {
      // 半透明遮罩（点击关闭）：撑满根容器
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.3)')
        .onClick(() => {
          this.showSortPanel = false;
        })

      // 下拉面板：全宽
      Column() {
        Column() {
          ForEach(this.sortOptions, (option: string, index: number) => {
            Row() {
              Text(option)
                .fontSize(14)
                .fontColor(this.sortType === index ? '#15944B' : $r('[module_base].color.txt_color'))
                .layoutWeight(1)
              if (this.sortType === index) {
                Text('✓')
                  .fontSize(14)
                  .fontColor('#15944B')
              }
            }
            .width('100%')
            .height(44)
            .padding({ left: 16, right: 16 })
            .onClick(() => {
              this.sortType = index;
              this.showSortPanel = false;
              this.applyFilters();
            })
          }, (option: string, index: number) => `${index}_${option}`)
        }
        .width('100%')
      }
      .width('100%')
      .backgroundColor(Color.White)
      .borderRadius({ bottomLeft: 12, bottomRight: 12 })
      .shadow({ radius: 8, color: 'rgba(0,0,0,0.08)', offsetX: 0, offsetY: 2 })
    }
    .width('100%')
    .height(MyApp.Size.screenHeight - CouponPage.TOP_BARS_HEIGHT)
    .position({ x: 0, y: CouponPage.TOP_BARS_HEIGHT })
  }

  /** 价格区间横向滑动标签面板（状态栏区域不遮挡） */
  @Builder
  PricePanelOverlay() {
    // 根容器自身只覆盖 FilterBar 以下区域：上方顶部栏不在容器边界内，点击事件自然落到页面内容上
    Stack({ alignContent: Alignment.TopStart }) {
      // 半透明遮罩（点击关闭）：撑满根容器
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.3)')
        .onClick(() => {
          this.showPricePanel = false;
        })

      // 价格区间标签条：紧贴 FilterBar 下方，全宽
      Column() {
        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.priceRanges, (range: string, index: number) => {
              Text(range)
                .fontSize(13)
                .fontColor(this.priceRange === index ? '#15944B' : $r('[module_base].color.txt_color_666'))
                .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                .backgroundColor(this.priceRange === index ? '#EAF8EE' : '#F5F5F5')
                .borderRadius(14)
                .border({
                  width: this.priceRange === index ? 1 : 0,
                  color: '#15944B'
                })
                .onClick(() => {
                  this.priceRange = index;
                  this.showPricePanel = false;
                  this.applyFilters();
                })
            }, (range: string, index: number) => `${index}_${range}`)
          }
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      }
      .width('100%')
      .backgroundColor(Color.White)
      .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 2 })
    }
    .width('100%')
    .height(MyApp.Size.screenHeight - CouponPage.TOP_BARS_HEIGHT)
    .position({ x: 0, y: CouponPage.TOP_BARS_HEIGHT })
  }
}
