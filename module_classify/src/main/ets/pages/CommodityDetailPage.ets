import { emitter } from '@kit.BasicServicesKit';
import { promptAction, router } from '@kit.ArkUI';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CartInfo } from 'module_base/src/main/ets/bean/CartBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { CartTargetManager } from 'module_base/src/main/ets/common/CartTargetManager';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { drawTabSeam as drawSeam } from 'module_base/src/main/ets/utils/TabSeamUtils';
import { FlyToCartOverlay } from 'module_base/src/main/ets/view/FlyToCartOverlay';
import { LiveFreshSheetOverlay } from 'module_base/src/main/ets/view/LiveFreshSheetOverlay';
import { SkuSelectOverlay } from 'module_base/src/main/ets/view/SkuSelectOverlay';
import {
  BannerSlide,
  ComboItem,
  CommodityDetailModel,
  DetailAttr,
  NutritionRow,
  ReasonItem,
  RecipeItem,
  RecipeStep,
  ReviewItem,
  ReviewTag,
  SkuOption
} from '../model/CommodityDetailModel';
import {
  DetailCategoryRowCard,
  DetailDateRow,
  DetailDescSection,
  DetailGuessLikeSection,
  DetailInfoRow,
  DetailNutritionView,
  DetailOriginReasonCard,
  DetailPriceRow,
  DetailRecipeSection,
  DetailReviewSection,
  DetailSimilarSection,
  DetailSincerityCard,
  NutritionTableView
} from '../view/DetailSectionViews';
import {
  BaseInfoSheetView,
  DateNoteSheetView,
  PromiseSheetView,
  RecipeStepSheetView,
  SharePosterSheetView
} from '../view/DetailSheetViews';

/**
 * @author weioule
 * @date 2026-11-14
 * 商品详情页：沉浸式轮播 + 吸顶锚点 Tab + 单品/搭配购买 + 底栏
 * 页面跳转关系：
 *  - 榜单行 → RankingPage；评价区 → CommodityReviewPage；去开通 → GreenCardPage
 *  - 底栏购物车 → 返回主页面并切到购物车 Tab（不再压入独立购物车页）；推荐理由/昨日生产 → 基本信息半模态；服务行 → 说明半模态
 *  - 轮播图/评价图 → 全屏图预览；分享 → 分享海报半模态；Ai → AI 饮食管家半模态
 *  - 相似商品/经常一起买/猜你喜欢/搭配购条目 → 重新进入本页（replace）
 */

interface DetailPageParams {
  commodityId: string;
}

const TAB_NAMES: string[] = ['商品', '营养', '评价', '菜谱', '详情', '推荐'];
const TAB_KEYS: string[] = ['goods', 'nutrition', 'review', 'recipe', 'desc', 'guess'];
const BANNER_HEIGHT: number = 310;
/** 图底部渐变遮罩（营销文案 + 页码/营养/搭配购）的高度 */
const BANNER_BOTTOM_BAR_HEIGHT: number = 96;
/** banner 底部白色蒙层：交界线上方的渐变高度（长尾曲线，前段几乎透明，白度随着接近交界缓慢升高） */
const BANNER_FADE_HEIGHT: number = 130;
/** banner 与商品卡之间的白→灰过渡带高度，同时也是蒙层向下淡出的高度 */
const HEADER_BREAK_HEIGHT: number = 10;
/** 蒙层总高（上 + 下）：交界线位于 BANNER_FADE_HEIGHT 处，是渐变最白的位置 */
const BANNER_FADE_TOTAL_HEIGHT: number = BANNER_FADE_HEIGHT + HEADER_BREAK_HEIGHT;
/** 交界线在蒙层渐变中的相对位置（最白处） */
const BANNER_FADE_WHITE_STOP: number = BANNER_FADE_HEIGHT / BANNER_FADE_TOTAL_HEIGHT;
/** 图片页营销文案底边距 banner 底边的距离：文案属于图片本身，随图片一起滑动；
 *  文案放在「质检报告」徽标下方，紧贴底部白色蒙层之前，徽标在上、文案在下 */
const BANNER_TEXT_BOTTOM: number = 185;
/** 营养页卡片底部避让：不让卡片落进蒙层最后一段明显发白的区域 */
const BANNER_CONTENT_BOTTOM: number = 48;
/** 白底导航栏随滚动淡入的区间：一开始滑动就淡入，滚动 120vp 完全显现 */
const NAV_FADE_START: number = 0;
const NAV_FADE_END: number = 120;
/** 导航栏淡入进度按 10% 量化，避免滚动时每一帧都写 @State 触发整页重建 */
const NAV_FADE_STEPS: number = 10;
/** 预览器直开本页时无路由参数，用该商品作为默认数据，保证可独立预览 */
const PREVIEW_COMMODITY_ID: string = 'goods_banana';
/** 猜你喜欢每页数量 */
const GUESS_LIKE_PAGE_SIZE: number = 20;
/** 底栏「加入购物车」抛物线起点：屏幕水平居中、垂直居中向上偏移 100vp */
const CART_FLY_CENTER_OFFSET_Y: number = 100;
/** 底栏加购抛物线使用的商品主图展示尺寸（vp） */
const CART_FLY_MAIN_IMG_SIZE: number = 200;

@Entry
@Component
export struct CommodityDetailPage {
  @State commodity: Commodity = new Commodity();
  /** 轮播图片页：每页自带营销文案与文字明暗主题 */
  @State bannerSlides: BannerSlide[] = [];
  /** 预览用的纯图片列表（轮播文案不参与全屏预览） */
  private bannerPics: Resource[] = [];
  @State skuOptions: SkuOption[] = [];
  @State skuIndex: number = 0;
  /** 页面是否可见：不可见时卸载全局弹层，避免后台页面同时响应 emitter 出现重复弹框 */  @State overlayActive: boolean = true;
  /** 轮播当前页：0..n-1 为图片，n 为营养，n+1 为灵感菜谱/搭配购（存在时） */
  @State bannerPage: number = 0;
  /** 角标与购买 tab 跟随的页码：切换动画一开始就更新，不等动画结束的 onChange */
  @State bannerActivePage: number = 0;

  /** 营养页内容是否超出可视区——超出才显示"查看更多"
   *  Banner 高 320vp，扣掉 navBottom(~42) + bottom bar(56) + 内外框 padding ≈ 180vp 可用。
   *  5 行营养表（compact 28vp/行 + header 28）+ 配料框(~38vp) + 间距，必定超，所以一直显示。 */
  private showNutritionMore(): boolean {
    return this.nutritionRowsCache.length >= 3;
  }

  /** 购买 tab 选中态用 Canvas 绘制 S 形分割线 */
  private tabCanvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true));
  @State showFloatActions: boolean = false;
  @State navVisible: boolean = false;
  /** 白底导航栏淡入进度 0~1：跟随滚动距离连续变化，导航栏/首屏按钮/顶部遮罩按它插值透明度 */
  @State navProgress: number = 0;
  @State activeTab: number = 0;
  @State isComboMode: boolean = false;
  @State comboItems: ComboItem[] = [];
  @State comboQuantities: number[] = [];
  @State isFavorite: boolean = false;
  @State showAiBubble: boolean = true;
  @State showBaseInfoSheet: boolean = false;
  @State showPromiseSheet: boolean = false;
  @State showDateSheet: boolean = false;
  @State showShareSheet: boolean = false;
  @State showRecipeStepSheet: boolean = false;
  @State currentRecipeSteps: RecipeStep[] = [];
  @State currentRecipeTitle: string = '';
  /** 自建蒙层透明度（4 个半模态共用，同一时间只开一个） */
  @State maskOpacity: number = 0;
  /** 白面板垂直偏移（从屏幕底部滑入/滑出） */
  @State panelOffset: number = 800;
  @State previewImages: Resource[] = [];
  @State previewIndex: number = 0;
  /** 今日疯抢倒计时（距当天 23:59:59） */
  @State countdownText: string = '00:00:00';
  @StorageProp('cartInfo') cartInfo: CartInfo = new CartInfo();
  private scroller: Scroller = new Scroller();
  private sectionY: Map<string, number> = new Map();
  private basePrice: number = 0;
  private baseSpec: string = '';
  private countdownTimer: number = -1;
  private bannerTimer: number = -1;
  private bannerSwiper: SwiperController = new SwiperController();
  /** 标记本次轮播切换是否由自动轮播发起，用于区分是否联动下方 tab */
  private bannerAutoChanging: boolean = false;
  // ---------- 商品派生数据缓存 ----------
  // 这些数据只跟当前商品有关；若在 build 里直接调 model，滚动触发的每次重建都会重新算一遍
  // （生成若干数组/对象），是详情页滚动卡顿的主要来源，因此进入页面时算一次缓存下来。
  private attrsCache: DetailAttr[] = [];
  private sectionsCache: string[] = [];
  private priceNotesCache: string[] = [];
  private recipesCache: RecipeItem[] = [];
  private reasonsCache: ReasonItem[] = [];
  private nutritionRowsCache: NutritionRow[] = [];
  private ingredientsCache: string = '';
  private reviewTagsCache: ReviewTag[] = [];
  private reviewsCache: ReviewItem[] = [];
  private similarCache: Commodity[] = [];
  private boughtTogetherCache: Commodity[] = [];
  /** 猜你喜欢列表（上拉加载更多时追加） */
  @State guessLikeList: Commodity[] = [];
  /** 猜你喜欢当前页码 */
  private guessLikePage: number = 1;
  /** 猜你喜欢需要排除的商品 id（搭配购买 / 相似商品 / 经常一起买），分页时复用保证不重复 */
  private guessExcludeIds: string[] = [];
  /** 猜你喜欢加载中（同时防止重复触发） */
  @State guessLikeLoading: boolean = false;
  /** 猜你喜欢是否还有下一页 */
  @State guessLikeHasMore: boolean = true;
  private produceDateCache: string = '';
  private shelfLifeCache: string = '';
  private rankingTitleCache: string = '';
  private originCache: string = '';
  private hasComboCache: boolean = false;

  /** 购物车图标 bounce 回弹缩放（抛物线飞入终点后触发） */
  @State cartBounceScale: number = 1;

  private static readonly EVENT_FLY: string = 'flyToCart';
  private static readonly EVENT_BOUNCE: string = 'cartBounce';

  private onCartBounce = (_data: emitter.EventData) => {
    animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
      this.cartBounceScale = 1.3;
    });
    setTimeout(() => {
      animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
        this.cartBounceScale = 0.9;
      });
    }, 120);
    setTimeout(() => {
      animateTo({ duration: 150, curve: Curve.EaseOut }, () => {
        this.cartBounceScale = 1.05;
      });
    }, 300);
    setTimeout(() => {
      animateTo({ duration: 100 }, () => {
        this.cartBounceScale = 1;
      });
    }, 450);
  };

  aboutToAppear(): void {
    const params = router.getParams() as DetailPageParams;
    const paramId = params?.commodityId ?? '';
    const found = CommodityRepository.getById(paramId.length > 0 ? paramId : PREVIEW_COMMODITY_ID);
    if (found == null) {
      promptAction.showToast({ message: '商品不存在或已下架' });
      router.back();
      return;
    }
    this.commodity = found;
    this.basePrice = found.price;
    this.baseSpec = found.commoditySpec;
    this.bannerSlides = CommodityDetailModel.getBannerSlides(found);
    this.bannerPics = this.bannerSlides.map((slide: BannerSlide) => slide.pic);
    this.skuOptions = CommodityDetailModel.getSkuOptions(found);
    this.comboItems = CommodityDetailModel.getComboItems(found);
    this.comboQuantities = this.comboItems.map(() => 1);
    this.initDerivedData(found);
    StatusBarUtils.setActivePage('commodityDetail');
    this.updateStatusBar(false);
    this.startCountdown();
    this.startBannerAutoPlay();
    emitter.on(CommodityDetailPage.EVENT_BOUNCE, this.onCartBounce);
  }

  /** 进入页面时一次性生成商品派生数据，供各 builder 直接读取 */
  private initDerivedData(commodity: Commodity): void {
    this.attrsCache = CommodityDetailModel.getDetailAttrs(commodity);
    this.sectionsCache = CommodityDetailModel.getDetailSections(commodity);
    this.priceNotesCache = CommodityDetailModel.getPriceNotes();
    this.recipesCache = CommodityDetailModel.getRecipes(commodity);
    this.reasonsCache = CommodityDetailModel.getReasons(commodity);
    this.nutritionRowsCache = CommodityDetailModel.getNutritionRows(commodity);
    this.ingredientsCache = CommodityDetailModel.getIngredients(commodity);
    this.reviewTagsCache = CommodityDetailModel.getReviewTags(commodity);
    this.reviewsCache = CommodityDetailModel.getReviews(commodity).slice(0, 1);
    // 同页面多个列表统一按 commodityId 去重：搭配购买 > 相似商品 > 经常一起买 > 猜你喜欢
    let comboIds: string[] = [];
    for (let i = 0; i < this.comboItems.length; i++) {
      comboIds.push(this.comboItems[i].commodity.commodityId);
    }
    this.similarCache = CommodityDetailModel.getSimilarCommodities(commodity, 6, comboIds);
    let shownIds: string[] = comboIds.concat(CommodityDetailModel.commodityIds(this.similarCache));
    this.boughtTogetherCache = CommodityDetailModel.getBoughtTogether(commodity, shownIds);
    this.guessExcludeIds = shownIds.concat(CommodityDetailModel.commodityIds(this.boughtTogetherCache));
    this.guessLikePage = 1;
    const guessLike = CommodityDetailModel.getGuessLikePage(commodity, 1, GUESS_LIKE_PAGE_SIZE,
      this.guessExcludeIds);
    this.guessLikeList = guessLike.items;
    this.guessLikeHasMore = guessLike.hasMore;
    this.produceDateCache = CommodityDetailModel.getProduceDate(commodity);
    this.shelfLifeCache = CommodityDetailModel.getShelfLifeText(commodity);
    this.rankingTitleCache = CommodityDetailModel.getRankingTitle(commodity);
    this.hasComboCache = CommodityDetailModel.hasCombo(commodity);
    this.originCache = '';
    for (let i = 0; i < this.attrsCache.length; i++) {
      if (this.attrsCache[i].label == '产地') {
        this.originCache = this.attrsCache[i].value;
        break;
      }
    }
    if (this.originCache.length == 0) {
      this.originCache = commodity.commoditySubName.substring(0, 10);
    }
  }

  /** 上拉加载更多猜你喜欢：追加下一页，加载中或没有更多时忽略重复触发 */
  private loadMoreGuessLike(): void {
    if (this.guessLikeLoading || !this.guessLikeHasMore) {
      return;
    }
    this.guessLikeLoading = true;
    const nextPage = this.guessLikePage + 1;
    setTimeout(() => {
      const next = CommodityDetailModel.getGuessLikePage(this.commodity, nextPage,
        GUESS_LIKE_PAGE_SIZE, this.guessExcludeIds);
      if (next.items.length > 0) {
        this.guessLikePage = nextPage;
        // 赋新数组引用触发瀑布流刷新
        this.guessLikeList = this.guessLikeList.concat(next.items);
      }
      this.guessLikeHasMore = next.hasMore;
      this.guessLikeLoading = false;
    }, 400);
  }

  aboutToDisappear(): void {
    if (this.countdownTimer >= 0) {
      clearInterval(this.countdownTimer);
      this.countdownTimer = -1;
    }
    if (this.bannerTimer >= 0) {
      clearInterval(this.bannerTimer);
      this.bannerTimer = -1;
    }
    emitter.off(CommodityDetailPage.EVENT_BOUNCE, this.onCartBounce);
    // 不在这里清空 pageTarget：返回本页时 onPageShow 的恢复可能早于本页销毁执行，
    // 清空会覆盖恢复结果。统一由主 Tab 的 onPageShow 清理。
  }

  /** 从评价页等子页面返回时恢复详情页状态栏样式（评价页会把状态栏改为白底） */
  onPageShow(): void {
    this.overlayActive = true;
    StatusBarUtils.restorePageStatusBar(MyApp.AppUtil.context, 'commodityDetail');
  }

  /** 离开本页时卸载全局弹层，避免后台页面与目标页同时响应 emitter 出现重复弹框 */
  onPageHide(): void {
    this.overlayActive = false;
  }

  /** 轮播自动切换：遍历图片 → 营养 → 灵感菜谱/搭配购；手动操作后停止，且不联动下方购买 tab */
  private startBannerAutoPlay(): void {
    this.bannerTimer = setInterval(() => {
      // 走控制器切换以保留滑动动画；onChange 会同步 bannerPage
      this.bannerAutoChanging = true;
      this.bannerSwiper.changeIndex((this.bannerPage + 1) % this.totalBannerPages(), true);
    }, 4000);
  }

  private stopBannerAutoPlay(): void {
    if (this.bannerTimer >= 0) {
      clearInterval(this.bannerTimer);
      this.bannerTimer = -1;
    }
  }

  private startCountdown(): void {
    this.updateCountdown();
    this.countdownTimer = setInterval(() => {
      this.updateCountdown();
    }, 1000);
  }

  private updateCountdown(): void {
    const now: Date = new Date();
    const end: Date = new Date(now.getFullYear(), now.getMonth(), now.getDate(), 23, 59, 59);
    let diff = Math.max(0, Math.floor((end.getTime() - now.getTime()) / 1000));
    const h = Math.floor(diff / 3600);
    const m = Math.floor((diff % 3600) / 60);
    const s = diff % 60;
    this.countdownText = `${this.pad2(h)}:${this.pad2(m)}:${this.pad2(s)}`;
  }

  private pad2(n: number): string {
    return n < 10 ? '0' + n : '' + n;
  }

  /** 产地值（进入页面时已从详情参数预计算） */
  private originText(): string {
    return this.originCache;
  }

  private updateStatusBar(dark: boolean): void {
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context,
      dark ? StatusBarContentColor.BLACK : StatusBarContentColor.WHITE, '#00000000', 'commodityDetail');
  }

  /** 当前 SKU 对应的展示商品（不动仓库原对象） */
  private displayCommodity(): Commodity {
    const c = new Commodity();
    c.itemType = this.commodity.itemType;
    c.commodityId = this.commodity.commodityId;
    c.commodityName = this.commodity.commodityName;
    c.commoditySubName = this.commodity.commoditySubName;
    c.commodityUnit = this.commodity.commodityUnit;
    c.commodityPic = this.commodity.commodityPic;
    c.salesVolume = this.commodity.salesVolume;
    c.discountTag = this.commodity.discountTag;
    c.minBuyQuantity = this.commodity.minBuyQuantity;
    c.hasStock = this.commodity.hasStock;
    c.heat = this.commodity.heat;
    c.oldPrice = this.commodity.oldPrice;
    c.isLiveFresh = this.commodity.isLiveFresh;
    c.processingOptions = this.commodity.processingOptions;
    c.skuOptions = this.commodity.skuOptions;
    c.skuDeltas = this.commodity.skuDeltas;
    c.isLimitedDeal = this.commodity.isLimitedDeal;
    c.remainingStock = this.commodity.remainingStock;
    // 详情页自带规格列表时，以详情页规格为准，保证弹框回显与横向列表一致（活鲜只选处理方式，不带规格）
    if (!this.commodity.isLiveFresh && this.skuOptions.length > 1) {
      c.skuOptions = this.skuOptions.map((s: SkuOption) => s.name);
      c.skuDeltas = this.skuOptions.map((s: SkuOption) => s.delta);
    }
    let delta = 0;
    if (this.skuOptions.length > this.skuIndex) {
      delta = this.skuOptions[this.skuIndex].delta;
      c.commoditySpec = this.skuOptions[this.skuIndex].name;
    } else {
      c.commoditySpec = this.baseSpec;
    }
    c.price = Math.max(0, this.basePrice + delta);
    return c;
  }

  private navBottom(): number {
    return MyApp.Size.statusBar + MyApp.Size.naviBar;
  }

  private onSectionArea(key: string, newValue: Area): void {
    const y = Number(newValue.globalPosition.y);
    if (this.sectionY.get(key) == y) {
      return;
    }
    this.sectionY.set(key, y);
  }

  /** 兼容 onDidScroll 回调给增量、Scroller 给绝对偏移两种语义，统一换算成"向下滚动的正距离" */
  private syncScrollProgress(callbackOffset: number): void {
    const fromScroller = Math.abs(this.scroller.currentOffset().yOffset);
    const fromCallback = Math.abs(callbackOffset);
    this.handleScroll(Math.max(fromScroller, fromCallback));
  }

  private handleScroll(offset: number): void {
    // 导航栏透明度跟随滚动距离连续插值，但按 5% 量化后再写 @State：
    // 整个淡入区间只会触发 20 次重建，配合 topOverlayBuilder 里的 .animation 依然过渡顺滑
    const raw = (offset - NAV_FADE_START) / (NAV_FADE_END - NAV_FADE_START);
    const progress = Math.round(Math.min(1, Math.max(0, raw)) * NAV_FADE_STEPS) / NAV_FADE_STEPS;
    if (progress != this.navProgress) {
      this.navProgress = progress;
    }
    // 点按可用性仍按"过半"切换，避免半透明导航栏提前挡住首屏手势区
    const visible = progress >= 0.5;
    if (visible != this.navVisible) {
      this.navVisible = visible;
      this.updateStatusBar(visible);
    }
    const showFloat = offset > 400;
    if (showFloat != this.showFloatActions) {
      this.showFloatActions = showFloat;
    }
    let current = 0;
    const keys = this.visibleTabKeys();
    for (let i = 0; i < keys.length; i++) {
      const y = this.sectionY.get(keys[i]);
      if (y != undefined && y - this.navBottom() <= 12) {
        current = i;
      }
    }
    if (current != this.activeTab) {
      this.activeTab = current;
    }
  }

  private scrollToTab(index: number): void {
    this.activeTab = index;
    if (index == 0) {
      this.scroller.scrollTo({ xOffset: 0, yOffset: 0, animation: true });
      return;
    }
    const y = this.sectionY.get(this.visibleTabKeys()[index]);
    if (y == undefined) {
      return;
    }
    const target = y + this.scroller.currentOffset().yOffset - this.navBottom() - 6;
    this.scroller.scrollTo({ xOffset: 0, yOffset: Math.max(0, target), animation: true });
  }

  private openPreview(pics: Resource[], index: number): void {
    this.previewImages = pics;
    this.previewIndex = index;
  }

  /** 名称后追加展示的规格：仅重量/体积类规格商品，跟随当前选中规格 */
  private titleSpecName(): string {
    if (!this.commodity.isWeightSpec()) {
      return '';
    }
    if (this.skuOptions.length > this.skuIndex) {
      return this.skuOptions[this.skuIndex].name;
    }
    return this.commodity.commoditySpec;
  }

  /** 详情页底栏加购统一起点：屏幕垂直中心向上 30vp，使用商品主图固定尺寸；
   *  同时写入 fly_src_*，让规格/活鲜弹框确认后的飞行动画也使用同一起点 */
  private applyDetailFlyStart(): void {
    const cx = MyApp.Size.screenWidth / 2;
    const cy = MyApp.Size.screenHeight / 2 - CART_FLY_CENTER_OFFSET_Y;
    const cid = this.commodity.commodityId;
    AppStorage.SetOrCreate('fly_src_x_' + cid, cx);
    AppStorage.SetOrCreate('fly_src_y_' + cid, cy);
    AppStorage.SetOrCreate('fly_src_w_' + cid, CART_FLY_MAIN_IMG_SIZE);
    AppStorage.SetOrCreate('fly_src_h_' + cid, CART_FLY_MAIN_IMG_SIZE);
    AppStorage.SetOrCreate('fly_start_img', this.commodity.commodityPic);
    AppStorage.SetOrCreate('fly_start_x', cx);
    AppStorage.SetOrCreate('fly_start_y', cy);
    AppStorage.SetOrCreate('fly_start_w', CART_FLY_MAIN_IMG_SIZE);
    AppStorage.SetOrCreate('fly_start_h', CART_FLY_MAIN_IMG_SIZE);
  }

  private addCurrentToCart(): void {
    if (!this.commodity.hasStock) { return; }
    const display = this.displayCommodity();
    // 统一抛物线起点（直接加购与弹框确认后加购共用）
    this.applyDetailFlyStart();

    // 1. 活鲜（宰杀/不处理）+ 规格 → 合并弹框
    if (display.isLiveFresh && display.processingOptions.length > 0) {
      AppStorage.SetOrCreate('live_fresh_commodity', display);
      AppStorage.SetOrCreate('sku_select_commodity', display);
      emitter.emit('showLiveFreshSheet', { data: true });
      return;
    }
    // 2. 多规格 → SkuSelectOverlay（所有多规格商品都需显式选择，不再跳过重量规格）
    if (display.skuOptions.length > 1) {
      AppStorage.SetOrCreate('sku_select_commodity', display);
      AppStorage.SetOrCreate('sku_select_index', this.skuIndex);
      emitter.emit('showSkuSelect', { data: true });
      return;
    }
    // 3. 抢购/普通：直接加购 + 抛物线
    CartManager.addCommodity(display);
    emitter.emit(CommodityDetailPage.EVENT_FLY, { data: true });
  }

  /** 底栏购物车角标数量（读取 this.cartInfo 以建立响应式依赖，加购后角标实时刷新） */
  private cartTotalQuantity(): number {
    return CartManager.getTotalQuantity(this.cartInfo);
  }

  // ---------- 搭配购 ----------

  private checkedComboCount(): number {
    let count = 0;
    for (let i = 0; i < this.comboItems.length; i++) {
      if (this.comboItems[i].checked) {
        count += this.comboQuantities[i] ?? 1;
      }
    }
    return count;
  }

  private comboTotal(): number {
    let total = 0;
    for (let i = 0; i < this.comboItems.length; i++) {
      if (this.comboItems[i].checked) {
        total += this.comboItems[i].commodity.price * (this.comboQuantities[i] ?? 1);
      }
    }
    return total;
  }

  private isAllChecked(): boolean {
    for (let i = 0; i < this.comboItems.length; i++) {
      if (!this.comboItems[i].checked) {
        return false;
      }
    }
    return this.comboItems.length > 0;
  }

  private toggleComboAll(): void {
    const target = !this.isAllChecked();
    this.comboItems = this.comboItems.map((item: ComboItem) => {
      item.checked = target;
      return item;
    });
  }

  private toggleComboItem(index: number): void {
    this.comboItems[index].checked = !this.comboItems[index].checked;
    this.comboItems = this.comboItems.slice();
  }

  private changeComboQty(index: number, delta: number): void {
    const next = Math.max(1, (this.comboQuantities[index] ?? 1) + delta);
    this.comboQuantities[index] = next;
    this.comboQuantities = this.comboQuantities.slice();
  }

  private addComboToCart(): void {
    const count = this.checkedComboCount();
    if (count == 0) {
      promptAction.showToast({ message: '请先勾选商品' });
      return;
    }
    for (let i = 0; i < this.comboItems.length; i++) {
      if (!this.comboItems[i].checked) {
        continue;
      }
      const commodity = this.comboItems[i].commodity;
      for (let q = 0; q < (this.comboQuantities[i] ?? 1); q++) {
        CartManager.addCommodity(commodity);
        // 搭配商品从搭配区域的图片位置抛物线飞入
        const cid = commodity.commodityId;
        AppStorage.SetOrCreate('fly_start_img', commodity.commodityPic);
        AppStorage.SetOrCreate('fly_start_x', AppStorage.Get<number>('fly_src_x_' + cid) ?? 0);
        AppStorage.SetOrCreate('fly_start_y', AppStorage.Get<number>('fly_src_y_' + cid) ?? 0);
        AppStorage.SetOrCreate('fly_start_w', AppStorage.Get<number>('fly_src_w_' + cid) ?? 40);
        AppStorage.SetOrCreate('fly_start_h', AppStorage.Get<number>('fly_src_h_' + cid) ?? 40);
        emitter.emit(CommodityDetailPage.EVENT_FLY, { data: true });
      }
    }
  }

  // ---------- 顶部 ----------

  /** 首屏圆形半透明黑底按钮：返回 / 搜索 / 分享 */
  @Builder
  overlayCircle(icon: Resource, action: () => void) {
    Stack({ alignContent: Alignment.Center }) {
      Image(icon)
        .width(18)
        .height(18)
        .objectFit(ImageFit.Contain)
    }
    .width(32)
    .height(32)
    .borderRadius(16)
    .backgroundColor('#4D000000')
    .onClick(action)
  }

  @Builder
  tabRow(lightText: boolean) {
    Row() {
      ForEach(this.visibleTabNames(), (name: string, index: number) => {
        Column({ space: 3 }) {
          Text(name)
            .fontSize(14)
            .fontWeight(this.activeTab == index ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(lightText ?
              (this.activeTab == index ? Color.White : '#B3FFFFFF') :
              (this.activeTab == index ? '#019C2A' : '#666666'))
          Blank()
            .width(16)
            .height(3)
            .borderRadius(2)
            .backgroundColor(this.activeTab == index ? (lightText ? Color.White : '#019C2A') : Color.Transparent)
        }
        .constraintSize({ minWidth: 0 })
        .onClick(() => {
          this.scrollToTab(index);
        })
      }, (name: string) => `tab_${name}`)
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceEvenly)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  topOverlayBuilder() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 第 1 层：顶部遮罩，保证白底图上状态栏文字可读；85% 处即收成全透明，边界看不出
      Row()
        .width('100%')
        .height(MyApp.Size.statusBar + 25)
        .linearGradient({
          angle: 180,
          colors: [['#4D000000', 0.0], ['#26000000', 0.3], ['#00000000', 1]]
        })
        .opacity(1 - this.navProgress)
        .animation({ duration: 120, curve: Curve.EaseOut })
        .hitTestBehavior(HitTestMode.None)

      // 第 2 层：首屏圆形按钮（返回 / 搜索 / 分享），滚动时淡出
      Row() {
        this.overlayCircle($r('app.media.ic_collapse_white'), () => {
          router.back();
        })
        Blank()
        this.overlayCircle($r('app.media.ic_search_white'), () => {
          AppRouter.toSearchPage();
        })
        Blank().width(10)
        this.overlayCircle($r('app.media.ic_share_white'), () => {
          this.showShareSheet = true;
        })
      }
      .width('100%')
      .height(MyApp.Size.naviBar)
      .padding({ left: 12, right: 12 })
      .alignItems(VerticalAlign.Center)
      .position({ x: 0, y: MyApp.Size.statusBar })
      .opacity(1 - this.navProgress)
      .animation({ duration: 120, curve: Curve.EaseOut })
      .hitTestBehavior(this.navVisible ? HitTestMode.None : HitTestMode.Default)
      // 隐藏时连同子节点一起禁用，避免透明的隐藏层拦截下面圆形按钮的点击
      .enabled(!this.navVisible)

      // 第 3 层：白底导航栏（返回 + 六个 tab + 搜索 + 分享），滚动时淡入并盖住第 2 层；未出现时整层禁用
      // 灵感菜谱/搭配购模式下隐藏中间 tab 行，只保留白底与左右图标；整体渐入淡出仍跟随滚动
      Column() {
        Row() {
          Image($r('[module_base].media.ic_back'))
            .width(22)
            .height(22)
            .onClick(() => {
              router.back();
            })
          if (!this.isComboMode) {
            Row() {
              this.tabRow(false)
            }
            .layoutWeight(1)
            .alignItems(VerticalAlign.Center)
          } else {
            Blank().layoutWeight(1)
          }

          Image($r('[module_base].media.ic_search'))
            .width(25)
            .height(25)
            .onClick(() => {
              AppRouter.toSearchPage();
            })
          Blank().width(16)
          Image($r('app.media.ic_share_dark'))
            .width(20)
            .height(20)
            .onClick(() => {
              this.showShareSheet = true;
            })
        }
        .width('100%')
        .height(MyApp.Size.naviBar)
        .padding({ left: 12, right: 12 })
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height(MyApp.Size.statusBar + MyApp.Size.naviBar)
      .justifyContent(FlexAlign.End)
      .backgroundColor(Color.White)
      .opacity(this.navProgress)
      .animation({ duration: 120, curve: Curve.EaseOut })
      .hitTestBehavior(this.navVisible ? HitTestMode.Default : HitTestMode.None)
      // 未滚到导航栏时整层禁用，否则透明层里的返回/搜索/分享/ tab 会挡住首屏圆形按钮
      .enabled(this.navVisible)
    }
    .width('100%')
    .height(MyApp.Size.statusBar + MyApp.Size.naviBar)
    .position({ x: 0, y: 0 })
    .bindContentCover($$this.showShareSheet, this.shareSheetBuilder(), {
      modalTransition: ModalTransition.NONE,
      backgroundColor: Color.Transparent
    })
  }

  // ---------- 轮播 ----------

  /** 轮播总页数：图片 + 营养 +（灵感菜谱/搭配购） */
  private totalBannerPages(): number {
    return this.bannerCount() + (this.hasRightTab() ? 2 : 1);
  }

  /** 图片页数量（营养/灵感菜谱页不计入页码） */
  private bannerCount(): number {
    return this.bannerSlides.length;
  }

  /** 当前是否停留在图片页 */
  private isImageBannerPage(): boolean {
    return this.bannerActivePage < this.bannerCount();
  }

  /** 手动跳转轮播页：角标与购买 tab 立即更新，Swiper 通过 index 跟随动画 */
  private jumpBannerPage(target: number): void {
    this.bannerActivePage = target;
    this.bannerPage = target;
  }

  /** 轮播切页后联动下方购买模式：图片/营养页为单品购买，灵感菜谱/搭配购页为搭配购买 */
  private applyBannerMode(index: number): void {
    if (index < this.bannerCount()) {
      this.setComboMode(false);
    } else if (this.hasRightTab() && index == this.bannerCount() + 1) {
      this.setComboMode(true);
    }
  }

  /** banner 内的营养成分页（与图片、灵感菜谱同属轮播子项） */
  @Builder
  nutritionBannerPage() {
    Column() {
      // 白色大卡片：固定高 + clip，内部用 Scroll 包防止溢出
      Column() {
        Scroll() {
          Column({ space: 10 }) {
            Text('营养成分')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('[module_base].color.txt_color'))
              .width('100%')

            // 第一张卡：特色成分（生鲜）或配料（加工）
            Text(`${CommodityDetailModel.getFeatureIngredientLabel(
              this.commodity)}：${CommodityDetailModel.getFeatureIngredientText(this.commodity)}`)
              .fontSize(13)
              .fontColor($r('[module_base].color.txt_color'))
              .lineHeight(20)
              .width('100%')
              .padding(10)
              .backgroundColor('#E5E9E1')
              .borderRadius(8)

            if (CommodityDetailModel.isFresh(this.commodity)) {
              // 生鲜：基础成分（汇总文本）
              Text(`${CommodityDetailModel.getBaseNutritionLabel(
                this.commodity)}：${CommodityDetailModel.getBaseNutritionText(this.commodity)}`)
                .fontSize(13)
                .fontColor($r('[module_base].color.txt_color'))
                .lineHeight(20)
                .width('100%')
                .padding(10)
                .backgroundColor('#E5E9E1')
                .borderRadius(8)
            } else {
              // 加工：营养成分表
              NutritionTableView({
                rows: this.nutritionRowsCache,
                headLabel: CommodityDetailModel.getBaseNutritionLabel(this.commodity),
                compact: true,
                boxBg: '#E5E9E1',
                headerBg: '#E5E9E1'
              })
            }
          }
          .width('100%')
        }
        .scrollBar(BarState.Off)
        .width('100%')
        .padding(12)
        .layoutWeight(1)

        // 查看更多：固定在卡片底部，不随内容滚动
        if (this.showNutritionMore()) {
          Row({ space: 2 }) {
            Text('查看更多')
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))
            Image($r('app.media.ic_arrow_right_gray'))
              .width(12)
              .height(12)
          }
            .width('100%')
            .height(35)
            .justifyContent(FlexAlign.Center)
            .borderRadius({ bottomLeft: 12, bottomRight: 12 })
            .backgroundColor(Color.White)
            .onClick(() => {
              this.scrollToTab(1);
            })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F8F8F8')
      .borderRadius(12)
      .clip(true)
    }
    .width('100%')
    .height('100%')
    .padding({
      left: 12,
      right: 12,
      top: this.navBottom() + 8,
      bottom: BANNER_CONTENT_BOTTOM
    })
    .linearGradient({
      angle: 160,
      colors: [['#D1EBCB', 0.0], ['#E8F5E5', 0.5], ['#E8F5E5', 1.0]]
    })
    .clip(true)
  }

  /** 轮播角标：页码 + 营养 + 灵感菜谱，当前页黑底白字，点击跳转对应页 */
  @Builder
  modeSwitchPillBuilder() {
    Row({ space: 2 }) {
      // 页码只统计图片数量，不含营养/灵感菜谱页；非图片页显示最后一张图片序号
      Text(`${this.isImageBannerPage() ? this.bannerActivePage + 1 : this.bannerCount()}/${this.bannerCount()}`)
        .fontSize(10)
        .fontColor(Color.White)
        .padding({
          left: 5,
          right: 5,
          top: 1,
          bottom: 1
        })
        .borderRadius(8)
        .backgroundColor(this.isImageBannerPage() ? Color.Black : Color.Transparent)
        .onClick(() => {
          // 页码角标：手动切换后停止自动轮播；仅在图片页间轮询，非图片页点击回到第一张
          this.stopBannerAutoPlay();
          this.jumpBannerPage(this.isImageBannerPage() ? (this.bannerActivePage + 1) % this.bannerCount() : 0);
          this.setComboMode(false);
        })
      Text('营养')
        .fontSize(10)
        .fontColor(Color.White)
        .padding({
          left: 5,
          right: 5,
          top: 1,
          bottom: 1
        })
        .borderRadius(8)
        .backgroundColor(this.bannerActivePage == this.bannerCount() ? Color.Black : Color.Transparent)
        .onClick(() => {
          this.stopBannerAutoPlay();
          this.jumpBannerPage(this.bannerCount());
        })
      if (this.hasRightTab()) {
        Text(this.hasRecipes() ? '灵感菜谱' : '搭配购')
          .fontSize(10)
          .fontColor(Color.White)
          .padding({
            left: 5,
            right: 5,
            top: 1,
            bottom: 1
          })
          .borderRadius(8)
          .backgroundColor(this.bannerActivePage == this.bannerCount() + 1 ? Color.Black : Color.Transparent)
          .onClick(() => {
            this.stopBannerAutoPlay();
            this.jumpBannerPage(this.bannerCount() + 1);
            this.setComboMode(true);
          })
      }
    }
    .padding({
      left: 4,
      right: 4,
      top: 3,
      bottom: 3
    })
    .borderRadius(11)
    .backgroundColor('#59000000')
  }

  /** banner 内的灵感菜谱 / 搭配购页：有菜谱展示菜谱大图，否则展示搭配购买横向商品列表 */
  @Builder
  rightBannerPage() {
    Column() {
      if (this.hasRecipes()) {
        ForEach(this.recipesCache.slice(0, 1), (recipe: RecipeItem) => {
          Column({ space: 7 }) {
            Stack({ alignContent: Alignment.BottomEnd }) {
              Image(recipe.pic)
                .width('100%')
                .height(160)
                .borderRadius(12)
                .objectFit(ImageFit.Cover)
              if (recipe.steps.length > 0) {
                Row({ space: 3 }) {
                  Text('步骤讲解')
                    .fontSize(10)
                    .fontColor(Color.White)
                  Image($r('app.media.ic_arrow_right_white'))
                    .width(10)
                    .height(10)
                }
                  .padding({
                    left: 9,
                    right: 9,
                    top: 4,
                    bottom: 4
                  })
                  .borderRadius(11)
                  .backgroundColor('#80000000')
                  .margin({ right: 10, bottom: 10 })
                  .onClick(() => {
                    this.currentRecipeTitle = recipe.title;
                    this.currentRecipeSteps = recipe.steps;
                    this.showRecipeStepSheet = true;
                  })
              }
            }
            .width('100%')
            .height(160)
            .bindSheet($$this.showRecipeStepSheet, this.recipeStepSheetBuilder(), {
              height: SheetSize.FIT_CONTENT,
              dragBar: false,
              showClose: false,
              backgroundColor: Color.White
            })

            Text(recipe.title)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('[module_base].color.txt_color'))
              .maxLines(1)
              .margin({ top: 5 })
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')

            Row({ space: 14 }) {
              Row({ space: 4 }) {
                Image($r('app.media.ic_clock_gray'))
                  .width(12)
                  .height(12)
                Text(recipe.duration)
                  .fontSize(11)
                  .fontColor($r('[module_base].color.txt_color_666'))
              }

              Text(recipe.level)
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color_666'))
              Text(recipe.tool)
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color_666'))
            }
            .width('100%')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }, (recipe: RecipeItem) => `combo_recipe_${recipe.title}`)
      } else {
        Column({ space: 12 }) {
          Column({ space: 4 }) {
            Text('搭配购买')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#C2255C')
            Text('一键购齐 精选好物')
              .fontSize(12)
              .fontColor('#AD5E80')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          List({ space: 10 }) {
            ForEach(this.comboItems, (item: ComboItem, index: number) => {
              ListItem() {
                Column({ space: 6 }) {
                  Image(item.commodity.commodityPic)
                    .width(72)
                    .height(72)
                    .borderRadius(10)
                    .objectFit(ImageFit.Cover)
                    .backgroundColor(Color.White)
                    .onAreaChange((_old: Area, nw: Area) => {
                      const gx = Number(nw.globalPosition.x);
                      const gy = Number(nw.globalPosition.y);
                      const w = Number(nw.width);
                      const h = Number(nw.height);
                      AppStorage.SetOrCreate('fly_src_x_' + item.commodity.commodityId, gx + w / 2);
                      AppStorage.SetOrCreate('fly_src_y_' + item.commodity.commodityId, gy + h / 2);
                      AppStorage.SetOrCreate('fly_src_w_' + item.commodity.commodityId, w);
                      AppStorage.SetOrCreate('fly_src_h_' + item.commodity.commodityId, h);
                    })
                    .onClick(() => {
                      if (!item.isCurrent) {
                        AppRouter.toCommodityDetailPage(item.commodity.commodityId);
                      }
                    })
                  Text(item.commodity.commodityName)
                    .fontSize(11)
                    .fontColor($r('[module_base].color.txt_color_666'))
                    .lineHeight(15)
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width(72)
                }
                .width(72)
                .alignItems(HorizontalAlign.Start)
              }
            }, (item: ComboItem, index: number) => `combo_header_${index}_${item.commodity.commodityId}`)
          }
          .width('100%')
          .height(116)
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .padding(14)
        .borderRadius(12)
        .linearGradient({
          angle: 120,
          colors: [['#FFE0EC', 0.0], ['#FFF5F8', 1.0]]
        })
      }
    }
    .width('100%')
    .height('100%')
    .padding({
      left: 14,
      right: 14,
      top: this.navBottom() + 4,
      bottom: 56
    })
    .alignItems(HorizontalAlign.Start)
    .linearGradient({
      angle: 180,
      colors: [['#FFF0F5', 0.0], ['#F5F7FF', 0.9], ['#FFFFFF', 1.0]]
    })
  }

  /** 单张图片页：图片 + 图上文案 + 质检徽标是一个整体，随轮播一起滑入滑出 */
  @Builder
  bannerImagePageBuilder(slide: BannerSlide, index: number) {
    Stack({ alignContent: Alignment.BottomStart }) {
      Image(slide.pic)
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .onClick(() => {
          this.openPreview(this.bannerPics, index);
        })

      // 营销文案直接写在图片上，按该图明暗切换深浅色；
      // 白字用实黑描边 + 远层柔光（双层 shadow 数组），深字用暗色描边 + 中性柔光；
      // 每一层都是 OffsetY 向下 1~2vp，让投影像图片本身的阴影，不是贴在字上的光晕
      Column({ space: 3 }) {
        Text(slide.title)
          .fontSize(21)
          .fontWeight(FontWeight.Bold)
          .fontColor(slide.lightText ? Color.White : '#1A1A1A')
          .textShadow(slide.lightText ? [
            { radius: 1, color: '#F2000000', offsetX: 0, offsetY: 2 },
            { radius: 12, color: '#80000000', offsetX: 0, offsetY: 2 }
          ] : [
            { radius: 1, color: '#99000000', offsetX: 0, offsetY: 1 },
            { radius: 6, color: '#4D000000', offsetX: 0, offsetY: 1 }
          ])
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
        Text(slide.sub)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor(slide.lightText ? Color.White : '#99000000')
          .textShadow(slide.lightText ? [
            { radius: 1, color: '#D9000000', offsetX: 0, offsetY: 1 },
            { radius: 8, color: '#66000000', offsetX: 0, offsetY: 1 }
          ] : [
            { radius: 1, color: '#80000000', offsetX: 0, offsetY: 1 },
            { radius: 4, color: '#33000000', offsetX: 0, offsetY: 1 }
          ])
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
      }
      .width('100%')
      .padding({ left: 14, right: 118 })
      .margin({ bottom: BANNER_TEXT_BOTTOM })
      .alignItems(HorizontalAlign.Start)
      .hitTestBehavior(HitTestMode.None)

      // 左上角质检徽标（绿色方块「质检报告」+ 黑色半透明胶囊「点击查看」），
      // 位于文案上方，与文案上下互换后的位置
      Column({ space: 2 }) {
        Column() {
          Text('质检\n报告')
            .fontSize(9)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .textAlign(TextAlign.Center)
            .lineHeight(12)
        }
        .padding(4)
        .backgroundColor('#2BAE67')
        .borderRadius(4)

        Row({ space: 2 }) {
          Text('点击查看')
            .fontSize(8)
            .fontColor(Color.White)
          Image($r('app.media.ic_arrow_right_white'))
            .width(8)
            .height(8)
        }
          .padding({
            left: 6,
            right: 6,
            top: 2,
            bottom: 2
          })
          .backgroundColor('#80000000')
          .borderRadius(8)
      }
      .alignItems(HorizontalAlign.Start)
      .position({ x: 12, y: BANNER_HEIGHT - 150 })
      .hitTestBehavior(HitTestMode.None)
    }
    .width('100%')
    .height(BANNER_HEIGHT)
    .clip(true)
  }

  @Builder
  bannerBuilder() {
    Stack({ alignContent: Alignment.TopStart }) {
      Swiper(this.bannerSwiper) {
        ForEach(this.bannerSlides, (slide: BannerSlide, index: number) => {
          this.bannerImagePageBuilder(slide, index)
        }, (slide: BannerSlide, index: number) => `banner_${index}_${slide.title}`)

        // 营养、灵感菜谱与图片同属一个轮播，左右滑动即可切换
        this.nutritionBannerPage()

        if (this.hasRightTab()) {
          this.rightBannerPage()
        }
      }
      .width('100%')
      .height(BANNER_HEIGHT)
      .index(this.bannerPage)
      .autoPlay(false)
      .indicator(false)
      .onGestureSwipe(() => {
        // 用户手动滑动轮播：停止自动切换，手动操作一律联动下方购买 tab
        this.stopBannerAutoPlay();
        this.bannerAutoChanging = false;
      })
      .onAnimationStart((index: number, targetIndex: number) => {
        // 动画一开始就同步角标与下方购买 tab：等到动画结束的 onChange 再更新会明显滞后
        this.bannerActivePage = targetIndex;
        if (!this.bannerAutoChanging) {
          this.applyBannerMode(targetIndex);
        }
      })
      .onChange((index: number) => {
        // 动画结束的最终值兜底（含取消滑动、程序跳转等场景）
        this.bannerPage = index;
        this.bannerActivePage = index;
        this.bannerAutoChanging = false;
      })

      // 白色渐变蒙层：以 banner 与下方内容的交界线为中线，向上、向下对称淡出到透明。
      // 长尾曲线：距交界线 60vp 以上白度不到 10%，之后才缓慢升高，
      // 图片是"逐渐化开"的，不会在某一高度突然出现一条白带。
      Column()
        .width('100%')
        .height(BANNER_FADE_TOTAL_HEIGHT)
        .position({ x: 0, y: BANNER_HEIGHT - BANNER_FADE_HEIGHT })
        .linearGradient({
          angle: 180,
          colors: [
            ['#00FFFFFF', 0.0],
            ['#03FFFFFF', 0.1528],
            ['#06FFFFFF', 0.2639],
            ['#0DFFFFFF', 0.3611],
            ['#1AFFFFFF', 0.4861],
            ['#2EFFFFFF', 0.5694],
            ['#4DFFFFFF', 0.6528],
            ['#78FFFFFF', 0.7500],
            ['#ADFFFFFF', 0.8125],
            ['#DEFFFFFF', 0.8611],
            ['#FFFFFFFF', BANNER_FADE_WHITE_STOP],
            ['#00FFFFFF', 1.0]
          ]
        })
        .hitTestBehavior(HitTestMode.None)

      // 页码 / 营养 / 灵感菜谱角标：固定在 banner 右下角，图片文案已经跟随图片，不再放外层
      Row() {
        Blank()
        this.modeSwitchPillBuilder()
      }
      .width('100%')
      .height(BANNER_BOTTOM_BAR_HEIGHT)
      .alignItems(VerticalAlign.Bottom)
      .padding({ right: 12, bottom: 0 })
      .position({ x: 0, y: BANNER_HEIGHT - BANNER_BOTTOM_BAR_HEIGHT })
      .hitTestBehavior(HitTestMode.Transparent)
    }
    .width('100%')
    .height(BANNER_HEIGHT)
    .backgroundColor('#EFEFEF')
    // 蒙层下半段要压到页面自身的白→灰过渡带上，需盖在后续兄弟节点之上
    .zIndex(1)
  }

  // ---------- 单品购买内容 ----------

  /** 是否存在今日疯抢活动：有原价且现价低于原价 */
  private hasFlashSale(): boolean {
    return this.commodity.price > 0 && this.commodity.oldPrice > this.commodity.price;
  }

  /** 是否有灵感菜谱：种子配置了菜谱数据才展示 tab、轮播入口与菜谱区 */
  private hasRecipes(): boolean {
    return this.recipesCache.length > 0;
  }

  /** 当前页面可见的 tab 名列表：无菜谱时过滤掉「菜谱」，避免点了没反应 */
  private visibleTabNames(): string[] {
    if (this.hasRecipes()) {
      return TAB_NAMES;
    }
    return TAB_NAMES.filter((name: string) => name !== '菜谱');
  }

  /** 当前页面可见的 tab key 列表（与 visibleTabNames 一一对应） */
  private visibleTabKeys(): string[] {
    if (this.hasRecipes()) {
      return TAB_KEYS;
    }
    // 与 TAB_NAMES 中「菜谱」同下标（index=3）
    return TAB_KEYS.filter((_key: string, idx: number) => idx !== 3);
  }

  /** 是否有搭配购买：种子 comboPoint 非空 */
  private hasCombo(): boolean {
    return this.hasComboCache;
  }

  /** 是否展示右侧 tab（灵感菜谱或搭配购买） */
  private hasRightTab(): boolean {
    return this.hasRecipes() || this.hasCombo();
  }

  /** 今日疯抢红色倒计时条 */
  @Builder
  flashSaleBuilder() {
    Row() {
      Text('今日疯抢')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
      Blank()
      Text('距结束')
        .fontSize(11)
        .fontColor(Color.White)
        .margin({ right: 6 })
      Row({ space: 2 }) {
        Text(this.countdownText.split(':')[0])
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF3B30')
          .padding(2)
          .backgroundColor(Color.White)
          .borderRadius(3)
        Text(':')
          .fontSize(11)
          .fontColor(Color.White)
        Text(this.countdownText.split(':')[1])
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF3B30')
          .padding(2)
          .backgroundColor(Color.White)
          .borderRadius(3)
        Text(':')
          .fontSize(11)
          .fontColor(Color.White)
        Text(this.countdownText.split(':')[2])
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF3B30')
          .padding(2)
          .backgroundColor(Color.White)
          .borderRadius(3)
      }
      .alignItems(VerticalAlign.Center)

      Image($r('app.media.ic_arrow_right_white'))
        .width(13)
        .height(13)
        .margin({ left: 6 })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding({
      left: 12,
      right: 12,
      top: 9,
      bottom: 9
    })
    .borderRadius({ topLeft: 12, topRight: 12 })
    .linearGradient({
      angle: 90,
      colors: [['#FF3B30', 0.0], ['#FF7A45', 1.0]]
    })
  }

  /** 切换购买模式并重绘 tab 的 S 形选中效果；顶部导航栏三层的渐入淡出始终跟随滚动 */
  private setComboMode(value: boolean): void {
    this.isComboMode = value;
    this.drawTabSeam();
  }

  /**
   * Canvas 绘制选中侧白底：曲线轮廓与凑单助手 tab 共用 TabSeamUtils，
   * 右侧选中时整体镜像。
   */
  private drawTabSeam(): void {
    drawSeam(this.tabCanvasCtx, this.tabCanvasCtx.width, this.tabCanvasCtx.height, this.isComboMode);
  }

  /** tab 行内容：S 曲线分割选中态 — 选中侧白底，未选中侧粉色渐变，交界处为平滑 S 形曲线 */
  @Builder
  tabRowBuilder() {
    Stack() {
      // 底色：未选中侧粉色渐变（外缘最浅，向交界线渐深，左右两种状态对称）
      Row()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: this.isComboMode ? 90 : 270,
          colors: [['#FFF8FA', 0.0], ['#FFE7EF', 0.5]]
        })

      // 选中侧白色区域：Canvas 按实际尺寸绘制 S 形曲线
      Canvas(this.tabCanvasCtx)
        .width('100%')
        .height(40)
        .onReady(() => {
          this.drawTabSeam();
        })

      // 文案与点击区
      Row() {
        Column() {
          Text('单品购买')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#222222')
        }
        .layoutWeight(1)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.stopBannerAutoPlay();
          this.setComboMode(false);
          // 轮播同步回到图片页
          if (this.bannerActivePage >= this.bannerCount()) {
            this.jumpBannerPage(0);
          }
        })

        Column() {
          Row({ space: 4 }) {
            Text(this.hasRecipes() ? '灵感菜谱' : '搭配购买')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#222222')
            Text(this.hasRecipes() ? this.recipesCache[0].title : '推荐清单')
              .fontSize(9)
              .fontColor(Color.White)
              .padding({
                left: 4,
                right: 4,
                top: 1,
                bottom: 1
              })
              .borderRadius(4)
              .backgroundColor('#FF3B30')
          }
        }
        .layoutWeight(1)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.stopBannerAutoPlay();
          this.setComboMode(true);
          // 轮播同步切到灵感菜谱/搭配购页
          this.jumpBannerPage(this.bannerCount() + 1);
        })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height(40)
    .clip(true)
    .borderRadius({ topLeft: 10, topRight: 10 })
  }

  /** tab 行外壳：各 tab 自带圆角；有活动时红条延伸到圆角下层，避免圆角处露灰底 */
  @Builder
  modeTabBuilder() {
    Stack() {
      if (this.hasFlashSale()) {
        Row()
          .width('100%')
          .height(40)
          .linearGradient({
            angle: 90,
            colors: [['#FF3B30', 0.0], ['#FF7A45', 1.0]]
          })
      }
      this.tabRowBuilder()
    }
    .width('100%')
    .height(40)
  }

  @Builder
  skuBuilder() {
    List({ space: 8 }) {
      ForEach(this.skuOptions, (sku: SkuOption, index: number) => {
        ListItem() {
          Row({ space: 6 }) {
            Image(sku.pic)
              .width(22)
              .height(22)
              .borderRadius(50)
              .objectFit(ImageFit.Cover)
              Text(sku.name)
                .fontSize(11)
                .fontColor(this.skuIndex == index ? '#019C2A' : '#333333')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .padding({
            left: 1,
            right: 3,
            top: 1,
            bottom: 1
          })
          .borderRadius(50)
          .backgroundColor(this.skuIndex == index ? '#F0FAF2' : '#F6F7F6')
          .border({
            width: 1,
            color: this.skuIndex == index ? '#2BB856' : Color.Transparent
          })
          .onClick(() => {
            this.skuIndex = index;
          })
        }
      }, (sku: SkuOption, index: number) => `sku_${index}_${sku.name}`)
    }
    .listDirection(Axis.Horizontal)
    .scrollBar(BarState.Off)
    .backgroundColor(Color.White)
    .width('100%')
    .padding(6)
  }

  /** 商品头部整卡：红条 + tab + 价格卡共用外层 12vp 内缩，视觉上是一张卡 */
  @Builder
  goodsCardBuilder() {
    Row() {
      Column() {
        // 只有存在活动价（原价高于现价）的商品才展示今日疯抢条
        if (this.hasFlashSale()) {
          this.flashSaleBuilder()
        }
        // 有灵感菜谱或搭配购买的商品才展示 tab 行
        if (this.hasRightTab()) {
          this.modeTabBuilder()
        }
        if (!this.isComboMode) {
          // 单品模式 + 有多个规格：tab 下方展示横向可滑动规格列表（活鲜商品只选处理方式，不展示规格）
          if (!this.commodity.isLiveFresh && this.skuOptions.length > 1) {
            this.skuBuilder()
          }
          this.priceCardBuilder()
        }
      }
      .width('100%')
    }
    .width('100%')
    .margin({top:10})
    .padding({ left: 12, right: 12 })
  }

  /** 价格 + 绿卡 + 标题（商品锚点，底部圆角承接上方 tab） */
  @Builder
  priceCardBuilder() {
    Column() {
      Row() {
        DetailPriceRow({ commodity: this.displayCommodity(), bigSize: 26 })
      }
      .width('100%')
      .alignItems(VerticalAlign.Bottom)

      // 活动库存 / 折扣 粉色描边小标签，仅活动商品展示
      if (this.hasFlashSale()) {
        Row({ space: 6 }) {
          Text('活动库存剩3件')
            .fontSize(10)
            .fontColor($r('[module_base].color.red_color'))
            .padding({
              left: 6,
              right: 6,
              top: 3,
              bottom: 3
            })
            .borderRadius(4)
            .border({ width: 1, color: '#FFB3AE' })
          Text('7.99折')
            .fontSize(10)
            .fontColor($r('[module_base].color.red_color'))
            .padding({
              left: 6,
              right: 6,
              top: 3,
              bottom: 3
            })
            .borderRadius(4)
            .border({ width: 1, color: '#FFB3AE' })
        }
        .width('100%')
        .margin({ top: 8 })
        .justifyContent(FlexAlign.Start)
      }

      // 绿卡横幅
      Row({ space: 5 }) {
        Image($r('app.media.ic_crown_gold'))
          .width(15)
          .height(15)
        Text('开通绿卡 本单预计可省')
          .fontSize(12)
          .fontColor('#2B5B38')
        Text(`¥${MoneyUtils.formattedAmount(CommodityDetailModel.getGreenCardSave(this.basePrice))}`)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.red_color'))
        Blank()
        Text('去开通')
          .fontSize(11)
          .fontColor(Color.White)
          .padding({
            left: 12,
            right: 12,
            top: 5,
            bottom: 5
          })
          .borderRadius(13)
          .backgroundColor('#1E7A3C')
      }
      .width('100%')
      .padding({
        left: 10,
        right: 10,
        top: 8,
        bottom: 8
      })
      .margin({ top: 10 })
      .backgroundColor('#EAF6E4')
      .borderRadius(8)
      .onClick(() => {
        AppRouter.toGreenCardPage();
      })

      Text() {
        Span(this.commodity.commodityName)
        // 明确规格重量的商品：名称后追加当前规格展示
        if (this.titleSpecName().length > 0) {
          Span(' ' + this.titleSpecName())
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_999'))
        }
      }
      .fontSize(18)
      .fontWeight(FontWeight.Bold)
      .fontColor($r('[module_base].color.txt_color'))
      .margin({ top: 12 })
      Text(this.commodity.commoditySubName)
        .fontSize(12)
        .fontColor($r('[module_base].color.txt_color_999'))
        .lineHeight(18)
        .margin({ top: 5 })

      // 生产日期 / 保质期行（生产日期弹独立日期说明半模态）
      Column() {
        if (this.produceDateCache.length > 0 || this.shelfLifeCache.length > 0) {
          DetailDateRow({
            produceDate: this.produceDateCache,
            shelfLife: this.shelfLifeCache,
            onProduceClick: () => {
              this.showDateSheet = true;
            }
          })
        }
      }
      .width('100%')
      .bindContentCover($$this.showDateSheet, this.dateSheetBuilder(), {
        modalTransition: ModalTransition.NONE,
        backgroundColor: Color.Transparent
      })

      // 产地 / 推荐理由横滑卡（基本信息半模态挂载点）
      Column() {
        DetailOriginReasonCard({
          origin: this.originText(),
          reasons: this.reasonsCache,
          onCardClick: () => {
            this.showBaseInfoSheet = true;
          }
        })
      }
      .width('100%')
      .bindContentCover($$this.showBaseInfoSheet, this.baseInfoSheetBuilder(), {
        modalTransition: ModalTransition.NONE,
        backgroundColor: Color.Transparent
      })

      // 真诚卡
      Column() {
        DetailSincerityCard({ commodityName: this.commodity.commodityName })
      }
      .width('100%')

    }
    .width('100%')
    .padding({ left: 12, right: 12, bottom: 12 })
    .backgroundColor(Color.White)
    .borderRadius({
      topLeft: !this.hasFlashSale() && !this.hasRightTab() ? 10 : 0,
      topRight: !this.hasFlashSale() && !this.hasRightTab() ? 10 : 0,
      bottomLeft: 10,
      bottomRight: 10
    })
    .alignItems(HorizontalAlign.Start)
    .onAreaChange((oldValue: Area, newValue: Area) => {
      this.onSectionArea('goods', newValue);
    })
  }

  @Builder
  normalContentBuilder() {
    Column() {
      // 榜单行 + 服务行
      Column() {
        Column() {
          DetailInfoRow({
            label: '榜单',
            goldTag: 'TOP',
            items: [this.rankingTitleCache],
            onRowClick: () => {
              AppRouter.toRankingPage(this.commodity.commodityId);
            }
          })
          Divider()
            .strokeWidth(0.5)
            .color('#F0F0F0')
          DetailInfoRow({
            label: '服务',
            labelBg: '#EAF6E4',
            labelColor: '#2E7D32',
            items: ['农产品生长特性与瑕疵'],
            showInfoIcon: true,
            onRowClick: () => {
              this.showPromiseSheet = true;
            }
          })
            .bindContentCover($$this.showPromiseSheet, this.promiseSheetBuilder(), {
              modalTransition: ModalTransition.NONE,
              backgroundColor: Color.Transparent
            })
        }
        .width('100%')
        .padding({ left: 12, right: 12 })
        .backgroundColor(Color.White)
        .borderRadius(10)
      }
      .width('100%')
      .padding({ left: 12, right: 12 })
      .margin({ top: 8 })

      // 营养
      Column() {
        Column() {
          DetailNutritionView({
            commodity: this.commodity,
            onMoreClick: () => {
              this.scrollToTab(1);
            }
          })
        }
        .width('100%')
        .backgroundColor(Color.White)
        .borderRadius(10)
        .clip(true)
        .onAreaChange((oldValue: Area, newValue: Area) => {
          this.onSectionArea('nutrition', newValue);
        })
      }
      .width('100%')
      .padding({ left: 12, right: 12 })
      .margin({ top: 8 })

      // 评价
      Column() {
        Column() {
          DetailReviewSection({
            commodity: this.commodity,
            tags: this.reviewTagsCache,
            reviews: this.reviewsCache,
            onMoreClick: () => {
              AppRouter.toCommodityReviewPage(this.commodity.commodityId);
            },
            onImageClick: (pics: Resource[], index: number) => {
              this.openPreview(pics, index);
            }
          })
        }
        .width('100%')
        .padding({ top: 12 })
        .backgroundColor(Color.White)
        .borderRadius(10)
        .clip(true)
        .onAreaChange((oldValue: Area, newValue: Area) => {
          this.onSectionArea('review', newValue);
        })
      }
      .width('100%')
      .padding({ left: 12, right: 12 })
      .margin({ top: 8 })

      // 相似商品 / 经常一起买
      Column() {
        DetailSimilarSection({
          title: '相似商品',
          commodities: this.similarCache,
          onItemClick: (item: Commodity) => {
            AppRouter.toCommodityDetailPage(item.commodityId);
          }
        })
        DetailSimilarSection({
          title: '经常一起买',
          commodities: this.boughtTogetherCache,
          showUnit: true,
          onItemClick: (item: Commodity) => {
            AppRouter.toCommodityDetailPage(item.commodityId);
          }
        })
      }
      .width('100%')
      .padding({ left: 12, right: 12 })

      // 分类行卡（逛逛同类商品）
      Column() {
        DetailCategoryRowCard({ commodity: this.commodity, categoryName: '青菜/叶菜' })
      }
      .width('100%')
      .padding({ left: 12, right: 12 })

      // 菜谱（无灵感菜谱的商品整段隐藏）
      if (this.hasRecipes()) {
        Column() {
          DetailRecipeSection({
            recipes: this.recipesCache
          })
        }
        .width('100%')
        .padding({ left: 12, right: 12 })
        .onAreaChange((oldValue: Area, newValue: Area) => {
          this.onSectionArea('recipe', newValue);
        })
      }

      // 详情
      Column() {
        DetailDescSection({
          commodity: this.commodity,
          attrs: this.attrsCache,
          sections: this.sectionsCache,
          priceNotes: this.priceNotesCache
        })
      }
      .width('100%')
      .onAreaChange((oldValue: Area, newValue: Area) => {
        this.onSectionArea('desc', newValue);
      })

      // 猜你喜欢
      Column() {
        DetailGuessLikeSection({
          commodities: this.guessLikeList,
          loading: this.guessLikeLoading,
          hasMore: this.guessLikeHasMore
        })
      }
      .width('100%')
      .padding({ bottom: 20 })
      .onAreaChange((oldValue: Area, newValue: Area) => {
        this.onSectionArea('guess', newValue);
      })
    }
    .width('100%')
  }

  // ---------- 搭配购买内容 ----------

  @Builder
  comboCheck(index: number) {
    Row() {
      if (this.comboItems[index].checked) {
        Image($r('app.media.ic_check_white'))
          .width(12)
          .height(12)
      }
    }
    .width(20)
    .height(20)
    .justifyContent(FlexAlign.Center)
    .borderRadius(10)
    .backgroundColor(this.comboItems[index].checked ? '#2BB856' : Color.White)
    .border({ width: 1, color: this.comboItems[index].checked ? '#2BB856' : '#C9C9C9' })
    .onClick(() => {
      this.toggleComboItem(index);
    })
  }

  @Builder
  comboCheckAll() {
    Row() {
      if (this.isAllChecked()) {
        Image($r('app.media.ic_check_white'))
          .width(12)
          .height(12)
      }
    }
    .width(20)
    .height(20)
    .justifyContent(FlexAlign.Center)
    .borderRadius(10)
    .backgroundColor(this.isAllChecked() ? '#2BB856' : Color.White)
    .border({ width: 1, color: this.isAllChecked() ? '#2BB856' : '#C9C9C9' })
    .onClick(() => {
      this.toggleComboAll();
    })
  }

  @Builder
  comboBuilder() {
    Column() {
      // 商品清单：与上方 tab 连成同一张白卡（无间距），行间仅用细分隔线
      // 灵感菜谱/搭配购头部内容已作为 banner 轮播子项展示
      ForEach(this.comboItems, (item: ComboItem, index: number) => {
        Row({ space: 8 }) {
          this.comboCheck(index)
          Image(item.commodity.commodityPic)
            .width(64)
            .height(64)
            .borderRadius(8)
            .objectFit(ImageFit.Cover)
            .onClick(() => {
              if (!item.isCurrent) {
                AppRouter.toCommodityDetailPage(item.commodity.commodityId);
              }
            })

          Column({ space: 4 }) {
            Row({ space: 4 }) {
              Text(item.commodity.commodityName)
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('[module_base].color.txt_color'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .layoutWeight(1)
              if (item.isCurrent) {
                Text('当前商品')
                  .fontSize(9)
                  .fontColor('#019C2A')
                  .padding({
                    left: 4,
                    right: 4,
                    top: 1,
                    bottom: 1
                  })
                  .borderRadius(4)
                  .backgroundColor('#E4F7E9')
              }
            }
            .width('100%')

            if (item.point.length > 0) {
              Text(item.point)
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color_666'))
            }

            Row({ space: 4 }) {
              if (item.isWorryFree) {
                Text('省心价·闭眼买')
                  .fontSize(9)
                  .fontColor('#B8860B')
                  .padding({
                    left: 4,
                    right: 4,
                    top: 1,
                    bottom: 1
                  })
                  .borderRadius(4)
                  .backgroundColor('#FFF6E5')
              }
              if (item.seasonTag.length > 0) {
                Text(item.seasonTag)
                  .fontSize(9)
                  .fontColor('#019C2A')
                  .padding({
                    left: 4,
                    right: 4,
                    top: 1,
                    bottom: 1
                  })
                  .borderRadius(4)
                  .backgroundColor('#E4F7E9')
              }
            }

            if (item.boughtNote.length > 0) {
              Text(item.boughtNote)
                .fontSize(10)
                .fontColor('#FF8A00')
            }

            Row() {
              Text(`¥${MoneyUtils.formattedAmount(item.commodity.price)}`)
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('[module_base].color.red_color'))
              Blank()
              // 截图样式：仅当前商品展示数量步进器，搭配商品固定 1 件
              if (item.isCurrent) {
                Row({ space: 10 }) {
                  Text('−')
                    .fontSize(15)
                    .fontColor('#666666')
                    .width(22)
                    .height(22)
                    .textAlign(TextAlign.Center)
                    .borderRadius(11)
                    .backgroundColor('#F2F3F2')
                    .onClick(() => {
                      this.changeComboQty(index, -1);
                    })
                  Text(`${this.comboQuantities[index] ?? 1}`)
                    .fontSize(13)
                    .fontColor($r('[module_base].color.txt_color'))
                  Text('+')
                    .fontSize(15)
                    .fontColor(Color.White)
                    .width(22)
                    .height(22)
                    .textAlign(TextAlign.Center)
                    .borderRadius(11)
                    .backgroundColor('#2BB856')
                    .onClick(() => {
                      this.changeComboQty(index, 1);
                    })
                }
                .alignItems(VerticalAlign.Center)
              }
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding(12)
        .backgroundColor(Color.White)
        .border({ width: { top: index > 0 ? 0.5 : 0 }, color: '#F2F3F2' })
        .borderRadius({
          bottomLeft: index === this.comboItems.length - 1 ? 10 : 0,
          bottomRight: index === this.comboItems.length - 1 ? 10 : 0
        })
      }, (item: ComboItem, index: number) => `combo_${index}_${item.commodity.commodityId}`)

      Text('搭配推荐基于购买记录生成，价格以结算页为准')
        .fontSize(11)
        .fontColor($r('[module_base].color.txt_color_999'))
        .margin({ top: 14, bottom: 20 })
    }
    .width('100%')
    .padding({ left: 12, right: 12 })
  }

  // ---------- 悬浮 ----------

  @Builder
  floatButton(icon: Resource, label: string, action: () => void) {
    Column({ space: 2 }) {
      Image(icon)
        .width(16)
        .height(16)
      Text(label)
        .fontSize(8)
        .fontColor($r('[module_base].color.txt_color_666'))
        .maxLines(2)
        .textAlign(TextAlign.Center)
        .lineHeight(10)
    }
    .width(46)
    .padding({ top: 7, bottom: 7 })
    .justifyContent(FlexAlign.Center)
    .borderRadius(23)
    .backgroundColor(Color.White)
    .shadow({ radius: 8, color: '#14000000', offsetY: 2 })
    .onClick(action)
  }

  @Builder
  floatBuilder() {
    Column({ space: 10 }) {
      if (this.showFloatActions) {
        Column({ space: 10 }) {
          this.floatButton($r('app.media.ic_collapse_dark'), '收起', () => {
            this.scrollToTab(4);
          })
          this.floatButton($r('app.media.ic_feedback_gray'), '反馈', () => {
            promptAction.showToast({ message: '感谢反馈，我们会持续改进' });
          })
          this.floatButton($r('app.media.ic_arrow_up_dark'), '顶部', () => {
            this.scroller.scrollTo({ xOffset: 0, yOffset: 0, animation: true });
          })
        }
        .hitTestBehavior(HitTestMode.Transparent)
      }

      if (this.showAiBubble && !this.isComboMode) {
        Row({ space: 6 }) {
          Image($r('app.media.ic_ai_spark'))
            .width(16)
            .height(16)
          Text(CommodityDetailModel.getAiBubbleText(this.commodity))
            .fontSize(11)
            .fontColor($r('[module_base].color.txt_color'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .constraintSize({ maxWidth: 200 })
            .onClick(() => {
              AppRouter.toAiTab(this.commodity.commodityId);
            })
          Text('✕')
            .fontSize(11)
            .fontColor($r('[module_base].color.txt_color_999'))
            .onClick(() => {
              this.showAiBubble = false;
            })
        }
        .padding({
          left: 10,
          right: 10,
          top: 8,
          bottom: 8
        })
        .borderRadius(18)
        .backgroundColor(Color.White)
        .shadow({ radius: 10, color: '#1A000000', offsetY: 2 })
        .margin({ bottom: 8 })
      }
    }
    .alignItems(HorizontalAlign.End)
    .margin({ right: 12, bottom: 12 })
    // 外层 Column 宽度由 AI 气泡撑开，透明区域默认会拦截下方商品「加车」按钮的点击
    .hitTestBehavior(HitTestMode.Transparent)
  }

  // ---------- 底栏 ----------

  @Builder
  bottomBarBuilder() {
    Row() {
      if (!this.isComboMode) {
        Column() {
          Stack({ alignContent: Alignment.TopEnd }) {
            Image($r('app.media.ic_cart_dark'))
              .width(24)
              .height(24)
              .margin({ top: 3, right: 6 })
              .scale({ x: this.cartBounceScale, y: this.cartBounceScale })
            if (this.cartTotalQuantity() > 0) {
              Text(this.cartTotalQuantity() > 99 ? '99+' : `${this.cartTotalQuantity()}`)
                .fontSize(9)
                .fontColor(Color.White)
                .padding({ left: 4, right: 4 })
                .height(14)
                .borderRadius(7)
                .backgroundColor($r('[module_base].color.red_color'))
            }
          }
        }
        .height(44)
        .justifyContent(FlexAlign.Center)
        .margin({ right: 20 })
        .onAreaChange((_oldArea: Area, newArea: Area) => {
          // 购物车图标屏幕中心坐标 → 抛物线终点
          const gx = Number(newArea.globalPosition.x);
          const gy = Number(newArea.globalPosition.y);
          const w = Number(newArea.width);
          const h = Number(newArea.height);
          CartTargetManager.setPageTarget('detail', gx + w / 2, gy + h / 2);
        })
        .onClick(() => {
          AppRouter.toCartPage();
        })

        Column() {
          Image(this.isFavorite ? $r('app.media.ic_star_orange') : $r('app.media.ic_star_gray'))
            .width(24)
            .height(24)
        }
        .height(44)
        .justifyContent(FlexAlign.Center)
        .margin({ right: 20 })
        .onClick(() => {
          this.isFavorite = !this.isFavorite;
        })

        Column() {
          Row() {
            Text('Ai')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
          }
          .width(28)
          .height(28)
          .justifyContent(FlexAlign.Center)
          .borderRadius(14)
          .linearGradient({
            angle: 135,
            colors: [['#39D96B', 0.0], ['#7A5BFF', 1.0]]
          })
        }
        .height(44)
        .justifyContent(FlexAlign.Center)
        .margin({ right: 12 })
        .onClick(() => {
          AppRouter.toAiTab(this.commodity.commodityId);
        })

        if (!this.commodity.hasStock) {
          // 缺货商品：禁止加购
          Text('该商品暂不可购买')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(44)
            .borderRadius(22)
            .backgroundColor('#CCCCCC')
        } else if (this.commodity.isLimitedDeal) {
          // 限时抢购：红色渐变按钮
          Text('去抢购')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(44)
            .borderRadius(22)
            .linearGradient({
              angle: 90,
              colors: [['#FF6B35', 0.0], ['#FF3B30', 1.0]]
            })
            .onClick(() => {
              this.addCurrentToCart();
            })
        } else {
          Text('加入购物车')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(44)
            .borderRadius(22)
            .linearGradient({
              angle: 90,
              colors: [['#39D96B', 0.0], ['#019C2A', 1.0]]
            })
            .onClick(() => {
              this.addCurrentToCart();
            })
        }
      } else {
        Row({ space: 5 }) {
          this.comboCheckAll()
          Text('全选')
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_666'))
        }
        .margin({ right: 10 })

        Text(`已选${this.checkedComboCount()}件`)
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_666'))

        Blank()

        Column({ space: 1 }) {
          Row({ space: 4 }) {
            Text('组合价')
              .fontSize(10)
              .fontColor($r('[module_base].color.txt_color_999'))
            Text(`¥${MoneyUtils.formattedAmount(this.comboTotal())}`)
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('[module_base].color.red_color'))
          }
          .alignItems(VerticalAlign.Bottom)

          Text('优惠说明')
            .fontSize(9)
            .fontColor($r('[module_base].color.txt_color_999'))
        }
        .alignItems(HorizontalAlign.End)
        .margin({ right: 10 })
        .onClick(() => {
          this.showPromiseSheet = true;
        })

        Text(`一键加购 ${this.checkedComboCount()} 件`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .textAlign(TextAlign.Center)
          .padding({ left: 18, right: 18 })
          .height(44)
          .borderRadius(22)
          .linearGradient({
            angle: 90,
            colors: [['#39D96B', 0.0], ['#019C2A', 1.0]]
          })
          .onClick(() => {
            this.addComboToCart();
          })
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding({
      left: 12,
      right: 12,
      top: 8,
      bottom: MyApp.Size.safeArea
    })
    .backgroundColor(Color.White)
  }

  // ---------- 半模态 Builder ----------

  /**
   * 通用关闭半模态：蒙层淡出 + 白面板下滑，动画结束后把对应 showXxxSheet 置 false。
   * 4 个半模态共用同一组 maskOpacity / panelOffset，同一时间只开一个。
   */
  private closeCover(showFlag: 'showShareSheet' | 'showDateSheet' | 'showBaseInfoSheet' | 'showPromiseSheet' | 'showRecipeStepSheet'): void {
    animateTo({
      duration: 200,
      curve: Curve.EaseIn,
      onFinish: () => {
        if (showFlag == 'showShareSheet') {
          this.showShareSheet = false;
        } else if (showFlag == 'showDateSheet') {
          this.showDateSheet = false;
        } else if (showFlag == 'showBaseInfoSheet') {
          this.showBaseInfoSheet = false;
        } else if (showFlag == 'showPromiseSheet') {
          this.showPromiseSheet = false;
        } else if (showFlag == 'showRecipeStepSheet') {
          this.showRecipeStepSheet = false;
        }
      }
    }, () => {
      this.maskOpacity = 0;
      this.panelOffset = MyApp.Size.screenHeight;
    });
  }

  @Builder
  baseInfoSheetBuilder() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：全屏固定，只做透明度淡入（不位移），点击关闭
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
        .opacity(this.maskOpacity)
        .onClick(() => {
          this.closeCover('showBaseInfoSheet');
        })

      // 白色面板：顶部圆角16，内容高度自适应，单独从底部滑入
      Column() {
        BaseInfoSheetView({
          rows: CommodityDetailModel.getBaseInfoRows(this.commodity),
          onClose: () => {
            this.closeCover('showBaseInfoSheet');
          }
        })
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
      this.maskOpacity = 0;
      this.panelOffset = MyApp.Size.screenHeight;
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.maskOpacity = 1;
        this.panelOffset = 0;
      });
    })
  }

  @Builder
  promiseSheetBuilder() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
        .opacity(this.maskOpacity)
        .onClick(() => {
          this.closeCover('showPromiseSheet');
        })

      Column() {
        PromiseSheetView({
          onClose: () => {
            this.closeCover('showPromiseSheet');
          }
        })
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
      this.maskOpacity = 0;
      this.panelOffset = MyApp.Size.screenHeight;
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.maskOpacity = 1;
        this.panelOffset = 0;
      });
    })
  }

  @Builder
  dateSheetBuilder() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
        .opacity(this.maskOpacity)
        .onClick(() => {
          this.closeCover('showDateSheet');
        })

      Column() {
        DateNoteSheetView({
          onClose: () => {
            this.closeCover('showDateSheet');
          }
        })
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
      this.maskOpacity = 0;
      this.panelOffset = MyApp.Size.screenHeight;
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.maskOpacity = 1;
        this.panelOffset = 0;
      });
    })
  }

  @Builder
  shareSheetBuilder() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
        .opacity(this.maskOpacity)
        .onClick(() => {
          this.closeCover('showShareSheet');
        })

      Column() {
        SharePosterSheetView({
          commodity: this.commodity,
          onChannelClick: (channel: string) => {
            if (channel == '取消') {
              this.closeCover('showShareSheet');
            } else {
              promptAction.showToast({ message: `${channel}分享为演示功能` });
            }
          }
        })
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
      this.maskOpacity = 0;
      this.panelOffset = MyApp.Size.screenHeight;
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.maskOpacity = 1;
        this.panelOffset = 0;
      });
    })
  }

  @Builder
  recipeStepSheetBuilder() {
    RecipeStepSheetView({
      recipeTitle: this.currentRecipeTitle,
      steps: this.currentRecipeSteps,
      onClose: () => {
        this.showRecipeStepSheet = false;
      }
    })
  }

  // ---------- 全屏图预览 ----------

  @Builder
  previewBuilder() {
    Stack() {
      Swiper() {
        ForEach(this.previewImages, (pic: Resource, index: number) => {
          Image(pic)
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Contain)
            .onClick(() => {
              this.previewImages = [];
            })
        }, (pic: Resource, index: number) => `preview_${index}`)
      }
      .width('100%')
      .height('100%')
      .index(this.previewIndex)
      .indicator(false)
      .onChange((index: number) => {
        this.previewIndex = index;
      })

      // 截图样式：页码居中、无关闭按钮，点击图片关闭预览
      Text(`${this.previewIndex + 1}/${this.previewImages.length}`)
        .fontSize(15)
        .fontColor(Color.White)
        .width('100%')
        .textAlign(TextAlign.Center)
        .position({ x: 0, y: MyApp.Size.statusBar + 12 })
        .onClick(() => {
          this.previewImages = [];
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
  }

  build() {
    Stack() {
      Column() {
        Stack({ alignContent: Alignment.BottomEnd }) {
          Scroll(this.scroller) {
            Column() {
              // 图片、营养、灵感菜谱同属一个轮播，滑动时角标同步高亮
              this.bannerBuilder()
              // 头部与商品卡之间的白色渐变过渡带（也是蒙层向下淡出的承接区）
              // Row()
              //   .width('100%')
              //   .height(HEADER_BREAK_HEIGHT)
                // .linearGradient({
                //   angle: 180,
                //   colors: [['#FFFFFFFF', 0.0], ['#F5F6F5', 1.0]]
                // })
              this.goodsCardBuilder()
              if (this.isComboMode) {
                this.comboBuilder()
              } else {
                this.normalContentBuilder()
              }
            }
            .width('100%')
          }
          .width('100%')
          .height('100%')
          .scrollBar(BarState.Off)
          .onDidScroll((scrollOffset: number) => {
            this.syncScrollProgress(scrollOffset);
          })
          .onReachEnd(() => {
            this.loadMoreGuessLike();
          })

          this.floatBuilder()
          this.topOverlayBuilder()
        }
        .layoutWeight(1)
        .width('100%')

        this.bottomBarBuilder()
      }
      .width('100%')
      .height('100%')

      if (this.previewImages.length > 0) {
        this.previewBuilder()
      }

      // 抛物线飞入购物车动画覆盖层（Z 轴最高，全屏透明）
      if (this.overlayActive) {
        FlyToCartOverlay({ pageKey: 'detail' })
        LiveFreshSheetOverlay()
        SkuSelectOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F5')
  }
}
