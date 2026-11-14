import { router } from '@kit.ArkUI';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { MessageBean, UserMockData } from '../bean/UserMockData';

@Entry
@Component
export struct MessageCenterPage {
  @State showUnreadBadges: boolean = true;
  private readonly pageTag: string = 'message_center';
  private messages: MessageBean[] = UserMockData.getMessages();

  aboutToAppear(): void {
    this.updateStatusBar();
  }

  onPageShow(): void {
    this.updateStatusBar();
  }

  private updateStatusBar(): void {
    StatusBarUtils.setActivePage(this.pageTag);
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK,
      '#00000000', this.pageTag);
  }

  private clearUnread(): void {
    this.showUnreadBadges = false;
    ToastUtil.show('未读消息已清除');
  }

  private openCategory(title: string): void {
    ToastUtil.show(`${title}为本地演示功能`);
  }

  build() {
    Column() {
      Column() {
        Row() {
          Image($r('app.media.ic_back'))
            .width(22)
            .height(22)
            .fillColor($r('[module_base].color.txt_color'))
            .onClick(() => router.back())

          Text('消息中心')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('[module_base].color.txt_color'))
            .margin({ left: 6 })

          Row() {
            SymbolGlyph($r('sys.symbol.paintbrush'))
              .fontSize(16)
              .fontColor([$r('[module_base].color.txt_color_666')])
            Text('清除未读')
              .fontSize(14)
              .fontColor($r('[module_base].color.txt_color'))
              .margin({ left: 4 })
          }
          .margin({ left: 12 })
          .onClick(() => this.clearUnread())

          Blank()

          Row() {
            SymbolGlyph($r('sys.symbol.gearshape'))
              .fontSize(16)
              .fontColor([$r('[module_base].color.green_color')])
            Text('设置')
              .fontSize(14)
              .fontColor($r('[module_base].color.green_color'))
              .margin({ left: 4 })
          }
          .onClick(() => AppRouter.toSettingsPage())
        }
        .width('100%')
        .height(52)
        .padding({ left: 14, right: 14 })
      }
      .width('100%')
      .padding({ top: MyApp.Size.statusBar })

      Scroll() {
        Column() {
          Column() {
            Row() {
              this.CategoryEntry('订单消息', $r('sys.symbol.doc_plaintext'), '#28C96B', '2')
              this.CategoryEntry('账户通知', $r('sys.symbol.creditcard'), '#F8C633', '8')
              this.CategoryEntry('活动福利', $r('sys.symbol.gift'), '#FF637D', '99+')
            }
            .width('100%')
            .padding({ left: 8, right: 8, top: 16, bottom: 12 })

            Row() {
              Text('您获得了一张 5.00 元优惠券,有效期至 2026-11-08')
                .width('100%')
                .height(40)
                .fontSize(14)
                .fontColor($r('[module_base].color.txt_color_666'))
                .textAlign(TextAlign.Center)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .backgroundColor($r('[module_base].color.white_f6'))
                .borderRadius(10)
            }
            .width('100%')
            .padding({ left: 12, right: 12, top: 4, bottom: 12 })
            .onClick(() => ToastUtil.show('优惠券通知为本地演示功能'))
          }
          .width('auto')
          .margin({ left: 10, right: 10, top: 10 })
          .backgroundColor($r('[module_base].color.white'))
          .borderRadius(14)

          Column() {
            ForEach(this.messages, (item: MessageBean, index: number) => {
              this.MessageRow(item, index < this.messages.length - 1)
            }, (item: MessageBean) => item.title)
          }
          .width('auto')
          .margin({ left: 10, right: 10, top: 10, bottom: 24 })
          .backgroundColor($r('[module_base].color.white'))
          .borderRadius(14)
        }
        .width('100%')
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      angle: 180,
      colors: [['#EAF9F0', 0], ['#F4FAF6', 0.3], ['#F4F5F4', 0.7]]
    })
  }

  @Builder
  CategoryEntry(title: string, icon: Resource, color: string, badge: string) {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Stack() {
          SymbolGlyph(icon)
            .fontSize(27)
            .fontColor([Color.White])
        }
        .width(52)
        .height(52)
        .margin({ top: 4, right: 5 })
        .backgroundColor(color)
        .borderRadius(26)

        if (this.showUnreadBadges) {
          Text(badge)
            .height(18)
            .constraintSize({ minWidth: 18 })
            .padding({ left: 4, right: 4 })
            .fontSize(10)
            .fontColor(Color.White)
            .textAlign(TextAlign.Center)
            .backgroundColor('#FF4F61')
            .borderRadius(9)
        }
      }
      .width(62)
      .height(58)

      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('[module_base].color.txt_color'))
        .margin({ top: 6 })
    }
    .layoutWeight(1)
    .onClick(() => this.openCategory(title))
  }

  @Builder
  MessageRow(item: MessageBean, showDivider: boolean) {
    Column() {
      Row() {
        Stack() {
          SymbolGlyph(item.icon)
            .fontSize(28)
            .fontColor([Color.White])
        }
        .width(52)
        .height(52)
        .backgroundColor(item.color)
        .borderRadius(26)

        Column() {
          Text(item.title)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('[module_base].color.txt_color'))
          Text(item.subtitle)
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color_999'))
            .margin({ top: 8 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 16 })
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16 })

      if (showDivider) {
        Divider()
          .height(0.5)
          .color($r('[module_base].color.line_gray'))
          .margin({ left: 84, right: 16 })
      }
    }
    .width('100%')
    .height(82)
    .onClick(() => this.openCategory(item.title))
  }
}
