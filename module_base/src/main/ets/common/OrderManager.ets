import { preferences } from '@kit.ArkData';
import { Commodity } from '../bean/ClassifyBean';
import { CommodityRepository } from './CommodityRepository';
import {
  OrderBean, OrderItem, OrderStatus, OrderStatusEvent, buildOrderItem, orderStatusText
} from '../bean/OrderBean';

/**
 * @author weioule
 * @date 2026-11-28
 * 全局订单管理器（与 CartManager 同模式）
 * - AppStorage('orderList') 跨页面联动：下单/支付/删除后订单列表与详情自动刷新
 * - preferences 本地持久化，重启后回显
 * - 首次启动注入演示历史订单（已完成 / 待收货 / 待支付 / 已取消），保证各 tab 有真实数据
 */
export class OrderManager {
  private static readonly STORAGE_KEY: string = 'orderList';
  private static readonly PREF_NAME: string = 'fresh_mart_order';
  private static readonly PREF_KEY: string = 'orders';
  /** 种子数据版本号：升级后旧种子被丢弃并重新注入，保证各 tab 有真实数据 */
  private static readonly SEED_VERSION_KEY: string = 'seed_version';
  private static readonly SEED_VERSION: number = 4;
  private static seeded: boolean = false;

  /** 获取全部订单（首次调用时从本地恢复，无记录或种子版本过期则重新注入演示数据） */
  static getOrders(): OrderBean[] {
    let list = AppStorage.Get<OrderBean[]>(OrderManager.STORAGE_KEY);
    if (!list) {
      list = OrderManager.restore();
      if (list.length === 0 || OrderManager.seedOutdated()) {
        list = OrderManager.seedOrders();
        OrderManager.markSeedVersion();
      }
      OrderManager.writeStorage(list);
    }
    return list.slice();
  }

  /** 当前本地种子版本是否过期 */
  private static seedOutdated(): boolean {
    try {
      let pref = preferences.getPreferencesSync(getContext(), { name: OrderManager.PREF_NAME });
      let v = pref.getSync(OrderManager.SEED_VERSION_KEY, 0) as number;
      return v < OrderManager.SEED_VERSION;
    } catch (e) {
      return true;
    }
  }

  /** 标记当前种子版本已落地 */
  private static markSeedVersion(): void {
    try {
      let pref = preferences.getPreferencesSync(getContext(), { name: OrderManager.PREF_NAME });
      pref.putSync(OrderManager.SEED_VERSION_KEY, OrderManager.SEED_VERSION);
      pref.flush();
    } catch (e) {
      // 忽略
    }
  }

  /** 按 id 查订单 */
  static getOrderById(id: string): OrderBean | null {
    let list = OrderManager.getOrders();
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === id) {
        return list[i];
      }
    }
    return null;
  }

  /** 新增订单（插到最前） */
  static addOrder(order: OrderBean): void {
    let list = OrderManager.getOrders();
    list.unshift(order);
    OrderManager.writeStorage(list);
  }

  /** 删除订单 */
  static deleteOrder(id: string): void {
    let list = OrderManager.getOrders();
    let next: OrderBean[] = [];
    for (let i = 0; i < list.length; i++) {
      if (list[i].id !== id) {
        next.push(list[i]);
      }
    }
    OrderManager.writeStorage(next);
  }

  /** 待支付订单完成支付：状态 -> 待收货，补齐时间线 */
  static markPaid(id: string): void {
    let list = OrderManager.getOrders();
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === id && list[i].statusCode === OrderStatus.UNPAID) {
        let order = list[i];
        order.statusCode = OrderStatus.TO_RECEIVE;
        order.statusText = orderStatusText(OrderStatus.TO_RECEIVE);
        let now = Date.now();
        for (let j = 0; j < order.timeline.length; j++) {
          let ev = order.timeline[j];
          if (ev.title === '支付成功') {
            ev.done = true;
            ev.time = OrderManager.fmtTime(new Date(now + 2 * 1000));
          } else if (ev.title === '等待配送') {
            ev.done = true;
            ev.time = OrderManager.fmtTime(new Date(now + 5 * 60 * 1000));
          }
        }
        break;
      }
    }
    OrderManager.writeStorage(list);
  }

  /** 待收货订单确认收货：状态 -> 待评价，「订单完成」节点置绿 */
  static markReceived(id: string): void {
    let list = OrderManager.getOrders();
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === id && list[i].statusCode === OrderStatus.TO_RECEIVE) {
        let order = list[i];
        order.statusCode = OrderStatus.TO_REVIEW;
        order.statusText = orderStatusText(OrderStatus.TO_REVIEW);
        for (let j = 0; j < order.timeline.length; j++) {
          let ev = order.timeline[j];
          if (ev.title === '订单完成') {
            ev.done = true;
            ev.desc = '';
            ev.time = OrderManager.fmtTime(new Date());
          }
        }
        break;
      }
    }
    OrderManager.writeStorage(list);
  }

  /** 待评价订单提交评价：状态 -> 已完成 */
  static markReviewed(id: string): void {
    let list = OrderManager.getOrders();
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === id && list[i].statusCode === OrderStatus.TO_REVIEW) {
        let order = list[i];
        order.statusCode = OrderStatus.COMPLETED;
        order.statusText = orderStatusText(OrderStatus.COMPLETED);
        for (let j = 0; j < order.timeline.length; j++) {
          let ev = order.timeline[j];
          if (ev.title === '订单完成') {
            ev.desc = '感谢您对咚咚买菜的信任，祝您生活愉快';
          }
        }
        break;
      }
    }
    OrderManager.writeStorage(list);
  }

  /** 待支付 / 待收货订单取消：状态 -> 已取消，追加「订单已取消」时间线
   *  守卫收紧：已确认收货（待评价/已完成）不允许取消，只能走删除 */
  static markCancelled(id: string): void {
    let list = OrderManager.getOrders();
    for (let i = 0; i < list.length; i++) {
      let order = list[i];
      if (order.id === id
        && (order.statusCode === OrderStatus.UNPAID
          || order.statusCode === OrderStatus.TO_RECEIVE)) {
        order.statusCode = OrderStatus.CANCELLED;
        order.statusText = orderStatusText(OrderStatus.CANCELLED);
        // 把未达成节点清空，再在最前插入「订单已取消」
        let nextTimeline: OrderStatusEvent[] = [];
        let cancelEv = new OrderStatusEvent();
        cancelEv.title = '订单已取消';
        cancelEv.desc = '用户主动取消订单';
        cancelEv.time = OrderManager.fmtTime(new Date());
        cancelEv.done = true;
        nextTimeline.push(cancelEv);
        for (let j = 0; j < order.timeline.length; j++) {
          let ev = order.timeline[j];
          if (ev.done) {
            nextTimeline.push(ev);
          }
        }
        order.timeline = nextTimeline;
        break;
      }
    }
    OrderManager.writeStorage(list);
  }

  /** 写入 AppStorage（全新引用触发订阅刷新）并持久化 */
  private static writeStorage(list: OrderBean[]): void {
    let clone = OrderManager.cloneList(list);
    AppStorage.SetOrCreate(OrderManager.STORAGE_KEY, clone);
    OrderManager.persist(clone);
  }

  // ==================== 持久化 ====================

  private static persist(list: OrderBean[]): void {
    try {
      let pref = preferences.getPreferencesSync(getContext(), { name: OrderManager.PREF_NAME });
      pref.putSync(OrderManager.PREF_KEY, JSON.stringify(list));
      pref.flush();
    } catch (e) {
      // 写盘失败不影响内存态
    }
  }

  private static restore(): OrderBean[] {
    let list: OrderBean[] = [];
    try {
      let pref = preferences.getPreferencesSync(getContext(), { name: OrderManager.PREF_NAME });
      let json = pref.getSync(OrderManager.PREF_KEY, '') as string;
      if (json.length === 0) {
        return list;
      }
      let arr = JSON.parse(json) as Array<Record<string, Object>>;
      for (let i = 0; i < arr.length; i++) {
        let order = OrderManager.orderFromRaw(arr[i]);
        if (order !== null) {
          list.push(order);
        }
      }
    } catch (e) {
      // 本地数据异常时降级为空，由 seedOrders 兜底
    }
    return list;
  }

  private static orderFromRaw(raw: Record<string, Object>): OrderBean | null {
    try {
      let order = new OrderBean();
      order.id = raw['id'] as string ?? '';
      order.orderNo = raw['orderNo'] as string ?? '';
      order.statusCode = raw['statusCode'] as number ?? OrderStatus.COMPLETED;
      order.statusText = raw['statusText'] as string ?? '';
      order.createTime = raw['createTime'] as string ?? '';
      order.receiverName = raw['receiverName'] as string ?? '';
      order.receiverPhone = raw['receiverPhone'] as string ?? '';
      order.receiverAddress = raw['receiverAddress'] as string ?? '';
      order.riderName = raw['riderName'] as string ?? '';
      order.riderPhone = raw['riderPhone'] as string ?? '';
      order.deliveryTime = raw['deliveryTime'] as string ?? '';
      order.leavePlace = raw['leavePlace'] as string ?? '';
      order.outOfStockWay = raw['outOfStockWay'] as string ?? '';
      order.payMethodText = raw['payMethodText'] as string ?? '';
      order.goodsAmount = raw['goodsAmount'] as number ?? 0;
      order.packageFee = raw['packageFee'] as number ?? 0;
      order.basePackageFee = raw['basePackageFee'] as number ?? 0;
      order.deliveryFee = raw['deliveryFee'] as number ?? 0;
      order.baseDeliveryFee = raw['baseDeliveryFee'] as number ?? 0;
      order.discountAmount = raw['discountAmount'] as number ?? 0;
      order.balanceDeduction = raw['balanceDeduction'] as number ?? 0;
      order.payDiscount = raw['payDiscount'] as number ?? 0;
      order.payAmount = raw['payAmount'] as number ?? 0;
      order.balanceRefund = raw['balanceRefund'] as number ?? 0;

      let rawItems = raw['items'] as Array<Record<string, Object>> ?? [];
      for (let i = 0; i < rawItems.length; i++) {
        let r = rawItems[i];
        let item = new OrderItem();
        item.commodityId = r['commodityId'] as string ?? '';
        item.commodityName = r['commodityName'] as string ?? '';
        item.commodityPic = r['commodityPic'] as Resource ?? $r('app.media.img_product1');
        item.commoditySpec = r['commoditySpec'] as string ?? '';
        item.commodityUnit = r['commodityUnit'] as string ?? '';
        item.price = r['price'] as number ?? 0;
        item.originalPrice = r['originalPrice'] as number ?? 0;
        item.quantity = r['quantity'] as number ?? 1;
        item.subtotal = r['subtotal'] as number ?? 0;
        item.weightRefundText = r['weightRefundText'] as string ?? '';
        item.badgeText = r['badgeText'] as string ?? '';
        order.items.push(item);
      }

      let rawTimeline = raw['timeline'] as Array<Record<string, Object>> ?? [];
      for (let i = 0; i < rawTimeline.length; i++) {
        let r = rawTimeline[i];
        let ev = new OrderStatusEvent();
        ev.title = r['title'] as string ?? '';
        ev.desc = r['desc'] as string ?? '';
        ev.time = r['time'] as string ?? '';
        ev.done = r['done'] as boolean ?? false;
        order.timeline.push(ev);
      }
      return order;
    } catch (e) {
      return null;
    }
  }

  /** 深拷贝订单列表（确保每次写入都是全新引用，触发 ArkUI 重建） */
  private static cloneList(list: OrderBean[]): OrderBean[] {
    let out: OrderBean[] = [];
    for (let i = 0; i < list.length; i++) {
      let src = list[i];
      let order = new OrderBean();
      order.id = src.id;
      order.orderNo = src.orderNo;
      order.statusCode = src.statusCode;
      order.statusText = src.statusText;
      order.createTime = src.createTime;
      order.receiverName = src.receiverName;
      order.receiverPhone = src.receiverPhone;
      order.receiverAddress = src.receiverAddress;
      order.riderName = src.riderName;
      order.riderPhone = src.riderPhone;
      order.deliveryTime = src.deliveryTime;
      order.leavePlace = src.leavePlace;
      order.outOfStockWay = src.outOfStockWay;
      order.payMethodText = src.payMethodText;
      order.goodsAmount = src.goodsAmount;
      order.packageFee = src.packageFee;
      order.basePackageFee = src.basePackageFee;
      order.deliveryFee = src.deliveryFee;
      order.baseDeliveryFee = src.baseDeliveryFee;
      order.discountAmount = src.discountAmount;
      order.balanceDeduction = src.balanceDeduction;
      order.payDiscount = src.payDiscount;
      order.payAmount = src.payAmount;
      order.balanceRefund = src.balanceRefund;
      for (let j = 0; j < src.items.length; j++) {
        let s = src.items[j];
        let item = new OrderItem();
        item.commodityId = s.commodityId;
        item.commodityName = s.commodityName;
        item.commodityPic = s.commodityPic;
        item.commoditySpec = s.commoditySpec;
        item.commodityUnit = s.commodityUnit;
        item.price = s.price;
        item.originalPrice = s.originalPrice;
        item.quantity = s.quantity;
        item.subtotal = s.subtotal;
        item.weightRefundText = s.weightRefundText;
        item.badgeText = s.badgeText;
        order.items.push(item);
      }
      for (let j = 0; j < src.timeline.length; j++) {
        let s = src.timeline[j];
        let ev = new OrderStatusEvent();
        ev.title = s.title;
        ev.desc = s.desc;
        ev.time = s.time;
        ev.done = s.done;
        order.timeline.push(ev);
      }
      out.push(order);
    }
    return out;
  }

  // ==================== 时间工具 ====================

  private static pad2(n: number): string {
    return n < 10 ? '0' + n : '' + n;
  }

  static fmtTime(d: Date): string {
    return `${d.getFullYear()}-${OrderManager.pad2(d.getMonth() + 1)}-${OrderManager.pad2(d.getDate())} ` +
      `${OrderManager.pad2(d.getHours())}:${OrderManager.pad2(d.getMinutes())}:${OrderManager.pad2(d.getSeconds())}`;
  }

  static nowText(): string {
    return OrderManager.fmtTime(new Date());
  }

  /** 生成 19 位订单号：26 + 13 位时间戳 + 4 位随机 */
  static genOrderNo(): string {
    let rand = Math.floor(Math.random() * 10000);
    return '26' + Date.now() + (rand < 10 ? '000' + rand : rand < 100 ? '00' + rand : rand < 1000 ? '0' + rand : '' + rand);
  }

  /** 生成订单 id */
  static genOrderId(): string {
    return 'order_' + Date.now() + '_' + Math.floor(Math.random() * 1000);
  }

  // ==================== 演示种子数据 ====================

  private static seedOrders(): OrderBean[] {
    let list: OrderBean[] = [];
    list.push(OrderManager.seedCompletedOrder());
    list.push(OrderManager.seedToReviewOrder());
    list.push(OrderManager.seedToReceiveOrder());
    list.push(OrderManager.seedUnpaidOrder());
    list.push(OrderManager.seedCancelledOrder());
    return list;
  }

  private static timeline(events: Array<[string, string, string, boolean]>): OrderStatusEvent[] {
    let out: OrderStatusEvent[] = [];
    for (let i = 0; i < events.length; i++) {
      let ev = new OrderStatusEvent();
      ev.title = events[i][0];
      ev.desc = events[i][1];
      ev.time = events[i][2];
      ev.done = events[i][3];
      out.push(ev);
    }
    return out;
  }

  /** 已完成订单（严格对齐设计图数据） */
  private static seedCompletedOrder(): OrderBean {
    let ids = ['greens', 'garlic', 'broccoli', 'north_tofu', 'milk', 'yogurt', 'apple', 'pork'];
    let products = CommodityRepository.getBySeedIds(ids);
    let items: OrderItem[] = [];
    items.push(buildOrderItem(products[0], 4.9, 4.9, 1, '约300g', '份', 'GAP认证蔬果', ''));
    items.push(buildOrderItem(products[1], 3.9, 3.9, 1, '约200g', '份', '',
      '因重量误差 2g，已返还 ¥0.03 至买菜金'));
    items.push(buildOrderItem(products[2], 8.9, 10.9, 2, '约400g', '份', '', ''));
    items.push(buildOrderItem(products[3], 4.5, 4.5, 2, '400g', '盒', '', ''));
    items.push(buildOrderItem(products[4], 9.9, 12.9, 2, '950ml', '盒', '', ''));
    items.push(buildOrderItem(products[5], 7.9, 9.9, 1, '4杯', '组', '', ''));
    items.push(buildOrderItem(products[6], 15.9, 19.9, 2, '4个', '份', '', ''));
    items.push(buildOrderItem(products[7], 18.9, 18.9, 1, '300g', '盒', '', ''));

    let order = new OrderBean();
    order.id = 'order_seed_completed';
    order.orderNo = '261006344315526973683';
    order.statusCode = OrderStatus.COMPLETED;
    order.statusText = orderStatusText(OrderStatus.COMPLETED);
    order.createTime = '2026-10-06 19:00:04';
    order.items = items;
    order.receiverName = '垚鑫先生';
    order.receiverPhone = '18888888888';
    order.receiverAddress = '上海市杨浦区政立路499号国正中心2号楼1楼';
    order.riderName = '张师傅';
    order.riderPhone = '13800138001';
    order.deliveryTime = '尽快送达 (19:14-19:29)';
    order.leavePlace = '联系不上我时放前台';
    order.outOfStockWay = '缺货时与我电话沟通';
    order.payMethodText = '抖音免密支付';
    order.goodsAmount = 114.0;
    order.packageFee = 0.6;
    order.basePackageFee = 0.6;
    order.deliveryFee = 0;
    order.baseDeliveryFee = 0;
    order.discountAmount = 5.9;
    order.payDiscount = 0.01;
    order.payAmount = 108.7;
    order.balanceRefund = 0.36;
    order.timeline = OrderManager.timeline([
      ['订单完成', '感谢您对咚咚买菜的信任，祝您生活愉快', '2026-10-06 19:20:10', true],
      ['等待配送', '', '2026-10-06 19:05:55', true],
      ['支付成功', '', '2026-10-06 19:00:06', true],
      ['订单提交成功', '', '2026-10-06 19:00:04', true]
    ]);
    return order;
  }

  /** 待收货订单 */
  private static seedToReceiveOrder(): OrderBean {
    let products = CommodityRepository.getBySeedIds(['tomato', 'egg', 'tofu']);
    let items: OrderItem[] = [];
    items.push(buildOrderItem(products[0], 5.9, 7.9, 2, '约500g', '份', '', ''));
    items.push(buildOrderItem(products[1], 11.9, 14.9, 1, '10枚', '盒', '', ''));
    items.push(buildOrderItem(products[2], 3.9, 4.9, 2, '350g', '盒', '', ''));

    let order = new OrderBean();
    order.id = 'order_seed_receive';
    order.orderNo = '2611281024001234567';
    order.statusCode = OrderStatus.TO_RECEIVE;
    order.statusText = orderStatusText(OrderStatus.TO_RECEIVE);
    order.createTime = '2026-11-28 10:24:00';
    order.items = items;
    order.receiverName = '垚鑫先生';
    order.receiverPhone = '18888888888';
    order.receiverAddress = '上海市杨浦区政立路499号国正中心2号楼1楼';
    order.riderName = '李师傅';
    order.riderPhone = '13800138002';
    order.deliveryTime = '尽快送达 (10:40-10:50)';
    order.leavePlace = '联系不上我时放前台';
    order.outOfStockWay = '缺货时与我电话沟通';
    order.payMethodText = '抖音免密支付';
    order.goodsAmount = 31.5;
    order.packageFee = 0.6;
    order.basePackageFee = 0.6;
    order.deliveryFee = 0;
    order.baseDeliveryFee = 0;
    order.discountAmount = 0;
    order.payDiscount = 0;
    order.payAmount = 32.1;
    order.balanceRefund = 0;
    order.timeline = OrderManager.timeline([
      ['订单完成', '', '', false],
      ['等待配送', '', '2026-11-28 10:29:00', true],
      ['支付成功', '', '2026-11-28 10:24:02', true],
      ['订单提交成功', '', '2026-11-28 10:24:00', true]
    ]);
    return order;
  }

  /** 待评价订单（演示待评价 tab 真实数据） */
  private static seedToReviewOrder(): OrderBean {
    let products = CommodityRepository.getBySeedIds(['apple', 'milk']);
    let items: OrderItem[] = [];
    items.push(buildOrderItem(products[0], 12.9, 15.9, 1, '4个', '份', '', ''));
    items.push(buildOrderItem(products[1], 9.9, 12.9, 1, '950ml', '盒', '', ''));

    let order = new OrderBean();
    order.id = 'order_seed_review';
    order.orderNo = '2611290945007654321';
    order.statusCode = OrderStatus.TO_REVIEW;
    order.statusText = orderStatusText(OrderStatus.TO_REVIEW);
    order.createTime = '2026-11-29 09:45:00';
    order.items = items;
    order.receiverName = '垚鑫先生';
    order.receiverPhone = '18888888888';
    order.receiverAddress = '上海市杨浦区政立路499号国正中心2号楼1楼';
    order.riderName = '王师傅';
    order.riderPhone = '13800138003';
    order.deliveryTime = '尽快送达 (10:00-10:15)';
    order.leavePlace = '联系不上我时放前台';
    order.outOfStockWay = '缺货时与我电话沟通';
    order.payMethodText = '抖音免密支付';
    order.goodsAmount = 22.8;
    order.packageFee = 0.6;
    order.basePackageFee = 0.6;
    order.deliveryFee = 0;
    order.baseDeliveryFee = 0;
    order.discountAmount = 3;
    order.payDiscount = 0;
    order.payAmount = 20.4;
    order.balanceRefund = 0;
    order.timeline = OrderManager.timeline([
      ['订单完成', '', '2026-11-29 10:12:30', true],
      ['等待配送', '', '2026-11-29 09:50:00', true],
      ['支付成功', '', '2026-11-29 09:45:02', true],
      ['订单提交成功', '', '2026-11-29 09:45:00', true]
    ]);
    return order;
  }

  /** 待支付订单（演示待支付 tab 真实数据） */
  private static seedUnpaidOrder(): OrderBean {
    let products = CommodityRepository.getBySeedIds(['banana', 'spinach']);
    let items: OrderItem[] = [];
    items.push(buildOrderItem(products[0], 9.9, 12.9, 1, '约1kg', '份', '', ''));
    items.push(buildOrderItem(products[1], 5.9, 7.5, 2, '约300g', '份', '', ''));

    let order = new OrderBean();
    order.id = 'order_seed_unpaid';
    order.orderNo = '2611281530009876543';
    order.statusCode = OrderStatus.UNPAID;
    order.statusText = orderStatusText(OrderStatus.UNPAID);
    order.createTime = '2026-11-28 15:30:00';
    order.items = items;
    order.receiverName = '垚鑫先生';
    order.receiverPhone = '18888888888';
    order.receiverAddress = '上海市杨浦区政立路499号国正中心2号楼1楼';
    order.riderName = '赵师傅';
    order.riderPhone = '13800138004';
    order.deliveryTime = '尽快送达 (15:50-16:00)';
    order.leavePlace = '联系不上我时放前台';
    order.outOfStockWay = '缺货时与我电话沟通';
    order.payMethodText = '抖音免密支付';
    order.goodsAmount = 21.7;
    order.packageFee = 0.6;
    order.basePackageFee = 0.6;
    order.deliveryFee = 5;
    order.baseDeliveryFee = 5;
    order.discountAmount = 0;
    order.payDiscount = 0;
    order.payAmount = 27.3;
    order.balanceRefund = 0;
    order.timeline = OrderManager.timeline([
      ['订单完成', '', '', false],
      ['等待配送', '', '', false],
      ['支付成功', '', '', false],
      ['订单提交成功', '', '2026-11-28 15:30:00', true]
    ]);
    return order;
  }

  /** 已取消订单 */
  private static seedCancelledOrder(): OrderBean {
    let products = CommodityRepository.getBySeedIds(['yogurt']);
    let items: OrderItem[] = [buildOrderItem(products[0], 13.9, 15.9, 1, '4杯', '组', '', '')];
    let order = new OrderBean();
    order.id = 'order_seed_cancelled';
    order.orderNo = '2611011722000000001';
    order.statusCode = OrderStatus.CANCELLED;
    order.statusText = orderStatusText(OrderStatus.CANCELLED);
    order.createTime = '2026-11-01 17:22:25';
    order.items = items;
    order.receiverName = '垚鑫先生';
    order.receiverPhone = '18888888888';
    order.receiverAddress = '上海市杨浦区政立路499号国正中心2号楼1楼';
    order.riderName = '孙师傅';
    order.riderPhone = '13800138005';
    order.deliveryTime = '尽快送达 (17:40-17:50)';
    order.leavePlace = '联系不上我时放前台';
    order.outOfStockWay = '缺货时与我电话沟通';
    order.payMethodText = '抖音免密支付';
    order.goodsAmount = 13.9;
    order.packageFee = 0.6;
    order.basePackageFee = 0.6;
    order.deliveryFee = 5;
    order.baseDeliveryFee = 5;
    order.discountAmount = 0;
    order.payDiscount = 0;
    order.payAmount = 19.5;
    order.balanceRefund = 0;
    order.timeline = OrderManager.timeline([
      ['订单已取消', '超时未支付，订单已自动取消', '2026-11-01 17:52:25', true],
      ['订单提交成功', '', '2026-11-01 17:22:25', true]
    ]);
    return order;
  }
}
