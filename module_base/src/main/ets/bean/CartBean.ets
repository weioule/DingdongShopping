import { Commodity } from './ClassifyBean';

/**
 * @author weioule
 * @date 2025-11-05
 * 满减活动
 */
@Observed
export class FullReduction {
  /** 满减条件金额 */
  fullAmount: number = 0;
  /** 优惠金额 */
  reductionAmount: number = 0;
  /** 描述 */
  description: string = '';
}

/**
 * @author weioule
 * @date 2025-11-05
 * 购物车商品条目
 */
@Observed
export class CartItem {
  constructor(commodity?: Commodity) {
    if (commodity) {
      this.commodityId = commodity.commodityId;
      this.commodityName = commodity.commodityName;
      this.commodityPic = commodity.commodityPic;
      this.commoditySpec = commodity.commoditySpec;
      this.commodityUnit = commodity.commodityUnit;
      this.price = commodity.price;
      this.oldPrice = commodity.oldPrice;
      this.hasStock = commodity.hasStock;
      this.minBuyQuantity = commodity.minBuyQuantity;
      this.commoditySubName = commodity.commoditySubName;
      this.salesVolume = commodity.salesVolume;
      this.discountTag = commodity.discountTag;
    }
  }

  commodityId: string = '';
  commodityName: string = '';
  commodityPic: Resource = $r("app.media.img_product1");
  commoditySpec: string = '';
  commodityUnit: string = '';
  commoditySubName: string = '';
  price: number = 0;
  oldPrice: number = 0;
  quantity: number = 1;
  hasStock: boolean = true;
  minBuyQuantity: number = 0;
  salesVolume: number = 0;
  discountTag: string = '';
  checked: boolean = true;

  /** 小计金额 */
  get subtotal(): number {
    return this.price * this.quantity;
  }
}

/**
 * @author weioule
 * @date 2025-11-05
 * 购物车数据
 */
@Observed
export class CartInfo {
  /** 购物车商品列表 */
  cartItems: CartItem[] = [];
  /** 满减活动列表 */
  fullReductions: FullReduction[] = [];
  /** 配送费 */
  deliveryFee: number = 5;
  /** 免配送费门槛 */
  freeDeliveryThreshold: number = 39;
  /** 是否全选 */
  isAllChecked: boolean = true;

  /** 选中商品总金额 */
  get totalAmount(): number {
    let total = 0;
    for (let i = 0; i < this.cartItems.length; i++) {
      if (this.cartItems[i].checked) {
        total += this.cartItems[i].subtotal;
      }
    }
    return total;
  }

  /** 选中商品数量 */
  get totalCount(): number {
    let count = 0;
    for (let i = 0; i < this.cartItems.length; i++) {
      if (this.cartItems[i].checked) {
        count += this.cartItems[i].quantity;
      }
    }
    return count;
  }

  /** 选中商品件数（去重） */
  get selectedItemCount(): number {
    let count = 0;
    for (let i = 0; i < this.cartItems.length; i++) {
      if (this.cartItems[i].checked) {
        count++;
      }
    }
    return count;
  }

  /** 计算当前可用的满减 */
  get currentFullReduction(): FullReduction | null {
    let result: FullReduction | null = null;
    for (let i = 0; i < this.fullReductions.length; i++) {
      if (this.totalAmount >= this.fullReductions[i].fullAmount) {
        if (result === null || this.fullReductions[i].reductionAmount > result.reductionAmount) {
          result = this.fullReductions[i];
        }
      }
    }
    return result;
  }

  /** 下一个未达成的满减 */
  get nextFullReduction(): FullReduction | null {
    for (let i = 0; i < this.fullReductions.length; i++) {
      if (this.totalAmount < this.fullReductions[i].fullAmount) {
        return this.fullReductions[i];
      }
    }
    return null;
  }

  /** 实际支付金额（扣除满减后 + 配送费）；无勾选商品时为 0 */
  get payAmount(): number {
    if (this.selectedItemCount === 0) {
      return 0;
    }
    let pay = this.totalAmount;
    let reduction = this.currentFullReduction;
    if (reduction !== null) {
      pay -= reduction.reductionAmount;
    }
    // 配送费
    if (this.totalAmount < this.freeDeliveryThreshold) {
      pay += this.deliveryFee;
    }
    return pay > 0 ? pay : 0;
  }

  /** 还需多少钱可免配送费（无勾选商品或已达标时返回 0） */
  get needForFreeDelivery(): number {
    if (this.selectedItemCount === 0) {
      return 0;
    }
    if (this.totalAmount >= this.freeDeliveryThreshold) {
      return 0;
    }
    return this.freeDeliveryThreshold - this.totalAmount;
  }
}
