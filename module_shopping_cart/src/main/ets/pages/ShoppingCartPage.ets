import { CartInfo, CartItem } from 'module_base/src/main/ets/bean/CartBean';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CartItemView } from '../view/CartItemView';
import { CartBottomBar } from '../view/CartBottomBar';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { AddCartButtonView } from 'module_base/src/main/ets/view/AddCartButtonView';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { PullToRefresh, RefreshState } from 'module_base/src/main/ets/refresh/MyPullToRefresh';
import { PullToRefreshConfigurator } from 'module_base/src/main/ets/refresh/MyPullToRefreshConfigurator';
import { CartMockData, InvalidItem } from '../bean/MockData';
import { emitter } from '@kit.BasicServicesKit';

/**
 * @author weioule
 * @date 2025-11-05
 * 购物车页面（叮咚买菜样式）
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
  @State refreshState: number = RefreshState.FREE;
  /** 吸顶区（标题栏+VIP Banner）白色背景的透明度：随列表滚动渐变，0→1 */
  @State stickyBgOpacity: number = 0;
  /** 赠品提示条：勾选金额达到门槛时在底部弹出，10 秒后自动隐藏 */
  @State showGiftPrompt: boolean = false;
  /** 是否已领取小葱赠品（领取后内容区展示赠品商品） */
  @State giftSelected: boolean = false;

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
  private exchangeList: Commodity[] = CartMockData.getExchangeCommodities();
  /** 推荐商品（@State 驱动上拉加载分页刷新） */
  @State recommendList: Commodity[] = CartMockData.getRecommendCommodities(1);
  /** 推荐商品当前页码 */
  private recommendPage: number = 1;
  /** 推荐商品最大页数（模拟分页上限） */
  private static readonly RECOMMEND_MAX_PAGE: number = 5;
  /** 加载更多进行中（@State 驱动底部加载动画显示，同时防止重复触发） */
  @State isLoadingMore: boolean = false;

  aboutToAppear(): void {
    // 状态栏：透明背景 + 深色图标（白色背景由页面内 UI 层的白色 Column 覆盖实现）
    StatusBarUtils.setActivePage('cart');
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK, '#00000000', 'cart');
    // 进入页面时若已勾选金额达到门槛（如重启后回显的购物车），同样弹出赠品提示
    if (this.cartInfo.totalAmount >= ShoppingCartPage.FREE_GIFT_THRESHOLD) {
      this.showGiftPromptBar();
    }
  }

  aboutToDisappear(): void {
    this.clearGiftPromptTimer();
  }

  /** 购物车变化时联动赠品：达额弹提示，不足额自动回收 */
  onCartInfoChanged(): void {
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
          // 赠品提示条与凑单助手同位互斥：赠品提示弹出时覆盖凑单助手，只展示一个
          if (this.showGiftPrompt) {
            this.GiftPromptBar()
          } else {
            this.CouponBar()
          }
          CartBottomBar({
            isEditing: this.isEditing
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

                Text('去凑单 >')
                  .fontSize(12)
                  .fontColor($r('[module_base].color.red_color'))
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 12, bottom: 4 })

              ForEach(this.cartInfo.cartItems, (item: CartItem) => {
                CartItemView({
                  item: item,
                  showCheckbox: true,
                  isEditing: this.isEditing
                })
              }, (item: CartItem) => item.commodityId + '_' + item.checked + '_' + item.quantity + '_' + this.isEditing)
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

          // ⑤ 更多商品分割线 + 推荐
          ListItem() {
            Column() {
              this.MoreDivider()
              this.RecommendGrid()
            }
          }

          // ⑥ 加载到底提示（加载动画由 PullToRefresh 自带 footer 统一展示，此处只提示到顶）
          if (this.recommendPage >= ShoppingCartPage.RECOMMEND_MAX_PAGE) {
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
        // 刷新/加载过程中锁定列表滚动，避免手势冲突
        .enableScrollInteraction(this.refreshState == RefreshState.FREE || this.refreshState > RefreshState.Refreshing)
        .onDidScroll(() => {
          let yOffset = this.listScroller.currentOffset().yOffset;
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
      Text('请选择收货地址')
        .fontSize(12)
        .fontColor($r('[module_base].color.txt_color_666'))
      Text(' >')
        .fontSize(12)
        .fontColor($r('[module_base].color.txt_color_666'))
    }
    .width('100%')
    .height(ShoppingCartPage.ADDRESS_BAR_HEIGHT)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.White)
    .onClick(() => {
      ToastUtil.show('选择收货地址功能开发中...');
    })
  }

  /** ========= ② 标题栏 ========= */
  @Builder
  TitleBar() {
    Row() {
      Text('购物车')
        .fontSize(21)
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

      Text('优惠券(2)')
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color'))
        .onClick(() => {
          ToastUtil.show('优惠券功能开发中...');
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

      Text('去看看 >')
        .fontSize(12)
        .fontColor('#01A72B')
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
      ToastUtil.show('开卡功能开发中...');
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

        Text('去凑单 >')
          .fontSize(12)
          .fontColor($r('[module_base].color.green_color'))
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

          Text('找相似 >')
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_666'))
            .border({ width: 1, color: $r('[module_base].color.line_gray'), radius: 14 })
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .onClick(() => {
              ToastUtil.show('找相似功能开发中...');
            })
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 10, bottom: 10 })
        .alignItems(VerticalAlign.Center)
      }, (invalid: InvalidItem) => invalid.name)
    }
    .width('100%')
    .margin({ top: 8 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    .padding({ bottom: 4 })
  }

  /** ========= 更多商品分割线 ========= */
  @Builder
  MoreDivider() {
    Row() {
      Line()
        .height(0.5)
        .width(60)
        .backgroundColor($r('[module_base].color.line_gray'))
      Text('◆ ')
        .fontSize(8)
        .fontColor($r('[module_base].color.txt_color_999'))
        .margin({ left: 8 })
      Text('更多商品')
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color_666'))
      Text(' ◆')
        .fontSize(8)
        .fontColor($r('[module_base].color.txt_color_999'))
        .margin({ right: 8 })
      Line()
        .height(0.5)
        .width(60)
        .backgroundColor($r('[module_base].color.line_gray'))
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .margin({ top: 16, bottom: 12 })
  }

  /** ========= 推荐商品网格 ========= */
  @Builder
  RecommendGrid() {
    Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
      ForEach(this.recommendList, (commodity: Commodity) => {
        Column() {
          Stack({ alignContent: Alignment.BottomStart }) {
            Image(commodity.commodityPic)
              .width('100%')
              .height(160)
              .objectFit(ImageFit.Cover)
              .borderRadius({ topLeft: 10, topRight: 10 })
              .backgroundColor($r('[module_base].color.white_f6'))
            Stack() {
              Text('药食\n同源')
                .fontSize(8)
                .fontColor(Color.White)
                .textAlign(TextAlign.Center)
            }
            .width(28)
            .height(28)
            .borderRadius(14)
            .backgroundColor($r('[module_base].color.green_color'))
            .margin({ left: 6, bottom: 6 })
          }
          .width('100%')
          .height(160)

          Column() {
            Text(commodity.commodityName)
              .fontSize(13)
              .fontColor($r('[module_base].color.txt_color'))
              .fontWeight(FontWeight.Medium)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')

            if (commodity.commoditySubName.length > 0) {
              Text(commodity.commoditySubName)
                .fontSize(10)
                .fontColor($r('[module_base].color.txt_color_999'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 3 })
                .width('100%')
            }

            if (commodity.discountTag.length > 0) {
              Text(commodity.discountTag)
                .fontSize(9)
                .fontColor($r('[module_base].color.red_color'))
                .border({ width: 1, color: $r('[module_base].color.red_color'), radius: 3 })
                .padding({ left: 3, right: 3, top: 1, bottom: 1 })
                .margin({ top: 4 })
            }

            Row() {
              Text('¥' + MoneyUtils.formattedAmount(commodity.price))
                .fontSize(15)
                .fontColor($r('[module_base].color.red_color'))
                .fontWeight(FontWeight.Bold)
                .layoutWeight(1)

              AddCartButtonView({ commodity: commodity })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .margin({ top: 6 })
          }
          .width('100%')
          .padding({ left: 8, right: 8, top: 8, bottom: 8 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('48.5%')
        .margin({ bottom: 8 })
        .backgroundColor(Color.White)
        .borderRadius(10)
        .clip(true)
      }, (commodity: Commodity) => commodity.commodityId)
    }
    .width('100%')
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

      Text('去凑单 >')
        .fontSize(12)
        .fontColor($r('[module_base].color.txt_color'))
    }
    .width('100%')
    .height(36)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFF3F3')
    .border({ width: { top: 0.5 }, color: $r('[module_base].color.line_gray') })
    .onClick(() => {
      ToastUtil.show('凑单功能开发中...');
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
  /** 下拉整体刷新：推荐商品重置回第一页 */
  private doRefresh(): Promise<string> {
    return new Promise<string>((resolve) => {
      setTimeout(() => {
        this.recommendPage = 1;
        this.recommendList = CartMockData.getRecommendCommodities(1);
        resolve('');
      }, 1000);
    });
  }

  /** 上拉加载更多：推荐商品追加下一页，到达上限后不再加载 */
  private doLoadMore(): Promise<string> {
    return new Promise<string>((resolve) => {
      // 加载中或已到上限，直接忽略（onReachEnd 与手势路径可能同时进来）
      if (this.isLoadingMore || this.recommendPage >= ShoppingCartPage.RECOMMEND_MAX_PAGE) {
        resolve('');
        return;
      }
      this.isLoadingMore = true;
      setTimeout(() => {
        this.recommendPage += 1;
        // 赋新数组引用触发 @State 刷新
        this.recommendList = this.recommendList.concat(CartMockData.getRecommendCommodities(this.recommendPage));
        this.isLoadingMore = false;
        resolve('');
      }, 1000);
    });
  }
}
