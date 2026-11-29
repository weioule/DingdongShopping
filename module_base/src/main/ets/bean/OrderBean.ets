import { Commodity } from './ClassifyBean';

/**
 * @author weioule
 * @date 2026-11-28
 * 订单状态码
 * 0 待支付  1 待收货  2 待评价  3 已完成  -1 已取消
 */
export enum OrderStatus {
  UNPAID = 0,
  TO_RECEIVE = 1,
  TO_REVIEW = 2,
  COMPLETED = 3,
  CANCELLED = -1
}

/** 订单商品明细（下单时的快照，与购物车解耦） */
@Observed
export class OrderItem {
  commodityId: string = '';
  commodityName: string = '';
  commodityPic: Resource = $r('app.media.img_product1');
  /** 展示规格，如 "约100g" */
  commoditySpec: string = '';
  /** 计价单位，如 "份" */
  commodityUnit: string = '';
  /** 实付单价 */
  price: number = 0;
  /** 划线原价（原价/份） */
  originalPrice: number = 0;
  quantity: number = 1;
  /** 小计（实付） */
  subtotal: number = 0;
  /** 称重退差价文案，如 "因重量误差 2g，已返还 ¥0.03 至买菜金"；空则不展示 */
  weightRefundText: string = '';
  /** 角标文案，如 "GAP认证蔬果"；空则不展示 */
  badgeText: string = '';
}

/** 订单状态时间线节点 */
@Observed
export class OrderStatusEvent {
  /** 节点标题，如 "订单完成" */
  title: string = '';
  /** 节点描述（仅首个达成节点展示） */
  desc: string = '';
  /** 达成时间，如 "2026-10-06 19:20:10" */
  time: string = '';
  /** 是否已达成（绿点） */
  done: boolean = false;
}

/** 订单详情（下单时全量快照，供订单列表与订单详情页复用） */
@Observed
export class OrderBean {
  id: string = '';
  /** 订单编号，如 261006344315526973683 */
  orderNo: string = '';
  statusCode: number = OrderStatus.COMPLETED;
  /** 列表展示的状态文案，如 "订单完成" */
  statusText: string = '';
  /** 下单时间，如 2026-10-06 19:00:04 */
  createTime: string = '';

  items: OrderItem[] = [];

  /** 收货人 */
  receiverName: string = '';
  receiverPhone: string = '';
  receiverAddress: string = '';

  /** 骑手（配送员）信息，未派单时为空 */
  riderName: string = '';
  riderPhone: string = '';

  /** 预约送达时间，如 "尽快送达 (19:14-19:29)" */
  deliveryTime: string = '';
  /** 联系不上时放指定位置，如 "放家门口" */
  leavePlace: string = '';
  /** 如遇缺货处理方式，如 "缺货时与我电话沟通" */
  outOfStockWay: string = '';

  /** 支付方式文案，如 "抖音免密支付" */
  payMethodText: string = '';

  /** 商品金额 */
  goodsAmount: number = 0;
  /** 包装费 */
  packageFee: number = 0;
  /** 基础包装费 */
  basePackageFee: number = 0;
  /** 配送费 */
  deliveryFee: number = 0;
  /** 基础配送费 */
  baseDeliveryFee: number = 0;
  /** 活动立减（正数，展示为 -¥） */
  discountAmount: number = 0;
  /** 余额抵扣（正数，展示为 -¥），0 则不展示该行 */
  balanceDeduction: number = 0;
  /** 支付优惠（如抖音立减 0.01），仅作 "(含¥0.01支付优惠)" 说明 */
  payDiscount: number = 0;
  /** 实付金额 */
  payAmount: number = 0;
  /** 称重差额返菜金（本单返 X 元），0 则不展示 */
  balanceRefund: number = 0;

  /** 状态时间线（最新在前） */
  timeline: OrderStatusEvent[] = [];
}

/** 状态码 -> 列表状态文案 */
export function orderStatusText(code: number): string {
  switch (code) {
    case OrderStatus.UNPAID:
      return '待支付';
    case OrderStatus.TO_RECEIVE:
      return '待收货';
    case OrderStatus.TO_REVIEW:
      return '待评价';
    case OrderStatus.COMPLETED:
      return '已完成';
    case OrderStatus.CANCELLED:
      return '已取消';
    default:
      return '';
  }
}

/** 状态码 -> 详情页标题 */
export function orderDetailTitle(code: number): string {
  switch (code) {
    case OrderStatus.UNPAID:
      return '等待支付';
    case OrderStatus.TO_RECEIVE:
      return '待收货';
    case OrderStatus.TO_REVIEW:
      return '订单完成';
    case OrderStatus.COMPLETED:
      return '订单完成';
    case OrderStatus.CANCELLED:
      return '订单已取消';
    default:
      return '订单详情';
  }
}

/** 从商品快照构造订单明细 */
export function buildOrderItem(commodity: Commodity, price: number, originalPrice: number,
  quantity: number, spec: string = '', unit: string = '', badgeText: string = '',
  weightRefundText: string = ''): OrderItem {
  let item = new OrderItem();
  item.commodityId = commodity.commodityId;
  item.commodityName = commodity.commodityName;
  item.commodityPic = commodity.commodityPic;
  item.commoditySpec = spec.length > 0 ? spec : commodity.commoditySpec;
  item.commodityUnit = unit.length > 0 ? unit : commodity.commodityUnit;
  item.price = price;
  item.originalPrice = originalPrice;
  item.quantity = quantity;
  item.subtotal = Math.round(price * quantity * 100) / 100;
  item.badgeText = badgeText;
  item.weightRefundText = weightRefundText;
  return item;
}
