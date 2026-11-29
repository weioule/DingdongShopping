import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { PullToRefresh, RefreshState } from 'module_base/src/main/ets/refresh/MyPullToRefresh';
import { PullToRefreshConfigurator } from 'module_base/src/main/ets/refresh/MyPullToRefreshConfigurator';
import { GreenBenefitBean, UserMockData, UserToolBean } from '../bean/UserMockData';
import { UserRecommendView } from '../view/UserRecommendView';

@Entry
@Component
export struct UserPage {
  @Prop @Watch('customShow') userShow: boolean
  @State compactHeader: boolean = false;
  /** 列表滚动偏移量（控制置顶按钮显隐，与首页/搜索页逻辑一致） */
  @State scrollOffset: number = 0;
  @State recommendList: Commodity[] = UserMockData.getRecommendCommodities();
  @State isLoadingMore: boolean = false;
  @State greenBenefits: GreenBenefitBean[] = UserMockData.getGreenBenefits();
  @State benefitIndex: number = 0;
  @State benefitOffsetX: number = 0;
  @State benefitUnit: number = (MyApp.Size.screenWidth - 48) / 4;
  @State expandNextBenefit: boolean = false;
  private scroller: Scroller = new Scroller();
  private couponScroller: Scroller = new Scroller();
  private recommendPage: number = 1;
  private recommendGeneration: number = 0;
  private firstTools: UserToolBean[] = UserMockData.getFirstTools();
  private secondTools: UserToolBean[] = UserMockData.getSecondTools();
  private benefitTimer: number | null = null;
  private benefitAnimating: boolean = false;

  aboutToAppear(): void {
    this.syncBenefitTimer();
  }

  private refreshConfigurator: PullToRefreshConfigurator = MyApp.Refresh.configurator()
    .setRefreshTopInset(MyApp.Size.statusBar)
    .setHasLoadMore(UserMockData.getRecommendCommodities(2).length > 0)
    .setRefreshBackgroundColor($r('[module_base].color.bg_color'))
    .setRefreshContentBgColor($r('[module_base].color.bg_color'))
    .setLoadBackgroundColor($r('[module_base].color.bg_color'))
    .setLoadContentBgColor($r('[module_base].color.bg_color'));

  customShow() {
    if (this.userShow) {
      this.updateStatusBar();
    }
    this.syncBenefitTimer();
  }

  onPageShow(): void {
    if (this.userShow) {
      this.updateStatusBar();
    }
    this.syncBenefitTimer();
  }

  onPageHide(): void {
    this.stopBenefitTimer();
  }

  aboutToDisappear(): void {
    this.stopBenefitTimer();
  }

  private updateStatusBar(): void {
    StatusBarUtils.setActivePage('user');
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK,
      '#00000000', 'user');
  }

  private benefitAt(slot: number): GreenBenefitBean {
    let count = this.greenBenefits.length;
    return this.greenBenefits[(this.benefitIndex + slot) % count];
  }

  private benefitSlotWidth(slot: number): number {
    let unit = this.benefitUnit;
    if (slot === 0) {
      return this.expandNextBenefit ? unit : unit * 2;
    }
    if (slot === 1) {
      return this.expandNextBenefit ? unit * 2 : unit;
    }
    return unit;
  }

  private benefitSlotWide(slot: number): boolean {
    return slot === 0 || (this.expandNextBenefit && slot === 1);
  }

  private benefitSlotContentWidth(slot: number): number {
    // 内容按目标宽度排版，动画过程中只裁剪不重排
    if (slot === 0) {
      return this.benefitUnit * 2;
    }
    if (slot === 1 && this.expandNextBenefit) {
      return this.benefitUnit * 2;
    }
    return this.benefitUnit;
  }

  private syncBenefitTimer(): void {
    let shouldRun = this.userShow && this.benefitUnit > 0;
    if (shouldRun && this.benefitTimer === null) {
      this.benefitTimer = setInterval(() => {
        this.moveNextBenefit();
      }, 5000);
    } else if (!shouldRun) {
      this.stopBenefitTimer();
    }
  }

  private stopBenefitTimer(): void {
    if (this.benefitTimer !== null) {
      clearInterval(this.benefitTimer);
      this.benefitTimer = null;
    }
  }

  private moveNextBenefit(): void {
    let unit = this.benefitUnit;
    if (this.benefitAnimating || unit <= 0 || this.greenBenefits.length < 2) {
      return;
    }
    this.benefitAnimating = true;
    animateTo({
      duration: 550,
      curve: Curve.EaseInOut,
      onFinish: () => {
        this.benefitIndex = (this.benefitIndex + 1) % this.greenBenefits.length;
        this.benefitOffsetX = 0;
        this.expandNextBenefit = false;
        this.benefitAnimating = false;
      }
    }, () => {
      this.expandNextBenefit = true;
      this.benefitOffsetX = -(unit + 8);
    });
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
      .backgroundColor('#F5F6F8')

      if (this.compactHeader) {
        Column() {
          Row() {
            Image($r('app.media.ic_user_avatar'))
              .width(34)
              .height(34)
              .borderRadius(17)
            Text('垚鑫先生')
              .fontSize(15)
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

      // 置顶按钮（与首页/搜索页同一图标、同一显隐阈值）
      // 根容器是 Stack 而非 RelativeContainer，alignRules 不生效，这里用透明包裹 Column 做底部右对齐
      Column() {
        Image($r("app.media.ic_to_top"))
          .width(36)
          .height(36)
          .visibility(this.scrollOffset > 1000 ? Visibility.Visible : Visibility.None)
          .onClick(() => {
            this.scroller.scrollToIndex(0)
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
    .backgroundColor('#F5F6F8')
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
      this.scrollOffset = this.scroller.currentOffset().yOffset;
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
        Text('垚鑫先生')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('[module_base].color.txt_color'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row() {
          SymbolGlyph($r('sys.symbol.checkmark_shield_fill'))
            .fontSize(13)
            .fontColor(['#9C9C9C'])
          Text('188****8888')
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
            SymbolGlyph($r('sys.symbol.chevron_right'))
              .fontSize(16)
              .fontColor(['#A6A6A6'])
              .margin({ left: 4 })
          }
          .alignItems(VerticalAlign.Center)
          .border({ width: 1, color: '#E3B94F' })
          .backgroundColor('#FFFBEC')
          .borderRadius(14)
          .padding({ left: 6, right: 6, top: 3, bottom: 3 })
        }
        .alignItems(VerticalAlign.Center)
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
      Column() {
        SymbolGlyph($r('sys.symbol.headphones'))
          .fontSize(23)
          .fontColor([$r('[module_base].color.txt_color')])
      }
      .width(30)
      .height(42)
      .justifyContent(FlexAlign.Center) // 垂直居中
      .alignItems(HorizontalAlign.Center) // ⭐️ 水平居中
      .onClick(() => ToastUtil.show('客服为本地演示功能'))

      Column() {
        SymbolGlyph($r('sys.symbol.gearshape'))
          .fontSize(23)
          .fontColor([$r('[module_base].color.txt_color')])
      }
      .width(30)
      .height(42)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center) // ⭐️ 水平居中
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
      .width(32)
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
        Text('已过期301天，累计已省12.76元')
          .fontSize(13)
          .fontColor('#F5F3D7')
          .layoutWeight(1)
          .margin({ left: 8 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row({ space: 2 }) {
          Text('88元开年卡')
            .fontSize(12)
            .fontColor('#536334')
          Image($r('app.media.ic_arrow_right_gold'))
            .width(12)
            .height(12)
        }
        .backgroundColor('#F2DF9D')
        .borderRadius(14)
        .padding({ left: 10, right: 10, top: 5, bottom: 5 })
      }
      .width('100%')
      .padding({ left: 12, right: 10, top: 8, bottom: 8 })

      Column() {
        Stack({ alignContent: Alignment.Start }) {
          Row({ space: 8 }) {
            this.MemberBenefit(0)
            this.MemberBenefit(1)
            this.MemberBenefit(2)
            this.MemberBenefit(3)
          }
          .offset({ x: this.benefitOffsetX })
        }
        .width('100%')
        .height(106)
        .clip(true)
        .onAreaChange((oldValue: Area, newValue: Area) => {
          this.benefitUnit = Math.max(0, ((newValue.width as number) - 16) / 4);
          this.syncBenefitTimer();
        })
      }
      .width('100%')
      .padding({ left: 6, right: 6, bottom: 6 })
    }
    .width('auto')
    .margin({ left: 10, right: 10, top: 2 })
    .borderRadius(14)
    .linearGradient({ angle: 90, colors: [['#00834C', 0], ['#00643D', 1]] })
    .onClick(() => AppRouter.toGreenCardPage())
  }

  @Builder
  MemberBenefit(slot: number) {
    Column() {
      Column() {
      Row() {
        Text(this.benefitAt(slot).title)
          .fontSize(this.benefitSlotWide(slot) ? 14 : 13)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.txt_color'))
          .maxLines(1)
        if (this.benefitSlotWide(slot) && this.benefitAt(slot).type !== 1 && this.benefitAt(slot).type !== 2) {
          Text(this.benefitAt(slot).subtitle)
            .fontSize(8)
            .fontColor(this.benefitAt(slot).type === 5 ? '#C99442' : '#A58B55')
            .margin({ left: 4 })
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        if (this.benefitSlotWide(slot) && this.benefitAt(slot).type === 1) {
          Text('10 张券可领')
            .fontSize(9)
            .fontColor('#8B6A2E')
            .backgroundColor('#F8E8BC')
            .borderRadius(5)
            .padding({ left: 5, right: 5, top: 1, bottom: 1 })
            .margin({ left: 5 })
        }
      }
      .width('100%')
      .height(20)
      .justifyContent(FlexAlign.Start)
      .alignItems(VerticalAlign.Center)

      if (this.benefitAt(slot).type === 0 || this.benefitAt(slot).type === 3) {
        Row({ space: 4 }) {
          Column() {
            Image(this.benefitAt(slot).type === 0 ? $r('app.media.img_member_green_tea') :
              $r('app.media.img_member_pomelo'))
              .width('100%')
              .height(56)
              .borderRadius(6)
              .objectFit(ImageFit.Contain)
            if (this.benefitAt(slot).type === 0) {
              Text() {
                Span('¥0').fontSize(11).fontWeight(FontWeight.Bold).fontColor('#36875B')
                Span(' ¥5.00').fontSize(8).fontColor('#B7B7B7')
                  .decoration({ type: TextDecorationType.LineThrough, color: '#B7B7B7' })
              }
              .margin({ top: 1 })
              .maxLines(1)
            } else {
              Text('9.6折')
                .fontSize(10)
                .fontColor('#D96A42')
                .backgroundColor('#FFF1E8')
                .borderRadius(3)
                .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                .margin({ top: 2 })
            }
          }
          .layoutWeight(1)

          if (this.benefitSlotWide(slot)) {
            Column() {
              Image(this.benefitAt(slot).type === 0 ? $r('app.media.img_member_barley_tea') :
                $r('[module_base].media.img_goods_lettuce'))
                .width('100%')
                .height(56)
                .borderRadius(6)
                .objectFit(ImageFit.Contain)
              if (this.benefitAt(slot).type === 0) {
                Text() {
                  Span('¥0').fontSize(11).fontWeight(FontWeight.Bold).fontColor('#36875B')
                  Span(' ¥4.00').fontSize(8).fontColor('#B7B7B7')
                    .decoration({ type: TextDecorationType.LineThrough, color: '#B7B7B7' })
                }
                .margin({ top: 1 })
                .maxLines(1)
              } else {
                Text('9.6折')
                  .fontSize(10)
                  .fontColor('#D96A42')
                  .backgroundColor('#FFF1E8')
                  .borderRadius(3)
                  .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                  .margin({ top: 2 })
              }
            }
            .layoutWeight(1)
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .margin({ top: 2 })
      } else if (this.benefitAt(slot).type === 1) {
        if (this.benefitSlotWide(slot)) {
          Row({ space: 6 }) {
            this.CouponTicket('¥', '15')
            this.CouponTicket('', '8.4折')
          }
          .width('100%')
          .layoutWeight(1)
          .margin({ top: 4 })
        } else {
          Row() {
            this.CouponTicket('¥', '15')
          }
          .width('100%')
          .layoutWeight(1)
          .margin({ top: 4 })
        }
      } else if (this.benefitAt(slot).type === 2) {
        if (this.benefitSlotWide(slot)) {
          Row({ space: 4 }) {
            Column() {
              Text(this.benefitAt(slot).subtitle)
                .fontSize(10)
                .fontColor('#6BA778')
                .maxLines(1)
              Text('配送费 0元')
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor('#36875B')
                .margin({ top: 6 })
                .maxLines(1)
            }
            .layoutWeight(1)
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            Image($r('app.media.img_member_delivery'))
              .width('100%')
              .layoutWeight(1)
              .height('100%')
              .objectFit(ImageFit.Contain)
          }
          .width('100%')
          .layoutWeight(1)
          .margin({ top: 2 })
        } else {
          Column() {
            Text(this.benefitAt(slot).subtitle)
              .fontSize(8)
              .fontColor('#6BA778')
              .width('100%')
              .textAlign(TextAlign.Center)
              .maxLines(1)
            Image($r('app.media.img_member_delivery'))
              .width('100%')
              .layoutWeight(1)
              .objectFit(ImageFit.Contain)
            Text('配送费 0元')
              .fontSize(9)
              .fontColor('#36875B')
              .maxLines(1)
          }
          .width('100%')
          .layoutWeight(1)
          .margin({ top: 2 })
        }
      } else if (this.benefitAt(slot).type === 4) {
        Row({ space: 4 }) {
          Stack({ alignContent: Alignment.BottomStart }) {
            Image($r('app.media.img_member_life_hotel'))
              .width('100%')
              .height('100%')
              .objectFit(ImageFit.Cover)
            Text('免费领')
              .fontSize(8)
              .fontColor(Color.White)
              .backgroundColor('#EF604B')
              .padding({ left: 5, right: 5, top: 2, bottom: 2 })
              .margin({ left: 4, bottom: 4 })
          }
          .layoutWeight(1)
          .height('100%')
          .borderRadius(5)
          .clip(true)

          if (this.benefitSlotWide(slot)) {
            Stack({ alignContent: Alignment.BottomStart }) {
              Image($r('app.media.img_member_life_home'))
                .width('100%')
                .height('100%')
                .objectFit(ImageFit.Cover)
              Text('免费领')
                .fontSize(8)
                .fontColor(Color.White)
                .backgroundColor('#EF604B')
                .padding({ left: 5, right: 5, top: 2, bottom: 2 })
                .margin({ left: 4, bottom: 4 })
            }
            .layoutWeight(1)
            .height('100%')
            .borderRadius(5)
            .clip(true)
          }
        }
        .width('100%')
        .layoutWeight(1)
        .margin({ top: 3 })
      } else {
        Row({ space: 10 }) {
          Column() {
            Row()
              .width('100%')
              .height(10)
              .backgroundColor('#FF8B68')
              .borderRadius({ topLeft: 5, topRight: 5 })
            Text() {
              Span('¥').fontSize(13).fontColor('#FFF1C8')
              Span('25').fontSize(27).fontWeight(FontWeight.Bold).fontColor('#FFF1C8')
            }
            .margin({ top: 3 })
          }
          .width(this.benefitSlotWide(slot) ? 54 : 58)
          .height(this.benefitSlotWide(slot) ? 58 : 55)
          .backgroundColor('#F2644B')
          .borderRadius(5)
          .border({ width: 1, color: '#FFAA85' })
          .shadow({ color: '#24D76B42', radius: 6, offsetY: 2 })

          if (this.benefitSlotWide(slot)) {
            Column() {
              Text('最高得价值¥25好礼')
                .fontSize(10)
                .fontColor('#8B7350')
                .maxLines(1)
              Text('25元优惠券')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#39734B')
                .margin({ top: 5 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
        }
        .width('100%')
        .justifyContent(this.benefitSlotWide(slot) ? FlexAlign.Start : FlexAlign.Center)
        .margin({ top: 5 })
      }
      }
      .width(this.benefitSlotContentWidth(slot))
      .height('100%')
      .padding({ left: 6, right: 6, top: 7, bottom: 5 })
      .alignItems(HorizontalAlign.Start)
    }
    .width(this.benefitSlotWidth(slot))
    .height(106)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(this.benefitAt(slot).type === 2 ? '#F7FCF7' :
      this.benefitAt(slot).type === 5 ? '#FFFDF8' :
        this.benefitAt(slot).type === 1 ? '#FFF9E9' : Color.White)
    .borderRadius(10)
    .clip(true)
  }

  @Builder
  CouponTicket(prefix: string, amount: string) {
    Column() {
      Row() {
        if (prefix.length > 0) {
          Text(prefix)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor('#7A571C')
            .margin({ right: 1, bottom: 5 })
        }
        Text(amount)
          .fontSize(prefix.length > 0 ? 25 : 20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#7A571C')
      }
      .layoutWeight(1)
      .alignItems(VerticalAlign.Bottom)
      Text('· · · · · ·')
        .fontSize(9)
        .fontColor('#DDBE7E')
        .maxLines(1)
      Text('限品类')
        .fontSize(10)
        .fontColor('#8A6A33')
        .margin({ top: 2, bottom: 4 })
    }
    .layoutWeight(1)
    .height('100%')
    .backgroundColor('#FBEDC2')
    .borderRadius(8)
  }

  @Builder
  AssetCard() {
    Row({ space: 8 }) {
      // 左侧卡片：优惠券 + 余额
      Row() {
        this.AssetItem('2', '优惠券', true)
        this.AssetItem('¥0.36', '余额·充值', false)
      }
      .layoutWeight(1)
      .height('100%')
      .backgroundColor(Color.White)
      .borderRadius(12)

      // 右侧卡片：积分 + 任务奖励
      Row() {
        this.AssetItem('0', '福利·积分', false)
        Column() {
          Text('+300')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .width(40)
            .height(40)
            .textAlign(TextAlign.Center)
            .linearGradient({ angle: 135, colors: [['#FFDD6A', 0], ['#F2A31D', 1]] })
            .borderRadius(20)
          Text('做下单任务')
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .textAlign(TextAlign.Center)
            .linearGradient({ angle: 90, colors: [['#FFA53B', 0], ['#F75E14', 1]] })
            .borderRadius(15)
            .padding({ left: 11, right: 11, top: 5, bottom: 5 })
            .margin({ top: 6 })
        }
        .layoutWeight(1)
        .height('100%')
        .justifyContent(FlexAlign.Center)
      }
      .layoutWeight(1)
      .height('100%')
      .backgroundColor(Color.White)
      .borderRadius(12)
    }
    .width('auto')
    .height(78)
    .margin({ left: 10, right: 10, top: 10 })
    .onClick(() => ToastUtil.show('资产明细为本地演示功能'))
  }

  @Builder
  AssetItem(value: string, label: string, dot: boolean) {
    Column() {
      Row() {
        if (value.startsWith('¥')) {
          // 金额拆分：¥ 小号，数字加粗大号
          Text() {
            Span('¥').fontSize(15).fontWeight(FontWeight.Bold).fontColor($r('[module_base].color.txt_color'))
            Span(value.substring(1)).fontSize(24).fontWeight(FontWeight.Bold)
              .fontColor($r('[module_base].color.txt_color'))
          }
        } else {
          Text(value)
            .fontSize(24)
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
        .fontSize(14)
        .fontColor($r('[module_base].color.txt_color'))
        .margin({ top: 9 })
    }
    .layoutWeight(1)
  }

  @Builder
  OrderCard() {
    Row() {
      this.OrderEntry('待支付', $r('app.media.ic_order_pay'), 1)
      this.OrderEntry('待收货', $r('app.media.ic_order_receive'), 2)
      this.OrderEntry('待评价', $r('app.media.ic_order_comment'), 3)
      this.OrderEntry('售后/退款', $r('app.media.ic_order_refund'), 0)
      Stack() {
        Column()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 90,
            colors: [['#00000000', 0], ['#08000000', 0.5], ['#00000000', 1]]
          })
        // 上下覆盖白色渐变，让分割线两端也自然淡出
        Column()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 180,
            colors: [
              ['#FFFFFFFF', 0],
              ['#00FFFFFF', 0.3],
              ['#00FFFFFF', 0.7],
              ['#FFFFFFFF', 1]
            ]
          })
      }
      .width(5)
      .height(65)
      .margin({ top: 12, bottom: 12 })
      .hitTestBehavior(HitTestMode.None)
      this.OrderEntry('我的订单', $r('app.media.ic_order_list'), 0)
    }
    .width('auto')
    .height(80)
    .margin({ left: 10, right: 10, top: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder
  OrderEntry(title: string, icon: Resource, index: number) {
    Column() {
      Image(icon)
        .width(26)
        .height(26)
        .objectFit(ImageFit.Contain)
      Text(title)
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color'))
        .margin({ top: 8 })
    }
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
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
      Scroll(this.couponScroller) {
        Row() {
          this.Coupon('¥5', '全场券')
          this.Coupon('¥8', '全场券')
          this.Coupon('¥10', '全场券')
          this.Coupon('¥15', '全场券')
          this.Coupon('¥5', '限品券')
          this.Coupon('¥8', '满减券')
          this.Coupon('¥1', '全场券')
        }
        // 预留右侧覆盖区宽度，最后一张券滑到底时仍能完整显示
        .padding({ left: 8, right: 100, top: 26, bottom: 6 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .height('100%')

      // 右侧内容和阴影为同一覆盖层，不再产生两个背景之间的接缝
      Row() {
        Column() {
          Text('最高省¥50').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#E2493F')
          Row({ space: 2 }) {
            Text('一单回本')
              .fontSize(11)
              .fontColor(Color.White)
            Image($r('app.media.ic_arrow_right_white'))
              .width(11)
              .height(11)
          }
          .borderRadius(16)
          .linearGradient({ angle: 90, colors: [['#FF6E61', 0], ['#EF3F58', 1]] })
          .padding({ left: 11, right: 11, top: 5, bottom: 5 })
          .margin({ top: 7 })
        }
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ left: 24, right: 8 })
        .linearGradient({
          angle: 90,
          colors: [['#00FFC9D6', 0], ['#FFC9D6', 0.3], ['#FFDDE6', 1]]
        })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.End)
      .zIndex(2)
      .hitTestBehavior(HitTestMode.None)

      Row({ space: 3 }) {
        Text('省钱包')
          .fontSize(10)
          .fontColor(Color.White)
        Image($r('app.media.ic_arrow_right_white'))
          .width(9)
          .height(9)
      }
      .linearGradient({ angle: 90, colors: [['#F95D74', 0], ['#EE5A46', 1]] })
      .borderRadius({ topLeft: 12, bottomRight: 10 })
      .padding({ left: 9, right: 8, top: 3, bottom: 3 })
    }
    .width('auto')
    .height(84)
    .margin({ left: 10, right: 10, top: 10 })
    .borderRadius(12)
    .shadow({ color: '#30FFB4C7', radius: 18, offsetY: 4 })
    .clip(true)
    .linearGradient({ angle: 90, colors: [['#FFE0E7', 0], ['#FFEDF2', 1]] })
    .onClick(() => AppRouter.toGreenCardPage())
  }

  @Builder
  Coupon(value: string, label: string) {
    Column() {
      Text(value)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#E5534B')
        .margin({ top: 3})
      // 券面虚线分隔，点更密、上下更贴近
      Text('·········')
        .fontSize(10)
        .letterSpacing(0.1)
        .fontColor('#F2C9CF')
        .maxLines(1)
      Text(label)
        .fontSize(10)
        .fontColor('#B99AA0')
    }
    .width(64)
    .height(54)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .margin({ right: 4 })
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
  @State itemWidth: number = 64;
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
            .width(this.itemWidth)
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
        this.itemWidth = Math.max(52, this.viewWidth / 5.8);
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