import { CartInfo, CartItem } from 'module_base/src/main/ets/bean/CartBean';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { AddCartButtonView } from 'module_base/src/main/ets/view/AddCartButtonView';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { AddressBean, CartMockData } from '../bean/MockData';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { promptAction, router } from '@kit.ArkUI';

/**
 * @author weioule
 * @date 2025-11-05
 * 确认订单页（叮咚买菜样式）
 * 数据联动：@StorageProp('cartInfo') 单向订阅全局购物车，商品/金额全部取自 CartManager 勾选数据
 */
@Entry
@Component
export struct ConfirmOrderPage {
  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  @State addresses: AddressBean[] = CartMockData.getMockAddresses();
  @State selectedAddress: AddressBean = CartMockData.getMockAddresses()[0];
  @State deliveryTime: string = '';
  @State showAddressSheet: boolean = false;
  @State showTimeSheet: boolean = false;
  @State showItemsSheet: boolean = false;
  /** 收货备注半模态 */
  @State showRemarkSheet: boolean = false;
  @State riderCallAllow: boolean = true;
  @State riderKnockAllow: boolean = true;
  @State leaveAtPlace: boolean = true;
  @State leavePlace: string = '放家门口';
  @State outOfStockWay: string = '与我电话沟通';
  @State remarkText: string = '';
  private leavePlaces: string[] =
    ['放家门口', '放门把手', '放门卫室', '放自提点', '放外卖存放桌', '放外卖取餐架', '放单元楼一楼大堂'];
  private outOfStockWays: string[] = ['与我电话沟通', '直接退款', '换同类商品'];
  @State selectedDateIndex: number = 0;
  /** 地址卡片是否已滚出可视区（滚出后标题栏切换为地址） */
  @State addressSticky: boolean = false;
  private contentScroller: Scroller = new Scroller();
  /** 标题切换为地址的滚动阈值：渐变上边距2 + 卡片上边距10 + 地址行 + 姓名电话行滚出（约 2+10+12+24+18+12） */
  private static readonly ADDRESS_STICKY_THRESHOLD: number = 78;
  @State payMethod: number = 1; // 0 支付宝 1 抖音免密支付
  @State useBalance: boolean = true;
  private dates: string[] = ['今天', '明天 11月06日'];
  private alongsideList: Commodity[] = CartMockData.getAlongsideCommodities();

  /** 两位数字格式化 */
  private fmtTime(d: Date): string {
    let h = d.getHours();
    let m = d.getMinutes();
    return (h < 10 ? '0' + h : '' + h) + ':' + (m < 10 ? '0' + m : '' + m);
  }

  /** 今天的时段：按当前时间动态生成，尽快送达=当前时间+10~20分钟，后续每30分钟一段到21:30 */
  private buildTodaySlots(): string[] {
    let now = new Date();
    let slots: string[] = ['尽快送达（' + this.fmtTime(new Date(now.getTime() + 10 * 60000)) + '-' +
      this.fmtTime(new Date(now.getTime() + 20 * 60000)) + '）'];
    // 后续时段从下一个整半点开始
    let start = new Date(now);
    if (now.getMinutes() < 30) {
      start.setMinutes(30, 0, 0);
    } else {
      start.setHours(start.getHours() + 1, 0, 0, 0);
    }
    while (start.getHours() < 22) {
      let end = new Date(start.getTime() + 30 * 60000);
      slots.push(this.fmtTime(start) + '-' + this.fmtTime(end));
      start = end;
    }
    return slots;
  }

  /** 明天的时段：08:00 起每 30 分钟一段，到 22:00 */
  private buildTomorrowSlots(): string[] {
    let slots: string[] = [];
    let start = new Date();
    start.setHours(8, 0, 0, 0);
    while (start.getHours() < 22) {
      let end = new Date(start.getTime() + 30 * 60000);
      slots.push(this.fmtTime(start) + '-' + this.fmtTime(end));
      start = end;
    }
    return slots;
  }

  /** 当前选中日期的时段列表 */
  private currentTimeSlots(): string[] {
    return this.selectedDateIndex === 0 ? this.buildTodaySlots() : this.buildTomorrowSlots();
  }

  aboutToAppear(): void {
    StatusBarUtils.setStatusBarTextColor(MyApp.AppUtil.context, StatusBarContentColor.WHITE);
    // 默认选中今天第一个时段（尽快送达，按当前时间动态生成）
    this.deliveryTime = this.buildTodaySlots()[0];
  }

  /** 从添加地址页返回时刷新地址列表（新增地址写入 AppStorage('addressList')） */
  onPageShow(): void {
    let list = AppStorage.get('addressList') as AddressBean[];
    if (list && list.length > 0) {
      this.addresses = list;
      // 新增的默认地址优先展示
      for (let i = 0; i < list.length; i++) {
        if (list[i].isDefault) {
          this.selectedAddress = list[i];
          break;
        }
      }
    }
  }

  /** 包装费 */
  private packageFee(): number {
    return this.cartInfo.selectedItemCount > 0 ? 0.6 : 0;
  }

  /** 配送费 */
  private deliveryFee(): number {
    if (this.cartInfo.selectedItemCount === 0) {
      return 0;
    }
    return this.cartInfo.totalAmount >= this.cartInfo.freeDeliveryThreshold ? 0 : this.cartInfo.deliveryFee;
  }

  /** 满减优惠 */
  private reduction(): number {
    let r = this.cartInfo.currentFullReduction;
    return r !== null ? r.reductionAmount : 0;
  }

  /** 余额抵扣 */
  private balanceDeduction(): number {
    return this.useBalance ? 0.36 : 0;
  }

  /** 待支付金额 */
  private payAmount(): number {
    let pay = this.cartInfo.totalAmount - this.reduction() + this.packageFee() + this.deliveryFee()
      - this.balanceDeduction();
    return pay > 0 ? pay : 0;
  }

  /** 已优惠金额（满减 + 余额抵扣） */
  private savedAmount(): number {
    return this.reduction() + this.balanceDeduction();
  }

  /** 划线原价总额 */
  private oldTotalAmount(): number {
    let total = 0;
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      let item = this.cartInfo.cartItems[i];
      if (item.checked) {
        total += (item.oldPrice > item.price ? item.oldPrice : item.price) * item.quantity;
      }
    }
    return total;
  }

  build() {
    Column() {
      // 标题栏：纯色绿（地址滚出后切换为地址，对齐设计图）
      Column() {
        Row() {
          Image($r('app.media.ic_back'))
            .width(22)
            .height(22)
            .fillColor(Color.White)
            .onClick(() => {
              router.back();
            })

          Blank()

          if (this.addressSticky) {
            // 吸顶标题 = 定位点 + 地址
            Row() {
              Stack() {
                Circle()
                  .width(12)
                  .height(12)
                  .fill(Color.White)
                Circle()
                  .width(5)
                  .height(5)
                  .fill('#01c335')
              }
              .width(12)
              .height(12)

              Text(this.selectedAddress.address)
                .fontSize(15)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Medium)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ left: 4 })
                .constraintSize({ maxWidth: 220 })
            }
          } else {
            Text('确认订单')
              .fontSize(17)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Medium)
          }

          Blank()

          // 占位保持标题居中
          Column().width(22).height(22)
        }
        .width('100%')
        .height(44)
        .padding({ left: 14, right: 14 })
      }
      .width('100%')
      .padding({ top: MyApp.Size.statusBar })
      .backgroundColor('#01c335')

      // 内容区（地址卡片随内容一起滚动，滚出后标题切换为地址）
      Scroll(this.contentScroller) {
        Column() {
          // 地址模块：渐变背景通栏无左右边距（对齐真实 APP），白色卡片自身留左右边距
          Column() {
            this.AddressCard()
          }
          .width('100%')
          .padding({
            left: 10,
            right: 10,
            top: 0,
            bottom: 0
          })
          .linearGradient({
            angle: 180,
            colors: [
              ['#01c335', 0.0],
              // 绿色保持到 55% 再开始褪：滚动时标题栏下沿始终是绿色对绿色，看不出分界线
              ['#019c2a', 0.55],
              [$r('[module_base].color.bg_color'), 1.0],
            ]
          })

          // 其余卡片：左右外边距统一由容器 padding 实现
          Column() {
            // 送达时间 + 商品缩略图
            this.DeliveryCard()

            // 顺手买一件
            this.AlongsideCard()

            // 费用明细
            this.FeeCard()

            // 支付方式
            this.PaymentCard()

            // 安心保障
            this.AssuranceCard()

            Blank().height(16)
          }
          .width('100%')
          // 左右外边距统一放在内容容器上（卡片 width 100% + margin 在 Scroll 里会被撑出可视区）
          .padding({ left: 10, right: 10 })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
      .edgeEffect(EdgeEffect.None)
      .onDidScroll(() => {
        this.addressSticky =
          this.contentScroller.currentOffset().yOffset > ConfirmOrderPage.ADDRESS_STICKY_THRESHOLD;
      })

      // 底部支付栏
      this.PayBar()
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('[module_base].color.bg_color'))
    // 同一组件绑定多个 bindSheet 不稳定（后绑定的不弹窗），三个半模态分散到不同容器：
    // 地址选择挂在根容器上；送达时间/商品清单分别挂在对应卡片/行上
    .bindSheet($$this.showAddressSheet, this.AddressSheet(), {
      height: SheetSize.MEDIUM,
      showClose: false
    })
  }

  /** 地址卡片 */
  @Builder
  AddressCard() {
    Column() {
      // 地址行
      Row() {
        Column() {
          Row() {
            Text(this.selectedAddress.address)
              .fontSize(17)
              .fontColor($r('[module_base].color.txt_color'))
              .fontWeight(FontWeight.Bold)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)

            if (this.selectedAddress.isDefault) {
              Text('默认')
                .fontSize(9)
                .fontColor(Color.White)
                .backgroundColor($r('[module_base].color.green_color'))
                .padding({
                  left: 4,
                  right: 4,
                  top: 1,
                  bottom: 1
                })
                .borderRadius(3)
                .margin({ left: 4 })
            }
            if (this.selectedAddress.isCommon) {
              Text('常用')
                .fontSize(9)
                .fontColor('#b8860b')
                .backgroundColor('#fff8dc')
                .padding({
                  left: 4,
                  right: 4,
                  top: 1,
                  bottom: 1
                })
                .borderRadius(3)
                .margin({ left: 4 })
            }
            if (this.selectedAddress.tag.length > 0) {
              Text(this.selectedAddress.tag)
                .fontSize(9)
                .fontColor($r('[module_base].color.green_color'))
                .backgroundColor('#e8f5e9')
                .padding({
                  left: 4,
                  right: 4,
                  top: 1,
                  bottom: 1
                })
                .borderRadius(3)
                .margin({ left: 4 })
            }
          }
          .width('100%')

          Text(`${this.selectedAddress.name} ${this.selectedAddress.phone}`)
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color_666'))
            .margin({ top: 6 })
            .width('100%')
        }
        .layoutWeight(1)

        Text('>')
          .fontSize(16)
          .fontColor($r('[module_base].color.txt_color_999'))
          .margin({ left: 8 })
      }
      .width('100%')
      .padding({
        left: 14,
        right: 14,
        top: 14,
        bottom: 10
      })
      .onClick(() => {
        this.showAddressSheet = true;
      })

      Divider().color($r('[module_base].color.line_gray')).strokeWidth(0.5).margin({ left: 14, right: 14 })

      // 收货备注
      Row() {
        Text('收货备注')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))

        Text(this.selectedAddress.remark.length > 0 ? this.selectedAddress.remark : '请选择地址后可查看收货备注')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_999'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .textAlign(TextAlign.End)
          .layoutWeight(1)
          .margin({ left: 12 })

        Text(' >')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_999'))
      }
      .width('100%')
      .padding({
        left: 14,
        right: 14,
        top: 12,
        bottom: 12
      })
      .onClick(() => {
        this.showRemarkSheet = true;
      })
      // 收货备注半模态挂在备注行上，避免与根容器的地址选择 bindSheet 冲突
      .bindSheet($$this.showRemarkSheet, this.RemarkSheet(), {
        height: SheetSize.FIT_CONTENT,
        showClose: false
      })
    }
    .width('100%')
    .margin({ top: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /** 送达时间 + 商品缩略图卡片 */
  @Builder
  DeliveryCard() {
    Column() {
      // 送达时间
      Row() {
        Text('送达时间')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))

        Blank()

        Text(this.deliveryTime)
          .fontSize(14)
          .fontColor($r('[module_base].color.green_color'))
          .fontWeight(FontWeight.Medium)

        Text(' >')
          .fontSize(14)
          .fontColor($r('[module_base].color.green_color'))
      }
      .width('100%')
      .padding({
        left: 14,
        right: 14,
        top: 14,
        bottom: 12
      })
      .onClick(() => {
        this.showTimeSheet = true;
      })

      // 商品缩略图
      Row() {
        ForEach(this.getCheckedItems(), (item: CartItem) => {
          Stack({ alignContent: Alignment.BottomEnd }) {
            Image(item.commodityPic)
              .width(56)
              .height(56)
              .borderRadius(8)
              .objectFit(ImageFit.Cover)
              .backgroundColor($r('[module_base].color.white_f6'))

            Text(`x${item.quantity}`)
              .fontSize(9)
              .fontColor(Color.White)
              .backgroundColor('#80000000')
              .padding({
                left: 4,
                right: 4,
                top: 1,
                bottom: 1
              })
              .borderRadius({ topLeft: 8, bottomRight: 8 })
          }
          .width(56)
          .height(56)
          .margin({ right: 8 })
        }, (item: CartItem) => `${item.commodityId}_${item.quantity}_${item.checked}`)

        Blank()

        Text(`共${this.cartInfo.totalCount}件`)
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_666'))
        Text(' >')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_999'))
      }
      .width('100%')
      .padding({ left: 14, right: 14, bottom: 14 })
      .onClick(() => {
        this.showItemsSheet = true;
      })
      // 商品清单半模态挂在这一行上（避免与根容器其他 bindSheet 冲突）
      .bindSheet($$this.showItemsSheet, this.ItemsSheet(), {
        height: SheetSize.MEDIUM,
        showClose: false
      })
    }
    .width('100%')
    .margin({ top: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    // 送达时间半模态挂在卡片上（避免与根容器其他 bindSheet 冲突）
    .bindSheet($$this.showTimeSheet, this.TimeSheet(), {
      height: SheetSize.MEDIUM,
      showClose: false
    })
  }

  /** 顺手买一件 */
  @Builder
  AlongsideCard() {
    Column() {
      Text('顺手买一件')
        .fontSize(15)
        .fontColor($r('[module_base].color.txt_color'))
        .fontWeight(FontWeight.Medium)
        .width('100%')
        .padding({ left: 14, top: 14, bottom: 10 })

      Scroll() {
        Row() {
          ForEach(this.alongsideList, (commodity: Commodity) => {
            Column() {
              Image(commodity.commodityPic)
                .width(100)
                .height(100)
                .borderRadius(8)
                .objectFit(ImageFit.Cover)
                .backgroundColor($r('[module_base].color.white_f6'))

              if (commodity.discountTag.length > 0) {
                Text(commodity.discountTag)
                  .fontSize(8)
                  .fontColor($r('[module_base].color.red_color'))
                  .backgroundColor('#ffe4e1')
                  .padding({
                    left: 3,
                    right: 3,
                    top: 1,
                    bottom: 1
                  })
                  .borderRadius(3)
                  .margin({ top: 4 })
              }

              Text(commodity.commodityName)
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color'))
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 3 })
                .width('100%')

              Row() {
                Text('¥' + MoneyUtils.formattedAmount(commodity.price))
                  .fontSize(13)
                  .fontColor($r('[module_base].color.red_color'))
                  .fontWeight(FontWeight.Bold)

                if (commodity.oldPrice > commodity.price) {
                  Text('¥' + MoneyUtils.formattedAmount(commodity.oldPrice))
                    .fontSize(9)
                    .fontColor($r('[module_base].color.txt_color_999'))
                    .decoration({
                      color: $r('[module_base].color.txt_color_999'),
                      type: TextDecorationType.LineThrough
                    })
                    .margin({ left: 2 })
                }

                Blank()

                AddCartButtonView({ commodity: commodity })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .margin({ top: 3 })
            }
            .width(110)
            .padding(5)
            .alignItems(HorizontalAlign.Start)
          }, (commodity: Commodity) => commodity.commodityId)
        }
        .padding({ left: 9, right: 9, bottom: 12 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
    }
    .width('100%')
    .margin({ top: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /** 费用明细卡片 */
  @Builder
  FeeCard() {
    Column() {
      // 商品金额
      Row() {
        Text('商品金额')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))
        Text(` 共${this.cartInfo.totalCount}件`)
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_999'))

        Blank()

        if (this.oldTotalAmount() > this.cartInfo.totalAmount) {
          Text('¥' + MoneyUtils.formattedAmount(this.oldTotalAmount()))
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_999'))
            .decoration({
              color: $r('[module_base].color.txt_color_999'),
              type: TextDecorationType.LineThrough
            })
            .margin({ right: 4 })
        }
        Text('¥' + MoneyUtils.formattedAmount(this.cartInfo.totalAmount))
          .fontSize(15)
          .fontColor($r('[module_base].color.txt_color'))
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .padding({
        left: 14,
        right: 14,
        top: 14,
        bottom: 6
      })

      // 包装费
      Row() {
        Text('包装费')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))

        Blank()

        Text('¥' + MoneyUtils.formattedAmount(this.packageFee()))
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 6 })

      Row() {
        Text('基础包装费')
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_999'))

        Blank()

        Text('¥' + MoneyUtils.formattedAmount(this.packageFee()))
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_999'))
      }
      .width('100%')
      .padding({
        left: 14,
        right: 14,
        top: 4,
        bottom: 6
      })

      // 配送费
      Row() {
        Text('配送费')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))

        if (this.deliveryFee() === 0) {
          Text(' 满39元已免基础配送费')
            .fontSize(10)
            .fontColor($r('[module_base].color.green_color'))
            .backgroundColor('#e8f5e9')
            .padding({
              left: 4,
              right: 4,
              top: 1,
              bottom: 1
            })
            .borderRadius(3)
        }

        Blank()

        if (this.deliveryFee() === 0) {
          Text('¥' + MoneyUtils.formattedAmount(this.cartInfo.deliveryFee))
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_999'))
            .decoration({
              color: $r('[module_base].color.txt_color_999'),
              type: TextDecorationType.LineThrough
            })
            .margin({ right: 4 })
          Text('¥0')
            .fontSize(14)
            .fontColor($r('[module_base].color.txt_color'))
            .fontWeight(FontWeight.Bold)
        } else {
          Text('¥' + MoneyUtils.formattedAmount(this.deliveryFee()))
            .fontSize(14)
            .fontColor($r('[module_base].color.txt_color'))
            .fontWeight(FontWeight.Bold)
        }
      }
      .width('100%')
      .padding({
        left: 14,
        right: 14,
        top: 6,
        bottom: 6
      })

      // 优惠券
      Row() {
        Text('优惠券')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))

        Blank()

        Text('共2张，0张可用 >')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_999'))
      }
      .width('100%')
      .padding({
        left: 14,
        right: 14,
        top: 6,
        bottom: 6
      })
      .onClick(() => {
        ToastUtil.show('优惠券功能开发中...');
      })

      // 余额抵扣
      Row() {
        Text('余额')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))

        Blank()

        Text('用礼品卡抵扣')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_666'))
        Text('¥0.36')
          .fontSize(13)
          .fontColor($r('[module_base].color.red_color'))
          .fontWeight(FontWeight.Bold)

        Toggle({ type: ToggleType.Switch, isOn: this.useBalance })
          .selectedColor($r('[module_base].color.green_color'))
          .width(40)
          .height(22)
          .margin({ left: 8 })
          .onChange((isOn: boolean) => {
            this.useBalance = isOn;
          })
      }
      .width('100%')
      .padding({
        left: 14,
        right: 14,
        top: 6,
        bottom: 14
      })
    }
    .width('100%')
    .margin({ top: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /** 支付方式卡片 */
  @Builder
  PaymentCard() {
    Column() {
      // 支付宝支付
      Row() {
        Stack() {
          Text('支')
            .fontSize(13)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
        }
        .width(24)
        .height(24)
        .borderRadius(12)
        .backgroundColor('#1677ff')

        Column() {
          Text('支付宝支付')
            .fontSize(15)
            .fontColor($r('[module_base].color.txt_color'))
          Text('本单立减最高8.88')
            .fontSize(10)
            .fontColor($r('[module_base].color.red_color'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 10 })
        .layoutWeight(1)

        this.PayRadio(0)
      }
      .width('100%')
      .padding({
        left: 14,
        right: 14,
        top: 12,
        bottom: 12
      })

      // 抖音免密支付
      Row() {
        Stack() {
          Text('d')
            .fontSize(13)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
        }
        .width(24)
        .height(24)
        .borderRadius(12)
        .backgroundColor(Color.Black)

        Column() {
          Row() {
            Text('抖音免密支付')
              .fontSize(15)
              .fontColor($r('[module_base].color.txt_color'))
            Text(' 切换普通支付 >')
              .fontSize(11)
              .fontColor($r('[module_base].color.green_color'))
          }

          Text('至高立减18.88元，节日特惠')
            .fontSize(10)
            .fontColor($r('[module_base].color.red_color'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 10 })
        .layoutWeight(1)

        this.PayRadio(1)
      }
      .width('100%')
      .padding({
        left: 14,
        right: 14,
        top: 4,
        bottom: 12
      })

      Text('微信支付等更多支付方式 ⌄')
        .fontSize(12)
        .fontColor($r('[module_base].color.txt_color_999'))
        .width('100%')
        .textAlign(TextAlign.Center)
        .padding({ bottom: 12 })
    }
    .width('100%')
    .margin({ top: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /** 支付方式单选圈 */
  @Builder
  PayRadio(index: number) {
    Stack() {
      if (this.payMethod === index) {
        Stack()
          .width(20)
          .height(20)
          .borderRadius(10)
          .linearGradient({
            angle: 90,
            colors: [
              ['#01c335', 0.0],
              ['#019c2a', 1.0],
            ]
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
          .border({
            width: 1,
            color: $r('[module_base].color.line_gray'),
            radius: 10
          })
      }
    }
    .width(20)
    .height(20)
    .onClick(() => {
      this.payMethod = index;
    })
  }

  /** 安心保障卡片 */
  @Builder
  AssuranceCard() {
    Column() {
      Text('安心保障')
        .fontSize(15)
        .fontColor($r('[module_base].color.txt_color'))
        .fontWeight(FontWeight.Medium)
        .width('100%')
        .padding({ left: 14, top: 14, bottom: 10 })

      this.AssuranceRow('L', '超时补偿', '订单超时30分钟，最低补偿10元无门槛券（恶劣天气等不可控情形导致超时除外）')
      this.AssuranceRow('退', '缺重退款', '分拣时如商品实际重量不足，按缺重比例自动退款')
      this.AssuranceRow('保', '安心退换', '商品质量问题支持退换货')
    }
    .width('100%')
    .margin({ top: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    .padding({ bottom: 14 })
  }

  /** 安心保障行 */
  @Builder
  AssuranceRow(icon: string, title: string, desc: string) {
    Row() {
      Stack() {
        Text(icon)
          .fontSize(9)
          .fontColor(Color.White)
      }
      .width(16)
      .height(16)
      .borderRadius(4)
      .backgroundColor($r('[module_base].color.green_color'))

      Column() {
        Text(title)
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color'))
          .fontWeight(FontWeight.Medium)
          .width('100%')
        Text(desc)
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_999'))
          .margin({ top: 2 })
          .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 8 })
    }
    .width('100%')
    .padding({
      left: 14,
      right: 14,
      top: 4,
      bottom: 4
    })
  }

  /** 底部支付栏 */
  @Builder
  PayBar() {
    Row() {
      Column() {
        Row() {
          Text('待支付 ')
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_666'))
          Text('¥' + MoneyUtils.formattedAmount(this.payAmount()))
            .fontSize(22)
            .fontColor($r('[module_base].color.red_color'))
            .fontWeight(FontWeight.Bold)
        }
        .alignItems(VerticalAlign.Bottom)

        Text(`已优惠 ¥${MoneyUtils.formattedAmount(this.savedAmount())}`)
          .fontSize(10)
          .fontColor($r('[module_base].color.txt_color_999'))
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16 })

      Blank()

      Stack() {
        Text('立即支付')
          .fontSize(16)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
      }
      .width(130)
      .height(46)
      .borderRadius(23)
      .linearGradient({
        angle: 90,
        colors: [
          ['#ff6b35', 0.0],
          ['#ff4444', 1.0],
        ]
      })
      .margin({ right: 12 })
      .opacity(this.cartInfo.selectedItemCount > 0 ? 1 : 0.5)
      .onClick(() => {
        this.onPayClick();
      })
    }
    .width('100%')
    .height(64)
    .backgroundColor(Color.White)
    .alignItems(VerticalAlign.Center)
    .border({
      width: { top: 0.5 },
      color: $r('[module_base].color.line_gray')
    })
  }

  /** 地址选择半模态 */
  @Builder
  AddressSheet() {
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
            this.showAddressSheet = false;
          })
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 16,
        bottom: 12
      })

      // 地址列表
      List() {
        ForEach(this.addresses, (addr: AddressBean) => {
          ListItem() {
            Row() {
              // 单选圈
              Stack() {
                if (this.selectedAddress.id === addr.id) {
                  Stack()
                    .width(20)
                    .height(20)
                    .borderRadius(10)
                    .linearGradient({
                      angle: 90,
                      colors: [
                        ['#01c335', 0.0],
                        ['#019c2a', 1.0],
                      ]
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
                    .border({
                      width: 1,
                      color: $r('[module_base].color.line_gray'),
                      radius: 10
                    })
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
                      .padding({
                        left: 4,
                        right: 4,
                        top: 1,
                        bottom: 1
                      })
                      .borderRadius(3)
                      .margin({ right: 4 })
                  }
                  if (addr.isCommon) {
                    Text('常用')
                      .fontSize(9)
                      .fontColor('#b8860b')
                      .backgroundColor('#fff8dc')
                      .padding({
                        left: 4,
                        right: 4,
                        top: 1,
                        bottom: 1
                      })
                      .borderRadius(3)
                      .margin({ right: 4 })
                  }
                  if (addr.tag.length > 0) {
                    Text(addr.tag)
                      .fontSize(9)
                      .fontColor($r('[module_base].color.green_color'))
                      .backgroundColor('#e8f5e9')
                      .padding({
                        left: 4,
                        right: 4,
                        top: 1,
                        bottom: 1
                      })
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
            .padding({
              left: 16,
              right: 16,
              top: 12,
              bottom: 12
            })
            .onClick(() => {
              this.selectedAddress = addr;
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
        colors: [
          ['#01c335', 0.0],
          ['#019c2a', 1.0],
        ]
      })
      .margin({ top: 10, bottom: 20 })
      .onClick(() => {
        this.showAddressSheet = false;
        AppRouter.toAddAddressPage();
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }

  /** 收货备注半模态（图 IMG_0912 样式） */
  @Builder
  RemarkSheet() {
    Column() {
      // 标题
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
            this.showRemarkSheet = false;
          })
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 12,
        bottom: 8
      })

      // 当前地址
      Row() {
        Text('◎')
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_999'))
          .margin({ right: 4 })
        Text(this.selectedAddress.address)
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_999'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ bottom: 8 })

      Scroll() {
        Column() {
          // 骑手电话联系
          Row() {
            Text('骑手电话联系')
              .fontSize(14)
              .fontColor($r('[module_base].color.txt_color'))
              .layoutWeight(1)
            Text('允许')
              .fontSize(13)
              .fontColor(
                this.riderCallAllow ? $r('[module_base].color.green_color') : $r('[module_base].color.txt_color_666'))
              .backgroundColor(this.riderCallAllow ? '#e8f5e9' : $r('[module_base].color.white_f6'))
              .padding({
                left: 14,
                right: 14,
                top: 6,
                bottom: 6
              })
              .borderRadius(15)
              .margin({ left: 10 })
              .onClick(() => {
                this.riderCallAllow = true;
              })
            Text('不允许')
              .fontSize(13)
              .fontColor(
                !this.riderCallAllow ? $r('[module_base].color.green_color') : $r('[module_base].color.txt_color_666'))
              .backgroundColor(!this.riderCallAllow ? '#e8f5e9' : $r('[module_base].color.white_f6'))
              .padding({
                left: 14,
                right: 14,
                top: 6,
                bottom: 6
              })
              .borderRadius(15)
              .margin({ left: 10 })
              .onClick(() => {
                this.riderCallAllow = false;
              })
          }
          .width('100%')
          .margin({ top: 8 })

          // 骑手敲门/按门铃
          Row() {
            Text('骑手敲门/按门铃')
              .fontSize(14)
              .fontColor($r('[module_base].color.txt_color'))
              .layoutWeight(1)
            Text('允许')
              .fontSize(13)
              .fontColor(
                this.riderKnockAllow ? $r('[module_base].color.green_color') : $r('[module_base].color.txt_color_666'))
              .backgroundColor(this.riderKnockAllow ? '#e8f5e9' : $r('[module_base].color.white_f6'))
              .padding({
                left: 14,
                right: 14,
                top: 6,
                bottom: 6
              })
              .borderRadius(15)
              .margin({ left: 10 })
              .onClick(() => {
                this.riderKnockAllow = true;
              })
            Text('不允许')
              .fontSize(13)
              .fontColor(
                !this.riderKnockAllow ? $r('[module_base].color.green_color') : $r('[module_base].color.txt_color_666'))
              .backgroundColor(!this.riderKnockAllow ? '#e8f5e9' : $r('[module_base].color.white_f6'))
              .padding({
                left: 14,
                right: 14,
                top: 6,
                bottom: 6
              })
              .borderRadius(15)
              .margin({ left: 10 })
              .onClick(() => {
                this.riderKnockAllow = false;
              })
          }
          .width('100%')
          .margin({ top: 16 })

          // 联系不上我时放指定位置
          Row() {
            Text('联系不上我时放指定位置')
              .fontSize(14)
              .fontColor($r('[module_base].color.txt_color'))
              .fontWeight(FontWeight.Medium)
            Text(' ⓘ')
              .fontSize(13)
              .fontColor($r('[module_base].color.txt_color_999'))
            Blank()
            Toggle({ type: ToggleType.Switch, isOn: $$this.leaveAtPlace })
              .selectedColor($r('[module_base].color.green_color'))
          }
          .width('100%')
          .margin({ top: 16 })

          // 指定位置选项
          if (this.leaveAtPlace) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.leavePlaces, (place: string) => {
                Text(place)
                  .fontSize(13)
                  .fontColor(this.leavePlace === place ?
                    $r('[module_base].color.green_color') : $r('[module_base].color.txt_color'))
                  .backgroundColor(this.leavePlace === place ? '#e8f5e9' :
                    $r('[module_base].color.white_f6'))
                  .padding({
                    left: 12,
                    right: 12,
                    top: 6,
                    bottom: 6
                  })
                  .borderRadius(6)
                  .margin({ right: 10, top: 10 })
                  .onClick(() => {
                    this.leavePlace = place;
                  })
              }, (place: string) => place)
            }
            .width('100%')
          }

          // 如遇缺货
          Row() {
            Text('如遇缺货')
              .fontSize(14)
              .fontColor($r('[module_base].color.txt_color'))
              .layoutWeight(1)
            Text(this.outOfStockWay + ' >')
              .fontSize(13)
              .fontColor($r('[module_base].color.txt_color'))
              .bindMenu([
                {
                  value: this.outOfStockWays[0], action: () => {
                  this.outOfStockWay = this.outOfStockWays[0];
                }
                },
                {
                  value: this.outOfStockWays[1], action: () => {
                  this.outOfStockWay = this.outOfStockWays[1];
                }
                },
                {
                  value: this.outOfStockWays[2], action: () => {
                  this.outOfStockWay = this.outOfStockWays[2];
                }
                }
              ])
          }
          .width('100%')
          .margin({ top: 20 })

          // 其他收货说明
          Row() {
            Text('其他收货说明')
              .fontSize(14)
              .fontColor($r('[module_base].color.txt_color'))
              .layoutWeight(1)
            Text('仅用于本次订单 >')
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_999'))
          }
          .width('100%')
          .margin({ top: 20 })

          Stack({ alignContent: Alignment.BottomEnd }) {
            TextArea({ text: $$this.remarkText, placeholder: '可以告诉我们您的特殊需求' })
              .width('100%')
              .height(140)
              .fontSize(13)
              .placeholderFont({ size: 13 })
              .placeholderColor($r('[module_base].color.txt_color_999'))
              .backgroundColor($r('[module_base].color.white_f6'))
              .borderRadius(8)
              .maxLength(200)
              .padding(12)
            Text(`${this.remarkText.length}/200`)
              .fontSize(11)
              .fontColor($r('[module_base].color.txt_color_999'))
              .margin({ right: 10, bottom: 8 })
          }
          .width('100%')
          .margin({ top: 10 })

          Text('ⓘ 若您对配送、商品等有特别要求，我们会尽力配合，可能会存在不能满足的情况，敬请谅解')
            .fontSize(11)
            .fontColor($r('[module_base].color.txt_color_999'))
            .width('100%')
            .margin({ top: 10 })

          Text('ⓘ 除"其他收货说明"外其他修改将默认应用于当前地址')
            .fontSize(11)
            .fontColor($r('[module_base].color.txt_color_999'))
            .width('100%')
            .margin({ top: 6 })
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 6 })
      }
      .width('100%')
      .scrollBar(BarState.Off)

      // 保存按钮
      Stack() {
        Text('保存')
          .fontSize(16)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
      }
      .width('90%')
      .height(46)
      .borderRadius(23)
      .linearGradient({
        angle: 90,
        colors: [
          ['#01c335', 0.0],
          ['#019c2a', 1.0],
        ]
      })
      .margin({ top: 10, bottom: 16 })
      .onClick(() => {
        // 保存备注到当前地址（优先使用填写的说明，否则汇总偏好设置）
        let remark = this.remarkText.trim();
        if (remark.length === 0) {
          remark = (this.riderCallAllow ? '电话联系' : '勿电话联系') + '；' +
            (this.riderKnockAllow ? '可敲门' : '勿敲门') +
            (this.leaveAtPlace ? '；联系不上' + this.leavePlace : '');
        }
        this.selectedAddress.remark = remark;
        // 同步到地址列表
        for (let i = 0; i < this.addresses.length; i++) {
          if (this.addresses[i].id === this.selectedAddress.id) {
            this.addresses[i].remark = remark;
            break;
          }
        }
        // AddressBean 未加 @Observed，字段修改不触发刷新，重赋新实例驱动 UI 更新
        let updated = new AddressBean();
        updated.id = this.selectedAddress.id;
        updated.address = this.selectedAddress.address;
        updated.name = this.selectedAddress.name;
        updated.phone = this.selectedAddress.phone;
        updated.remark = this.selectedAddress.remark;
        updated.tag = this.selectedAddress.tag;
        updated.isDefault = this.selectedAddress.isDefault;
        updated.isCommon = this.selectedAddress.isCommon;
        this.selectedAddress = updated;
        this.showRemarkSheet = false;
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
  }

  /** 送达时间选择半模态 */
  @Builder
  TimeSheet() {
    Column() {
      // 标题
      Row() {
        Blank()
        Text('选择送达时间')
          .fontSize(16)
          .fontColor($r('[module_base].color.txt_color'))
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text('✕')
          .fontSize(16)
          .fontColor($r('[module_base].color.txt_color_999'))
          .onClick(() => {
            this.showTimeSheet = false;
          })
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 16,
        bottom: 12
      })

      // 提示条
      Text('本单含仅今日可送商品，如选明日配送，需要拆分包裹或移除仅今日商品')
        .fontSize(11)
        .fontColor('#b8860b')
        .backgroundColor('#fff8dc')
        .padding({
          left: 12,
          right: 12,
          top: 8,
          bottom: 8
        })
        .width('100%')

      Row() {
        // 日期列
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
                // 切换日期后时段列表同步更换，已选时间跨天不保留
                this.deliveryTime = '';
              })
          }, (date: string) => date)
        }
        .width(110)
        .height('100%')
        .backgroundColor($r('[module_base].color.white_f6'))

        // 时间列
        List() {
          ForEach(this.currentTimeSlots(), (time: string) => {
            ListItem() {
              Row() {
                Text(time)
                  .fontSize(14)
                  .fontColor(this.deliveryTime === time ?
                    $r('[module_base].color.green_color') : $r('[module_base].color.txt_color'))
                  .fontWeight(this.deliveryTime === time ? FontWeight.Medium : FontWeight.Regular)
                  .layoutWeight(1)

                if (this.deliveryTime === time) {
                  Text('✓')
                    .fontSize(14)
                    .fontColor($r('[module_base].color.green_color'))
                    .fontWeight(FontWeight.Bold)
                }
              }
              .width('100%')
              .padding({
                left: 20,
                right: 20,
                top: 16,
                bottom: 16
              })
              .onClick(() => {
                this.deliveryTime = time;
                this.showTimeSheet = false;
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
    .height('100%')
    .backgroundColor(Color.White)
  }

  /** 商品明细半模态 */
  @Builder
  ItemsSheet() {
    Column() {
      // 标题
      Row() {
        Blank()
        Text(`共${this.cartInfo.totalCount}件商品`)
          .fontSize(16)
          .fontColor($r('[module_base].color.txt_color'))
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text('✕')
          .fontSize(16)
          .fontColor($r('[module_base].color.txt_color_999'))
          .onClick(() => {
            this.showItemsSheet = false;
          })
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 16,
        bottom: 12
      })

      List() {
        ForEach(this.getCheckedItems(), (item: CartItem) => {
          ListItem() {
            Row() {
              Image(item.commodityPic)
                .width(64)
                .height(64)
                .borderRadius(8)
                .objectFit(ImageFit.Cover)
                .backgroundColor($r('[module_base].color.white_f6'))

              Column() {
                Text(item.commodityName)
                  .fontSize(14)
                  .fontColor($r('[module_base].color.txt_color'))
                  .fontWeight(FontWeight.Medium)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')
                Text(`重量：${item.commoditySpec.length > 0 ? item.commoditySpec : '-'}`)
                  .fontSize(11)
                  .fontColor($r('[module_base].color.txt_color_999'))
                  .margin({ top: 3 })
                  .width('100%')
                Text(`单价：¥${MoneyUtils.formattedAmount(item.price)}`)
                  .fontSize(11)
                  .fontColor($r('[module_base].color.txt_color_999'))
                  .margin({ top: 2 })
                  .width('100%')
                Text(`数量：${item.quantity}${item.commodityUnit.length > 0 ? item.commodityUnit : '件'}`)
                  .fontSize(11)
                  .fontColor($r('[module_base].color.txt_color_999'))
                  .margin({ top: 2 })
                  .width('100%')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .margin({ left: 10 })

              Column() {
                Text('¥' + MoneyUtils.formattedAmount(item.subtotal))
                  .fontSize(15)
                  .fontColor($r('[module_base].color.txt_color'))
                  .fontWeight(FontWeight.Bold)
                if (item.oldPrice > item.price) {
                  Text('¥' + MoneyUtils.formattedAmount(item.oldPrice * item.quantity))
                    .fontSize(10)
                    .fontColor($r('[module_base].color.txt_color_999'))
                    .decoration({
                      color: $r('[module_base].color.txt_color_999'),
                      type: TextDecorationType.LineThrough
                    })
                    .margin({ top: 2 })
                }
              }
              .alignItems(HorizontalAlign.End)
            }
            .width('100%')
            .padding({
              left: 16,
              right: 16,
              top: 10,
              bottom: 10
            })
          }
        }, (item: CartItem) => `${item.commodityId}_${item.quantity}_${item.checked}`)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }

  /** 勾选的购物车商品 */
  private getCheckedItems(): CartItem[] {
    let result: CartItem[] = [];
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      if (this.cartInfo.cartItems[i].checked) {
        result.push(this.cartInfo.cartItems[i]);
      }
    }
    return result;
  }

  /** 立即支付 */
  private onPayClick(): void {
    if (this.cartInfo.selectedItemCount === 0) {
      ToastUtil.show('请选择要支付的商品');
      return;
    }
    promptAction.showDialog({
      title: '确认支付',
      message: `实付 ¥${MoneyUtils.formattedAmount(this.payAmount())}，确认支付吗？`,
      buttons: [
        {
          text: '取消',
          color: '#999999'
        },
        {
          text: '确认支付',
          color: '#ff0000'
        }
      ]
    }).then((result) => {
      if (result.index === 1) {
        // 支付成功：移除已结算商品，联动刷新全 App（购物车页/角标/红点）
        CartManager.removeChecked();
        ToastUtil.show('支付成功');
        router.back();
      }
    });
  }
}
