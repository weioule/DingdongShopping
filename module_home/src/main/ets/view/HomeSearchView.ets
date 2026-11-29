import { PopularSearchesBean } from 'module_base/src/main/ets/bean/PopularSearchesBean';
import { ColorUtils } from 'module_base/src/main/ets/utils/ColorUtils';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { DeliveryTimeManager } from 'module_base/src/main/ets/common/DeliveryTimeManager';
import { HomeResourceBitView } from './HomeResourceBitView';
import { SearchBoxView } from './SearchBoxView';

/**
 * @author weioule
 * @date 2025-10-12
 */
@Component
export struct HomeSearchView {
  @State type: number = 1
  @Prop scrollOffset: number = 0
  @State popularSearches: PopularSearchesBean[] = []

  /** 已选送达时段（来自 AppStorage 实时订阅，首页标签文案跟随更新） */
  @StorageLink(DeliveryTimeManager.STORAGE_KEY) storedDeliveryTime: string = ''

  /** 配送时间弹框状态 */
  @State private showTimeSheet: boolean = false
  @State private timeMaskOpacity: number = 0
  @State private timePanelOffset: number = 800
  @State private selectedDateIndex: number = 0
  private dates: string[] = ['今天', '明天']

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Row() {
        Row() {
          Image($r('app.media.ic_rider'))
            .width(30)
            .height(20)
            .padding({ left: 10 })

          Text(this.labelText())
            .maxLines(1)
            .fontSize(14)
            .margin({ left: 5 })
            .margin({ right: 10 })
            .fontColor($r('[module_base].color.green_color'))
        }
        .clip(true)
        .height(36)
        .width(this.getEasedWidth())
        .alignItems(VerticalAlign.Center)
        .visibility(this.scrollOffset > 0 ? Visibility.Visible : Visibility.Hidden)
        .opacity(Math.min(this.scrollOffset / 45, 1)) //滚动高度是42，使用45是为了提早一点透明
        .margin({ right: Math.min(6 * (this.scrollOffset / HomeResourceBitView.ROLLING_OFFSET), 10) })
        .border({
          width: 1,
          radius: 20,
          color: ColorUtils.transparentToColor('#e7e7e7', Math.min(this.scrollOffset / 45, 1))
        })
        .onClick(() => {
          this.openTimeSheet();
        })

        SearchBoxView({
          popularSearches: this.popularSearches,
          ratio: this.scrollOffset >= HomeResourceBitView.ROLLING_OFFSET ? 1 :
            this.scrollOffset / HomeResourceBitView.ROLLING_OFFSET
        }).layoutWeight(1)

      }
      .alignItems(VerticalAlign.Center)
      .height(this.type == 1 ? 50 + MyApp.Size.statusBar : 50)
      .backgroundColor(this.type == 1 ? Color.White : Color.Transparent)
      .padding({ left: 10, top: this.type == 1 ? MyApp.Size.statusBar : 0 })

      // 配送时间选择半模态（挂在根容器上，Stack 分层：蒙层只淡入、面板单独从底部上滑）
      if (this.showTimeSheet) {
      Stack({ alignContent: Alignment.Bottom }) {
        // 蒙层：全屏，仅透明度淡入
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0,0,0,0.3)')
          .opacity(this.timeMaskOpacity)
          .onClick(() => {
            this.closeTimeSheet();
          })

        // 白色面板：占屏高 60%，顶部圆角16
        Column() {
          // 标题栏
          Row() {
            Blank()
            Text('选择送达时间')
              .fontSize(15)
              .fontColor($r('[module_base].color.txt_color'))
              .fontWeight(FontWeight.Medium)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
            Text('✕')
              .fontSize(15)
              .fontColor($r('[module_base].color.txt_color_999'))
              .onClick(() => {
                this.closeTimeSheet();
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16, bottom: 12 })

          // 日期列 + 时段列
          Row() {
            Column() {
              ForEach(this.dates, (date: string, index: number) => {
                Text(date)
                  .fontSize(14)
                  .fontColor(this.selectedDateIndex === index ?
                    $r('[module_base].color.green_color') : $r('[module_base].color.txt_color'))
                  .fontWeight(this.selectedDateIndex === index ? FontWeight.Medium : FontWeight.Regular)
                  .width('100%')
                  .textAlign(TextAlign.Center)
                  .padding({ top: 16, bottom: 16 })
                  .backgroundColor(this.selectedDateIndex === index ? Color.White :
                    $r('[module_base].color.white_f6'))
                  .onClick(() => {
                    this.selectedDateIndex = index;
                  })
              }, (date: string) => date)
            }
            .width(110)
            .height('100%')
            .backgroundColor($r('[module_base].color.white_f6'))

            List({ space: 0 }) {
              ForEach(this.currentSlots(), (time: string) => {
                ListItem() {
                  Row() {
                    Text(time)
                      .fontSize(14)
                      .fontColor(this.isCurrentSlotSelected(time) ?
                        $r('[module_base].color.green_color') : $r('[module_base].color.txt_color'))
                      .fontWeight(this.isCurrentSlotSelected(time) ? FontWeight.Medium : FontWeight.Regular)
                      .layoutWeight(1)

                    if (this.isCurrentSlotSelected(time)) {
                      Text('✓')
                        .fontSize(14)
                        .fontColor($r('[module_base].color.green_color'))
                        .fontWeight(FontWeight.Bold)
                    }
                  }
                  .width('100%')
                  .padding({ left: 20, right: 20, top: 16, bottom: 16 })
                  .onClick(() => {
                    DeliveryTimeManager.saveSelected(this.selectedDateIndex, time);
                    this.closeTimeSheet();
                  })
                }
              }, (time: string) => time)
            }
            .layoutWeight(1)
            .height('100%')
            .scrollBar(BarState.Off)
          }
          .width('100%')
          .layoutWeight(1)
          .margin({ top: 8 })
        }
        .width('100%')
        .height('60%')
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 16, topRight: 16 })
        .clip(true)
        .translate({ y: this.timePanelOffset })
      }
      .width('100%')
      .height('100%')
      .onAppear(() => {
        // 打开弹框时回显已选日期列
        let saved = DeliveryTimeManager.loadSelected();
        this.selectedDateIndex = saved ? saved.dateIndex : DeliveryTimeManager.DATE_TODAY;
        animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
          this.timeMaskOpacity = 1;
          this.timePanelOffset = 0;
        });
      })
    }
    }
    .width('100%')
  }

  /** 标签文案：已选时段显示「已选HH:mm配送」，未选显示「可约HH:mm配送」 */
  private labelText(): string {
    let saved = DeliveryTimeManager.loadSelected();
    if (saved && saved.slot.length > 0) {
      let hm = DeliveryTimeManager.extractHourMinute(saved.slot);
      if (hm.length > 0) {
        return '已约' + hm + '配送';
      }
    }
    return DeliveryTimeManager.defaultLabelText();
  }

  /** 当前日期列对应的时段列表 */
  private currentSlots(): string[] {
    return this.selectedDateIndex === DeliveryTimeManager.DATE_TODAY
      ? DeliveryTimeManager.buildTodaySlots()
      : DeliveryTimeManager.buildTomorrowSlots();
  }

  /** 判断某时段是否为已选中项 */
  private isCurrentSlotSelected(slot: string): boolean {
    let saved = DeliveryTimeManager.loadSelected();
    if (!saved) {
      return false;
    }
    return saved.dateIndex === this.selectedDateIndex && saved.slot === slot;
  }

  /** 打开弹框：先复位到初始值再置位 showTimeSheet 触发动画 */
  private openTimeSheet(): void {
    this.timeMaskOpacity = 0;
    this.timePanelOffset = MyApp.Size.screenHeight;
    this.showTimeSheet = true;
  }

  /** 关闭弹框：动画结束后销毁 */
  private closeTimeSheet(): void {
    animateTo({
      duration: 200,
      curve: Curve.EaseIn,
      onFinish: () => {
        this.showTimeSheet = false;
      }
    }, () => {
      this.timeMaskOpacity = 0;
      this.timePanelOffset = MyApp.Size.screenHeight;
    });
  }

  // 使用缓动函数
  private getEasedWidth(): number {
    const progress = Math.min(Math.max(this.scrollOffset / HomeResourceBitView.ROLLING_OFFSET, 0), 1);
    const easedProgress = progress * progress;
    return 140 * easedProgress;
  }
}
