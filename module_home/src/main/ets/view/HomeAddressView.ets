import { MyApp } from 'module_base/src/main/ets/common/Application';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { AddressBean } from 'module_base/src/main/ets/bean/AddressBean';
import { AddressManager } from 'module_base/src/main/ets/common/AddressManager';

/**
 * @author weioule
 * @date 2025-10-12
 */
@Component
export struct HomeAddressView {
  /** 地址列表（@StorageLink 监听 AppStorage 变化，添加新地址后组件自动刷新） */
  @StorageLink(AddressManager.LIST_KEY) addresses: AddressBean[] = [];
  /** 当前选中地址 id（@StorageLink 监听，首页/确认订单页状态双向同步） */
  @StorageLink(AddressManager.SELECTED_ID_KEY) selectedAddressId: string = '';
  @State msgCount: number = 0

  /** 地址选择弹框状态（使用 bindContentCover，与购物车页一致） */
  @State private showAddressSheet: boolean = false;
  @State private maskOpacity: number = 0;
  @State private panelOffset: number = 800;

  aboutToAppear(): void {
    // 首次进入时确保默认数据已注入
    this.addresses = AddressManager.getList();
    // 兜底：若尚未记录选中地址 id，把默认地址写入 AppStorage，
    // 这样地址栏文案、弹框单选圈、购物车/确认订单页都能立即拿到一致的选中态
    if (AddressManager.getSelectedId().length === 0) {
      let defaultAddr = AddressManager.getSelectedAddress();
      if (defaultAddr) {
        AddressManager.select(defaultAddr);
        this.selectedAddressId = defaultAddr.id;
      }
    } else {
      this.selectedAddressId = AddressManager.getSelectedId();
    }
  }

  build() {
    RelativeContainer() {
      Row() {
        Image($r('app.media.ic_address'))
          .width(20)
          .height(20)
          .id('iv_back')
          .objectFit(ImageFit.Cover)

        Text(this.currentAddressText())
          .fontSize(15)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          // 约束最大宽度，避免长地址顶到右侧消息图标
          .constraintSize({ maxWidth: 230 })
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.white'))

        Image($r('app.media.ic_pull_down'))
          .width(25)
          .height(25)
          .padding(5)
      }
      .height(32)
      .width('auto')
      .justifyContent(FlexAlign.Start)
      .padding({ left: 10, right: 5 })
      .alignItems(VerticalAlign.Center)
      .alignRules({
        left: { anchor: '__container__', align: HorizontalAlign.Start },
        top: { anchor: '__container__', align: VerticalAlign.Top },
        bottom: { anchor: '__container__', align: VerticalAlign.Bottom }
      })
      .onClick(() => {
        this.openAddressSheet();
      })

      RelativeContainer() {
        Image($r('app.media.ic_msg'))
          .width(24)
          .height(24)
          .id('iv_cart')
          .objectFit(ImageFit.Contain)
          .alignRules({
            top: { anchor: '__container__', align: VerticalAlign.Top },
            bottom: { anchor: '__container__', align: VerticalAlign.Bottom }
          })

        Text((this.msgCount ?? 0 > 99) ? "99+" : `${this.msgCount ?? 0}`)
          .height(13)
          .fontSize(10)
          .width('auto')
          .minFontSize(8)
          .borderRadius(6)
          .margin({ left: -10 })
          .fontColor(Color.White)
          .textAlign(TextAlign.Center)
          .constraintSize({ minWidth: 13 })
          .backgroundColor($r('[module_base].color.red_color'))
          .visibility(this.msgCount ?? 0 > 0 ? Visibility.Visible : Visibility.None)
          .padding({
            top: 1,
            bottom: 1,
            left: 2,
            right: 2
          })
          .alignRules({
            top: { anchor: '__container__', align: VerticalAlign.Top },
            left: { anchor: 'iv_cart', align: HorizontalAlign.End }
          })
      }
      .width(50)
      .height(30)
      .id('rc_cart')
      .padding({ left: 10 })
      .onClick(async () => {
      })
      .alignRules({
        top: { anchor: '__container__', align: VerticalAlign.Top },
        right: { anchor: '__container__', align: HorizontalAlign.End },
        bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
      })
    }
    .width('100%')
    .height(42 + MyApp.Size.statusBar)
    .padding({ top: MyApp.Size.statusBar })
    // 弹框走 bindContentCover，与购物车页一致：从底部上滑，不会出现在顶部
    .bindContentCover($$this.showAddressSheet, this.AddressSheetContent(), {
      modalTransition: ModalTransition.NONE,
      backgroundColor: Color.Transparent
    })
  }

  /** 地址选择弹层：遮罩全屏淡入，白色面板从底部上滑（与购物车页模板完全一致） */
  @Builder
  AddressSheetContent() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：全屏固定，只做透明度淡入（不位移），点击关闭
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.3)')
        .opacity(this.maskOpacity)
        .onClick(() => {
          this.showAddressSheet = false;
        })

      // 白色面板：顶部圆角16，占屏高70%，单独从底部滑入
      Column() {
        // 标题栏
        Row() {
          Blank()
          Text('选择收货地址')
            .fontSize(16)
            .fontColor($r('[module_base].color.txt_color'))
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          Text('✕')
            .fontSize(16)
            .fontColor($r('[module_base].color.txt_color_999'))
            .onClick(() => {
              this.showAddressSheet = false;
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 12 })

        // 地址列表
        List({ space: 0 }) {
          ForEach(this.addresses, (addr: AddressBean) => {
            ListItem() {
              Row() {
                // 单选圈
                Stack() {
                  if (this.selectedAddressId === addr.id) {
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
                  } else {
                    Stack()
                      .width(20)
                      .height(20)
                      .borderRadius(10)
                      .backgroundColor(Color.White)
                      .border({ width: 1, color: $r('[module_base].color.line_gray'), radius: 10 })
                  }
                }
                .width(20)
                .height(20)

                Column() {
                  Row() {
                    if (addr.isDefault) {
                      Text('默认')
                        .fontSize(9)
                        .fontColor(Color.White)
                        .backgroundColor($r('[module_base].color.green_color'))
                        .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                        .borderRadius(3)
                        .margin({ right: 4 })
                    }
                    if (addr.isCommon) {
                      Text('常用')
                        .fontSize(9)
                        .fontColor('#b8860b')
                        .backgroundColor('#fff8dc')
                        .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                        .borderRadius(3)
                        .margin({ right: 4 })
                    }
                    if (addr.tag.length > 0) {
                      Text(addr.tag)
                        .fontSize(9)
                        .fontColor($r('[module_base].color.green_color'))
                        .backgroundColor('#e8f5e9')
                        .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                        .borderRadius(3)
                        .margin({ right: 4 })
                    }

                    Text(addr.address)
                      .fontSize(15)
                      .fontColor($r('[module_base].color.txt_color'))
                      .fontWeight(FontWeight.Medium)
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .layoutWeight(1)
                  }
                  .width('100%')

                  Text(`${addr.name} ${addr.phone}`)
                    .fontSize(12)
                    .fontColor($r('[module_base].color.txt_color_666'))
                    .margin({ top: 6 })
                    .width('100%')

                  if (addr.remark.length > 0) {
                    Row() {
                      Text('备注')
                        .fontSize(10)
                        .fontColor($r('[module_base].color.txt_color_999'))
                      Text(addr.remark)
                        .fontSize(11)
                        .fontColor($r('[module_base].color.txt_color_666'))
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .layoutWeight(1)
                        .margin({ left: 6 })
                    }
                    .width('100%')
                    .margin({ top: 4 })
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 10 })
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 12, bottom: 12 })
              .onClick(() => {
                AddressManager.select(addr);
                this.selectedAddressId = addr.id;
                this.showAddressSheet = false;
              })
            }
          }, (addr: AddressBean) => addr.id)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        // 添加新地址
        Stack() {
          Text('+ 添加新地址')
            .fontSize(16)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
        }
        .width('80%')
        .height(46)
        .borderRadius(23)
        .linearGradient({
          angle: 90,
          colors: [['#01c335', 0.0], ['#019c2a', 1.0]]
        })
        .margin({ top: 10, bottom: 20 })
        .onClick(() => {
          this.showAddressSheet = false;
          AppRouter.toAddAddressPage();
        })
      }
      .width('100%')
      .height('70%')
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 16, topRight: 16 })
      .clip(true)
      .translate({ y: this.panelOffset })
    }
    .width('100%')
    .height('100%')
    .onAppear(() => {
      // 弹框打开时同步最新列表（从添加新地址页返回后也能正确展示）
      this.addresses = AddressManager.getList();
      // 兜底：若 AppStorage 中尚未记录选中地址 id，则把默认地址作为当前选中，
      // 否则首次打开弹框时所有单选圈都为空，与购物车/确认订单页表现不一致
      let currentId = AddressManager.getSelectedId();
      if (currentId.length === 0) {
        let defaultAddr = AddressManager.getSelectedAddress();
        if (defaultAddr) {
          AddressManager.select(defaultAddr);
          this.selectedAddressId = defaultAddr.id;
        }
      } else {
        this.selectedAddressId = currentId;
      }
      this.maskOpacity = 0;
      this.panelOffset = MyApp.Size.screenHeight;
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.maskOpacity = 1;
        this.panelOffset = 0;
      });
    })
  }

  /** 当前选中地址文案：跟随 AppStorage 实时刷新 */
  private currentAddressText(): string {
    let addr: AddressBean | null = AddressManager.getSelectedAddress();
    if (addr && addr.address.length > 0) {
      return addr.address;
    }
    return '选择收货地址';
  }

  /** 打开地址弹框 */
  private openAddressSheet(): void {
    this.showAddressSheet = true;
  }
}
