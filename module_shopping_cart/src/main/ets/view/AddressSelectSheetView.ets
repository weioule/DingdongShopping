import { AddressBean } from '../bean/MockData';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { AddressManager } from 'module_base/src/main/ets/common/AddressManager';

/**
 * 收货地址选择半模态（复用组件）
 *
 * 原实现内联在 ConfirmOrderPage.AddressSheet，购物车页地址栏也需要相同的
 * 「选择已有地址 + 添加新地址」能力，抽取为独立组件供两处复用，保持样式一致。
 *
 * 联动方式重构：
 * - addresses 通过 @Link 双向绑定父组件列表
 * - selectedId 通过 value 传入（来自 AppStorage @StorageLink），不再持有 selectedAddress 对象
 * - 选中时调用 onSelect 回调，由父级决定如何写入 AppStorage；本组件内部默认调用 AddressManager.select
 *
 * @param addresses       可选地址列表（@Link，父级刷新后自动同步）
 * @param selectedId      当前选中地址 id（来自 AppStorage 实时订阅）
 * @param onClose         关闭半模态回调
 */
@Component
export struct AddressSelectSheetView {
  @Link addresses: AddressBean[];
  /** 当前选中地址 id（由父级从 AppStorage @StorageLink 传入） */
  selectedId: string = '';
  onClose: () => void = () => {};

  build() {
    Column() {
      // 标题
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
            this.onClose();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 12 })

      // 地址列表
      List() {
        ForEach(this.addresses, (addr: AddressBean) => {
          ListItem() {
            Row() {
              // 单选圈
              Stack() {
                if (this.selectedId === addr.id) {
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
              // 直接写入 AppStorage，所有订阅了 selectedAddressId 的页面自动同步刷新
              AddressManager.select(addr);
              this.onClose();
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
        this.onClose();
        AppRouter.toAddAddressPage();
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
