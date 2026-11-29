import { CartInfo, CartItem } from 'module_base/src/main/ets/bean/CartBean';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { OrderManager } from 'module_base/src/main/ets/common/OrderManager';
import { DeliveryTimeManager } from 'module_base/src/main/ets/common/DeliveryTimeManager';
import { AddressManager } from 'module_base/src/main/ets/common/AddressManager';
import { OrderBean, OrderItem, OrderStatus, OrderStatusEvent, orderStatusText } from 'module_base/src/main/ets/bean/OrderBean';
import { AddCartButtonView } from 'module_base/src/main/ets/view/AddCartButtonView';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { AddressBean, CartMockData } from '../bean/MockData';
import { AddressSelectSheetView } from '../view/AddressSelectSheetView';
import { promptAction, router } from '@kit.ArkUI';

/**
 * @author weioule
 * @date 2025-11-05
 * 确认订单页（项目样式）
 * 数据联动：@StorageProp('cartInfo') 单向订阅全局购物车，商品/金额全部取自 CartManager 勾选数据
 */
@Entry
@Component
export struct ConfirmOrderPage {
  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  /** 收货地址列表（@StorageLink 实时订阅 AppStorage，与首页/购物车页三处联动） */
  @StorageLink(AddressManager.LIST_KEY) addresses: AddressBean[] = [];
  /** 当前选中地址 id（@StorageLink 实时订阅，选中/添加新地址后立即刷新） */
  @StorageLink(AddressManager.SELECTED_ID_KEY) selectedAddressId: string = '';
  @State deliveryTime: string = '';
  @State showAddressSheet: boolean = false;
  @State showTimeSheet: boolean = false;
  @State showItemsSheet: boolean = false;
  // 商品清单弹层：遮罩只做透明度淡入（不位移），面板单独从底部滑入，避免遮罩跟着滑
  @State itemsMaskOpacity: number = 0;
  @State itemsPanelOffset: number = 800;
  private static readonly ITEMS_SHEET_RADIUS: number = 16;

  /** 通用自建弹层状态：同一时间只开一个弹框，所有自建弹框共享这两个变量 */
  @State maskOpacity: number = 0;
  @State panelOffset: number = 800;

  /** 打开自建弹层：先把状态复位到初始值（蒙层全透明、面板在屏外下方），再置位 showXxxSheet=true 触发 onAppear 动画 */
  private openCover(showFlag: 'showAddressSheet' | 'showRemarkSheet' | 'showTimeSheet'): void {
    this.maskOpacity = 0;
    this.panelOffset = MyApp.Size.screenHeight;
    if (showFlag === 'showAddressSheet') {
      this.showAddressSheet = true;
    } else if (showFlag === 'showRemarkSheet') {
      this.showRemarkSheet = true;
    } else {
      this.showTimeSheet = true;
    }
  }

  /** 关闭自建弹层：蒙层淡出、面板下滑，动画结束后把 showXxxSheet 置 false 销毁弹层 */
  private closeCover(showFlag: 'showAddressSheet' | 'showRemarkSheet' | 'showTimeSheet'): void {
    animateTo({
      duration: 200,
      curve: Curve.EaseIn,
      onFinish: () => {
        if (showFlag === 'showAddressSheet') {
          this.showAddressSheet = false;
        } else if (showFlag === 'showRemarkSheet') {
          this.showRemarkSheet = false;
        } else {
          this.showTimeSheet = false;
        }
      }
    }, () => {
      this.maskOpacity = 0;
      this.panelOffset = MyApp.Size.screenHeight;
    });
  }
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
  /** 鲜活角标蓝色（设计图缩略图右上角） */
  private static readonly FRESH_TAG_BLUE: string = '#2b7cff';
  @State payMethod: number = 1; // 0 支付宝 1 抖音免密支付
  @State useBalance: boolean = true;
  private dates: string[] = ['今天', '明天 11月06日'];
  private alongsideList: Commodity[] = CartMockData.getAlongsideCommodities();
  /** 顺手买选中状态：位掩码（第 i 位为 1 表示 alongsideList[i] 已选中），number 基本类型 @State 必触发刷新 */
  @State alongsideMask: number = 0;

  /** 判断某个顺手买商品是否已选中 */
  private isAlongsideSelected(index: number): boolean {
    return (this.alongsideMask & (1 << index)) !== 0;
  }

  /** 顺手买已选件数 */
  private alongsideSelectedCount(): number {
    let count = 0;
    for (let i = 0; i < this.alongsideList.length; i++) {
      if (this.isAlongsideSelected(i)) {
        count++;
      }
    }
    return count;
  }

  /** 切换顺手买商品选中状态：位异或翻转，直接改 number 触发 @State 刷新 */
  private toggleAlongside(index: number): void {
    this.alongsideMask = this.alongsideMask ^ (1 << index);
  }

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
    // 与设计图一致：未选择时显示「请选择送达时间」，用户点击后再选
    // 若用户已在首页「可约xx配送」标签上选过时段，进入页面时自动带上（过期时段由 manager 内部清空）
    let saved = DeliveryTimeManager.loadSelected();
    if (saved) {
      this.selectedDateIndex = saved.dateIndex;
      this.deliveryTime = saved.slot;
    }
    // 首次进入时若 AppStorage 中尚未记录选中 id，把默认地址写入，与首页/购物车页保持一致
    if (this.selectedAddressId.length === 0) {
      let defaultAddr = AddressManager.getSelectedAddress();
      if (defaultAddr) {
        AddressManager.select(defaultAddr);
        this.selectedAddressId = defaultAddr.id;
      }
    }
  }

  /** 根据 selectedAddressId 派生当前选中的 AddressBean，供 UI 各处使用 */
  private currentAddress(): AddressBean | null {
    return AddressManager.findByIdPublic(this.addresses, this.selectedAddressId);
  }

  /** 从添加地址页返回时刷新地址列表（@StorageLink 已自动订阅） */
  onPageShow(): void {
    // 兜底：若 AppStorage 中尚未记录选中 id，则把默认地址写入
    if (this.selectedAddressId.length === 0) {
      let defaultAddr = AddressManager.getSelectedAddress();
      if (defaultAddr) {
        AddressManager.select(defaultAddr);
        this.selectedAddressId = defaultAddr.id;
      }
    }
  }

  /** 包装费 */
  private packageFee(): number {
    return this.totalItemCount() > 0 ? 0.6 : 0;
  }

  /** 配送费 */
  private deliveryFee(): number {
    if (this.totalItemCount() === 0) {
      return 0;
    }
    return this.totalGoodsAmount() >= this.cartInfo.freeDeliveryThreshold ? 0 : this.cartInfo.deliveryFee;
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

  /** 顺手买已选商品金额合计 */
  private alongsideSelectedAmount(): number {
    let total = 0;
    for (let i = 0; i < this.alongsideList.length; i++) {
      if (this.isAlongsideSelected(i)) {
        total += this.alongsideList[i].price;
      }
    }
    return total;
  }

  /** 顺手买已选商品划线原价合计 */
  private alongsideSelectedOldAmount(): number {
    let total = 0;
    for (let i = 0; i < this.alongsideList.length; i++) {
      if (this.isAlongsideSelected(i)) {
        let c = this.alongsideList[i];
        total += c.oldPrice > c.price ? c.oldPrice : c.price;
      }
    }
    return total;
  }

  /** 合计商品件数（购物车勾选 + 顺手买已选） */
  private totalItemCount(): number {
    return this.cartInfo.totalCount + this.alongsideSelectedCount();
  }

  /** 合计商品金额（购物车勾选 + 顺手买已选） */
  private totalGoodsAmount(): number {
    return this.cartInfo.totalAmount + this.alongsideSelectedAmount();
  }

  /** 合计划线原价（购物车勾选 + 顺手买已选） */
  private totalOldAmount(): number {
    return this.oldTotalAmount() + this.alongsideSelectedOldAmount();
  }

  /** 待支付金额 */
  private payAmount(): number {
    let pay = this.totalGoodsAmount() - this.reduction() + this.packageFee() + this.deliveryFee()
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
            // 吸顶标题 = 定位针 + 地址 + 下箭头（整行可点，与地址卡片一致打开地址选择面板）
            Row({ space: 4 }) {
              Image($r('app.media.ic_location_pin_white'))
                .width(16)
                .height(14)

              Text(this.currentAddress()?.address ?? '')
                .fontSize(15)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Medium)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .constraintSize({ maxWidth: 250 })

              Image($r('app.media.ic_arrow_down_white'))
                .width(15)
                .height(15)
            }
            .onClick(() => {
              this.openCover('showAddressSheet');
            })
          } else {
            Text('确认订单')
              .fontSize(18)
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

            // 鲜活/冷藏冷冻提示条
            if (this.hasLiveFresh()) {
              Text('订单含鲜活/冷藏冷冻商品，请注意接听骑手电话并及时收货')
                .fontSize(12)
                .fontColor('#4a6f96')
                .width('100%')
                .padding({
                  left: 14,
                  right: 14,
                  top: 10,
                  bottom: 10
                })
                .backgroundColor('#e9f1fb')
                .borderRadius(12)
                .margin({ top: 10 })
            }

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
    .bindContentCover($$this.showAddressSheet, this.AddressSheet(), {
      modalTransition: ModalTransition.NONE,
      backgroundColor: Color.Transparent
    })
  }

  /** 收货地址选择半模态（复用组件）。自建蒙层+白面板分层：蒙层全屏淡入不位移，白面板单独从底部上滑，顶部圆角16 */
  @Builder
  AddressSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：全屏固定，只做透明度淡入（不位移），点击关闭
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
        .opacity(this.maskOpacity)
        .onClick(() => {
          this.closeCover('showAddressSheet');
        })

      // 白色面板：顶部圆角16，占屏高80%，单独从底部滑入
      Column() {
        AddressSelectSheetView({
          addresses: $addresses,
          selectedId: this.selectedAddressId,
          onClose: () => {
            this.closeCover('showAddressSheet');
          }
        })
      }
      .width('100%')
      .height('80%')
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 16, topRight: 16 })
      .clip(true)
      .translate({ y: this.panelOffset })
    }
    .width('100%')
    .height('100%')
    .onAppear(() => {
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.maskOpacity = 1;
        this.panelOffset = 0;
      });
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
            Text(this.currentAddress()?.address ?? '')
              .fontSize(16)
              .fontColor($r('[module_base].color.txt_color'))
              .fontWeight(FontWeight.Bold)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)

            if (this.currentAddress()?.isDefault ?? false) {
              Text('默认')
                .fontSize(10)
                .fontColor(Color.White)
                .backgroundColor($r('[module_base].color.green_color'))
                .padding({
                  left: 5,
                  right: 5,
                  top: 1,
                  bottom: 1
                })
                .borderRadius(3)
                .margin({ left: 4 })
            }
            if (this.currentAddress()?.isCommon ?? false) {
              Text('常用')
                .fontSize(10)
                .fontColor('#b8860b')
                .backgroundColor('#fff8dc')
                .padding({
                  left: 5,
                  right: 5,
                  top: 1,
                  bottom: 1
                })
                .borderRadius(3)
                .margin({ left: 4 })
            }
            if ((this.currentAddress()?.tag ?? '').length > 0) {
              Text(this.currentAddress()?.tag ?? '')
                .fontSize(10)
                .fontColor($r('[module_base].color.green_color'))
                .backgroundColor('#e8f5e9')
                .padding({
                  left: 5,
                  right: 5,
                  top: 1,
                  bottom: 1
                })
                .borderRadius(3)
                .margin({ left: 4 })
            }
          }
          .width('100%')

          Text(`${this.currentAddress()?.name ?? ''} ${this.currentAddress()?.phone ?? ''}`)
            .fontSize(14)
            .fontColor($r('[module_base].color.txt_color_666'))
            .margin({ top: 8 })
            .width('100%')
        }
        .layoutWeight(1)

        Image($r('app.media.ic_arrow_right_gray'))
          .width(18)
          .height(18)
          .margin({ left: 8 })
      }
      .width('100%')
      .padding({
        left: 12,
        right: 10,
        top: 14,
        bottom: 10
      })
      .onClick(() => {
        this.openCover('showAddressSheet');
      })

      Divider().color($r('[module_base].color.line_gray')).strokeWidth(0.5).margin({ left: 14, right: 14 })

      // 收货备注
      Row() {
        Text('收货备注')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))
          .fontWeight(FontWeight.Medium)

        Text((this.currentAddress()?.remark ?? '').length > 0
          ? this.currentAddress()?.remark ?? ''
          : '请选择地址后可查看收货备注')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .textAlign(TextAlign.End)
          .layoutWeight(1)
          .margin({ left: 12 })

        Image($r('app.media.ic_arrow_right_gray'))
          .width(18)
          .height(18)
          .margin({ left: 6 })
      }
      .width('100%')
      .padding({
        left: 12,
        right: 10,
        top: 12,
        bottom: 12
      })
      .onClick(() => {
        this.openCover('showRemarkSheet');
      })
      // 收货备注半模态挂在备注行上，bindContentCover 自建蒙层+白面板分层
      .bindContentCover($$this.showRemarkSheet, this.RemarkSheet(), {
        modalTransition: ModalTransition.NONE,
        backgroundColor: Color.Transparent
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
          .fontWeight(FontWeight.Medium)

        Blank()

        Text(this.deliveryTime.length > 0 ? this.deliveryTime : '请选择送达时间')
          .fontSize(14)
          .fontColor($r('[module_base].color.green_color'))
          .fontWeight(FontWeight.Medium)

        Image($r('app.media.ic_arrow_right_green'))
          .width(15)
          .height(15)
          .margin({ left: 4 })
      }
      .width('100%')
      .padding({
        left: 12,
        right: 10,
        top: 12,
        bottom: 10
      })
      .onClick(() => {
        this.openCover('showTimeSheet');
      })

      // 商品缩略图行：左边横向滑动浏览全部商品，右边「共X件 >」固定点击弹起商品清单
      Row() {
        // 左边：横向滚动缩略图（展示全部已选商品，可左右滑动）
        Stack({ alignContent: Alignment.End }) {
          Scroll() {
            Row() {
              ForEach(this.getCheckedItems(), (item: CartItem) => {
                Stack({ alignContent: Alignment.BottomEnd }) {
                  Image(item.commodityPic)
                    .width(44)
                    .height(44)
                    .borderRadius(8)
                    .objectFit(ImageFit.Cover)
                    .backgroundColor($r('[module_base].color.white_f6'))

                  // 鲜活角标（图片左上角）
                  Stack({ alignContent: Alignment.TopStart }) {
                    if (item.isLiveFresh) {
                      this.FreshTag()
                    }
                  }
                  .width(44)
                  .height(44)

                  // 数量胶囊（图片右下角，红字白底）
                  Text(`x${item.quantity}`)
                    .fontSize(11)
                    .fontColor($r('[module_base].color.red_color'))
                    .backgroundColor('#ffe4ec')
                    .padding({
                      left: 5,
                      right: 5,
                      top: 1,
                      bottom: 1
                    })
                    .borderRadius(8)
                    .margin({ right: 2, bottom: 2 })
                }
                .width(44)
                .height(44)
                .margin({ right: 8 })
              }, (item: CartItem) => `${item.cartItemId.length > 0 ? item.cartItemId : item.commodityId}_${item.quantity}`)
            }
            .width('auto')
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height('100%')
          .align(Alignment.Start)

          // 右边缘白色渐变蒙层：滑出视口的缩略图逐渐化开成白底（沿用详情页 banner 渐变的长尾曲线）
          Column()
            .width(28)
            .height('100%')
            .linearGradient({
              angle: 90,
              colors: [
                ['#00FFFFFF', 0.0],
                ['#06FFFFFF', 0.2639],
                ['#1AFFFFFF', 0.4861],
                ['#4DFFFFFF', 0.6528],
                ['#78FFFFFF', 0.75],
                ['#ADFFFFFF', 0.8125],
                ['#DEFFFFFF', 0.8611],
                ['#FFFFFFFF', 1.0]
              ]
            })
            .hitTestBehavior(HitTestMode.None)
        }
        .layoutWeight(1)
        .height(44)

        // 右边：共X件 > 固定显示，点击弹起商品清单（与左边滑动互不干扰）
        Row() {
          Text(`共${this.totalItemCount()}件`)
            .fontSize(14)
            .fontColor($r('[module_base].color.txt_color_666'))
          Image($r('app.media.ic_arrow_right_gray'))
            .width(14)
            .height(14)
            .margin({ left: 4 })
        }
        .onClick(() => {
          this.itemsMaskOpacity = 0;
          this.itemsPanelOffset = 800;
          this.showItemsSheet = true;
        })
        // 商品清单半模态挂在右侧点击区（bindContentCover 可自定义顶部小圆角；遮罩与面板动画分离，遮罩不位移）
        .bindContentCover($$this.showItemsSheet, this.ItemsSheet(), {
          modalTransition: ModalTransition.NONE,
          backgroundColor: Color.Transparent
        })
      }
      .width('100%')
      .padding({ left: 12, right: 10, top: 2, bottom: 6 })

      // 不可退换提示
      if (this.hasLiveFresh()) {
        Row() {
          Text('含不可退换商品')
            .fontSize(11)
            .fontColor($r('[module_base].color.txt_color_999'))
            .backgroundColor($r('[module_base].color.white_f6'))
            .padding({
              left: 6,
              right: 6,
              top: 2,
              bottom: 2
            })
            .borderRadius(4)
        }
        .width('100%')
        .padding({ left: 14, right: 14, bottom: 10 })
      } else {
        Blank().height(14)
      }
    }
    .width('100%')
    .margin({ top: 10 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    // 送达时间半模态挂在卡片上，bindContentCover 自建蒙层+白面板分层
    .bindContentCover($$this.showTimeSheet, this.TimeSheet(), {
      modalTransition: ModalTransition.NONE,
      backgroundColor: Color.Transparent
    })
  }

  /** 顺手买一件 - 子条目选择圆圈（选中绿色渐变+白勾，未选中空心灰圈）。@Builder 内部直接读 @State，避免参数传递丢失响应式 */
  @Builder
  AlongsideSelectCircle(index: number) {
    Stack() {
      if (this.isAlongsideSelected(index)) {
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
          .border({
            width: 1,
            color: '#c8c8c8',
            radius: 10
          })
      }
    }
    .width(20)
    .height(20)
  }

  /** 顺手买一件 */
  @Builder
  AlongsideCard() {
    Column() {
      // 标题区：粉色渐变背景（顶部圆角与卡片对齐）
      Row() {
        Text('顺手买一件')
          .fontSize(15)
          .fontColor($r('[module_base].color.txt_color'))
          .fontWeight(FontWeight.Medium)

        Text(` 已选${this.alongsideSelectedCount()}件`)
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_999'))

        Blank()

        Text('?')
          .fontSize(14)
          .fontColor($r('[module_base].color.txt_color_999'))
          .width(18)
          .height(18)
          .textAlign(TextAlign.Center)
          .border({ width: 1, color: '#d0d0d0', radius: 9 })
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 14, bottom: 10 })
      .linearGradient({
        angle: 180,
        colors: [
          ['#ffe4ec', 0.0],
          ['#fff5f8', 1.0],
        ]
      })
      .borderRadius({ topLeft: 12, topRight: 12 })

      // 横向滚动商品区（Row 必须 width('auto') 才能超出 Scroll 视口，产生横向滚动）
      Scroll() {
        Row() {
          ForEach(this.alongsideList, (commodity: Commodity, index: number) => {
            Column() {
              // 商品图 + 左上角折扣角标叠层
              Stack({ alignContent: Alignment.TopStart }) {
                Image(commodity.commodityPic)
                  .width(100)
                  .height(100)
                  .borderRadius(8)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor($r('[module_base].color.white_f6'))

                if (commodity.discountTag.length > 0) {
                  Text(commodity.discountTag)
                    .fontSize(9)
                    .fontColor(Color.White)
                    .fontWeight(FontWeight.Medium)
                    .padding({ left: 5, right: 5, top: 2, bottom: 2 })
                    .borderRadius({ topLeft: 8, bottomRight: 8 })
                    .linearGradient({
                      angle: 90,
                      colors: [['#ff6b35', 0.0], ['#ff4444', 1.0]]
                    })
                }
              }
              .width(100)
              .height(100)

              // 商品名
              Text(commodity.commodityName)
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color'))
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 6 })
                .width('100%')
                .fontWeight(FontWeight.Medium)

              // 规格（灰色小字，如 "150g/份"）
              if (commodity.commoditySpec.length > 0) {
                Text(commodity.commoditySpec)
                  .fontSize(10)
                  .fontColor($r('[module_base].color.txt_color_999'))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')
                  .margin({ top: 2 })
              } else {
                Blank().height(12)
              }

              // 价格 + 选择按钮
              Row() {
                Column() {
                  Text('¥' + MoneyUtils.formattedAmount(commodity.price))
                    .fontSize(15)
                    .fontColor($r('[module_base].color.red_color'))
                    .fontWeight(FontWeight.Bold)
                  if (commodity.oldPrice > commodity.price) {
                    Text('¥' + MoneyUtils.formattedAmount(commodity.oldPrice))
                      .fontSize(10)
                      .fontColor($r('[module_base].color.txt_color_999'))
                      .decoration({
                        color: $r('[module_base].color.txt_color_999'),
                        type: TextDecorationType.LineThrough
                      })
                      .margin({ top: 1 })
                  } else {
                    Blank().height(10)
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                this.AlongsideSelectCircle(index)
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .margin({ top: 6 })
            }
            .width(118)
            .padding({ left: 6, right: 6, top: 6, bottom: 8 })
            .alignItems(HorizontalAlign.Start)
            .borderRadius(10)
            .backgroundColor("#fff")
            .onClick(() => {
              this.toggleAlongside(index);
            })
          }, (commodity: Commodity, index: number) => commodity.commodityId + '_' + index)
        }
        .width('auto')
        .padding({ left: 8, right: 8, bottom: 2 })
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
        Text(` 共${this.totalItemCount()}件`)
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_999'))

        Blank()

        if (this.totalOldAmount() > this.totalGoodsAmount()) {
          Text('¥' + MoneyUtils.formattedAmount(this.totalOldAmount()))
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_999'))
            .decoration({
              color: $r('[module_base].color.txt_color_999'),
              type: TextDecorationType.LineThrough
            })
            .margin({ right: 4 })
        }
        Text('¥' + MoneyUtils.formattedAmount(this.totalGoodsAmount()))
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

      // 满减优惠（参与待支付计算与"已优惠"合计，必须展示，否则金额对不上）
      if (this.reduction() > 0) {
        Row() {
          Text('满减优惠')
            .fontSize(14)
            .fontColor($r('[module_base].color.txt_color'))

          Blank()

          Text('-¥' + MoneyUtils.formattedAmount(this.reduction()))
            .fontSize(14)
            .fontColor($r('[module_base].color.red_color'))
            .fontWeight(FontWeight.Bold)
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: 6 })
      }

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

        Row({ space: 2 }) {
          Text('共2张，0张可用')
            .fontSize(13)
            .fontColor($r('[module_base].color.txt_color_999'))
          Image($r('app.media.ic_arrow_right_gray'))
            .width(13)
            .height(13)
        }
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
        .backgroundColor('#2bb856')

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
          Text('抖')
            .fontSize(13)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
        }
        .width(24)
        .height(24)
        .borderRadius(12)
        .backgroundColor('#00C29A')

        Column() {
          Row() {
            Text('抖音免密支付')
              .fontSize(15)
              .fontColor($r('[module_base].color.txt_color'))
            Row({ space: 2 }) {
              Text('切换普通支付')
                .fontSize(11)
                .fontColor($r('[module_base].color.green_color'))
              Image($r('app.media.ic_arrow_right_green'))
                .width(11)
                .height(11)
            }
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

      Row() {
        Text('微信支付等更多支付方式')
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_999'))
        SymbolGlyph($r('sys.symbol.chevron_down'))
          .fontSize(12)
          .fontColor(['#999999'])
          .margin({ left: 2 })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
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
            .fontSize(18)
            .fontColor($r('[module_base].color.red_color'))
            .fontWeight(FontWeight.Bold)
        }
        .alignItems(VerticalAlign.Bottom)

        Text(`已优惠 ¥${MoneyUtils.formattedAmount(this.savedAmount())}`)
          .fontSize(11)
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
      .width(120)
      .height(40)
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
    .height(60)
    .backgroundColor(Color.White)
    .alignItems(VerticalAlign.Center)
    .border({
      width: { top: 0.5 },
      color: $r('[module_base].color.line_gray')
    })
  }

  /** 收货备注半模态（图 IMG_0912 样式）。外层 Stack 分层：蒙层全屏淡入不位移，白面板单独从底部上滑，顶部圆角16 */
  @Builder
  RemarkSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：全屏固定，只做透明度淡入（不位移），点击关闭
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
        .opacity(this.maskOpacity)
        .onClick(() => {
          this.closeCover('showRemarkSheet');
        })

      // 白色面板：顶部圆角16，内容高度自适应，单独从底部滑入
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
        Text(this.currentAddress()?.address ?? '')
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
            Row({ space: 4 }) {
              Text(this.outOfStockWay)
                .fontSize(13)
                .fontColor($r('[module_base].color.txt_color'))
              Image($r('app.media.ic_arrow_right_gray'))
                .width(13)
                .height(13)
            }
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
            Row({ space: 2 }) {
              Text('仅用于本次订单')
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_999'))
              Image($r('app.media.ic_arrow_right_gray'))
                .width(12)
                .height(12)
            }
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
        // 找到当前地址并更新备注（直接写 @StorageLink 数组里的元素，触发所有订阅页面刷新）
        for (let i = 0; i < this.addresses.length; i++) {
          if (this.addresses[i].id === this.selectedAddressId) {
            this.addresses[i].remark = remark;
            break;
          }
        }
        // 把更新后的列表写回 AppStorage，保证首页/购物车页同步刷新
        AddressManager.setList(this.addresses);
        this.closeCover('showRemarkSheet');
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
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.maskOpacity = 1;
        this.panelOffset = 0;
      });
    })
  }

  /** 送达时间选择半模态。外层 Stack 分层：蒙层全屏淡入不位移，白面板单独从底部上滑，顶部圆角16 */
  @Builder
  TimeSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：全屏固定，只做透明度淡入（不位移），点击关闭
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
        .opacity(this.maskOpacity)
        .onClick(() => {
          this.closeCover('showTimeSheet');
        })

      // 白色面板：顶部圆角16，内容高度自适应，单独从底部滑入
      Column() {
      // 标题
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
            this.closeCover('showTimeSheet');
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
                // 同步写入全局，与首页「可约xx配送」标签联动
                DeliveryTimeManager.saveSelected(this.selectedDateIndex, time);
                this.closeCover('showTimeSheet');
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
      // 占屏高 60%，避免面板顶到状态栏
      .height('60%')
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 16, topRight: 16 })
      .clip(true)
      .translate({ y: this.panelOffset })
    }
    .width('100%')
    .height('100%')
    .onAppear(() => {
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.maskOpacity = 1;
        this.panelOffset = 0;
      });
    })
  }

  /** 商品明细半模态（单一白色大背景 + 细分隔线 + 顶部小圆角；遮罩只淡入不位移，面板单独从底部滑入） */
  @Builder
  ItemsSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩：全屏固定，只做透明度淡入（不位移），点击关闭
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
        .opacity(this.itemsMaskOpacity)
        .onClick(() => {
          this.showItemsSheet = false;
        })

      // 底部白色面板：顶部小圆角、占屏高 80%，单独从底部滑入
      Column() {
        // 标题
        Stack() {
          Text(`共${this.totalItemCount()}件商品`)
            .fontSize(18)
            .fontColor($r('[module_base].color.txt_color'))
            .fontWeight(FontWeight.Bold)

          Row() {
            Blank()
            Text('✕')
              .fontSize(20)
              .fontColor('#c2c2c2')
              .padding(6)
              .onClick(() => {
                this.showItemsSheet = false;
              })
          }
          .width('100%')
          .padding({ right: 8 })
        }
        .width('100%')
        .height(54)

        // 标题下分隔线
        Divider()
          .color('#f0f0f0')
          .strokeWidth(0.5)

        // 列表：单一白背景，条目间细分隔线（缩进对齐商品名，避开图片）
        List() {
          ForEach(this.getSheetItems(), (item: CartItem) => {
            ListItem() {
              Row() {
                Stack({ alignContent: Alignment.TopStart }) {
                  Image(item.commodityPic)
                    .width(56)
                    .height(56)
                    .borderRadius(6)
                    .objectFit(ImageFit.Cover)
                    .backgroundColor($r('[module_base].color.white_f6'))

                  if (item.isLiveFresh) {
                    this.FreshTag()
                  }
                }
                .width(56)
                .height(56)

                Column() {
                  Text(item.commodityName)
                    .fontSize(15)
                    .fontColor($r('[module_base].color.txt_color'))
                    .fontWeight(FontWeight.Medium)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width('100%')
                  Text(`重量：${item.commoditySpec.length > 0 ? item.commoditySpec : '-'}`)
                    .fontSize(12)
                    .fontColor($r('[module_base].color.txt_color_999'))
                    .margin({ top: 4 })
                    .width('100%')
                  Text(`单价：¥${MoneyUtils.formattedAmount(item.price)}`)
                    .fontSize(12)
                    .fontColor($r('[module_base].color.txt_color_999'))
                    .margin({ top: 2 })
                    .width('100%')
                  Row() {
                    Text('数量：')
                      .fontSize(12)
                      .fontColor($r('[module_base].color.txt_color_999'))
                    Text(`${item.quantity}${item.commodityUnit.length > 0 ? item.commodityUnit : '件'}`)
                      .fontSize(12)
                      .fontColor($r('[module_base].color.red_color'))
                  }
                  .margin({ top: 2 })
                  .width('100%')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 10 })

                Column() {
                  Text('¥' + MoneyUtils.formattedAmount(item.subtotal))
                    .fontSize(16)
                    .fontColor($r('[module_base].color.txt_color'))
                    .fontWeight(FontWeight.Bold)
                  if (item.oldPrice > item.price) {
                    Text('¥' + MoneyUtils.formattedAmount(item.oldPrice * item.quantity))
                      .fontSize(12)
                      .fontColor($r('[module_base].color.txt_color_999'))
                      .decoration({
                        color: $r('[module_base].color.txt_color_999'),
                        type: TextDecorationType.LineThrough
                      })
                      .margin({ top: 3 })
                  }
                }
                .alignItems(HorizontalAlign.End)
                .margin({ left: 6 })
              }
              .width('100%')
              .padding({ left: 14, right: 14, top: 12, bottom: 12 })
            }
          }, (item: CartItem) => `${item.cartItemId.length > 0 ? item.cartItemId : item.commodityId}_${item.quantity}`)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .padding({ bottom: MyApp.Size.safeArea })
      }
      .width('100%')
      .height('80%')
      .backgroundColor(Color.White)
      .borderRadius({
        topLeft: ConfirmOrderPage.ITEMS_SHEET_RADIUS,
        topRight: ConfirmOrderPage.ITEMS_SHEET_RADIUS
      })
      .clip(true)
      .translate({ y: this.itemsPanelOffset })
    }
    .width('100%')
    .height('100%')
    .onAppear(() => {
      animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
        this.itemsMaskOpacity = 1;
        this.itemsPanelOffset = 0;
      });
    })
  }

  /** 鲜活角标（缩略图/商品图左上角） */
  @Builder
  FreshTag() {
    Text('鲜活')
      .fontSize(9)
      .fontColor(Color.White)
      .backgroundColor(ConfirmOrderPage.FRESH_TAG_BLUE)
      .padding({
        left: 4,
        right: 4,
        top: 1,
        bottom: 1
      })
      .borderRadius(4)
      .margin({ top: 3, left: 3 })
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

  /** 是否存在鲜活商品（控制鲜活角标、不可退换标签与冷链提示条） */
  private hasLiveFresh(): boolean {
    let items = this.getCheckedItems();
    for (let i = 0; i < items.length; i++) {
      if (items[i].isLiveFresh) {
        return true;
      }
    }
    return false;
  }

  /** 商品清单弹框数据：购物车勾选商品 + 顺手买已选商品（quantity 默认 1，cartItemId 加前缀避免与购物车条目重复） */
  private getSheetItems(): CartItem[] {
    let result: CartItem[] = this.getCheckedItems();
    for (let i = 0; i < this.alongsideList.length; i++) {
      if (this.isAlongsideSelected(i)) {
        let item = new CartItem(this.alongsideList[i]);
        item.cartItemId = 'alongside_' + this.alongsideList[i].commodityId;
        result.push(item);
      }
    }
    return result;
  }

  /** 根据当前结算信息构建一笔「待支付」订单快照，写入全局订单管理器后跳转详情页支付 */
  private createOrder(): OrderBean {
    let order = new OrderBean();
    order.id = OrderManager.genOrderId();
    order.orderNo = OrderManager.genOrderNo();
    order.statusCode = OrderStatus.UNPAID;
    order.statusText = orderStatusText(OrderStatus.UNPAID);
    order.createTime = OrderManager.nowText();

    // 商品明细：勾选的购物车商品 + 已选顺手买商品（getSheetItems 已合并）
    let sheetItems = this.getSheetItems();
    for (let i = 0; i < sheetItems.length; i++) {
      let src = sheetItems[i];
      let item = new OrderItem();
      item.commodityId = src.commodityId;
      item.commodityName = src.commodityName;
      item.commodityPic = src.commodityPic;
      item.commoditySpec = src.commoditySpec;
      item.commodityUnit = src.commodityUnit.length > 0 ? src.commodityUnit : '件';
      item.price = src.price;
      item.originalPrice = src.oldPrice > src.price ? src.oldPrice : src.price;
      item.quantity = src.quantity;
      item.subtotal = Math.round(src.price * src.quantity * 100) / 100;
      order.items.push(item);
    }

    order.receiverName = this.currentAddress()?.name ?? '';
    order.receiverPhone = this.currentAddress()?.phone ?? '';
    order.receiverAddress = this.currentAddress()?.address ?? '';
    order.riderName = '周师傅';
    order.riderPhone = '13800138006';
    order.deliveryTime = this.deliveryTime.length > 0 ? this.deliveryTime : '尽快送达';
    order.leavePlace = this.leavePlace;
    order.outOfStockWay = '缺货时' + this.outOfStockWay;
    order.payMethodText = this.payMethod === 0 ? '支付宝支付' : '抖音免密支付';

    let goodsAmount = this.totalGoodsAmount();
    let discount = this.reduction();
    let pkgFee = this.packageFee();
    let delFee = this.deliveryFee();
    let balanceDed = this.useBalance ? this.balanceDeduction() : 0;
    order.goodsAmount = goodsAmount;
    order.packageFee = pkgFee;
    order.basePackageFee = pkgFee;
    order.deliveryFee = delFee;
    order.baseDeliveryFee = delFee;
    order.discountAmount = discount;
    order.balanceDeduction = balanceDed;
    order.payDiscount = this.payMethod === 1 ? 0.01 : 0;
    let pay = goodsAmount - discount + pkgFee + delFee - balanceDed;
    order.payAmount = pay > 0 ? Math.round(pay * 100) / 100 : 0;
    order.balanceRefund = 0;

    // 状态时间线：最新在前；待支付仅「订单提交成功」达成
    let submit = new OrderStatusEvent();
    submit.title = '订单提交成功';
    submit.time = order.createTime;
    submit.done = true;
    let payEv = new OrderStatusEvent();
    payEv.title = '支付成功';
    let deliver = new OrderStatusEvent();
    deliver.title = '等待配送';
    let finish = new OrderStatusEvent();
    finish.title = '订单完成';
    order.timeline = [finish, deliver, payEv, submit];
    return order;
  }

  /** 立即支付：确认后生成待支付订单并跳详情页完成支付，联动「我的订单」列表 */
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
        // 生成订单（待支付），移除已结算商品，跳转订单详情完成支付
        let order = this.createOrder();
        OrderManager.addOrder(order);
        CartManager.removeChecked();
        ToastUtil.show('订单已提交');
        AppRouter.toOrderDetailPage(order.id, true);
      }
    });
  }
}
