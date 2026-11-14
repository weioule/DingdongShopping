import { router } from '@kit.ArkUI';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { UserMockData } from '../bean/UserMockData';
import { CartEntryView } from '../view/CartEntryView';

class GreenCardBenefit {
  title: string = '';
  icon: Resource = $r('sys.symbol.crown');
  badge: string = '';

  constructor(title: string, icon: Resource, badge: string = '') {
    this.title = title;
    this.icon = icon;
    this.badge = badge;
  }
}

class GreenCardPlan {
  title: string = '';
  price: string = '';
  originalPrice: string = '';
  promotion: string = '';

  constructor(title: string, price: string, originalPrice: string = '', promotion: string = '') {
    this.title = title;
    this.price = price;
    this.originalPrice = originalPrice;
    this.promotion = promotion;
  }
}

class GreenCardPayment {
  name: string = '';
  mark: string = '';
  color: string = '';

  constructor(name: string, mark: string, color: string) {
    this.name = name;
    this.mark = mark;
    this.color = color;
  }
}

class GreenCardTab {
  title: string = '';
  icon: Resource = $r('sys.symbol.house');

  constructor(title: string, icon: Resource) {
    this.title = title;
    this.icon = icon;
  }
}

function getFirstThreeCommodities(): Commodity[] {
  let source = UserMockData.getRecommendCommodities();
  let result: Commodity[] = [];
  for (let i = 0; i < source.length && i < 3; i++) {
    result.push(source[i]);
  }
  return result;
}

@Entry
@Component
export struct GreenCardPage {
  private static readonly DEEP_GREEN: string = '#073E35';
  private static readonly LIGHT_GOLD: string = '#F4E8B5';
  private static readonly TAB_GOLD: string = '#E3C44F';
  private static readonly PRICE_RED: string = '#D84E43';
  @State selectedPlan: number = 0;
  @State selectedPayment: number = 0;
  @State agreementChecked: boolean = false;
  @State selectedTab: number = 0;
  private scroller: Scroller = new Scroller();
  private commodities: Commodity[] = getFirstThreeCommodities();
  private benefits: GreenCardBenefit[] = [
    new GreenCardBenefit('绿卡会员日', $r('sys.symbol.crown')),
    new GreenCardBenefit('免费领菜', $r('sys.symbol.leaf'), '待领'),
    new GreenCardBenefit('绿卡专享券', $r('sys.symbol.doc_plaintext'), '可膨胀'),
    new GreenCardBenefit('绿卡专享价', $r('sys.symbol.star')),
    new GreenCardBenefit('生活特权', $r('sys.symbol.house')),
    new GreenCardBenefit('免配送费', $r('sys.symbol.truck_box_fill'))
  ];
  private plans: GreenCardPlan[] = [
    new GreenCardPlan('连续包年', '88', '¥168', '双11专享送85元'),
    new GreenCardPlan('连续包月', '9.9'),
    new GreenCardPlan('连续包季', '30'),
    new GreenCardPlan('年卡会员', '168', '', '双11专享送85元')
  ];
  private payments: GreenCardPayment[] = [
    new GreenCardPayment('支付宝', '支', '#1677FF'),
    new GreenCardPayment('抖音', '♪', '#111111'),
    new GreenCardPayment('微信', '微', '#09BB5C')
  ];
  private tabs: GreenCardTab[] = [
    new GreenCardTab('绿卡首页', $r('sys.symbol.house')),
    new GreenCardTab('会员日', $r('sys.symbol.gift')),
    new GreenCardTab('专享价', $r('sys.symbol.crown')),
    new GreenCardTab('省钱账单', $r('sys.symbol.doc_plaintext')),
    new GreenCardTab('我的绿卡', $r('sys.symbol.person_2'))
  ];

  aboutToAppear(): void {
    this.updateStatusBar();
  }

  onPageShow(): void {
    this.updateStatusBar();
  }

  private updateStatusBar(): void {
    StatusBarUtils.setActivePage('green_card');
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.WHITE,
      '#00000000', 'green_card');
  }

  private pay(): void {
    if (!this.agreementChecked) {
      ToastUtil.show('请先阅读并勾选相关协议');
      return;
    }
    ToastUtil.show('支付成功');
  }

  build() {
    Column() {
      this.PageHeader()

      Scroll(this.scroller) {
        Column() {
          this.MemberOverview()
          this.MemberDayContent()
        }
        .width('100%')
      }
      .width('100%')
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .backgroundColor($r('[module_base].color.bg_color'))

      this.FixedBottomArea()
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('[module_base].color.bg_color'))
  }

  @Builder
  PageHeader() {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        Text('绿卡会员')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor(GreenCardPage.LIGHT_GOLD)

        Row() {
          Image($r('app.media.ic_back'))
            .width(21)
            .height(21)
            .fillColor(GreenCardPage.LIGHT_GOLD)
            .margin({ left: 14 })
            .onClick(() => router.back())

          Blank()

          CartEntryView({ iconColor: '#F4E8B5' })

          Text('•••')
            .width(38)
            .height(44)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(GreenCardPage.LIGHT_GOLD)
            .textAlign(TextAlign.Center)
            .onClick(() => ToastUtil.show('更多功能为本地演示功能'))
        }
        .width('100%')
        .height(48)
        .padding({ right: 8 })
      }
      .width('100%')
      .height(48)
    }
    .width('100%')
    .padding({ top: MyApp.Size.statusBar })
    .backgroundColor(GreenCardPage.DEEP_GREEN)
  }

  @Builder
  MemberOverview() {
    Column() {
      Row() {
        Text() {
          Span('会员过期后近半年下了 ')
          Span('5')
            .fontSize(25)
            .fontWeight(FontWeight.Bold)
          Span(' 单，错过约 ')
          Span('52.5')
            .fontSize(25)
            .fontWeight(FontWeight.Bold)
          Span(' 元优惠')
        }
        .layoutWeight(1)
        .fontSize(12)
        .fontColor('#F5F4E9')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          SymbolGlyph($r('sys.symbol.doc_plaintext'))
            .fontSize(11)
            .fontColor(['#D5DFCE'])
            .margin({ right: 3 })
          Text('明细')
            .fontSize(10)
            .fontColor('#E8EBDF')
        }
        .height(24)
        .margin({ left: 6 })
        .padding({ left: 7, right: 7 })
        .border({ width: 1, color: '#668076', radius: 12 })
        .onClick(() => ToastUtil.show('优惠明细为本地演示功能'))
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 5, bottom: 12 })

      Stack({ alignContent: Alignment.End }) {
        SymbolGlyph($r('sys.symbol.crown'))
          .fontSize(142)
          .fontColor(['#86B68B'])
          .opacity(0.13)
          .margin({ right: 12 })

        Column() {
          Row() {
            Text('叮咚_jexQFqr8C5KwJ')
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor('#F5F4DC')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            SymbolGlyph($r('sys.symbol.crown'))
              .fontSize(18)
              .fontColor(['#E7DFC0'])
              .margin({ left: 6 })
          }

          Text('绿卡会员已到期 ›')
            .fontSize(13)
            .fontColor('#D4E6D5')
            .margin({ top: 4 })

          Row() {
            Column() {
              Text('双11专享送85元')
                .fontSize(10)
                .fontColor(Color.White)
                .backgroundColor('#F04F5C')
                .borderRadius(4)
                .padding({ left: 7, right: 7, top: 3, bottom: 3 })

              Text('立即开通')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#53613B')
                .textAlign(TextAlign.Center)
                .backgroundColor(GreenCardPage.LIGHT_GOLD)
                .borderRadius(18)
                .padding({ left: 18, right: 18, top: 7, bottom: 7 })
                .margin({ top: 7 })
                .onClick(() => {
                  this.selectedPlan = 0;
                  this.scroller.scrollEdge(Edge.Bottom);
                })
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Row() {
              Text('累计已省 ')
                .fontSize(12)
                .fontColor('#C5D9C5')
              Text('¥12.76')
                .fontSize(19)
                .fontWeight(FontWeight.Medium)
                .fontColor('#EEE8C9')
              Text(' ⓘ')
                .fontSize(11)
                .fontColor('#C5D9C5')
            }
            .alignItems(VerticalAlign.Bottom)
            .margin({ bottom: 7 })
          }
          .width('100%')
          .layoutWeight(1)
          .alignItems(VerticalAlign.Bottom)
          .margin({ top: 10 })
        }
        .width('100%')
        .height('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 16, right: 16, top: 15, bottom: 13 })
      }
      .width('auto')
      .height(148)
      .margin({ left: 14, right: 14, bottom: 12 })
      .borderRadius(16)
      .clip(true)
      .linearGradient({ angle: 110, colors: [['#23864F', 0], ['#087044', 1]] })

      Scroll() {
        Row() {
          ForEach(this.benefits, (item: GreenCardBenefit) => {
            this.BenefitEntry(item)
          }, (item: GreenCardBenefit) => item.title)
        }
        .padding({ left: 5, right: 5, bottom: 10 })
      }
      .width('100%')
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .backgroundColor(GreenCardPage.DEEP_GREEN)
  }

  @Builder
  BenefitEntry(item: GreenCardBenefit) {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Stack() {
          SymbolGlyph(item.icon)
            .fontSize(23)
            .fontColor(['#214B38'])
        }
        .width(42)
        .height(42)
        .borderRadius(21)
        .backgroundColor(GreenCardPage.LIGHT_GOLD)
        .margin({ top: 6, right: item.badge.length > 0 ? 4 : 8 })

        if (item.badge.length > 0) {
          Text(item.badge)
            .fontSize(9)
            .fontColor(Color.White)
            .backgroundColor('#E94C58')
            .borderRadius(9)
            .padding({ left: 5, right: 5, top: 2, bottom: 2 })
        }
      }
      .width(58)
      .height(51)

      Text(item.title)
        .fontSize(12)
        .fontColor('#F1EACB')
        .maxLines(1)
        .margin({ top: 4 })
    }
    .width(75)
    .onClick(() => ToastUtil.show(item.title))
  }

  @Builder
  MemberDayContent() {
    Column() {
      Row() {
        Text('绿卡会员日')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.txt_color'))

        Text('每周二、周五提供更多低价爆品')
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_666'))
          .layoutWeight(1)
          .maxLines(2)
          .margin({ left: 8, right: 7 })

        Column() {
          Text('¥279')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F4E8B5')
          Text('平均可省')
            .fontSize(9)
            .fontColor('#E3E9CE')
        }
        .width(62)
        .height(43)
        .justifyContent(FlexAlign.Center)
        .borderRadius(8)
        .backgroundColor('#1B6149')
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 15 })

      Column() {
        Row() {
          Text('周二')
            .width(34)
            .height(34)
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor('#D95660')
            .textAlign(TextAlign.Center)
            .backgroundColor('#FFF8F3')
            .border({ width: 3, color: '#F7C5C7', radius: 6 })

          Text('距结束')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor('#C95058')
            .margin({ left: 8, right: 7 })

          this.CountdownUnit('07')
          Text(':').fontSize(13).fontColor('#B94B50').margin({ left: 3, right: 3 })
          this.CountdownUnit('58')
          Text(':').fontSize(13).fontColor('#B94B50').margin({ left: 3, right: 3 })
          this.CountdownUnit('19')

          Text('47.2万+人正在围观')
            .fontSize(10)
            .fontColor('#B76368')
            .textAlign(TextAlign.End)
            .layoutWeight(1)
            .maxLines(1)
            .margin({ left: 8 })
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        Row() {
          ForEach(this.commodities, (item: Commodity, index: number) => {
            Stack({ alignContent: Alignment.TopEnd }) {
              Image(item.commodityPic)
                .width('100%')
                .height(112)
                .objectFit(ImageFit.Contain)
                .borderRadius(8)

              Text(index === 0 ? '冷冻' : '冷藏')
                .fontSize(10)
                .fontColor('#176CA2')
                .backgroundColor('#E9F5FF')
                .borderRadius(3)
                .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                .margin({ top: 6, right: 5 })
            }
            .layoutWeight(1)
            .height(116)
            .margin({ right: index < 2 ? 8 : 0 })
            .backgroundColor(Color.White)
            .borderRadius(9)
            .clip(true)
          }, (item: Commodity) => item.commodityId)
        }
        .width('100%')
        .margin({ top: 9 })
      }
      .width('auto')
      .margin({ left: 10, right: 10, top: 10 })
      .padding(10)
      .borderRadius(12)
      .linearGradient({ angle: 180, colors: [['#F8D7DB', 0], ['#FCE8E7', 1]] })

      Row() {
        Text('到期按88元/年自动续费，可随时关闭 ⓘ')
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_666'))
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text('展开 ⌃')
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_999'))
          .margin({ left: 8 })
          .onClick(() => ToastUtil.show('自动续费可随时关闭'))
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 10, bottom: 4 })

      this.PlanSelector()
      this.PaymentSelector()
    }
    .width('100%')
    .padding({ bottom: 14 })
    .backgroundColor($r('[module_base].color.white'))
    .borderRadius({ topLeft: 18, topRight: 18 })
  }

  @Builder
  CountdownUnit(value: string) {
    Text(value)
      .width(25)
      .height(22)
      .fontSize(12)
      .fontWeight(FontWeight.Bold)
      .fontColor('#FFF0D2')
      .textAlign(TextAlign.Center)
      .backgroundColor('#4C4842')
      .borderRadius(3)
  }

  @Builder
  PlanSelector() {
    Scroll() {
      Row() {
        ForEach(this.plans, (plan: GreenCardPlan, index: number) => {
          Column() {
            Text(plan.promotion.length > 0 ? plan.promotion : ' ')
              .width('100%')
              .height(18)
              .fontSize(9)
              .fontColor(plan.promotion.length > 0 ? '#E44943' : Color.Transparent)
              .textAlign(TextAlign.Center)
              .backgroundColor(plan.promotion.length > 0 ? '#FFF0EB' : Color.Transparent)
              .borderRadius({ topLeft: 7, topRight: 7 })

            Row() {
              Text(plan.title)
                .fontSize(13)
                .fontColor($r('[module_base].color.txt_color'))
                .maxLines(1)
              Text('¥')
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor(GreenCardPage.PRICE_RED)
                .margin({ left: 3 })
              Text(plan.price)
                .fontSize(21)
                .fontWeight(FontWeight.Bold)
                .fontColor(GreenCardPage.PRICE_RED)
            }
            .width('100%')
            .height(55)
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            .backgroundColor(this.selectedPlan === index ? '#FFF8D9' : '#F7F7F7')
            .border({
              width: this.selectedPlan === index ? 1.5 : 0,
              color: this.selectedPlan === index ? '#D8BC57' : Color.Transparent,
              radius: 8
            })
            .borderRadius(8)
          }
          .width(137)
          .height(75)
          .margin({ right: 8 })
          .onClick(() => {
            this.selectedPlan = index;
          })
        }, (plan: GreenCardPlan) => plan.title)
      }
      .padding({ left: 10, right: 2, top: 4, bottom: 4 })
    }
    .width('100%')
    .height(85)
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
  }

  @Builder
  PaymentSelector() {
    Row() {
      Text('支付方式：')
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color'))
        .margin({ right: 4 })

      ForEach(this.payments, (payment: GreenCardPayment, index: number) => {
        Row() {
          Stack() {
            Text(payment.mark)
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
          }
          .width(22)
          .height(22)
          .borderRadius(11)
          .backgroundColor(payment.color)
          .border({
            width: this.selectedPayment === index ? 2 : 0,
            color: this.selectedPayment === index ? '#A7DDB2' : Color.Transparent
          })

          Text(payment.name)
            .fontSize(12)
            .fontColor(this.selectedPayment === index ? '#21894A' :
              $r('[module_base].color.txt_color'))
            .fontWeight(this.selectedPayment === index ? FontWeight.Medium : FontWeight.Normal)
            .margin({ left: 4 })
        }
        .layoutWeight(1)
        .height(34)
        .justifyContent(FlexAlign.Center)
        .borderRadius(17)
        .backgroundColor(this.selectedPayment === index ? '#EFF9F0' : Color.Transparent)
        .onClick(() => {
          this.selectedPayment = index;
        })
      }, (payment: GreenCardPayment) => payment.name)
    }
    .width('100%')
    .padding({ left: 14, right: 10, top: 2, bottom: 8 })
  }

  @Builder
  FixedBottomArea() {
    Column() {
      Row() {
        Row() {
          Text(this.plans[this.selectedPlan].title)
            .fontSize(14)
            .fontColor(GreenCardPage.LIGHT_GOLD)
            .maxLines(1)
          Text(' ¥')
            .fontSize(14)
            .fontColor(GreenCardPage.LIGHT_GOLD)
            .margin({ left: 5 })
          Text(this.plans[this.selectedPlan].price)
            .fontSize(27)
            .fontWeight(FontWeight.Bold)
            .fontColor(GreenCardPage.LIGHT_GOLD)
          if (this.plans[this.selectedPlan].originalPrice.length > 0) {
            Text(this.plans[this.selectedPlan].originalPrice)
              .fontSize(10)
              .fontColor('#90A196')
              .margin({ left: 5 })
              .decoration({ type: TextDecorationType.LineThrough, color: '#90A196' })
          }
        }
        .layoutWeight(1)
        .height(52)
        .alignItems(VerticalAlign.Center)
        .padding({ left: 17, right: 5 })

        Text('签约并支付')
          .width(123)
          .height(52)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#594D2C')
          .textAlign(TextAlign.Center)
          .backgroundColor('#F2DDA1')
          .onClick(() => this.pay())
      }
      .width('auto')
      .height(52)
      .margin({ left: 10, right: 10, top: 7 })
      .borderRadius(26)
      .clip(true)
      .backgroundColor('#155D49')

      Row() {
        Stack() {
          if (this.agreementChecked) {
            Text('✓')
              .fontSize(9)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
          }
        }
        .width(15)
        .height(15)
        .borderRadius(8)
        .backgroundColor(this.agreementChecked ? $r('[module_base].color.green_color') : Color.Transparent)
        .border({
          width: this.agreementChecked ? 0 : 1,
          color: this.agreementChecked ? Color.Transparent : '#D7D7D7',
          radius: 8
        })
        .margin({ right: 7 })

        Text() {
          Span('已阅读并同意 ')
            .fontColor($r('[module_base].color.txt_color_999'))
          Span('《绿卡服务协议》')
            .fontColor('#6F9C76')
          Span(' 和 ')
            .fontColor($r('[module_base].color.txt_color_999'))
          Span('《自动续费协议》')
            .fontColor('#6F9C76')
        }
        .fontSize(10)
        .layoutWeight(1)
        .maxLines(1)
      }
      .width('100%')
      .height(35)
      .padding({ left: 62, right: 20 })
      .onClick(() => {
        this.agreementChecked = !this.agreementChecked;
      })

      this.MemberNavigation()
    }
    .width('100%')
    .backgroundColor($r('[module_base].color.bg_color'))
  }

  @Builder
  MemberNavigation() {
    Row() {
      ForEach(this.tabs, (tab: GreenCardTab, index: number) => {
        Column() {
          SymbolGlyph(tab.icon)
            .fontSize(24)
            .fontColor([this.selectedTab === index ? GreenCardPage.TAB_GOLD : '#333333'])
          Text(tab.title)
            .fontSize(11)
            .fontColor(this.selectedTab === index ? GreenCardPage.TAB_GOLD :
              $r('[module_base].color.txt_color'))
            .margin({ top: 5 })
            .maxLines(1)
        }
        .layoutWeight(1)
        .height(59)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.selectedTab = index;
          ToastUtil.show(tab.title);
        })
      }, (tab: GreenCardTab) => tab.title)
    }
    .width('100%')
    .height(63)
    .padding({ bottom: 4 })
    .backgroundColor($r('[module_base].color.white'))
  }
}
