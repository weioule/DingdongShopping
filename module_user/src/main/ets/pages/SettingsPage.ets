import { router } from '@kit.ArkUI';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';

@Entry
@Component
export struct SettingsPage {
  private readonly pageTag: string = 'settings';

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

  private openSetting(title: string): void {
    if (title === '收货地址') {
      AppRouter.toAddAddressPage();
    } else {
      ToastUtil.show(`${title}为本地演示功能`);
    }
  }

  build() {
    Column() {
      Column() {
        Row() {
          Image($r('app.media.ic_back'))
            .width(22)
            .height(22)
            .fillColor($r('[module_base].color.txt_color_666'))
            .onClick(() => router.back())

          Blank()

          Text('设置')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('[module_base].color.txt_color'))

          Blank()

          Column().width(22).height(22)
        }
        .width('100%')
        .height(44)
        .padding({ left: 20, right: 20 })
      }
      .width('100%')
      .padding({ top: MyApp.Size.statusBar })
      .backgroundColor($r('[module_base].color.white'))

      Scroll() {
        Column() {
          Column() {
            this.SettingRow('收货地址', '', false)
          }
          .width('100%')
          .margin({ top: 10, bottom: 10 })
          .backgroundColor($r('[module_base].color.white'))

          Column() {
            this.SettingRow('通用', '视频播放、清除缓存等', false)
            this.SettingRow('字体大小', '标准', false)
            this.SettingRow('长辈模式', '', false)
            this.SettingRow('消息通知管理', '', false)
          }
          .width('100%')
          .margin({ bottom: 10 })
          .backgroundColor($r('[module_base].color.white'))

          Column() {
            this.SettingRow('账号与安全', '', false)
            this.SettingRow('支付、免密、余额设置', '', false)
            this.SettingRow('隐私管理', '', false)
            this.SettingRow('基本功能隐私政策', '', false)
            this.SettingRow('隐私政策摘要', '', false)
            this.SettingRow('个人信息收集清单', '', false)
            this.SettingRow('第三方共享个人信息清单', '', false)
          }
          .width('100%')
          .margin({ bottom: 10 })
          .backgroundColor($r('[module_base].color.white'))

          Column() {
            this.SettingRow('功能Bug反馈', '上报日志', true)
            this.SettingRow('去评价', '', false)
            this.SettingRow('关于', '', false)
          }
          .width('100%')
          .margin({ bottom: 20 })
          .backgroundColor($r('[module_base].color.white'))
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
    .backgroundColor($r('[module_base].color.bg_color'))
  }

  @Builder
  SettingRow(title: string, detail: string, isCapsule: boolean) {
    Row() {
      Text(title)
        .fontSize(16)
        .fontColor($r('[module_base].color.txt_color'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Blank()

      if (detail.length > 0) {
        if (isCapsule) {
          Text(detail)
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_999'))
            .padding({ left: 10, right: 10, top: 3, bottom: 3 })
            .border({ width: 1, color: '#DDDDDD' })
            .borderRadius(14)
        } else {
          Text(detail)
            .fontSize(14)
            .fontColor($r('[module_base].color.txt_color_999'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ right: 4 })
        }
      }

      if (!isCapsule) {
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(17)
          .fontColor(['#BFBFBF'])
      }
    }
    .width('100%')
    .height(54)
    .padding({ left: 20, right: 20 })
    .onClick(() => this.openSetting(title))
  }
}
