import { AddressBean } from '../bean/AddressBean';

/**
 * 收货地址管理器：跨模块共享「地址列表」与「当前选中地址」
 * 与 DeliveryTimeManager 一样，全部用 AppStorage 承载，首页、确认订单页、
 * 添加地址页都通过同一个 key 读写，避免状态分裂。
 *
 * AppStorage key：
 * - addressList: 完整地址列表（数组，首次为空时由本模块注入默认 mock 数据）
 * - selectedAddressId: 当前选中地址的 id（首页/确认订单页共用）
 *
 * @author weioule
 * @date 2026-11-29
 */
export class AddressManager {
  /** AppStorage key：地址列表 */
  static readonly LIST_KEY: string = 'addressList';
  /** AppStorage key：当前选中地址 id */
  static readonly SELECTED_ID_KEY: string = 'selectedAddressId';

  /** 构造一个地址实例（ArkTS 下用工厂方法避免 new 推断为 any） */
  private static makeAddress(id: string, address: string, name: string, phone: string,
    tag: string, isDefault: boolean, isCommon: boolean, remark: string): AddressBean {
    let bean: AddressBean = new AddressBean();
    bean.id = id;
    bean.address = address;
    bean.name = name;
    bean.phone = phone;
    bean.tag = tag;
    bean.isDefault = isDefault;
    bean.isCommon = isCommon;
    bean.remark = remark;
    return bean;
  }

  /** 注入默认地址列表（仅在 AppStorage 中尚未存在时调用） */
  private static ensureDefaultList(): AddressBean[] {
    let existing = AppStorage.get<AddressBean[]>(AddressManager.LIST_KEY);
    if (existing && existing.length > 0) {
      return existing;
    }
    let list: AddressBean[] = [
      AddressManager.makeAddress('addr_01', '上海市杨浦区政立路499号国正中心2号楼1楼',
        '垚鑫先生', '18888888888', '家', true, true, '联系不上我时放前台'),
      AddressManager.makeAddress('addr_02', '上海市杨浦区政立路499号国正中心2号楼2楼',
        '垚鑫先生', '18888888889', '家', false, false, ''),
      AddressManager.makeAddress('addr_03', '上海市杨浦区政立路499号国正中心2号楼3楼',
        '垚鑫先生', '18888888887', '家', false, false, ''),
      AddressManager.makeAddress('addr_04', '上海市杨浦区政立路499号国正中心2号楼5楼',
        '兰女士', '18888888886', '', false, false, '')
    ];
    AppStorage.setOrCreate(AddressManager.LIST_KEY, list);
    return list;
  }

  /** 读取地址列表（首次调用会自动注入默认数据） */
  static getList(): AddressBean[] {
    return AddressManager.ensureDefaultList();
  }

  /** 写入地址列表 */
  static setList(list: AddressBean[]): void {
    AppStorage.setOrCreate(AddressManager.LIST_KEY, list);
  }

  /** 读取当前选中地址 id */
  static getSelectedId(): string {
    let id = AppStorage.get<string>(AddressManager.SELECTED_ID_KEY);
    return id ? id : '';
  }

  /** 写入当前选中地址 id */
  static setSelectedId(id: string): void {
    AppStorage.setOrCreate(AddressManager.SELECTED_ID_KEY, id);
  }

  /** 根据 id 在列表中查找地址；找不到时优先返回默认地址（公开方法，供 @StorageLink 派生当前选中地址） */
  static findByIdPublic(list: AddressBean[], id: string): AddressBean | null {
    if (!list || list.length === 0) {
      return null;
    }
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === id) {
        return list[i];
      }
    }
    for (let i = 0; i < list.length; i++) {
      if (list[i].isDefault) {
        return list[i];
      }
    }
    return list[0];
  }

  /** 综合读取：根据选中 id 在列表中解析出当前地址；未选过时回退默认地址 */
  static getSelectedAddress(): AddressBean | null {
    let list: AddressBean[] = AddressManager.getList();
    let id: string = AddressManager.getSelectedId();
    if (id.length === 0) {
      return AddressManager.findByIdPublic(list, '');
    }
    return AddressManager.findByIdPublic(list, id);
  }

  /** 选中某个地址并写入 AppStorage */
  static select(addr: AddressBean): void {
    AddressManager.setSelectedId(addr.id);
  }
}
