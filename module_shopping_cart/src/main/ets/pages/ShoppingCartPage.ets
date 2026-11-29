import { CartInfo, CartItem } from 'module_base/src/main/ets/bean/CartBean';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CartItemView } from '../view/CartItemView';
import { CartBottomBar } from '../view/CartBottomBar';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { AddressManager } from 'module_base/src/main/ets/common/AddressManager';
import { AddCartButtonView } from 'module_base/src/main/ets/view/AddCartButtonView';
import { CommodityWaterfallView } from 'module_base/src/main/ets/view/CommodityWaterfallView';
import { HeaderAndFooter } from 'module_base/src/main/ets/view/HeaderAndFooter';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { PullToRefresh, RefreshState } from 'module_base/src/main/ets/refresh/MyPullToRefresh';
import { PullToRefreshConfigurator } from 'module_base/src/main/ets/refresh/MyPullToRefreshConfigurator';
import { AddressBean, CartMockData, CouponBean, InvalidItem } from '../bean/MockData';
import { AddressSelectSheetView } from '../view/AddressSelectSheetView';
import { CouponListView } from '../view/CouponListView';
import { CouponSheetView } from '../view/CouponSheetView';
import { PriceDetailSheetContent } from '../view/PriceDetailSheet';
import { emitter } from '@kit.BasicServicesKit';
import { FlyToCartOverlay } from 'module_base/src/main/ets/view/FlyToCartOverlay';

/**
 * @author weioule
 * @date 2025-11-05
 * 购物车页面（项目样式）
 *
 * 滑动效果：
 * - 向上滑动：地址栏收缩隐藏 → 标题栏 + VIP开卡Banner 吸顶固定，列表继续上滚
 * - 向下滑动：标题栏保持不动，VIP Banner + 列表内容整体下拉，触发 PullToRefresh
 *
 * 实现方案：
 * - 地址栏：固定在页面顶部，高度随列表滚动偏移从 30 收缩到 0（滑走效果）
 * - 标题栏：固定在 PullToRefresh 外，不参与滚动与下拉
 * - VIP Banner：放在 PullToRefresh 的 customList 内、List 外，
 *   上滑时不滚动（吸顶），下拉时随内容整体下移
 * - 底部结算栏：Column 自然排列固定底部（根容器用 padding 避让状态栏，不用 margin，防止底部被 Tab 遮挡）
 */
@Entry
@Component
export struct ShoppingCartPage {
  // ---- 状态 ----
  @StorageProp('cartInfo') @Watch('onCartInfoChanged') cartInfo: CartInfo = CartManager.getCartInfo();
  @State isEditing: boolean = false;
  @State invalidItems: InvalidItem[] = CartMockData.getInvalidItems();
  /** 地址栏当前高度：随列表上滚从 30 收缩到 0（滑走隐藏） */
  @State addressBarHeight: number = ShoppingCartPage.ADDRESS_BAR_HEIGHT;
  /** 列表滚动偏移量（控制置顶按钮显隐，与首页/搜索页逻辑一致） */
  @State scrollOffset: number = 0;
  @State refreshState: number = RefreshState.FREE;
  /** 吸顶区（标题栏+VIP Banner）白色背景的透明度：随列表滚动渐变，0→1 */
  @State stickyBgOpacity: number = 0;
  /** 赠品提示条：勾选金额达到门槛时在底部弹出，10 秒后自动隐藏 */
  @State showGiftPrompt: boolean = false;
  /** 是否已领取小葱赠品（领取后内容区展示赠品商品） */
  @State giftSelected: boolean = false;
  /** 收货地址列表（@StorageLink 实时订阅 AppStorage，与首页/确认订单页三处联动） */
  @StorageLink(AddressManager.LIST_KEY) addresses: AddressBean[] = [];
  /** 当前选中地址 id（@StorageLink 实时订阅，选中/添加新地址后立即刷新） */
  @StorageLink(AddressManager.SELECTED_ID_KEY) selectedAddressId: string = '';
  /** 是否展示地址选择弹层 */
  @State showAddressSheet: boolean = false;
  /** 地址弹层动画：遮罩透明度 */
  @State addrMaskOpacity: number = 0;
  /** 地址弹层动画：内容层垂直位移 */
  @State addrPanelOffset: number = MyApp.Size.screenHeight;
  /** 是否展示底部弹框（优惠券 / 凑单助手共用一个半模态） */
  @State showSheet: boolean = false;
  /** 底部弹框内容：1 优惠券列表，2 凑单助手 */
  @State sheetKind: number = 0;
  /** 弹层动画：遮罩透明度（遮罩单独淡入，不随弹层上滑） */
  @State sheetMaskOpacity: number = 0;
  /** 弹层动画：内容层垂直位移（从屏幕下方滑入） */
  @State sheetOffset: number = MyApp.Size.screenHeight;
  /** 弹层 translate 终点：让弹层只从购物车 VipBanner 下方开始铺，顶部栏完全不被遮挡 */
  private static readonly SHEET_TOP_OFFSET: number = MyApp.Size.statusBar + 44 + 30 + 36 + 8;
  /** 是否展示「金额明细」弹层（点击结算栏中间区域弹出） */
  @State showPriceDetail: boolean = false;
  /** 底部结算栏（含凑单助手条）真实高度，实测得到；兜底结算栏 56。金额弹层遮罩精确裁到结算栏上缘 */
  @State bottomBarHeight: number = 56;

  // ---- 常量 ----
  /** 地址栏原始高度 */
  private static readonly ADDRESS_BAR_HEIGHT: number = 30;
  /** 限量赠品（小葱）满额门槛 */
  private static readonly FREE_GIFT_THRESHOLD: number = 59;
  /** 吸顶区白色背景渐变到不透明所需的滚动距离（像素） */
  private static readonly STICKY_FADE_DISTANCE: number = 40;
  /** 赠品提示条自动隐藏时长（毫秒） */
  private static readonly GIFT_PROMPT_DURATION: number = 10000;

  /** 赠品提示条定时器 id */
  private giftPromptTimer: number = -1;
  /** 本次达额是否已提示过（勾选金额低于门槛后重置） */
  private giftPromptShown: boolean = false;

  // ---- 引用 ----
  private listScroller: Scroller = new Scroller();
  // configurator() 每次返回新实例，这里覆盖本页配置不影响其他页面：
  // ① 全局配置默认关闭了上拉加载（setHasLoadMore(false)），本页需要开启
  // ② 全局配置把刷新/加载区域背景设为白色，本页改为与内容一致的 bg_color
  private refreshConfigurator: PullToRefreshConfigurator = MyApp.Refresh.configurator()
    .setHasLoadMore(true)
    .setRefreshBackgroundColor($r('[module_base].color.bg_color'))
    .setRefreshContentBgColor($r('[module_base].color.bg_color'))
    .setLoadBackgroundColor($r('[module_base].color.bg_color'))
    .setLoadContentBgColor($r('[module_base].color.bg_color'));

  // ---- 数据 ----
  @State exchangeList: Commodity[] = [];
  /** 推荐商品（@State 驱动上拉加载分页刷新） */
  @State recommendList: Commodity[] = [];
  /** 推荐商品当前页码 */
  private recommendPage: number = 1;
  /** 推荐商品总数（排除购物车+换购后，用于判断是否还有下一页） */
  private recommendTotal: number = 0;
  /** 换购区每个商品图的最新屏幕坐标 [cx, cy, w, h]，点击时写入全局缓存，避免与推荐区同商品互相覆盖 */
  private exchangeSrcMap: Map<string, number[]> = new Map();

  /** 点击换购卡片时把本卡片坐标写入全局缓存（与 CommodityItemView 的 TouchDown 兜底一致） */
  private cacheExchangeFlySource(commodity: Commodity, event: TouchEvent): void {
    let rect: number[] | undefined = this.exchangeSrcMap.get(commodity.commodityId);
    let x = rect ? rect[0] : 0;
    let y = rect ? rect[1] : 0;
    let w = rect ? rect[2] : 0;
    let h = rect ? rect[3] : 0;
    if (x <= 0 || y <= 0) {
      if (event.touches.length === 0) {
        return;
      }
      x = event.touches[0].windowX;
      y = event.touches[0].windowY;
      if (w <= 0) {
        w = 40;
      }
      if (h <= 0) {
        h = 40;
      }
    }
    const cid = commodity.commodityId;
    AppStorage.SetOrCreate('fly_src_x_' + cid, x);
    AppStorage.SetOrCreate('fly_src_y_' + cid, y);
    AppStorage.SetOrCreate('fly_src_w_' + cid, w);
    AppStorage.SetOrCreate('fly_src_h_' + cid, h);
  }

  /** 把购物车已有商品的 commodityId 转成 Set，供换购/推荐/凑单统一排除 */
  private cartExcludeIds(): Set<string> {
    let ids = new Set<string>();
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      ids.add(this.cartInfo.cartItems[i].commodityId);
    }
    return ids;
  }

  /**
   * 刷新换购区和推荐区：换购区固定展示，推荐区排除购物车已有 + 换购区商品。
   * 注意：加车后不再调用本方法。原因：同一页面已支持多列表展示重复商品（加车动画按 commodityId 取坐标，
   * 不再因页面内重复商品错乱），加购后保留推荐列表商品更符合用户预期，避免「点完加车商品就消失」。
   * 仅在首次进入 / 下拉刷新 / 加载更多时重新拉取，此时排除购物车已有是为了拉新一批不重复的推荐。
   */
  private refreshNonCartLists(): void {
    let ids = this.cartExcludeIds();
    this.exchangeList = CartMockData.getExchangeCommodities();
    this.recommendPage = 1;
    this.recommendTotal = CartMockData.getRecommendCommoditiesTotal(ids);
    this.recommendList = CartMockData.getRecommendCommodities(1, ids);
  }

  /** 推荐区是否还有下一页 */
  private recommendHasMore(): boolean {
    return this.recommendPage * 20 < this.recommendTotal;
  }
  /** 加载更多进行中（@State 驱动底部加载动画显示，同时防止重复触发） */
  @State isLoadingMore: boolean = false;
  /** 页面是否在前台：后台时卸载 FlyToCartOverlay，防止 emitter 同时响应 */
  @State overlayActive: boolean = true;
  /** 当前可用优惠券（标题栏数量与弹框共用） */
  private coupons: CouponBean[] = CartMockData.getCoupons();

  aboutToAppear(): void {
    // 状态栏：透明背景 + 深色图标（白色背景由页面内 UI 层的白色 Column 覆盖实现）
    StatusBarUtils.setActivePage('cart');
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK, '#00000000', 'cart');
    // 换购/推荐列表排除购物车已有商品
    this.refreshNonCartLists();
    // 进入页面时若已勾选金额达到门槛（如重启后回显的购物车），同样弹出赠品提示
    if (this.cartInfo.totalAmount >= ShoppingCartPage.FREE_GIFT_THRESHOLD) {
      this.showGiftPromptBar();
    }
  }

  aboutToDisappear(): void {
    this.clearGiftPromptTimer();
  }

  /** 系统返回：弹框打开时先关闭弹框 */
  onBackPress(): boolean {
    if (this.showPriceDetail) {
      this.showPriceDetail = false;
      return true;
    }
    if (this.showAddressSheet) {
      this.showAddressSheet = false;
      return true;
    }
    if (this.showSheet) {
      this.closeSheet();
      return true;
    }
    return false;
  }

  /** 打开底部弹框：遮罩与弹层从初始状态开始动画（见 BottomSheetContent.onAppear） */
  private openSheet(kind: number): void {
    this.sheetKind = kind;
    this.sheetMaskOpacity = 0;
    this.sheetOffset = MyApp.Size.screenHeight;
    // 全局标记：contentCover 弹层打开，让所有 CommodityItemView 停止写 fly_src_，
    // 避免后台主页面覆盖弹层内的正确起点坐标
    AppStorage.SetOrCreate('cover_active', 'shopping_cart_sheet');
    this.showSheet = true;
  }

  /** 关闭底部弹框：遮罩淡出、弹层下滑，动画结束后再销毁弹层 */
  private closeSheet(): void {
    animateTo({
      duration: 200,
      curve: Curve.EaseIn,
      onFinish: () => {
        this.showSheet = false;
        AppStorage.SetOrCreate('cover_active', '');
      }
    }, () => {
      this.sheetMaskOpacity = 0;
      this.sheetOffset = MyApp.Size.screenHeight;
    });
  }

  /** 从添加地址页返回时刷新地址列表（@StorageLink 已自动订阅，这里只需兜底默认选中态） */
  onPageShow(): void {
    this.overlayActive = true;
    // 切回 Tab 时不再重排换购/推荐列表：避免已加购的商品从推荐区消失。
    // 推荐列表只在首次进入 / 下拉刷新 / 加载更多时更新，此时排除购物车已有是为了拉新一批不重复的推荐。
    // 首次进入时若 AppStorage 中尚未记录选中 id，则把默认地址写入，保证与首页/确认订单页一致
    if (this.selectedAddressId.length === 0) {
      let defaultAddr = AddressManager.getSelectedAddress();
      if (defaultAddr) {
        AddressManager.select(defaultAddr);
        this.selectedAddressId = defaultAddr.id;
      }
    }
  }

  /** 根据 selectedAddressId 派生当前选中的 AddressBean，供 UI 各处使用 */
  private currentAddress(): AddressBean | null {
    return AddressManager.findByIdPublic(this.addresses, this.selectedAddressId);
  }

  /** 离开本页时卸载全局弹层，防止后台页面与目标页同时响应 emitter 出现重复弹框 */
  onPageHide(): void {
    this.overlayActive = false;
  }

  /** 购物车变化时联动赠品提示（不再重排推荐/换购列表，避免加购后商品立即从推荐区消失） */
  onCartInfoChanged(): void {
    // 金额明细弹框打开时，若用户取消全选（一个都没勾）→ 自动关闭弹框（没东西可看了）
    if (this.showPriceDetail && this.cartInfo.selectedItemCount === 0) {
      this.showPriceDetail = false;
    }
    if (this.cartInfo.totalAmount >= ShoppingCartPage.FREE_GIFT_THRESHOLD) {
      // 已领取或本次已提示过，不重复弹
      if (this.giftSelected || this.giftPromptShown) {
        return;
      }
      this.showGiftPromptBar();
    } else {
      // 勾选金额不足门槛：收回赠品、关闭提示，下次达额可再次提示
      this.giftSelected = false;
      this.showGiftPrompt = false;
      this.giftPromptShown = false;
      this.clearGiftPromptTimer();
    }
  }

  /** 弹出赠品提示条，10 秒后自动隐藏 */
  private showGiftPromptBar(): void {
    this.showGiftPrompt = true;
    this.giftPromptShown = true;
    this.clearGiftPromptTimer();
    this.giftPromptTimer = setTimeout(() => {
      this.showGiftPrompt = false;
      this.giftPromptTimer = -1;
    }, ShoppingCartPage.GIFT_PROMPT_DURATION);
  }

  private clearGiftPromptTimer(): void {
    if (this.giftPromptTimer != -1) {
      clearTimeout(this.giftPromptTimer);
      this.giftPromptTimer = -1;
    }
  }

  /** 领取小葱赠品：内容区展示赠品商品 */
  private selectGift(): void {
    this.giftSelected = true;
    this.showGiftPrompt = false;
    this.clearGiftPromptTimer();
  }

  /** 不需要赠品 */
  private declineGift(): void {
    this.giftSelected = false;
    this.showGiftPrompt = false;
    this.clearGiftPromptTimer();
  }

  /** 结算栏凑单助手：距离满 3 元还差多少 */
  private couponGap(): number {
    let gap = 3 - this.cartInfo.totalAmount;
    return gap > 0 ? Math.ceil(gap * 10) / 10 : 0;
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 页面主体
      this.PageBody()

      // 抛物线飞入购物车动画覆盖层（Z 轴最高，全屏透明）
      // 弹层打开时卸载：弹层盖在页面 Stack 之上，这里的动画层被压住看不见；
      // 弹层内的动画层挂在 BottomSheetContent Stack 顶层（遮罩/白面板之上），弹层内外互不重复响应。
      if (this.overlayActive && !this.showSheet) {
        FlyToCartOverlay({ pageKey: '' })
      }

      // 底部弹层：优惠券列表 / 凑单助手共用（页面内 Stack 层叠，而非 bindContentCover）
      // 弹层内点商品跳详情时，router push 的详情页自然盖在弹层上面，返回时弹层还在原地
      if (this.showSheet) {
        this.BottomSheetContent()
      }

      // 金额明细弹层：悬浮叠在页面 Stack 最上层。遮罩只盖列表区，底部结算栏（bottomBarHeight 实测高度）不覆盖、可点
      if (this.showPriceDetail) {
        PriceDetailSheetContent({
          bottomInset: this.bottomBarHeight,
          onClose: () => {
            this.showPriceDetail = false;
          }
        })
      }

      // 置顶按钮（与首页/搜索页同一图标、同一显隐阈值）
      // 根容器是 Stack 而非 RelativeContainer，alignRules 不生效，这里用透明包裹 Column 做底部右对齐
      Column() {
        Image($r("app.media.ic_to_top"))
          .width(36)
          .height(36)
          .visibility(this.scrollOffset > 1000 ? Visibility.Visible : Visibility.None)
          .onClick(() => {
            this.listScroller.scrollToIndex(0)
            this.scrollOffset = 0
          })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.End)
      .alignItems(HorizontalAlign.End)
      .padding({ right: 12, bottom: 40 + MyApp.Size.naviBar })
      // 透明包裹层不拦截手势，空白区域的点击穿透到下层列表，仅图标本身响应点击
      .hitTestBehavior(HitTestMode.Transparent)
    }
    .width('100%')
    .height('100%')
  }

  /** 购物车页面主体 */
  @Builder
  PageBody() {
    Column() {
      // ============ ⓪ 状态栏区域：白色背景 ============
      Column() {}
        .width('100%')
        .height(MyApp.Size.statusBar)
        .backgroundColor(Color.White)

      // ============ ① 地址栏：上滚时随内容一起向上滑出 ============
      Column() {
        // 容器高度收缩多少，内容就同步上移多少 → 视觉上是整栏向上滑出，而非原地被裁剪
        Column() {
          this.AddressBar()
        }
        .width('100%')
        .translate({ y: this.addressBarHeight - ShoppingCartPage.ADDRESS_BAR_HEIGHT })
      }
      .width('100%')
      .height(this.addressBarHeight)
      .clip(true)

      // ============ ② 标题栏：固定不动（始终白底） ============
      this.TitleBar()

      // ============ ③ 开卡一栏：固定吸顶 ============
      // 未吸顶（地址栏可见）时背景透明 → 露出页面灰底，卡片浮在灰色上；
      // 上滑吸顶时背景从透明渐变到不透明白色，下滑时反向渐变回透明
      if (this.cartInfo.cartItems.length > 0) {
        Column() {
          this.VipBanner()
        }
        .width('100%')
        // 左右 10 与列表卡片对齐；底部 6 让白色背景比卡片多延伸 6 像素
        .padding({ left: 10, right: 10, bottom: 6 })
        .backgroundColor('rgba(255, 255, 255, ' + this.stickyBgOpacity + ')')
      }

      // ============ ③ 下拉刷新区域：VIP Banner + 列表整体下拉 ============
      PullToRefresh({
        refreshConfigurator: this.refreshConfigurator,
        scroller: this.listScroller,
        customList: () => {
          this.ContentList();
        },
        onRefresh: () => {
          return this.doRefresh();
        },
        onLoadMore: () => {
          return this.doLoadMore();
        },
        changeStateOutside: (state: number) => {
          this.refreshState = state;
        }
      })
      .width('100%')
      .layoutWeight(1)
      .backgroundColor($r('[module_base].color.bg_color'))

      // ============ ④ 底部结算栏：固定底部 ============
      if (this.cartInfo.cartItems.length > 0) {
        Column() {
          // 赠品提示条与凑单助手同位互斥：赠品提示弹出时覆盖凑单助手，只展示一个；
          // 凑单弹框(showSheet)打开时隐藏凑单助手条，让 CartBottomBar 直接顶到凑单弹框下方，不留半透明间隙
          if (this.showGiftPrompt) {
            this.GiftPromptBar()
          } else if (!this.showSheet) {
            this.CouponBar()
          }
          // 只测 CartBottomBar 自身顶部 Y（不含凑单助手条）：金额弹层下沿落在此处 →
          // 凑单助手条被面板盖住不露出，只显示底部结算栏
          Column() {
            CartBottomBar({
              isEditing: this.isEditing,
              priceDetailOpen: this.showPriceDetail,
              onShowPriceDetail: () => {
                // 再次点击金额区域：弹框打开中则关闭，否则打开（切换）
                this.showPriceDetail = !this.showPriceDetail;
              }
            })
          }
          .width('100%')
          .onAreaChange((_old: Area, nw: Area) => {
            this.bottomBarHeight = Number(nw.globalPosition.y);
          })
        }
        .width('100%')
      }
    }
    .width('100%')
    .height('100%')
    // 根容器用灰色底：开卡栏透明时露出灰底（未吸顶态）；地址栏/标题栏自带白底不受影响
    // 状态栏区域由顶部白色条覆盖，不再用 padding 避让
    .backgroundColor($r('[module_base].color.bg_color'))
    // 地址选择弹层：与同页优惠券/凑单助手一致用 bindContentCover（bindSheet 在 Tab 页不弹）
    .bindContentCover($$this.showAddressSheet, this.AddressSheetContent(), {
      modalTransition: ModalTransition.NONE,
      backgroundColor: Color.Transparent
    })
  }

  /** 地址选择弹层：遮罩全屏淡入，白色面板从底部上滑（与 BottomSheetContent 同一套模板） */
  @Builder
  AddressSheetContent() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：全屏固定，只做透明度淡入（不位移），点击关闭
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.3)')
        .opacity(this.addrMaskOpacity)
        .onClick(() => {
          this.showAddressSheet = false;
        })

      // 弹层主体：顶部圆角16，占屏高70%，单独从底部滑入
      Column() {
        AddressSelectSheetView({
          addresses: $addresses,
          selectedId: this.selectedAddressId,
          onClose: () => {
            this.showAddressSheet = false;
          }
        })
      }
      .width('100%')
      .height('70%')
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 16, topRight: 16 })
      .clip(true)
      .translate({ y: this.addrPanelOffset })
    }
    .width('100%')
    .height('100%')
    .onAppear(() => {
      this.addrMaskOpacity = 0;
      this.addrPanelOffset = MyApp.Size.screenHeight;
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.addrMaskOpacity = 1;
        this.addrPanelOffset = 0;
      });
    })
  }

  /** 主列表内容（PullToRefresh 的 customList，下拉时整体下移） */
  @Builder
  ContentList() {
    Column() {
      if (this.cartInfo.cartItems.length > 0) {
        // List 内不再渲染 VIP Banner，已移到吸顶区（标题栏下方）固定显示

        List({ scroller: this.listScroller }) {
          // ① 全场换购区
          ListItem() {
            this.ExchangeSection()
          }

          // ② 限量赠品条（仅领取后展示）
          if (this.giftSelected) {
            ListItem() {
              this.FreeGiftBar()
            }
          }

          // ③ 商品列表（换购分组卡片）
          ListItem() {
            Column() {
              Row() {
                Text('换购')
                  .fontSize(10)
                  .fontColor($r('[module_base].color.red_color'))
                  .border({ width: 1, color: $r('[module_base].color.red_color'), radius: 3 })
                  .padding({ left: 4, right: 4, top: 1, bottom: 1 })

                Text('满1件，享超值换购，还差1件')
                  .fontSize(12)
                  .fontColor($r('[module_base].color.txt_color'))
                  .margin({ left: 6 })
                  .layoutWeight(1)

                Row({ space: 2 }) {
                  Text('去凑单')
                    .fontSize(12)
                    .fontColor($r('[module_base].color.red_color'))
                  Image($r('app.media.ic_arrow_right_red'))
                    .width(12)
                    .height(12)
                }
                  .onClick(() => {
                    AppRouter.toCouponPage();
                  })
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 12, bottom: 4 })

              ForEach(this.cartInfo.cartItems, (item: CartItem) => {
                CartItemView({
                  item: item,
                  showCheckbox: true,
                  isEditing: this.isEditing
                })
              }, (item: CartItem) => item.cartItemId + '_' + item.checked + '_' + item.quantity + '_' + this.isEditing)
            }
            .width('100%')
            .margin({ top: 8 })
            .backgroundColor(Color.White)
            .borderRadius(12)
            .clip(true)
            .padding({ bottom: 4 })
          }

          // ④ 失效商品
          if (this.invalidItems.length > 0) {
            ListItem() {
              this.InvalidSection()
            }
          }

          // ⑤ 更多商品分割线 + 推荐（复用全局双列瀑布流，与「我的」页/详情页同款商品卡）
          ListItem() {
            Column() {
              this.MoreDivider()
              CommodityWaterfallView({
                commodities: this.recommendList,
                state: this.refreshState,
                contentPadding:0
              })
            }
          }

          // ⑥ 加载到底提示（加载动画由 PullToRefresh 自带 footer 统一展示，此处只提示到顶）
          if (!this.recommendHasMore()) {
            ListItem() {
              Row() {
                Text('已经到底啦')
                  .fontSize(12)
                  .fontColor($r('[module_base].color.txt_color_999'))
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
              .padding({ top: 12, bottom: 12 })
            }
          }

          // 底部小间距（结算栏在 Column 文档流中不遮挡列表，无需大间距）
          ListItem() {
            Column().height(12)
          }
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .backgroundColor($r('[module_base].color.bg_color'))
        // 去掉弹簧回弹，否则下拉手势被 List 边缘回弹吞掉，PullToRefresh 收不到位移
        .edgeEffect(EdgeEffect.Fade)
        // 下拉(scrollForward)父容器优先 → PullToRefresh 先消费手势；上拉列表优先
        .nestedScroll({
          scrollForward: NestedScrollMode.PARENT_FIRST,
          scrollBackward: NestedScrollMode.SELF_FIRST
        })
        // 刷新/加载过程中锁定列表滚动；金额明细弹框打开时同样锁定列表滚动（遮罩 Transparent 不拦滚动手势，需程序化禁用）
        .enableScrollInteraction((this.refreshState == RefreshState.FREE || this.refreshState > RefreshState.Refreshing) && !this.showPriceDetail)
        .onDidScroll(() => {
          let yOffset = this.listScroller.currentOffset().yOffset;
          // 置顶按钮显隐与首页/搜索页一致（滚动超过 1000px 显示）
          this.scrollOffset = yOffset;
          // 非顶部禁止刷新，否则影响列表正常滚动
          if (yOffset != 0) {
            this.refreshConfigurator.setHasRefresh(false);
          }
          // 上滚：地址栏高度从 30 收缩到 0（滑走隐藏）
          // 下拉：地址栏最多恢复到 30（钳制上限），之后的下拉距离交由 PullToRefresh 处理，标题不再下移
          this.addressBarHeight = Math.min(ShoppingCartPage.ADDRESS_BAR_HEIGHT, Math.max(0,
            ShoppingCartPage.ADDRESS_BAR_HEIGHT - yOffset));
          // 吸顶区白色背景随滚动渐变：0 → STICKY_FADE_DISTANCE 像素内从透明过渡到不透明
          let raw = yOffset / ShoppingCartPage.STICKY_FADE_DISTANCE;
          this.stickyBgOpacity = Math.max(0, Math.min(1, raw));
        })
        .onReachStart(() => {
          // 滑动到顶部了，允许下拉刷新
          this.refreshConfigurator.setHasRefresh(true);
        })
        .onReachEnd(() => {
          // 兜底：PullToRefresh 的上拉手势依赖 scroller.isAtEnd()，
          // 内容不足一屏时该值不可靠，这里在列表到达末尾时直接触发加载更多
          this.doLoadMore();
        })
      } else {
        // 空购物车
        Column() {
          this.EmptyCartViewBuilder()
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    // 左右边距统一由外层 Column 提供，VIP Banner 与各卡片边距一致
    .padding({ left: 10, right: 10 })
  }

  /** ========= ① 地址栏 ========= */
  @Builder
  AddressBar() {
    Row() {
      Text(this.currentAddress() && this.currentAddress()!.address.length > 0
        ? this.currentAddress()!.address
        : '请选择收货地址')
        .fontSize(12)
        .fontColor($r('[module_base].color.txt_color_666'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .layoutWeight(1)
      Image($r('app.media.ic_arrow_right_gray'))
        .width(20)
        .height(20)
        .margin({ left: 4 })
    }
    .width('100%')
    .height(ShoppingCartPage.ADDRESS_BAR_HEIGHT)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.White)
    .onClick(() => {
      this.showAddressSheet = true;
    })
  }

  /** ========= ② 标题栏 ========= */
  @Builder
  TitleBar() {
    Row() {
      Text('购物车')
        .fontSize(20)
        .fontColor($r('[module_base].color.txt_color'))
        .fontWeight(FontWeight.Bold)

      Text('我常买')
        .fontSize(15)
        .fontColor($r('[module_base].color.txt_color'))
        .margin({ left: 14 })

      Text('任选2件9.9元')
        .fontSize(8)
        .fontColor(Color.White)
        .backgroundColor($r('[module_base].color.red_color'))
        .padding({ left: 4, right: 4, top: 1, bottom: 1 })
        .borderRadius(3)
        .margin({ left: 3 })

      Blank()

      Text(`优惠券(${this.coupons.length})`)
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color'))
        .onClick(() => {
          this.openSheet(1);
        })

      // 管理/完成
      Text(this.isEditing ? '完成' : '管理')
        .fontSize(15)
        .fontColor(this.cartInfo.cartItems.length > 0 ?
          $r('[module_base].color.txt_color') : $r('[module_base].color.txt_color_999'))
        .margin({ left: 16 })
        .enabled(this.cartInfo.cartItems.length > 0)
        .onClick(() => {
          if (this.cartInfo.cartItems.length > 0) {
            this.isEditing = !this.isEditing;
          }
        })
    }
    .width('100%')
    .height(44)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.White)
  }

  /** 底部弹层（方案A）：遮罩全屏淡入不位移，白色面板单独从底部上滑，顶部左右圆角16。与 ConfirmOrderPage.ItemsSheet 同一套模板 */
  @Builder
  BottomSheetContent() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：Stack已裁高到结算栏上缘，遮罩100%占满Stack（自动只到结算栏上缘），无需固定高度/position
      if (this.sheetKind === 2) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.3)')
          .opacity(this.sheetMaskOpacity)
          .onClick(() => {
            this.closeSheet();
          })
      } else {
        // 优惠券列表(sheetKind===1)：遮罩全屏
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.3)')
          .opacity(this.sheetMaskOpacity)
          .onClick(() => {
            this.closeSheet();
          })
      }

      // 关闭按钮：悬浮在白面板上缘之上的遮罩区，仅凑单助手(sheetKind===2)
      // 面板高80% of Stack(bottomBarHeight)、贴底对齐 → 面板上缘 y = 0.2*bottomBarHeight；按钮高30，定位在面板上缘上方12px
      if (this.sheetKind === 2) {
        Row() {
          Stack() {
            Text('✕')
              .fontSize(16)
              .fontColor('#4D4D4D')
          }
          .width(30)
          .height(30)
          .borderRadius(15)
          .backgroundColor(Color.White)
          .onClick(() => {
            this.closeSheet();
          })
        }
        .width('100%')
        .height(30)
        .padding({ right: 16 })
        .justifyContent(FlexAlign.End)
        .position({ x: 0, y: 0.2 * this.bottomBarHeight - 30 - 12 })
        .opacity(this.sheetMaskOpacity)
      }

      // 弹层主体：顶部圆角16，占屏高80%，单独从底部滑入。
      // 凑单助手(sheetKind===2) 时 margin bottom = 结算栏实测高度 → 面板停在购物车自身结算栏上方，下方露出 CartBottomBar
      Column() {
        if (this.sheetKind === 1) {
          CouponListView({
            onClose: () => {
              this.closeSheet();
            },
            onGotoShopping: () => {
              this.showSheet = false;
              AppRouter.toCouponPage();
            }
          })
        } else {
          CouponSheetView({
            onClose: () => {
              this.showSheet = false;
            }
          })
        }
      }
      .width('100%')
      .height('80%')
      // Stack已裁高到结算栏上缘，面板alignContent Bottom自然落在结算栏上缘，无需margin
      .margin({ bottom: 0 })
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 16, topRight: 16 })
      .clip(true)
      .translate({ y: this.sheetOffset })

      // 弹层内加购抛物线覆盖层：挂在遮罩/白面板之上（Z 轴最高），
      // 解决 contentCover 压住页面 Stack 动画层导致弹层内看不见飞行动画的问题。
      // 与页面 Stack 的动画层互斥（弹层打开时页面层已卸载），不会重复响应 emitter。
      FlyToCartOverlay({ pageKey: '' })
    }
    .width('100%')
    // 凑单助手(sheetKind===2) 时裁高=bottomBarHeight（CartBottomBar顶部Y实测）并置顶定位：
    // Stack容器本身只占屏顶到结算栏上缘，结算栏区域不在弹层范围内→触摸自然穿透到下层结算栏（可点），不再被全屏Stack拦截。
    // 关键：必须 clip —— 否则面板 translate 上滑动画不被裁剪，会从屏幕底(tab下方)一路滑上来、
    // 中途压过真实 CartBottomBar，视觉上像"从底部tab弹出 + 又重影一条结算栏"。
    // clip 后面板只在裁剪区内移动 → 从结算栏上缘"冒出来"往上滑，符合预期。
    .height(this.sheetKind === 2 ? this.bottomBarHeight : '100%')
    .position(this.sheetKind === 2 ? { x: 0, y: 0 } : undefined)
    .clip(this.sheetKind === 2)
    .onAppear(() => {
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.sheetMaskOpacity = 1;
        this.sheetOffset = 0;
      });
    })
  }

  /** ========= ③ VIP开卡Banner（浅绿底 + 会员价提示，严格对齐设计图） ========= */
  @Builder
  VipBanner() {
    Row() {
      // 会员徽章
      Stack() {
        Text('V')
          .fontSize(11)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
      }
      .width(18)
      .height(18)
      .borderRadius(4)
      .backgroundColor('#01A72B')
      .margin({ right: 6 })

      // 文案：数字加粗突出
      Text() {
        Span('最低')
        Span('9.9元')
          .fontWeight(FontWeight.Bold)
        Span('开会员，本单最多省')
        Span('6.9元')
          .fontWeight(FontWeight.Bold)
      }
      .fontSize(12)
      .fontColor($r('[module_base].color.txt_color'))
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .layoutWeight(1)

        Row({ space: 2 }) {
          Text('去看看')
            .fontSize(12)
            .fontColor('#01A72B')
          Image($r('app.media.ic_arrow_right_green'))
            .width(12)
            .height(12)
        }
          .margin({ left: 8 })
    }
    .width('100%')
    .height(36)
    .padding({ left: 12, right: 12 })
    // 顶部间距随吸顶渐变：未吸顶 8（卡片浮在灰底），吸顶后收为 0，白色背景铺满，间隙被遮住
    .margin({ top: 8 * (1 - this.stickyBgOpacity) })
    .borderRadius(8)
    // .backgroundColor('#EAF8EC')
    .backgroundColor('#CFF8E0')
    .onClick(() => {
      AppRouter.toGreenCardPage(1, '6.9');
    })
  }

  /** ========= ④ 全场换购区 ========= */
  @Builder
  ExchangeSection() {
    Column() {
      Row() {
        Text('全场换购')
          .fontSize(10)
          .fontColor(Color.White)
          .backgroundColor($r('[module_base].color.red_color'))
          .padding({ left: 5, right: 5, top: 1, bottom: 1 })
          .borderRadius(3)

        Text('换购商品8折')
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color'))
          .margin({ left: 6 })
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row({ space: 2 }) {
          Text('去凑单')
            .fontSize(12)
            .fontColor($r('[module_base].color.green_color'))
          Image($r('app.media.ic_arrow_right_green'))
            .width(12)
            .height(12)
        }
          .onClick(() => {
            AppRouter.toCouponPage('fruit');
          })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })

      Scroll() {
        Row() {
          ForEach(this.exchangeList, (commodity: Commodity) => {
            Column() {
              Stack({ alignContent: Alignment.TopStart }) {
                Image(commodity.commodityPic)
                  .width(90)
                  .height(90)
                  .borderRadius(8)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor($r('[module_base].color.white_f6'))
                  .onAreaChange((_old: Area, nw: Area) => {
                    // 弹层打开时 ExchangeSheetView/ExchangeRow 等 contentCover 组件也会写同一个 key，
                    // 后台的主页面横向 List 必须停止写入，否则会覆盖弹层内的正确起点坐标
                    const gx = Number(nw.globalPosition.x);
                    const gy = Number(nw.globalPosition.y);
                    const w = Number(nw.width);
                    const h = Number(nw.height);
                    // 本卡片坐标始终缓存，供 TouchDown 时取用（不受弹层影响）
                    this.exchangeSrcMap.set(commodity.commodityId, [gx + w / 2, gy + h / 2, w, h]);
                    if (this.showSheet) {
                      return;
                    }
                    AppStorage.SetOrCreate('fly_src_x_' + commodity.commodityId, gx + w / 2);
                    AppStorage.SetOrCreate('fly_src_y_' + commodity.commodityId, gy + h / 2);
                    AppStorage.SetOrCreate('fly_src_w_' + commodity.commodityId, w);
                    AppStorage.SetOrCreate('fly_src_h_' + commodity.commodityId, h);
                  })

                if (commodity.discountTag.length > 0) {
                  Text(commodity.discountTag)
                    .fontSize(8)
                    .fontColor($r('[module_base].color.red_color'))
                    .backgroundColor('#ffe4e1')
                    .padding({ left: 3, right: 3, top: 1, bottom: 1 })
                    .borderRadius({ topLeft: 8, bottomRight: 8 })
                }
              }
              .width(90)
              .height(90)

              Text(commodity.commodityName)
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color'))
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 4 })
                .width('100%')

              Row() {
                Text('¥' + MoneyUtils.formattedAmount(commodity.price))
                  .fontSize(13)
                  .fontColor($r('[module_base].color.red_color'))
                  .fontWeight(FontWeight.Bold)
                  .layoutWeight(1)

                AddCartButtonView({ commodity: commodity })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .margin({ top: 2 })

              if (commodity.oldPrice > commodity.price) {
                Text('¥' + MoneyUtils.formattedAmount(commodity.oldPrice))
                  .fontSize(9)
                  .fontColor($r('[module_base].color.txt_color_999'))
                  .decoration({
                    color: $r('[module_base].color.txt_color_999'),
                    type: TextDecorationType.LineThrough
                  })
                  .width('100%')
              }
            }
            .width(100)
            .padding(5)
            .alignItems(HorizontalAlign.Start)
            // 手指按下即锁定本卡片坐标，避免同商品在推荐区也可见时加购动画起点被覆盖
            .onTouch((event: TouchEvent) => {
              if (event.type === TouchType.Down) {
                this.cacheExchangeFlySource(commodity, event);
              }
            })
            // 整卡点击进入商详；加购按钮自身消费点击，不受影响
            .onClick(() => {
              AppRouter.toCommodityDetailPage(commodity.commodityId);
            })
          }, (commodity: Commodity) => commodity.commodityId)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
    }
    .width('100%')
    .margin({ top: 2 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /** ========= ⑤ 限量赠品条 ========= */
  @Builder
  FreeGiftBar() {
    Row() {
      // 绿色勾选
      Stack() {
        Stack()
          .width(20)
          .height(20)
          .borderRadius(10)
          .linearGradient({
            angle: 90,
            colors: [['#01c335', 0.0], ['#019c2a', 1.0]]
          })
        Text('✓')
          .fontSize(12)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
      }
      .width(20)
      .height(20)
      .margin({ right: 10 })

      Image($r('[module_base].media.img_product2'))
        .width(36)
        .height(36)
        .borderRadius(6)
        .objectFit(ImageFit.Cover)
        .margin({ right: 8 })

      Column() {
        Row() {
          Text('限量赠品')
            .fontSize(10)
            .fontColor(Color.White)
            .backgroundColor($r('[module_base].color.red_color'))
            .padding({ left: 4, right: 4, top: 1, bottom: 1 })
            .borderRadius(3)

          Text('一点小葱 约25g')
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color'))
            .margin({ left: 6 })
            .layoutWeight(1)
        }
        .width('100%')

        Text('送葱规则请查看商品详情')
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_999'))
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ top: 8 })
  }

  /** ========= 失效商品区 ========= */
  @Builder
  InvalidSection() {
    Column() {
      Row() {
        Text(`失效商品 ${this.invalidItems.length} 件`)
          .fontSize(15)
          .fontColor($r('[module_base].color.txt_color'))
          .fontWeight(FontWeight.Medium)
        Blank()
        Text('清空失效商品')
          .fontSize(13)
          .fontColor($r('[module_base].color.red_color'))
          .onClick(() => {
            this.invalidItems = [];
            ToastUtil.show('已清空失效商品');
          })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 12, bottom: 4 })

      ForEach(this.invalidItems, (invalid: InvalidItem) => {
        Row() {
          Stack({ alignContent: Alignment.Center }) {
            Image(invalid.pic)
              .width(80)
              .height(80)
              .borderRadius(8)
              .objectFit(ImageFit.Cover)
              .opacity(0.5)
            Text(invalid.status)
              .fontSize(11)
              .fontColor(Color.White)
              .backgroundColor('#80000000')
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .borderRadius(12)
          }
          .width(80)
          .height(80)

          Column() {
            Text(invalid.name)
              .fontSize(14)
              .fontColor($r('[module_base].color.txt_color_999'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
            Blank()
            Text(`¥${MoneyUtils.formattedAmount(invalid.price)}/份`)
              .fontSize(13)
              .fontColor($r('[module_base].color.txt_color_999'))
              .width('100%')
          }
          .layoutWeight(1)
          .height(80)
          .margin({ left: 10 })
          .alignItems(HorizontalAlign.Start)

          Row({ space: 2 }) {
            Text('找相似')
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))
            Image($r('app.media.ic_arrow_right_gray'))
              .width(12)
              .height(12)
          }
            .border({ width: 1, color: $r('[module_base].color.line_gray'), radius: 14 })
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .onClick(() => {
              ToastUtil.show('找相似功能开发中...');
            })
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 10, bottom: 10 })
        .alignItems(VerticalAlign.Center)
        // 整卡点击进入商详（该商品 hasStock=false，详情页不可加购）；找相似按钮自身消费点击，不受影响
        .onClick(() => {
          AppRouter.toCommodityDetailPage(invalid.commodityId);
        })
      }, (invalid: InvalidItem) => invalid.name)
    }
    .width('100%')
    .margin({ top: 8 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    .padding({ bottom: 4 })
  }

  /** ========= 更多商品分割线（统一复用公共 HeaderAndFooter，与首页/搜索页/详情页/订单页一致） ========= */
  @Builder
  MoreDivider() {
    HeaderAndFooter({ name: '更多商品' })
      .margin({ top: 16, bottom: 12 })
  }

  /** ========= 赠品提示条：勾选满 59 元后弹出，10 秒自动隐藏（对齐设计图） ========= */
  @Builder
  GiftPromptBar() {
    Row() {
      Text('选择赠品')
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color_666'))
        .layoutWeight(1)

      Text('不需要')
        .fontSize(12)
        .fontColor($r('[module_base].color.txt_color_666'))
        .height(28)
        .padding({ left: 14, right: 14 })
        .borderRadius(14)
        .border({ width: 0.5, color: $r('[module_base].color.line_gray') })
        .backgroundColor(Color.White)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.declineGift();
        })

      Text('小葱')
        .fontSize(12)
        .fontColor(Color.White)
        .height(28)
        .padding({ left: 16, right: 16 })
        .borderRadius(14)
        .backgroundColor('#26C753')
        .textAlign(TextAlign.Center)
        .margin({ left: 8 })
        .onClick(() => {
          this.selectGift();
        })
    }
    .width('100%')
    .height(36)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#F2FBF6')
    .border({ width: { top: 0.5 }, color: $r('[module_base].color.line_gray') })
  }

  /** ========= 底部凑单助手条（对齐设计图） ========= */
  @Builder
  CouponBar() {
    Row() {
      Text('凑单助手')
        .fontSize(14)
        .fontColor($r('[module_base].color.red_color'))
        .padding({ left: 4, right: 4, top: 1, bottom: 1 })
        .borderRadius(3)

      Text(this.couponGap() > 0 ? `还差${this.couponGap()}元可享` : '已享')
        .fontSize(12)
        .fontColor($r('[module_base].color.txt_color_666'))
        .margin({ left: 6 })

      Text('满3减3(限品类)')
        .fontSize(10)
        .fontColor('#01A72B')
        .backgroundColor('#EAF8EC')
        .padding({ left: 4, right: 4, top: 1, bottom: 1 })
        .borderRadius(3)
        .margin({ left: 4 })

      Text('?')
        .fontSize(9)
        .fontColor($r('[module_base].color.txt_color_999'))
        .width(12)
        .height(12)
        .textAlign(TextAlign.Center)
        .borderRadius(6)
        .border({ width: 0.5, color: $r('[module_base].color.txt_color_999') })
        .margin({ left: 4 })

      Blank()

      Row({ space: 2 }) {
        Text('去凑单')
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color'))
        Image($r('app.media.ic_arrow_right_gray'))
          .width(12)
          .height(12)
      }
    }
    .width('100%')
    .height(36)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFF3F3')
    .border({ width: { top: 0.5 }, color: $r('[module_base].color.line_gray') })
    .onClick(() => {
      this.openSheet(2);
    })
  }

  /** ========= 空购物车视图 ========= */
  @Builder
  EmptyCartViewBuilder() {
    Column() {
      Text('🛒')
        .fontSize(60)
        .margin({ top: 80 })
      Text('购物车空空如也')
        .fontSize(16)
        .fontColor($r('[module_base].color.txt_color_666'))
        .margin({ top: 20 })
      Text('快去挑选心仪的商品吧~')
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color_999'))
        .margin({ top: 8 })

      Stack() {
        Text('去逛逛')
          .fontSize(15)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
      }
      .width(140)
      .height(42)
      .margin({ top: 30 })
      .borderRadius(21)
      .linearGradient({
        angle: 90,
        colors: [['#01c335', 0.0], ['#019c2a', 1.0]]
      })
      .onClick(() => {
        emitter.emit('10003', { data: 1 });
      })
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('[module_base].color.bg_color'))
  }

  /** ========= PullToRefresh 回调 ========= */
  /** 下拉整体刷新：换购/推荐都重新排除购物车已有 */
  private doRefresh(): Promise<string> {
    return new Promise<string>((resolve) => {
      setTimeout(() => {
        this.refreshNonCartLists();
        this.refreshConfigurator.setHasLoadMore(this.recommendHasMore());
        resolve('');
      }, 800);
    });
  }

  /** 上拉加载更多：推荐商品追加下一页，到商品池末尾后不再加载 */
  private doLoadMore(): Promise<string> {
    return new Promise<string>((resolve) => {
      if (this.isLoadingMore || !this.recommendHasMore()) {
        resolve('');
        return;
      }
      this.isLoadingMore = true;
      setTimeout(() => {
        this.recommendPage += 1;
        let ids = this.cartExcludeIds();
        this.recommendList = this.recommendList.concat(
          CartMockData.getRecommendCommodities(this.recommendPage, ids));
        this.refreshConfigurator.setHasLoadMore(this.recommendHasMore());
        this.isLoadingMore = false;
        resolve('');
      }, 800);
    });
  }
}
