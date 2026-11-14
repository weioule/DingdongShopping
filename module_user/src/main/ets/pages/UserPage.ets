import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { PullToRefresh, RefreshState } from 'module_base/src/main/ets/refresh/MyPullToRefresh';
import { PullToRefreshConfigurator } from 'module_base/src/main/ets/refresh/MyPullToRefreshConfigurator';
import { UserMockData, UserToolBean } from '../bean/UserMockData';
import { UserRecommendView } from '../view/UserRecommendView';

@Entry
@Component
export struct UserPage {
  @Prop @Watch('customShow') userShow: boolean
  @State compactHeader: boolean = false;
  @State recommendList: Commodity[] = UserMockData.getRecommendCommodities();
  @State isLoadingMore: boolean = false;
  private scroller: Scroller = new Scroller();
  private couponScroller: Scroller = new Scroller();
  private recommendPage: number = 1;
  private recommendGeneration: number = 0;
  private firstTools: UserToolBean[] = UserMockData.getFirstTools();
  private secondTools: UserToolBean[] = UserMockData.getSecondTools();

  private refreshConfigurator: PullToRefreshConfigurator = MyApp.Refresh.configurator()
    .setHasLoadMore(UserMockData.getRecommendCommodities(2).length > 0)
    .setRefreshBackgroundColor($r('[module_base].color.bg_color'))
    .setRefreshContentBgColor($r('[module_base].color.bg_color'))
    .setLoadBackgroundColor($r('[module_base].color.bg_color'))
    .setLoadContentBgColor($r('[module_base].color.bg_color'));

  customShow() {
    if (this.userShow) {
      this.updateStatusBar();
    }
  }

  onPageShow(): void {
    if (this.userShow) {
      this.updateStatusBar();
    }
  }

  private updateStatusBar(): void {
    StatusBarUtils.setActivePage('user');
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK,
      '#00000000', 'user');
  }

  private openTool(item: UserToolBean): void {
    if (item.action === 'address') {
      AppRouter.toAddAddressPage();
    } else {
      ToastUtil.show(`${item.title}为本地演示功能`);
    }
  }

  private doRefresh(): Promise<string> {
    this.recommendGeneration += 1;
    return new Promise<string>((resolve) => {
      setTimeout(() => {
        this.recommendPage = 1;
        this.recommendList = [...UserMockData.getRecommendCommodities()];
        this.refreshConfigurator.setHasLoadMore(UserMockData.getRecommendCommodities(2).length > 0);
        resolve('');
      }, 800);
    });
  }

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

  build() {
    Stack({ alignContent: Alignment.Top }) {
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
      .height('100%')
      .backgroundColor($r('[module_base].color.bg_color'))

      if (this.compactHeader) {
        Column() {
          Row() {
            Image($r('app.media.ic_user_avatar'))
              .width(34)
              .height(34)
              .borderRadius(17)
            Text('叮咚_jexQFqr8C5KwJ')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('[module_base].color.txt_color'))
              .margin({ left: 8 })
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            this.HeaderActions()
          }
          .width('100%')
          .height(56)
          .padding({ left: 12, right: 8 })
        }
        .width('100%')
        .padding({ top: MyApp.Size.statusBar })
        .backgroundColor('#F4FAF7')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('[module_base].color.bg_color'))
  }

  @Builder
  ContentList() {
    List({ scroller: this.scroller }) {
      ListItem() {
        Column() {
          this.FullUserHeader()
          this.GreenMemberCard()
        }
        .width('100%')
        .linearGradient({ angle: 180, colors: [['#F2FBF6', 0], ['#E9F6EF', 1]] })
      }

      ListItem() {
        Column() {
          this.AssetCard()
          this.OrderCard()
          this.CouponCard()
          this.ToolCard(this.firstTools, true)
          this.ToolCard(this.secondTools, false)
        }
        .width('100%')
      }

      ListItem() {
        UserRecommendView({ commodities: this.recommendList })
          .margin({ top: 10, bottom: 16 })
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
    .onDidScroll(() => {
      this.compactHeader = this.scroller.currentOffset().yOffset > 72;
    })
    .onReachStart(() => {
      // 到达顶部，开启下拉刷新
      this.refreshConfigurator.setHasRefresh(true);
    })
    .onReachEnd(() => {
      // 到达底部，若还有下一页则允许上拉加载
      this.refreshConfigurator.setHasLoadMore(UserMockData.getRecommendCommodities(this.recommendPage + 1).length > 0);
    })
  }

  @Builder
  FullUserHeader() {
    Row() {
      Image($r('app.media.ic_user_avatar'))
        .width(58)
        .height(58)
        .borderRadius(29)

      Column() {
        Text('叮咚_jexQFqr8C5KwJ')
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('[module_base].color.txt_color'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row() {
          SymbolGlyph($r('sys.symbol.checkmark_shield_fill'))
            .fontSize(13)
            .fontColor(['#9C9C9C'])
          Text('176****5728')
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_666'))
            .margin({ left: 4, right: 8 })
          Row() {
            SymbolGlyph($r('sys.symbol.rosette'))
              .fontSize(14)
              .fontColor(['#C8A85D'])
            Text('勋章 0')
              .fontSize(11)
              .fontColor('#8E805F')
              .margin({ left: 3 })
          }
          .alignItems(VerticalAlign.Center)
          .border({ width: 1, color: '#E3B94F' })
          .backgroundColor('#FFFBEC')
          .borderRadius(14)
          .padding({ left: 6, right: 8, top: 3, bottom: 3 })
          SymbolGlyph($r('sys.symbol.chevron_right'))
            .fontSize(10)
            .fontColor(['#A6A6A6'])
            .margin({ left: 4 })
        }
        .margin({ top: 8 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12, right: 4 })

      this.HeaderActions()
    }
    .width('100%')
    .padding({ left: 14, right: 8, top: MyApp.Size.statusBar + 8, bottom: 8 })
  }

  @Builder
  HeaderActions() {
    Row() {
      SymbolGlyph($r('sys.symbol.headphones'))
        .fontSize(23)
        .fontColor([$r('[module_base].color.txt_color')])
        .width(34)
        .height(42)
        .onClick(() => ToastUtil.show('客服为本地演示功能'))
      SymbolGlyph($r('sys.symbol.gearshape'))
        .fontSize(23)
        .fontColor([$r('[module_base].color.txt_color')])
        .width(34)
        .height(42)
        .onClick(() => AppRouter.toSettingsPage())
      Stack({ alignContent: Alignment.TopEnd }) {
        SymbolGlyph($r('sys.symbol.bell'))
          .fontSize(23)
          .fontColor([$r('[module_base].color.txt_color')])
          .margin({ top: 10, right: 4 })
        Text('99+')
          .fontSize(9)
          .fontColor(Color.White)
          .backgroundColor('#FF4048')
          .borderRadius(8)
          .height(16)
          .padding({ left: 4, right: 4 })
      }
      .width(39)
      .height(42)
      .onClick(() => AppRouter.toMessageCenterPage())
    }
  }

  @Builder
  GreenMemberCard() {
    Column() {
      Row() {
        SymbolGlyph($r('sys.symbol.crown'))
          .fontSize(21)
          .fontColor(['#F5E6A7'])
        Text('已过期2983天，累计已省12.76元')
          .fontSize(13)
          .fontColor('#F5F3D7')
          .layoutWeight(1)
          .margin({ left: 8 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text('88元开年卡 ›')
          .fontSize(12)
          .fontColor('#536334')
          .backgroundColor('#F2DF9D')
          .borderRadius(14)
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
      }
      .width('100%')
      .padding({ left: 12, right: 10, top: 8, bottom: 8 })

      Row() {
        this.MemberBenefit('免费领菜', '49款可选', 0, 1.6)
        this.MemberBenefit('绿卡专享券', '限品类', 1)
        this.MemberBenefit('免配送费', '省心送到家', 2)
      }
      .width('100%')
      .padding({ left: 6, right: 6, bottom: 10 })
    }
    .width('auto')
    .margin({ left: 10, right: 10, top: 2 })
    .borderRadius(14)
    .linearGradient({ angle: 90, colors: [['#00834C', 0], ['#00643D', 1]] })
    .onClick(() => AppRouter.toGreenCardPage())
  }

  @Builder
  MemberBenefit(title: string, subtitle: string, type: number, weight: number = 1) {
    Column() {
      Row() {
        Text(title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.txt_color'))
          .maxLines(1)
        if (type === 0) {
          Text(subtitle)
            .fontSize(8)
            .fontColor('#B58C52')
            .margin({ left: 3 })
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      if (type === 2) {
        // 免配送费的绿色副标题单独一行展示，不与标题挤在同一行
        Text(subtitle)
          .fontSize(8)
          .fontColor('#6BA778')
          .margin({ top: 2 })
          .width('100%')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }

      if (type === 0) {
        // 一个白框内并排两个商品：图片尺寸统一，各自带价格行
        Row() {
          Column() {
            Image($r('[module_base].media.img_product1'))
              .width(42)
              .height(42)
              .borderRadius(6)
              .objectFit(ImageFit.Cover)
            Text() {
              Span('¥0').fontSize(11).fontWeight(FontWeight.Bold).fontColor('#36875B')
              Span(' ¥4.99').fontSize(8).fontColor('#B7B7B7')
                .decoration({ type: TextDecorationType.LineThrough, color: '#B7B7B7' })
            }
            .margin({ top: 4 })
            .maxLines(1)
          }
          .layoutWeight(1)

          Column() {
            Image($r('[module_base].media.img_product4'))
              .width(42)
              .height(42)
              .borderRadius(6)
              .objectFit(ImageFit.Cover)
            Text() {
              Span('¥0').fontSize(11).fontWeight(FontWeight.Bold).fontColor('#36875B')
              Span(' ¥3.99').fontSize(8).fontColor('#B7B7B7')
                .decoration({ type: TextDecorationType.LineThrough, color: '#B7B7B7' })
            }
            .margin({ top: 4 })
            .maxLines(1)
          }
          .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .margin({ top: 4 })
      } else if (type === 1) {
        Text() {
          Span('¥').fontSize(13).fontColor('#B4945C')
          Span('8').fontSize(30).fontWeight(FontWeight.Bold).fontColor('#9A7436')
        }
        .backgroundColor('#FFF6DC')
        .borderRadius(8)
        .padding({ left: 14, right: 14, top: 1, bottom: 5 })
        .margin({ top: 5 })
        Text(subtitle)
          .fontSize(10)
          .fontColor('#B4945C')
          .margin({ top: 5 })
      } else {
        SymbolGlyph($r('sys.symbol.truck_box_fill'))
          .fontSize(40)
          .fontColor(['#2A9D5C'])
          .margin({ top: 5 })
        Text('配送费 0元')
          .fontSize(9)
          .fontColor('#36875B')
          .maxLines(1)
      }
    }
    .layoutWeight(weight)
    .height(106)
    .margin({ left: 2, right: 2 })
    .padding({ left: 6, right: 4, top: 8, bottom: 6 })
    .alignItems(type === 0 ? HorizontalAlign.Start : HorizontalAlign.Center)
    .backgroundColor(Color.White)
    .borderRadius(10)
  }

  @Builder
  AssetCard() {
    Row() {
      this.AssetItem('4', '优惠券', true)
      this.AssetItem('¥0.36', '余额 · 充值', false)
      this.AssetItem('0', '福利 · 积分', false)
      Column() {
        Row() {
          Text('+300')
            .fontSize(12)
            .fontColor('#A76C16')
        }
        .width(40)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#FFE584')
        .borderRadius(20)
        Text('做下单任务')
          .fontSize(12)
          .fontColor(Color.White)
          .backgroundColor('#F69A31')
          .borderRadius(12)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .margin({ top: 5 })
      }
      .layoutWeight(1)
    }
    .width('auto')
    .height(94)
    .margin({ left: 10, right: 10, top: 10 })
    .padding({ top: 8, bottom: 8 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    .onClick(() => ToastUtil.show('资产明细为本地演示功能'))
  }

  @Builder
  AssetItem(value: string, label: string, dot: boolean) {
    Column() {
      Row() {
        if (value.startsWith('¥')) {
          // 金额拆分：¥ 小号，数字加粗大号
          Text() {
            Span('¥').fontSize(13).fontWeight(FontWeight.Bold).fontColor($r('[module_base].color.txt_color'))
            Span(value.substring(1)).fontSize(19).fontWeight(FontWeight.Bold)
              .fontColor($r('[module_base].color.txt_color'))
          }
        } else {
          Text(value)
            .fontSize(19)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('[module_base].color.txt_color'))
        }
        if (dot) {
          // 红点排在数字右侧，不重叠
          Row()
            .width(6)
            .height(6)
            .borderRadius(3)
            .backgroundColor('#F44336')
            .margin({ left: 4 })
        }
      }
      .alignItems(VerticalAlign.Top)
      Text(label)
        .fontSize(12)
        .fontColor($r('[module_base].color.txt_color_666'))
        .margin({ top: 10 })
    }
    .layoutWeight(1)
  }

  @Builder
  OrderCard() {
    Row() {
      this.OrderEntry('待支付', $r('sys.symbol.creditcard'), 1)
      this.OrderEntry('待收货', $r('sys.symbol.truck_box_fill'), 2)
      this.OrderEntry('待评价', $r('sys.symbol.message'), 3)
      this.OrderEntry('售后/退款', $r('sys.symbol.arrow_counterclockwise'), 0)
      this.OrderEntry('我的订单', $r('sys.symbol.doc_plaintext'), 0)
    }
    .width('auto')
    .height(94)
    .margin({ left: 10, right: 10, top: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder
  OrderEntry(title: string, icon: Resource, index: number) {
    Column() {
      SymbolGlyph(icon)
        .fontSize(25)
        .fontColor([$r('[module_base].color.txt_color')])
      Text(title)
        .fontSize(12)
        .fontColor($r('[module_base].color.txt_color'))
        .margin({ top: 9 })
    }
    .layoutWeight(1)
    .onClick(() => {
      if (title === '售后/退款') {
        ToastUtil.show('售后/退款为本地演示功能');
      } else {
        AppRouter.toOrderListPage(index);
      }
    })
  }

  @Builder
  CouponCard() {
    Stack({ alignContent: Alignment.TopStart }) {
      Row() {
        // 左侧：全部券（含 ¥10）一起横向滑动，右边界到固定区为止
        Scroll(this.couponScroller) {
          Row() {
            this.Coupon('¥5', '全场券')
            this.Coupon('¥5', '全场券')
            this.Coupon('¥8', '全场券')
            this.Coupon('¥10', '品类券')
            this.Coupon('¥5', '全场券')
            this.Coupon('¥8', '全场券')
          }
          .padding({ left: 8, top: 26, bottom: 8 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .height('100%')
        .layoutWeight(1)

        // 右侧：固定区只有「最高省¥40 / 一单回本」，自带不透明底色，左侧渐变过渡
        Column() {
          Text('最高省¥40').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#D64E45')
          Text('一单回本 ›')
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor('#EF6355')
            .borderRadius(14)
            .padding({ left: 12, right: 12, top: 5, bottom: 5 })
            .margin({ top: 8 })
        }
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ left: 12, right: 10 })
        .linearGradient({ angle: 90, colors: [['#00FFF8F2', 0], ['#FFF8F2', 0.28]] })
      }
      .width('100%')
      .height('100%')

      Text('省钱攻略')
        .fontSize(10)
        .fontColor(Color.White)
        .backgroundColor('#EF6355')
        .borderRadius({ topLeft: 12, bottomRight: 10 })
        .padding({ left: 9, right: 9, top: 3, bottom: 3 })
    }
    .width('auto')
    .height(96)
    .margin({ left: 10, right: 10, top: 10 })
    .borderRadius(12)
    .clip(true)
    .linearGradient({ angle: 90, colors: [['#FFF1EF', 0], ['#FFF8F2', 1]] })
    .onClick(() => AppRouter.toGreenCardPage())
  }

  @Builder
  Coupon(value: string, label: string) {
    Column() {
      Text(value).fontSize(24).fontWeight(FontWeight.Bold).fontColor('#E5534B')
      Text(label).fontSize(11).fontColor('#B8877D').margin({ top: 5 })
    }
    .width(72)
    .height(62)
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#FFF9F7')
    .borderRadius(7)
    .margin({ right: 6 })
  }

  @Builder
  ToolCard(tools: UserToolBean[], colorful: boolean) {
    Column() {
      ToolRowView({
        tools: tools,
        colorful: colorful,
        onItemClick: (item: UserToolBean) => this.openTool(item)
      })
    }
    .width('auto')
    .margin({ left: 10, right: 10, top: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }
}

/** 单行工具条：横向滑动 + 常驻进度条，两行工具复用。 */
@Component
struct ToolRowView {
  @Prop tools: UserToolBean[] = [];
  @Prop colorful: boolean = false;
  onItemClick: (item: UserToolBean) => void = (item: UserToolBean) => {};
  @State thumbWidth: number = 0;
  @State thumbX: number = 0;
  @State trackWidth: number = 0;
  private scroller: Scroller = new Scroller();
  private contentWidth: number = 0;
  private viewWidth: number = 0;

  private updateProgress(): void {
    if (this.viewWidth <= 0 || this.contentWidth <= 0) {
      return;
    }
    // 进度条轨道宽：可视宽度的 8%（按真机反馈在 11% 基础上再缩短）
    let track = this.viewWidth * 0.08;
    let maxScroll = this.contentWidth - this.viewWidth;
    let progress = maxScroll > 0 ? Math.min(1, Math.max(0, this.offsetX() / maxScroll)) : 0;
    // 滑块随轨道等比缩短（占轨道一半），避免轨道变短后绿色部分占比失调
    let thumb = Math.max(8, track * 0.5);
    this.trackWidth = track;
    this.thumbWidth = thumb;
    this.thumbX = (track - thumb) * progress;
  }

  private offsetX(): number {
    return this.scroller.currentOffset().xOffset;
  }

  build() {
    Column() {
      Scroll(this.scroller) {
        Row() {
          ForEach(this.tools, (item: UserToolBean) => {
            Column() {
              if (this.colorful) {
                Image(item.icon)
                  .width(26)
                  .height(26)
              } else {
                SymbolGlyph(item.icon)
                  .fontSize(26)
                  .fontColor([$r('[module_base].color.txt_color')])
              }
              Text(item.title)
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color'))
                .margin({ top: 10 })
                .maxLines(1)
            }
            .width(70)
            .onClick(() => this.onItemClick(item))
          }, (item: UserToolBean) => item.title)
        }
        .padding({ left: 4, right: 4, top: 14, bottom: 10 })
        .onAreaChange((oldValue: Area, newValue: Area) => {
          this.contentWidth = newValue.width as number;
          this.updateProgress();
        })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .onAreaChange((oldValue: Area, newValue: Area) => {
        this.viewWidth = newValue.width as number;
        this.updateProgress();
      })
      .onDidScroll(() => {
        this.updateProgress();
      })

      if (this.trackWidth > 0) {
        Row() {
          Stack({ alignContent: Alignment.Start }) {
            Row()
              .width(this.trackWidth)
              .height(4)
              .borderRadius(2)
              .backgroundColor('#E0EDE4')
            Row()
              .width(this.thumbWidth)
              .height(4)
              .borderRadius(2)
              .backgroundColor('#2BB856')
              .margin({ left: this.thumbX })
          }
          .width(this.trackWidth)
          .height(4)
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 2, bottom: 9 })
      }
    }
  }
}