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
import { PullToRefresh } from 'module_base/src/main/ets/refresh/MyPullToRefresh';
import { PullToRefreshConfigurator } from 'module_base/src/main/ets/refresh/MyPullToRefreshConfigurator';
import { FlyToCartOverlay } from 'module_base/src/main/ets/view/FlyToCartOverlay';
import { LiveFreshSheetOverlay } from 'module_base/src/main/ets/view/LiveFreshSheetOverlay';
import { SkuSelectOverlay } from 'module_base/src/main/ets/view/SkuSelectOverlay';
import { CommodityDetailModel, ReviewItem, ReviewTag } from '../model/CommodityDetailModel';
import { ReviewCardView } from '../view/DetailSectionViews';

/**
 * @author weioule
 * @date 2026-11-14
 * 商品评价页：筛选与标签合并的单选胶囊（3 行折叠/展开）+ AI 划重点 + 评价列表 + 图预览
 * 由商品详情页评价区进入，底栏与详情页一致（购物车 / AI 管家 / 加入购物车）
 */

interface ReviewPageParams {
  commodityId: string;
}

const FILTERS: string[] = ['综合', '有图', '最新', '好评', '中差评'];
/** 胶囊宽度随文案自适应，折叠时最多 3 行 */
const TAG_HEIGHT: number = 24;
const TAG_MAX_ROWS: number = 3;
const CHIP_PADDING: number = 12;
const CHIP_FONT_SIZE: number = 11;
const CHIP_ICON_SIZE: number = 11;
/** 胶囊之间的水平 / 垂直间距 */
const CHIP_H_GAP: number = 8;
const CHIP_V_GAP: number = 7;
/** 展开/收起图标胶囊宽度 */
const TOGGLE_WIDTH: number = 24;
/** 评价分页大小 */
const REVIEW_PAGE_SIZE: number = 5;
/** 上拉加载状态 */
const LOAD_IDLE: number = 0;
const LOADING: number = 1;
const LOAD_NO_MORE: number = 2;
/** 预览器直开本页时无路由参数，用该商品作为默认数据，保证可独立预览 */
const PREVIEW_COMMODITY_ID: string = 'goods_banana';

@Entry
@Component
export struct CommodityReviewPage {
  @State commodity: Commodity = new Commodity();
  @State reviews: ReviewItem[] = [];
  @State tags: ReviewTag[] = [];
  /** 合并后的胶囊选中下标：0~4 为筛选（综合/有图/最新/好评/中差评），5 起为评价标签；全局单选 */
  @State selectedChipIndex: number = 0;
  @State expandedChips: boolean = false;
  @State previewImages: Resource[] = [];
  @State previewIndex: number = 0;
  @State previewLikes: number = 0;
  @StorageProp('cartInfo') cartInfo: CartInfo = new CartInfo();
  /** 页面是否可见：不可见时卸载全局弹层，避免后台页面同时响应 emitter 出现重复弹框 */
  @State overlayActive: boolean = true;
  private contentScroller: Scroller = new Scroller();
  // 与首页/我的/购物车一致：configurator() 每次返回新实例，本页按需覆盖配置
  private refreshConfigurator: PullToRefreshConfigurator = MyApp.Refresh.configurator()
    .setRefreshBackgroundColor($r('[module_base].color.bg_color'))
    .setRefreshContentBgColor($r('[module_base].color.bg_color'))
    .setLoadBackgroundColor($r('[module_base].color.bg_color'))
    .setLoadContentBgColor($r('[module_base].color.bg_color'));
  /** 已加载到第几页 */
  private pageNo: number = 1;
  /** 是否还有下一页（控制上拉加载开关） */
  private hasMore: boolean = true;
  /** 上拉加载状态：0 可加载 / 1 加载中 / 2 没有更多 */
  @State loadStatus: number = LOAD_IDLE;
  @State bounceScale: number = 1;
  /** 底栏"加入购物车"按钮屏幕中心坐标（兜底起点，评价页没有商品主图） */
  @State addCartBtnCenterX: number = 0;
  @State addCartBtnCenterY: number = 0;

  private static readonly EVENT_BOUNCE: string = 'cartBounce';

  private onBounce = (_data: emitter.EventData): void => {
    animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
      this.bounceScale = 1.3;
    });
    setTimeout(() => {
      animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
        this.bounceScale = 0.9;
      });
    }, 120);
    setTimeout(() => {
      animateTo({ duration: 150, curve: Curve.EaseOut }, () => {
        this.bounceScale = 1.05;
      });
    }, 300);
    setTimeout(() => {
      animateTo({ duration: 100 }, () => {
        this.bounceScale = 1;
      });
    }, 450);
  };

  aboutToAppear(): void {
    const params = router.getParams() as ReviewPageParams;
    const paramId = params?.commodityId ?? '';
    const found = CommodityRepository.getById(paramId.length > 0 ? paramId : PREVIEW_COMMODITY_ID);
    if (found == null) {
      promptAction.showToast({ message: '商品不存在或已下架' });
      router.back();
      return;
    }
    this.commodity = found;
    this.pageNo = 1;
    this.reviews = CommodityDetailModel.getReviewsPage(found, this.pageNo, REVIEW_PAGE_SIZE);
    this.tags = CommodityDetailModel.getReviewTags(this.commodity);
    // 上拉加载走 PullToRefresh.onLoadMore，只有还有下一页才开启
    this.hasMore = this.reviews.length >= REVIEW_PAGE_SIZE;
    this.refreshConfigurator.setHasLoadMore(this.hasMore);
    StatusBarUtils.setActivePage('commodityReview');
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK,
      '#FFFFFF', 'commodityReview');
    emitter.on(CommodityReviewPage.EVENT_BOUNCE, this.onBounce);
  }

  aboutToDisappear(): void {
    emitter.off(CommodityReviewPage.EVENT_BOUNCE, this.onBounce);
  }

  onPageShow(): void {
    this.overlayActive = true;
  }

  /** 离开本页时卸载全局弹层，防止后台页面与目标页同时响应 emitter 出现重复弹框 */
  onPageHide(): void {
    this.overlayActive = false;
  }

  /** 下拉刷新：回到第一页并重新取标签 */
  private refreshReviews(): Promise<string> {
    console.info('[review] refresh start');
    return new Promise<string>((resolve) => {
      setTimeout(() => {
        this.pageNo = 1;
        this.loadStatus = LOAD_IDLE;
        this.tags = CommodityDetailModel.getReviewTags(this.commodity);
        this.reviews = CommodityDetailModel.getReviewsPage(this.commodity, this.pageNo, REVIEW_PAGE_SIZE);
        // 刷新后重置分页状态，重新开启上拉加载
        this.hasMore = this.reviews.length >= REVIEW_PAGE_SIZE;
        this.refreshConfigurator.setHasLoadMore(this.hasMore);
        resolve('');
      }, 500);
    });
  }

  /** 上拉加载更多：滚动到底部时追加下一页，没有下一页显示「没有更多评价了」 */
  private loadMoreReviews(): Promise<string> {
    return new Promise<string>((resolve) => {
      if (this.loadStatus == LOADING || !this.hasMore) {
        resolve('');
        return;
      }
      console.info(`[review] load more page=${this.pageNo + 1}`);
      this.loadStatus = LOADING;
      setTimeout(() => {
        const next = this.pageNo + 1;
        const list = CommodityDetailModel.getReviewsPage(this.commodity, next, REVIEW_PAGE_SIZE);
        if (list.length > 0) {
          this.pageNo = next;
          this.reviews = this.reviews.concat(list);
        }
        this.hasMore = list.length >= REVIEW_PAGE_SIZE;
        this.loadStatus = this.hasMore ? LOAD_IDLE : LOAD_NO_MORE;
        // 没有下一页时关闭上拉，避免继续触发无效加载
        this.refreshConfigurator.setHasLoadMore(this.hasMore);
        resolve(this.hasMore ? '' : '没有更多评价了');
      }, 400);
    });
  }

  private filteredReviews(): ReviewItem[] {
    let result = this.reviews.slice();
    const chipIndex = this.selectedChipIndex;
    if (chipIndex == 1) {
      result = result.filter((item: ReviewItem) => item.pics.length > 0);
    } else if (chipIndex == 2) {
      result = result.reverse();
    } else if (chipIndex == 3) {
      result = result.filter((item: ReviewItem) => item.stars >= 4);
    } else if (chipIndex == 4) {
      result = result.filter((item: ReviewItem) => item.stars < 4);
    } else if (chipIndex >= FILTERS.length) {
      // 评价标签：同一组条件，和上方筛选胶囊互斥单选
      const tag = this.tags[chipIndex - FILTERS.length];
      if (tag != undefined) {
        result = result.filter((item: ReviewItem) => item.tag.length == 0 || item.tag == tag.label);
      }
    }
    return result;
  }

  /** 胶囊单选：再次点击非「综合」项时回到综合 */
  private selectChip(index: number): void {
    this.selectedChipIndex = this.selectedChipIndex == index && index != 0 ? 0 : index;
  }

  private openPreview(pics: Resource[], index: number): void {
    this.previewImages = pics;
    this.previewIndex = index;
  }

  @Builder
  navBar() {
    Stack() {
      Text(`商品评价(${CommodityDetailModel.getReviewCountText(this.commodity)})`)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('[module_base].color.txt_color'))
      Row() {
        Image($r('[module_base].media.ic_back'))
          .width(22)
          .height(22)
          .onClick(() => {
            router.back();
          })
        Blank()
        Text('?')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_666'))
          .width(20)
          .height(20)
          .textAlign(TextAlign.Center)
          .borderRadius(10)
          .border({ width: 1, color: '#CCCCCC' })
          .onClick(() => {
            promptAction.showToast({ message: '评价来自真实购买用户，仅供参考' });
          })
      }
      .width('100%')
      .padding({ left: 14, right: 14 })
    }
    .width('100%')
    .height(MyApp.Size.naviBar)
    .backgroundColor(Color.White)
  }

  /** 估算单个胶囊宽度（含右侧间距）：胶囊宽度跟随文案，Flex 无法直接取行数，用估算决定折叠个数 */
  private estimateChipWidth(index: number): number {
    let text = '';
    let withIcon = false;
    if (index < FILTERS.length) {
      text = FILTERS[index];
      withIcon = index >= 2;
    } else {
      const tag = this.tags[index - FILTERS.length];
      text = `${tag.label} ${tag.count}`;
    }
    let textWidth = 0;
    for (let i = 0; i < text.length; i++) {
      const ch = text.charAt(i);
      if (ch == ' ') {
        textWidth += 3;
      } else if (text.charCodeAt(i) > 255) {
        textWidth += CHIP_FONT_SIZE + 1;
      } else {
        textWidth += CHIP_FONT_SIZE * 0.65;
      }
    }
    // 文字 + 左右内边距 + 可选图标 + 右侧间距，额外留 2vp 余量避免选中加粗后换行
    return textWidth + CHIP_PADDING * 2 + (withIcon ? CHIP_ICON_SIZE + 3 : 0) + CHIP_H_GAP + 2;
  }

  /** 指定数量的胶囊 + 末尾展开图标在给定宽度内需要多少行 */
  private chipRows(chipCount: number, withToggle: boolean): number {
    const maxWidth = MyApp.Size.screenWidth - 24 - 8;
    let rows = 1;
    let used = 0;
    for (let i = 0; i < chipCount; i++) {
      const width = this.estimateChipWidth(i);
      if (used == 0) {
        used = width;
      } else if (used + width <= maxWidth) {
        used += width;
      } else {
        rows++;
        used = width;
      }
    }
    if (withToggle) {
      const toggleWidth = TOGGLE_WIDTH + CHIP_H_GAP;
      if (used + toggleWidth <= maxWidth) {
        used += toggleWidth;
      } else {
        rows++;
      }
    }
    return rows;
  }

  /** 折叠时最多能展示的胶囊数（含末尾图标也要放进 3 行）；全部放得下则返回总数 */
  private collapsedChipCount(): number {
    const total = FILTERS.length + this.tags.length;
    if (this.chipRows(total, true) <= TAG_MAX_ROWS) {
      return total;
    }
    for (let count = total - 1; count >= 0; count--) {
      if (this.chipRows(count, true) <= TAG_MAX_ROWS) {
        return count;
      }
    }
    return 0;
  }

  private visibleChipCount(): number {
    return this.expandedChips ? FILTERS.length + this.tags.length : this.collapsedChipCount();
  }

  private visibleFilters(): string[] {
    return FILTERS.slice(0, Math.min(FILTERS.length, this.visibleChipCount()));
  }

  private visibleTags(): ReviewTag[] {
    return this.tags.slice(0, Math.max(0, this.visibleChipCount() - FILTERS.length));
  }

  /** 筛选与评价标签合并为一组单选胶囊，宽度随文案自适应，默认最多 3 行 */
  @Builder
  chipArea() {
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(this.visibleFilters(), (name: string, index: number) => {
        Row({ space: 3 }) {
          if (index == 2) {
            Image($r('app.media.ic_clock_gray'))
              .width(CHIP_ICON_SIZE)
              .height(CHIP_ICON_SIZE)
          } else if (index == 3) {
            Image($r('app.media.ic_like_gray'))
              .width(CHIP_ICON_SIZE)
              .height(CHIP_ICON_SIZE)
          } else if (index == 4) {
            Image($r('app.media.ic_like_gray'))
              .width(CHIP_ICON_SIZE)
              .height(CHIP_ICON_SIZE)
              .rotate({ angle: 180 })
          }
          Text(name)
            .fontSize(CHIP_FONT_SIZE)
            .fontColor(this.selectedChipIndex == index ? '#019C2A' : '#666666')
            .fontWeight(this.selectedChipIndex == index ? FontWeight.Bold : FontWeight.Normal)
            .maxLines(1)
        }
        .height(TAG_HEIGHT)
        .padding({ left: CHIP_PADDING, right: CHIP_PADDING })
        .borderRadius(TAG_HEIGHT / 2)
        .backgroundColor(this.selectedChipIndex == index ? '#E4F7E9' : '#F5F6F5')
        .margin({ right: CHIP_H_GAP, bottom: CHIP_V_GAP })
        .onClick(() => {
          this.selectChip(index);
        })
      }, (name: string) => `review_chip_filter_${name}`)

      ForEach(this.visibleTags(), (item: ReviewTag, index: number) => {
        Text(`${item.label} ${item.count}`)
          .fontSize(CHIP_FONT_SIZE)
          .fontColor(this.selectedChipIndex == FILTERS.length + index ? '#019C2A' : '#666666')
          .fontWeight(this.selectedChipIndex == FILTERS.length + index ? FontWeight.Bold : FontWeight.Normal)
          .maxLines(1)
          .height(TAG_HEIGHT)
          .padding({ left: CHIP_PADDING, right: CHIP_PADDING })
          .borderRadius(TAG_HEIGHT / 2)
          .backgroundColor(this.selectedChipIndex == FILTERS.length + index ? '#E4F7E9' : '#F5F6F5')
          .margin({ right: CHIP_H_GAP, bottom: CHIP_V_GAP })
          .onClick(() => {
            this.selectChip(FILTERS.length + index);
          })
      }, (item: ReviewTag) => `review_chip_tag_${item.label}`)

      // 超过 3 行时，在标签末尾只显示展开/收起图标
      if (FILTERS.length + this.tags.length > this.collapsedChipCount()) {
        Row() {
          Image($r('app.media.ic_collapse_dark'))
            .width(12)
            .height(12)
            .rotate({ angle: this.expandedChips ? 180 : 0 })
        }
        .width(TOGGLE_WIDTH)
        .height(TAG_HEIGHT)
        .justifyContent(FlexAlign.Center)
        .borderRadius(TAG_HEIGHT / 2)
        .backgroundColor('#F5F6F5')
        .margin({ right: CHIP_H_GAP, bottom: CHIP_V_GAP })
        .onClick(() => {
          this.expandedChips = !this.expandedChips;
          // 收起后若选中的标签被折叠隐藏，回到「综合」避免看不见的筛选条件
          if (!this.expandedChips && this.selectedChipIndex >= this.visibleChipCount()) {
            this.selectedChipIndex = 0;
          }
        })
      }
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 3 })
    .backgroundColor(Color.White)
  }

  @Builder
  aiSummaryCard() {
    Column() {
      Column({ space: 6 }) {
        Row({ space: 5 }) {
          Text('✨')
            .fontSize(13)
          Text('AI划重点')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor('#7A3FD1')
        }

        Text() {
          Span('大家普遍提到')
          Span(this.tags.length > 0 ? this.tags[0].label : '新鲜度好')
            .fontColor('#3B82F6')
          Span('、')
          Span(this.tags.length > 1 ? this.tags[1].label : '口感不错')
            .fontColor('#3B82F6')
          Span('提及最多；不少人回购时关注')
          Span('新鲜度与包装')
            .fontColor('#3B82F6')
          Span('，建议收货后尽快食用。')
        }
        .fontSize(12)
        .fontColor('#5B4A6E')
        .lineHeight(19)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(12)
      .borderRadius(10)
      .linearGradient({
        angle: 120,
        colors: [['#F3E8FF', 0.0], ['#FFE9F3', 1.0]]
      })
    }.width('100%')
    .padding({
      left: 10,
      right: 10,
      top: 10,
    }) // 外层控制留白
  }

  @Builder
  bottomBar() {
    Row() {
      Column({ space: 2 }) {
        Stack({ alignContent: Alignment.TopEnd }) {
          Image($r('app.media.ic_cart_dark'))
            .width(24)
            .height(24)
            .margin({ top: 3, right: 6 })
            .scale({ x: this.bounceScale, y: this.bounceScale })
          if (CartManager.getTotalQuantity(this.cartInfo) > 0) {
            Text(CartManager.getTotalQuantity(this.cartInfo) > 99 ? '99+' :
              `${CartManager.getTotalQuantity(this.cartInfo)}`)
              .fontSize(9)
              .fontColor(Color.White)
              .padding({ left: 4, right: 4 })
              .height(14)
              .borderRadius(7)
              .backgroundColor($r('[module_base].color.red_color'))
          }
        }

        Text('购物车')
          .fontSize(10)
          .fontColor($r('[module_base].color.txt_color_666'))
      }
      .margin({ right: 20 })
      .onAreaChange((_old: Area, nw: Area) => {
        const gx = Number(nw.globalPosition.x);
        const gy = Number(nw.globalPosition.y);
        const w = Number(nw.width);
        const h = Number(nw.height);
        CartTargetManager.setPageTarget('review', gx + w / 2, gy + h / 2);
      })
      .onClick(() => {
        AppRouter.toCartPage();
      })

      Column({ space: 2 }) {
        Row() {
          Text('Ai')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .width(26)
        .height(26)
        .justifyContent(FlexAlign.Center)
        .borderRadius(13)
        .linearGradient({
          angle: 135,
          colors: [['#39D96B', 0.0], ['#7A5BFF', 1.0]]
        })

        Text('AI管家')
          .fontSize(10)
          .fontColor($r('[module_base].color.txt_color_666'))
      }
      .margin({ right: 16 })
      .onClick(() => {
        AppRouter.toAiTab(this.commodity.commodityId);
      })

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
        .onAreaChange((_old: Area, nw: Area) => {
          const gx = Number(nw.globalPosition.x);
          const gy = Number(nw.globalPosition.y);
          this.addCartBtnCenterX = gx + Number(nw.width) / 2;
          this.addCartBtnCenterY = gy + Number(nw.height) / 2;
        })
        .onClick(() => {
          // 1. 活鲜 → 处理方式 + 规格合并弹框
          if (this.commodity.isLiveFresh && this.commodity.processingOptions.length > 0) {
            AppStorage.SetOrCreate('live_fresh_commodity', this.commodity);
            AppStorage.SetOrCreate('sku_select_commodity', this.commodity);
            emitter.emit('showLiveFreshSheet', { data: true });
            return;
          }
          // 2. 多规格 → SkuSelectOverlay（所有多规格商品都需显式选择，不再跳过重量规格）
          if (this.commodity.skuOptions.length > 1) {
            AppStorage.SetOrCreate('sku_select_commodity', this.commodity);
            AppStorage.SetOrCreate('sku_select_index', 0);
            emitter.emit('showSkuSelect', { data: true });
            return;
          }
          // 3. 抢购/普通：直接加购 + 抛物线
          CartManager.addCommodity(this.commodity);
          const cid = this.commodity.commodityId;
          AppStorage.SetOrCreate('fly_start_img', this.commodity.commodityPic);
          AppStorage.SetOrCreate('fly_start_x', this.addCartBtnCenterX);
          AppStorage.SetOrCreate('fly_start_y', this.addCartBtnCenterY);
          AppStorage.SetOrCreate('fly_start_w', AppStorage.Get<number>('fly_src_w_' + cid) ?? 40);
          AppStorage.SetOrCreate('fly_start_h', AppStorage.Get<number>('fly_src_h_' + cid) ?? 40);
          emitter.emit('flyToCart', { data: true });
        })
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

  @Builder
  previewBuilder() {
    Stack() {
      Swiper() {
        ForEach(this.previewImages, (pic: Resource, index: number) => {
          Image(pic)
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Contain)
        }, (pic: Resource, index: number) => `review_preview_${index}`)
      }
      .width('100%')
      .height('100%')
      .index(this.previewIndex)
      .indicator(false)
      .onChange((index: number) => {
        this.previewIndex = index;
      })

      Image($r('app.media.ic_back_white'))
        .width(22)
        .height(22)
        .position({ x: 16, y: MyApp.Size.statusBar + 10 })
        .onClick(() => {
          this.previewImages = [];
        })
      Text(`${this.previewIndex + 1}/${this.previewImages.length}`)
        .fontSize(15)
        .fontColor(Color.White)
        .width('100%')
        .textAlign(TextAlign.Center)
        .position({ x: 0, y: MyApp.Size.statusBar + 12 })

      Row({ space: 16 }) {
        Row({ space: 4 }) {
          Image($r('app.media.ic_like_gray'))
            .width(18)
            .height(18)
          Text('有用')
            .fontSize(12)
            .fontColor(Color.White)
        }
        .onClick(() => {
          promptAction.showToast({ message: '感谢反馈' });
        })

        Text('分享')
          .fontSize(12)
          .fontColor(Color.White)
          .onClick(() => {
            promptAction.showToast({ message: '图片分享为演示功能' });
          })
      }
      .position({ x: 16, y: '92%' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
  }

  @Builder
  contentView() {
    // 用 List 承载评价流，外层 PullToRefresh 负责下拉刷新／上拉加载
    List({ scroller: this.contentScroller }) {
      ListItem() {
        Column() {
          this.chipArea()
        }
        .width('100%')
        .backgroundColor(Color.White)
      }

      ListItem() {
        this.aiSummaryCard()
      }

      if (this.filteredReviews().length == 0) {
        ListItem() {
          Column({ space: 12 }) {
            Text('暂无符合条件的评价')
              .fontSize(13)
              .fontColor($r('[module_base].color.txt_color_999'))
            // 已加载页里没有匹配项时，允许继续往下取数据
            if (this.loadStatus == LOAD_IDLE && this.hasMore) {
              Text('加载更多评价')
                .fontSize(12)
                .fontColor($r('[module_base].color.green_color'))
                .onClick(() => {
                  this.loadMoreReviews();
                })
            } else if (this.loadStatus == LOADING) {
              LoadingProgress()
                .width(18)
                .height(18)
                .color($r('[module_base].color.txt_color_999'))
            } else if (!this.hasMore) {
              Text('没有更多评价了')
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_999'))
            }
          }
          .width('100%')
          .margin({ top: 60 })
        }
      } else {
        ForEach(this.filteredReviews(), (item: ReviewItem) => {
          ListItem() {
            ReviewCardView({
              review: item,
              cardStyle: true,
              showDivider: false,
              onImageClick: (pics: Resource[], index: number) => {
                this.openPreview(pics, index);
              }
            })
          }
          .margin({ left: 12, right: 12, top: 10 })
        }, (item: ReviewItem) => `review_page_${item.id}`)

        // 上拉加载的「加载中」动画由 PullToRefresh 内置底部承担，这里只保留到底提示
        if (this.loadStatus == LOAD_NO_MORE) {
          ListItem() {
            Row() {
              Text('没有更多评价了')
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_999'))
            }
            .width('100%')
            .height(40)
            .justifyContent(FlexAlign.Center)
          }
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F5')
    .scrollBar(BarState.Off)
    .padding({ bottom: 16 })
    // 去掉弹簧回弹，否则下拉手势被 List 边缘回弹吞掉，PullToRefresh 收不到位移
    .edgeEffect(EdgeEffect.Fade)
    // 下拉(scrollForward)父容器优先 → PullToRefresh 先消费手势；上拉列表优先
    .nestedScroll({
      scrollForward: NestedScrollMode.PARENT_FIRST,
      scrollBackward: NestedScrollMode.SELF_FIRST
    })
    .onReachStart(() => {
      // 回到顶部才允许下拉刷新
      this.refreshConfigurator.setHasRefresh(true);
    })
  }

  build() {
    Stack() {
      Column() {
        this.navBar()

        // 与首页/我的/购物车同一套下拉刷新组件，List 侧需配 edgeEffect + nestedScroll 才能收到手势
        PullToRefresh({
          refreshConfigurator: this.refreshConfigurator,
          scroller: this.contentScroller,
          customList: () => {
            this.contentView();
          },
          onRefresh: () => {
            return this.refreshReviews();
          },
          onLoadMore: () => {
            return this.loadMoreReviews();
          }
        })
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#F5F6F5')

        this.bottomBar()
      }
      .width('100%')
      .height('100%')
      .padding({ top: MyApp.Size.statusBar })
      .backgroundColor(Color.White)

      if (this.previewImages.length > 0) {
        this.previewBuilder()
      }

      if (this.overlayActive) {
        FlyToCartOverlay({ pageKey: 'review' })
        LiveFreshSheetOverlay()
        SkuSelectOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
