/**
 * 收货地址数据模型（跨模块共享）
 * 原仅 module_shopping_cart 使用，首页左上角地址栏也需要读取/选择地址，
 * 故上移到 module_base，购物车模块与首页模块共用同一份定义。
 *
 * @author weioule
 * @date 2026-11-29
 */
export class AddressBean {
  id: string = '';
  address: string = '';
  name: string = '';
  phone: string = '';
  remark: string = '';
  /** 地址标签：家 / 公司 等 */
  tag: string = '';
  isDefault: boolean = false;
  isCommon: boolean = false;
}
