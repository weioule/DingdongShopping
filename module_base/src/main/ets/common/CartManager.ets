import { CartInfo, CartItem, FullReduction } from '../bean/CartBean';
import { Commodity } from '../bean/ClassifyBean';
import { preferences } from '@kit.ArkData';

/**
 * @author weioule
 * @date 2025-11-05
 * 全局购物车管理器
 * 所有组件统一通过 @StorageProp('cartInfo') 单向订阅 AppStorage 实现跨页面同步：
 * CartManager 每次修改都深克隆并写入全新引用 → 所有订阅组件自动刷新，无需事件总线
 * - preferences：本地持久化，重启后自动回显
 */
export class CartManager {
  private static readonly CART_INFO_KEY: string = 'cartInfo';
  private static readonly PREF_NAME: string = 'dingdong_cart';
  private static readonly PREF_KEY_ITEMS: string = 'cart_items';

  /** 获取购物车数据（首次调用时自动从本地恢复） */
  static getCartInfo(): CartInfo {
    let cartInfo = AppStorage.Get<CartInfo>(CartManager.CART_INFO_KEY);
    if (!cartInfo) {
      cartInfo = CartManager.restoreFromLocal();
      AppStorage.SetOrCreate(CartManager.CART_INFO_KEY, cartInfo);
    }
    return cartInfo;
  }

  /** 从本地 preferences 恢复购物车商品（无记录时返回默认空购物车） */
  private static restoreFromLocal(): CartInfo {
    let cartInfo = CartManager.createDefaultCartInfo();
    try {
      let pref = preferences.getPreferencesSync(getContext(), { name: CartManager.PREF_NAME });
      let json = pref.getSync(CartManager.PREF_KEY_ITEMS, '') as string;
      if (json.length === 0) {
        return cartInfo;
      }
      let arr = JSON.parse(json) as Array<Record<string, Object>>;
      for (let i = 0; i < arr.length; i++) {
        let raw = arr[i];
        let item = new CartItem();
        item.commodityId = raw['commodityId'] as string;
        item.commodityName = raw['commodityName'] as string;
        item.commodityPic = raw['commodityPic'] as Resource;
        item.commoditySpec = raw['commoditySpec'] as string;
        item.commodityUnit = raw['commodityUnit'] as string;
        item.commoditySubName = raw['commoditySubName'] as string;
        item.price = raw['price'] as number;
        item.oldPrice = raw['oldPrice'] as number;
        item.quantity = raw['quantity'] as number;
        item.hasStock = raw['hasStock'] as boolean;
        item.minBuyQuantity = raw['minBuyQuantity'] as number;
        item.salesVolume = raw['salesVolume'] as number;
        item.discountTag = raw['discountTag'] as string;
        item.checked = raw['checked'] as boolean;
        cartInfo.cartItems.push(item);
      }
      CartManager.refreshAllChecked(cartInfo);
    } catch (e) {
      // 本地数据异常时静默降级为空购物车
    }
    return cartInfo;
  }

  /** 持久化购物车商品到本地 preferences */
  private static persistToLocal(info: CartInfo): void {
    try {
      let pref = preferences.getPreferencesSync(getContext(), { name: CartManager.PREF_NAME });
      pref.putSync(CartManager.PREF_KEY_ITEMS, JSON.stringify(info.cartItems));
      pref.flush();
    } catch (e) {
      // 写盘失败不影响内存态
    }
  }

  /** 初始化默认购物车数据 */
  private static createDefaultCartInfo(): CartInfo {
    let cartInfo = new CartInfo();
    cartInfo.deliveryFee = 5;
    cartInfo.freeDeliveryThreshold = 39;

    let fr1 = new FullReduction();
    fr1.fullAmount = 49;
    fr1.reductionAmount = 5;
    fr1.description = '满49减5';
    let fr2 = new FullReduction();
    fr2.fullAmount = 99;
    fr2.reductionAmount = 12;
    fr2.description = '满99减12';
    cartInfo.fullReductions.push(fr1);
    cartInfo.fullReductions.push(fr2);

    return cartInfo;
  }

  /** 保存并通知刷新（深度克隆，确保所有引用变化触发 ArkUI 重建） */
  private static saveAndNotify(oldInfo: CartInfo): void {
    let next = new CartInfo();
    next.deliveryFee = oldInfo.deliveryFee;
    next.freeDeliveryThreshold = oldInfo.freeDeliveryThreshold;
    next.isAllChecked = oldInfo.isAllChecked;
    // 克隆满减数组（保持引用即可，购物车操作不改这个）
    let newFR: FullReduction[] = [];
    for (let i = 0; i < oldInfo.fullReductions.length; i++) {
      newFR.push(oldInfo.fullReductions[i]);
    }
    next.fullReductions = newFR;
    // ★★★ 深度克隆每个 CartItem！确保 ForEach 传全新引用 → @Prop 浅比较通过 → 子组件重建
    let newItems: CartItem[] = [];
    for (let i = 0; i < oldInfo.cartItems.length; i++) {
      let src = oldInfo.cartItems[i];
      let clone = new CartItem();
      clone.commodityId = src.commodityId;
      clone.commodityName = src.commodityName;
      clone.commodityPic = src.commodityPic;
      clone.commoditySpec = src.commoditySpec;
      clone.commodityUnit = src.commodityUnit;
      clone.commoditySubName = src.commoditySubName;
      clone.price = src.price;
      clone.oldPrice = src.oldPrice;
      clone.quantity = src.quantity;
      clone.hasStock = src.hasStock;
      clone.minBuyQuantity = src.minBuyQuantity;
      clone.salesVolume = src.salesVolume;
      clone.discountTag = src.discountTag;
      clone.checked = src.checked;
      newItems.push(clone);
    }
    next.cartItems = newItems;
    AppStorage.SetOrCreate(CartManager.CART_INFO_KEY, next);
    CartManager.persistToLocal(next);
  }

  /** 稳定 id 前缀（历史数据用的是时间戳/随机 id，不含这些前缀） */
  private static readonly STABLE_ID_PREFIXES: string[] = [
    'goods_', 'home_diversion_', 'classify_goods_', 'hot_goods_',
    'exchange_', 'recommend_', 'alongside_'
  ];

  /** 是否为稳定 id */
  private static isStableId(id: string): boolean {
    for (let i = 0; i < CartManager.STABLE_ID_PREFIXES.length; i++) {
      if (id.startsWith(CartManager.STABLE_ID_PREFIXES[i])) {
        return true;
      }
    }
    return false;
  }

  /**
   * 查找商品在购物车中的下标
   * 1. 优先按商品 id 精确匹配
   * 2. 兜底：历史随机 id 的商品按商品名称匹配（兼容改造前的购物车数据）
   */
  private static findItemIndex(cartInfo: CartInfo, commodity: Commodity): number {
    for (let i = 0; i < cartInfo.cartItems.length; i++) {
      if (cartInfo.cartItems[i].commodityId === commodity.commodityId) {
        return i;
      }
    }
    for (let i = 0; i < cartInfo.cartItems.length; i++) {
      let item = cartInfo.cartItems[i];
      if (!CartManager.isStableId(item.commodityId) && item.commodityName === commodity.commodityName) {
        return i;
      }
    }
    return -1;
  }

  /**
   * 商品在购物车中的数量（加车角标使用，与 addCommodity 保持同一匹配规则）
   * 传入 cartInfo 而非内部取全局状态，保证组件在 AppStorage 变化后能触发刷新
   */
  static getCommodityQuantity(cartInfo: CartInfo, commodity: Commodity): number {
    let index = CartManager.findItemIndex(cartInfo, commodity);
    return index >= 0 ? cartInfo.cartItems[index].quantity : 0;
  }

  /** 添加商品到购物车 */
  static addCommodity(commodity: Commodity): void {
    CartManager.addCommodities([commodity]);
  }

  /** 批量添加商品，合并为一次状态通知和持久化，供 AI 菜谱清单等场景复用 */
  static addCommodities(commodities: Commodity[]): void {
    if (commodities.length === 0) {
      return;
    }
    let cartInfo = CartManager.getCartInfo();
    for (let i = 0; i < commodities.length; i++) {
      let commodity = commodities[i];
      let existingIndex = CartManager.findItemIndex(cartInfo, commodity);
      if (existingIndex >= 0) {
        cartInfo.cartItems[existingIndex].quantity++;
        // 再次加购的商品应进入结算清单
        cartInfo.cartItems[existingIndex].checked = true;
      } else {
        let cartItem = new CartItem(commodity);
        cartItem.quantity = commodity.minBuyQuantity > 0 ? commodity.minBuyQuantity : 1;
        cartItem.checked = true;
        cartInfo.cartItems.push(cartItem);
      }
    }
    CartManager.refreshAllChecked(cartInfo);
    CartManager.saveAndNotify(cartInfo);
  }

  /** 从购物车移除商品 */
  static removeCommodity(commodityId: string): void {
    let cartInfo = CartManager.getCartInfo();
    cartInfo.cartItems = cartInfo.cartItems.filter(item => item.commodityId !== commodityId);
    CartManager.refreshAllChecked(cartInfo);
    CartManager.saveAndNotify(cartInfo);
  }

  /** 批量删除选中商品 */
  static removeChecked(): void {
    let cartInfo = CartManager.getCartInfo();
    cartInfo.cartItems = cartInfo.cartItems.filter(item => !item.checked);
    CartManager.refreshAllChecked(cartInfo);
    CartManager.saveAndNotify(cartInfo);
  }

  /** 清空购物车 */
  static clear(): void {
    let cartInfo = CartManager.getCartInfo();
    cartInfo.cartItems = [];
    CartManager.refreshAllChecked(cartInfo);
    CartManager.saveAndNotify(cartInfo);
  }

  /** 切换全选 */
  static toggleAllChecked(): void {
    let cartInfo = CartManager.getCartInfo();
    cartInfo.isAllChecked = !cartInfo.isAllChecked;
    for (let i = 0; i < cartInfo.cartItems.length; i++) {
      cartInfo.cartItems[i].checked = cartInfo.isAllChecked;
    }
    CartManager.refreshAllChecked(cartInfo);
    CartManager.saveAndNotify(cartInfo);
  }

  /** 切换单个商品选中状态 */
  static toggleItemChecked(commodityId: string): void {
    let cartInfo = CartManager.getCartInfo();
    for (let i = 0; i < cartInfo.cartItems.length; i++) {
      if (cartInfo.cartItems[i].commodityId === commodityId) {
        cartInfo.cartItems[i].checked = !cartInfo.cartItems[i].checked;
        break;
      }
    }
    CartManager.refreshAllChecked(cartInfo);
    CartManager.saveAndNotify(cartInfo);
  }

  /** 商品数量 +1 */
  static increaseQuantity(commodityId: string): void {
    let cartInfo = CartManager.getCartInfo();
    for (let i = 0; i < cartInfo.cartItems.length; i++) {
      if (cartInfo.cartItems[i].commodityId === commodityId) {
        cartInfo.cartItems[i].quantity++;
        break;
      }
    }
    CartManager.refreshAllChecked(cartInfo);
    CartManager.saveAndNotify(cartInfo);
  }

  /** 商品数量 -1 */
  static decreaseQuantity(commodityId: string): void {
    let cartInfo = CartManager.getCartInfo();
    for (let i = 0; i < cartInfo.cartItems.length; i++) {
      if (cartInfo.cartItems[i].commodityId === commodityId) {
        if (cartInfo.cartItems[i].quantity > 1) {
          cartInfo.cartItems[i].quantity--;
        }
        break;
      }
    }
    CartManager.refreshAllChecked(cartInfo);
    CartManager.saveAndNotify(cartInfo);
  }

  /** 获取购物车商品总数 */
  static getTotalCount(): number {
    let cartInfo = CartManager.getCartInfo();
    let count = 0;
    for (let i = 0; i < cartInfo.cartItems.length; i++) {
      count += cartInfo.cartItems[i].quantity;
    }
    return count;
  }

  /** 刷新全选状态 */
  private static refreshAllChecked(cartInfo: CartInfo): void {
    if (cartInfo.cartItems.length > 0) {
      cartInfo.isAllChecked = true;
      for (let i = 0; i < cartInfo.cartItems.length; i++) {
        if (!cartInfo.cartItems[i].checked) {
          cartInfo.isAllChecked = false;
          break;
        }
      }
    } else {
      cartInfo.isAllChecked = false;
    }
  }
}
