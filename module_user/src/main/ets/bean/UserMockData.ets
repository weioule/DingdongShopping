import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';

export class UserToolBean {
  title: string = '';
  icon: Resource = $r('sys.symbol.house');
  action: string = '';
}

export class GreenBenefitBean {
  id: string = '';
  title: string = '';
  subtitle: string = '';
  type: number = 0;
}

export class MessageBean {
  title: string = '';
  subtitle: string = '暂无消息';
  icon: Resource = $r('sys.symbol.bell');
  color: string = '#2BB856';
  badge: string = '';
}

export class UserOrderItem {
  commodity: Commodity = new Commodity();
  quantity: number = 1;
}

export class UserOrderBean {
  id: string = '';
  time: string = '';
  status: string = '';
  items: UserOrderItem[] = [];
  amount: number = 0;
  deliveryFee: number = 0;
}

/** 用户中心本地 Mock，商品 ID 保持稳定以复用全局购物车数量。 */
export namespace UserMockData {
  function snapshot(source: Commodity, price: number, oldPrice: number): Commodity {
    let item = new Commodity();
    item.commodityId = source.commodityId;
    item.commodityName = source.commodityName;
    item.commoditySubName = source.commoditySubName;
    item.commoditySpec = source.commoditySpec;
    item.commodityPic = source.commodityPic;
    item.commodityUnit = source.commodityUnit;
    item.discountTag = source.discountTag;
    item.hasStock = source.hasStock;
    item.minBuyQuantity = source.minBuyQuantity;
    item.price = price;
    item.oldPrice = oldPrice;
    return item;
  }

  function tool(title: string, icon: Resource, action: string): UserToolBean {
    let item = new UserToolBean();
    item.title = title;
    item.icon = icon;
    item.action = action;
    return item;
  }

  function message(title: string, icon: Resource, color: string): MessageBean {
    let item = new MessageBean();
    item.title = title;
    item.icon = icon;
    item.color = color;
    return item;
  }

  export function getRecommendCommodities(page: number = 1): Commodity[] {
    let start = Math.max(0, page - 1) * 20;
    return CommodityRepository.getAll().slice(start, start + 20);
  }

  function greenBenefit(id: string, title: string, subtitle: string, type: number): GreenBenefitBean {
    let item = new GreenBenefitBean();
    item.id = id;
    item.title = title;
    item.subtitle = subtitle;
    item.type = type;
    return item;
  }

  export function getGreenBenefits(): GreenBenefitBean[] {
    return [
      greenBenefit('free_vegetables', '免费领菜', '36款可选', 0),
      greenBenefit('member_coupon', '绿卡专享券', '限品类', 1),
      greenBenefit('free_delivery', '免配送费', '省心送到家', 2),
      greenBenefit('member_price', '绿卡专享价', '专享超值购', 3),
      greenBenefit('lifestyle', '生活特权', '142款优质品牌', 4),
      greenBenefit('opening_gift', '开卡礼', '送25元全场券', 5)
    ];
  }

  function getOrderSnapshots(): Commodity[] {
    let products = CommodityRepository.getBySeedIds(['shrimp', 'north_tofu', 'basa_fillet', 'noodles',
      'yogurt', 'green_onion']);
    return [
      snapshot(products[0], 25.9, 26.9),
      snapshot(products[1], 6.79, 8.9),
      snapshot(products[2], 19.9, 25.9),
      snapshot(products[3], 12.8, 15.9),
      snapshot(products[4], 13.9, 15.9),
      snapshot(products[5], 1.99, 2.99)
    ];
  }

  /** 第一行工具：彩色图标，与设计图一致。 */
  export function getFirstTools(): UserToolBean[] {
    let list: UserToolBean[] = [];
    list.push(tool('会员鱼塘', $r('app.media.ic_tool_fish'), '鱼塘'));
    list.push(tool('精选榜单', $r('app.media.ic_tool_trophy'), '榜单'));
    list.push(tool('入群领券', $r('app.media.ic_tool_group'), '入群'));
    list.push(tool('邀请有礼', $r('app.media.ic_tool_invite'), '邀请'));
    list.push(tool('助力领券', $r('app.media.ic_tool_ticket'), '助力'));
    list.push(tool('鲜周刊', $r('app.media.ic_tool_weekly'), '周刊'));
    list.push(tool('赠品日历', $r('app.media.ic_tool_gift'), '赠品'));
    list.push(tool('抽奖中心', $r('app.media.ic_tool_lottery'), '抽奖'));
    list.push(tool('查添加剂', $r('app.media.ic_tool_ingredient'), '添加剂'));
    return list;
  }

  /** 第二行工具：黑色单色系统符号。 */
  export function getSecondTools(): UserToolBean[] {
    let list: UserToolBean[] = [];
    list.push(tool('收货地址', $r('sys.symbol.mappin_and_rectangle'), 'address'));
    list.push(tool('开具发票', $r('sys.symbol.doc_plaintext'), '发票'));
    list.push(tool('今天吃啥', $r('sys.symbol.fork_knife'), '吃啥'));
    list.push(tool('合作招募', $r('sys.symbol.handshake'), '合作'));
    list.push(tool('收藏', $r('sys.symbol.star'), '收藏'));
    list.push(tool('意见反馈', $r('sys.symbol.square_and_pencil'), '反馈'));
    list.push(tool('商品预定', $r('sys.symbol.bag'), '预定'));
    list.push(tool('饮食记录', $r('sys.symbol.doc_text'), '饮食'));
    list.push(tool('企业采购', $r('sys.symbol.briefcase'), '采购'));
    list.push(tool('公众号', $r('sys.symbol.message'), '公众号'));
    list.push(tool('人才招聘', $r('sys.symbol.person_badge_plus'), '招聘'));
    return list;
  }

  export function getMessages(): MessageBean[] {
    let list: MessageBean[] = [];
    list.push(message('绿卡会员', $r('sys.symbol.crown'), '#16844A'));
    list.push(message('订阅消息', $r('sys.symbol.bookmark'), '#8979E8'));
    list.push(message('提醒消息', $r('sys.symbol.bell'), '#F5B82E'));
    list.push(message('我的农场', $r('sys.symbol.house'), '#8B7CE6'));
    list.push(message('客服消息', $r('sys.symbol.headphones'), '#42A9DF'));
    list.push(message('重要通知', $r('sys.symbol.star'), '#F6B91F'));
    list.push(message('骑手消息', $r('sys.symbol.message'), '#36BE60'));
    return list;
  }

  function orderItem(item: Commodity, quantity: number = 1): UserOrderItem {
    let orderItem = new UserOrderItem();
    orderItem.commodity = item;
    orderItem.quantity = quantity;
    return orderItem;
  }

  export function getOrders(): UserOrderBean[] {
    let products = getOrderSnapshots();
    let orders: UserOrderBean[] = [];

    let cancelled = new UserOrderBean();
    cancelled.id = 'order_20261106';
    cancelled.time = '2026-11-01 17:22:25';
    cancelled.status = '已取消';
    cancelled.amount = 16.14;
    cancelled.deliveryFee = 5;
    cancelled.items.push(orderItem(products[4]));
    orders.push(cancelled);

    let completed = new UserOrderBean();
    completed.id = 'order_20261006';
    completed.time = '2026-10-06 19:00:04';
    completed.status = '已完成';
    completed.amount = 76.69;
    for (let i = 0; i < products.length; i++) {
      completed.items.push(orderItem(products[i], 2));
    }
    orders.push(completed);

    let finished = new UserOrderBean();
    finished.id = 'order_20260926';
    finished.time = '2026-09-26 20:37:14';
    finished.status = '已完成';
    finished.amount = 56.19;
    finished.items.push(orderItem(products[3], 2));
    finished.items.push(orderItem(products[1], 2));
    finished.items.push(orderItem(products[2]));
    finished.items.push(orderItem(products[4]));
    finished.items.push(orderItem(products[5]));
    orders.push(finished);
    return orders;
  }
}
