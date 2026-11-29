import { router } from '@kit.ArkUI';
import { pasteboard } from '@kit.BasicServicesKit';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { AddressManager } from 'module_base/src/main/ets/common/AddressManager';
import { AddressBean, CartMockData } from '../bean/MockData';

/**
 * @author weioule
 * @date 2026-11-01
 * 添加地址页（严格对齐 IMG_0913）
 * 卡片1：粘贴灰块 + 联系人/手机号（同一白色卡片，灰块嵌在卡片顶部）
 * 卡片2：收货地址/门牌号/标签/收货备注（行间分隔线）
 * 卡片3：设为默认地址；保存按钮跟随内容，不钉底
 */
@Entry
@Component
export struct AddAddressPage {
  @State pasteText: string = '';
  @State name: string = '';
  @State gender: number = -1; // -1 未选择 0 先生 1 女士
  @State phone: string = '';
  @State address: string = '';
  @State doorNumber: string = '';
  @State tag: string = '';
  @State remark: string = '';
  @State setDefault: boolean = false;
  @State showRemarkSheet: boolean = false;
  /** 自建弹层状态：蒙层全屏淡入不位移，白面板单独从底部上滑 */
  @State maskOpacity: number = 0;
  @State panelOffset: number = 800;
  private tags: string[] = ['家', '公司', '父母家'];

  aboutToAppear(): void {
    StatusBarUtils.setStatusBarTextColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK);
  }

  /** 一键粘贴：读取剪贴板并自动识别地址信息 */
  private pasteFromClipboard(): void {
    let board = pasteboard.getSystemPasteboard();
    board.getData().then((data: pasteboard.PasteData) => {
      let text = data.getPrimaryText();
      if (text && text.length > 0) {
        this.pasteText = text;
        this.parseAddressText(text);
      } else {
        ToastUtil.show('剪贴板没有内容');
      }
    }).catch(() => {
      ToastUtil.show('读取剪贴板失败');
    });
  }

  /** 本地识别剪贴板文本：拆分手机号、姓名（含先生/女士）、地址 */
  private parseAddressText(text: string): void {
    let rest = text;

    // 1. 提取 11 位手机号
    let phoneMatch = rest.match(/1\d{10}/);
    if (phoneMatch) {
      this.phone = phoneMatch[0];
      rest = rest.replace(phoneMatch[0], ' ');
    }

    // 2. 按常见分隔符拆分，识别姓名（2~4 个汉字，可带先生/女士后缀）
    let parts = rest.split(/[\s,，;；。、]+/);
    let addressParts: string[] = [];
    for (let i = 0; i < parts.length; i++) {
      let p = parts[i].trim();
      if (p.length === 0) {
        continue;
      }
      if (this.name.length === 0) {
        let nameMatch = p.match(/^[\u4e00-\u9fa5]{2,4}(先生|女士)?$/);
        if (nameMatch) {
          if (p.endsWith('先生')) {
            this.gender = 0;
            this.name = p.substring(0, p.length - 2);
          } else if (p.endsWith('女士')) {
            this.gender = 1;
            this.name = p.substring(0, p.length - 2);
          } else {
            this.name = p;
          }
          continue;
        }
      }
      addressParts.push(p);
    }

    // 3. 剩余部分拼接为地址，并从中拆分门牌号（X号楼…/X室 结尾部分）
    if (addressParts.length > 0) {
      let full = addressParts.join('');
      let doorMatch = full.match(/(\d+号楼.*|\d+单元.*|\d+室)$/);
      if (doorMatch && doorMatch.index !== undefined && doorMatch.index > 0) {
        this.doorNumber = doorMatch[0];
        this.address = full.substring(0, doorMatch.index);
      } else {
        this.address = full;
      }
    }
    ToastUtil.show('已自动识别地址信息');
  }

  /** 保存并使用 */
  private save(): void {
    if (this.name.trim().length === 0) {
      ToastUtil.show('请填写姓名');
      return;
    }
    if (this.phone.trim().length !== 11) {
      ToastUtil.show('请填写正确的手机号');
      return;
    }
    if (this.address.trim().length === 0) {
      ToastUtil.show('请填写收货地址');
      return;
    }
    let list = AppStorage.get('addressList') as AddressBean[];
    if (!list) {
      list = AddressManager.getList();
    }
    let bean = new AddressBean();
    bean.id = 'addr_new_' + list.length;
    bean.name = this.name + (this.gender === 0 ? '先生' : this.gender === 1 ? '女士' : '');
    bean.phone = this.phone;
    bean.address = this.address + this.doorNumber;
    bean.tag = this.tag;
    bean.remark = this.remark;
    if (this.setDefault) {
      list.forEach((a: AddressBean) => {
        a.isDefault = false;
      });
      bean.isDefault = true;
    }
    list.push(bean);
    AddressManager.setList(list);
    // 若勾选「设为默认」则把新地址同步为当前选中地址，首页与确认订单页同步刷新
    if (this.setDefault) {
      AddressManager.select(bean);
    }
    ToastUtil.show('保存成功');
    router.back();
  }

  build() {
    Column() {
      // ① 标题栏（statusBar padding 只加在标题栏包裹 Column 上，与 ConfirmOrderPage 一致）
      Column() {
        Row() {
          Image($r('app.media.ic_back'))
            .width(22)
            .height(22)
            .fillColor($r('[module_base].color.txt_color'))
            .onClick(() => {
              router.back();
            })

          Blank()

          Text('添加地址')
            .fontSize(17)
            .fontColor($r('[module_base].color.txt_color'))
            .fontWeight(FontWeight.Medium)

          Blank()

          Column().width(22).height(22)
        }
        .width('100%')
        .height(44)
        .padding({ left: 14, right: 14 })
      }
      .width('100%')
      .padding({ top: MyApp.Size.statusBar })
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          // ② 卡片1：粘贴灰块 + 联系人 + 手机号（同一白色卡片）
          Column() {
            // 粘贴灰块（嵌在卡片内顶部）
            Stack({ alignContent: Alignment.BottomEnd }) {
              TextArea({ text: $$this.pasteText, placeholder: '粘贴文本，将自动识别您的收货地址' })
                .width('100%')
                .height(88)
                .fontSize(14)
                .placeholderFont({ size: 14 })
                .placeholderColor($r('[module_base].color.txt_color_999'))
                .backgroundColor($r('[module_base].color.white_f6'))
                .borderRadius(8)
                .padding({
                  left: 12,
                  right: 84,
                  top: 10,
                  bottom: 10
                })

              Text('一键粘贴')
                .fontSize(12)
                .fontColor(Color.White)
                .backgroundColor('#01c335')
                .padding({
                  left: 12,
                  right: 12,
                  top: 5,
                  bottom: 5
                })
                .borderRadius(14)
                .margin({ right: 10, bottom: 10 })
                .onClick(() => {
                  this.pasteFromClipboard();
                })
            }
            .width('100%')

            // 联系人
            Row() {
              Text('联系人')
                .fontSize(15)
                .fontColor($r('[module_base].color.txt_color'))
                .fontWeight(FontWeight.Medium)
                .width(80)
              TextInput({ text: $$this.name, placeholder: '请填写姓名' })
                .fontSize(15)
                .placeholderColor($r('[module_base].color.txt_color_999'))
                .backgroundColor(Color.Transparent)
                .layoutWeight(1)
                .constraintSize({ minHeight: 28 })

              // 先生 女士 单选（默认都不选中，空心圆圈）
              Stack() {
                if (this.gender === 0) {
                  Column().width(18).height(18).borderRadius(9).backgroundColor('#01c335')
                  Text('✓').fontSize(11).fontColor(Color.White).fontWeight(FontWeight.Bold)
                } else {
                  Column().width(18).height(18).borderRadius(9).border({ width: 1.5, color: '#cccccc' })
                }
              }
              .width(18).height(18).onClick(() => {
                this.gender = 0;
              })

              Text('先生').fontSize(14).fontColor($r('[module_base].color.txt_color')).margin({ left: 4, right: 14 })

              Stack() {
                if (this.gender === 1) {
                  Column().width(18).height(18).borderRadius(9).backgroundColor('#01c335')
                  Text('✓').fontSize(11).fontColor(Color.White).fontWeight(FontWeight.Bold)
                } else {
                  Column().width(18).height(18).borderRadius(9).border({ width: 1.5, color: '#cccccc' })
                }
              }
              .width(18).height(18).onClick(() => {
                this.gender = 1;
              })

              Text('女士').fontSize(14).fontColor($r('[module_base].color.txt_color'))
            }
            .width('100%')
            .padding({ top: 16, bottom: 4 })
            .alignItems(VerticalAlign.Center)

            Divider()
              .color($r('[module_base].color.line_gray'))
              .strokeWidth(0.5)
              .margin({ top: 8, bottom: 8 })

            // 手机号
            Row() {
              Text('手机号')
                .fontSize(15)
                .fontColor($r('[module_base].color.txt_color'))
                .fontWeight(FontWeight.Medium)
                .width(80)
              Text('+86 ▾')
                .fontSize(15)
                .fontColor($r('[module_base].color.txt_color'))
                .margin({ right: 12 })
              TextInput({ text: $$this.phone, placeholder: '请填写手机号' })
                .fontSize(15)
                .placeholderColor($r('[module_base].color.txt_color_999'))
                .backgroundColor(Color.Transparent)
                .type(InputType.PhoneNumber)
                .maxLength(11)
                .layoutWeight(1)
                .constraintSize({ minHeight: 28 })
            }
            .width('100%')
            .padding({ top: 4, bottom: 4 })
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding({
            left: 14,
            right: 14,
            top: 12,
            bottom: 10
          })
          .margin({ left: 10, right: 10, top: 12 })
          .backgroundColor(Color.White)
          .borderRadius(12)

          // ③ 卡片2：收货地址/门牌号/标签/收货备注
          Column() {
            // 收货地址
            Row() {
              Text('收货地址')
                .fontSize(15)
                .fontColor($r('[module_base].color.txt_color'))
                .fontWeight(FontWeight.Medium)
                .width(80)
              TextInput({ text: $$this.address, placeholder: '请选择收货地址' })
                .fontSize(15)
                .placeholderColor($r('[module_base].color.txt_color_999'))
                .backgroundColor(Color.Transparent)
                .layoutWeight(1)
                .constraintSize({ minHeight: 28 })
              Image($r('app.media.ic_arrow_right_gray'))
                .width(16)
                .height(16)
            }
            .width('100%')
            .padding({ top: 4, bottom: 4 })
            .alignItems(VerticalAlign.Center)

            Divider().color($r('[module_base].color.line_gray')).strokeWidth(0.5).margin({ top: 8, bottom: 8 })

            // 门牌号
            Row() {
              Text('门牌号')
                .fontSize(15)
                .fontColor($r('[module_base].color.txt_color'))
                .fontWeight(FontWeight.Medium)
                .width(80)
              TextInput({ text: $$this.doorNumber, placeholder: '例：9号楼302室' })
                .fontSize(15)
                .placeholderColor($r('[module_base].color.txt_color_999'))
                .backgroundColor(Color.Transparent)
                .layoutWeight(1)
                .constraintSize({ minHeight: 28 })
            }
            .width('100%')
            .padding({ top: 4, bottom: 4 })
            .alignItems(VerticalAlign.Center)

            Divider().color($r('[module_base].color.line_gray')).strokeWidth(0.5).margin({ top: 8, bottom: 8 })

            // 标签
            Row() {
              Text('标签')
                .fontSize(15)
                .fontColor($r('[module_base].color.txt_color'))
                .fontWeight(FontWeight.Medium)
                .width(80)
              ForEach(this.tags, (t: string) => {
                Text(t)
                  .fontSize(13)
                  .fontColor(this.tag === t ? '#01c335' : $r('[module_base].color.txt_color_666'))
                  .backgroundColor(this.tag === t ? '#e8f5e9' : $r('[module_base].color.white_f6'))
                  .padding({
                    left: 14,
                    right: 14,
                    top: 5,
                    bottom: 5
                  })
                  .borderRadius(6)
                  .margin({ right: 10 })
                  .onClick(() => {
                    this.tag = t;
                  })
              }, (t: string) => t)
            }
            .width('100%')
            .padding({ top: 4, bottom: 4 })
            .alignItems(VerticalAlign.Center)

            Divider().color($r('[module_base].color.line_gray')).strokeWidth(0.5).margin({ top: 8, bottom: 8 })

            // 收货备注
            Row() {
              Text('收货备注')
                .fontSize(15)
                .fontColor($r('[module_base].color.txt_color'))
                .fontWeight(FontWeight.Medium)
                .width(80)
              Text(this.remark.length > 0 ? this.remark : '可以设置该地址的收货备注')
                .fontSize(14)
                .fontColor($r('[module_base].color.txt_color_999'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .layoutWeight(1)
              Image($r('app.media.ic_arrow_right_gray'))
                .width(16)
                .height(16)
            }
            .width('100%')
            .padding({ top: 4, bottom: 4 })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.showRemarkSheet = true;
            })
          }
          .width('100%')
          .padding({
            left: 14,
            right: 14,
            top: 8,
            bottom: 8
          })
          .margin({ left: 10, right: 10, top: 12 })
          .backgroundColor(Color.White)
          .borderRadius(12)
          .bindContentCover($$this.showRemarkSheet, this.RemarkInputSheet(), {
            modalTransition: ModalTransition.NONE,
            backgroundColor: Color.Transparent
          })

          // ④ 卡片3：设为默认地址
          Row() {
            Column() {
              Text('设为默认地址')
                .fontSize(15)
                .fontColor($r('[module_base].color.txt_color'))
                .fontWeight(FontWeight.Medium)
              Text('在启动APP时将优先定位至默认地址，避免下单时选择错误地址。')
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_999'))
                .margin({ top: 4 })
                .constraintSize({ minWidth: 0 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Toggle({ type: ToggleType.Switch, isOn: $$this.setDefault })
              .selectedColor('#01c335')
          }
          .width('100%')
          .padding({
            left: 14,
            right: 14,
            top: 14,
            bottom: 14
          })
          .margin({ left: 10, right: 10, top: 12 })
          .backgroundColor(Color.White)
          .borderRadius(12)
          .alignItems(VerticalAlign.Center)

          // ⑤ 保存按钮（跟随内容，不钉在屏幕底部）
          Stack() {
            Text('保存并使用')
              .fontSize(16)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Medium)
          }
          .width('94%')
          .height(46)
          .borderRadius(23)
          .backgroundColor('#01c335')
          .margin({ top: 24, bottom: 20 })
          .onClick(() => {
            this.save();
          })
        }
        .padding({ left: 10, right: 10 })
        .width('100%')
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
      .edgeEffect(EdgeEffect.None)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('[module_base].color.bg_color'))
  }

  /** 收货备注输入半模态。外层 Stack 分层：蒙层全屏淡入不位移，白面板单独从底部上滑，顶部圆角16 */
  @Builder
  RemarkInputSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：全屏固定，只做透明度淡入（不位移），点击关闭
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
        .opacity(this.maskOpacity)
        .onClick(() => {
          this.closeRemarkSheet();
        })

      // 白色面板：顶部圆角16，内容高度自适应，单独从底部滑入
      Column() {
        Row() {
          Blank()
          Text('收货备注')
            .fontSize(16)
            .fontColor($r('[module_base].color.txt_color'))
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          Text('✕')
            .fontSize(16)
            .fontColor($r('[module_base].color.txt_color_999'))
            .onClick(() => {
              this.closeRemarkSheet();
            })
        }
        .width('100%')
        .padding({
          left: 16,
          right: 16,
          top: 12,
          bottom: 8
        })

        TextArea({ text: $$this.remark, placeholder: '可以设置该地址的收货备注，如：放前台/放门口' })
          .width('100%')
          .height(120)
          .fontSize(14)
          .placeholderColor($r('[module_base].color.txt_color_999'))
          .backgroundColor($r('[module_base].color.white_f6'))
          .borderRadius(8)
          .padding(12)
          .margin({ left: 16, right: 16 })

        Stack() {
          Text('保存')
            .fontSize(16)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
        }
        .width('80%')
        .height(44)
        .borderRadius(22)
        .linearGradient({
          angle: 90,
          colors: [
            ['#01c335', 0.0],
            ['#019c2a', 1.0],
          ]
        })
        .margin({ top: 20, bottom: 20 })
        .onClick(() => {
          this.closeRemarkSheet();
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

  /** 关闭备注弹层：蒙层淡出、面板下滑，动画结束后销毁 */
  private closeRemarkSheet(): void {
    animateTo({
      duration: 200,
      curve: Curve.EaseIn,
      onFinish: () => {
        this.showRemarkSheet = false;
      }
    }, () => {
      this.maskOpacity = 0;
      this.panelOffset = MyApp.Size.screenHeight;
    });
  }
}
