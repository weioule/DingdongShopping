import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';

/**
 * @author weioule
 * @date 2025-11-05
 * 失效商品（补货中/已下架）
 */
export class InvalidItem {
  name: string = '';
  price: number = 0;
  /** 补货中 / 已下架 */
  status: string = '';
  pic: Resource = $r('[module_base].media.img_product1');
}

/**
 * @author weioule
 * @date 2025-11-05
 * 收货地址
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

/**
 * @author weioule
 * @date 2025-11-05
 * 购物车/确认订单页 Mock 数据
 * 注意：commodityId 必须固定，否则加车联动会对不上
 */
export namespace CartMockData {

  /** 购物车页 - 全场换购商品 */
  export function getExchangeCommodities(): Commodity[] {
    let products = CommodityRepository.getBySeedIds(['apple', 'orange', 'lettuce', 'carrot']);
    let result: Commodity[] = [];
    for (let i = 0; i < products.length; i++) {
      let source = products[i];
      let item = new Commodity();
      item.commodityId = source.commodityId;
      item.commodityName = source.commodityName;
      item.commoditySubName = source.commoditySubName;
      item.commodityPic = source.commodityPic;
      item.commoditySpec = source.commoditySpec;
      item.commodityUnit = source.commodityUnit;
      item.hasStock = source.hasStock;
      item.minBuyQuantity = source.minBuyQuantity;
      item.salesVolume = source.salesVolume;
      item.price = Math.round(source.price * 80) / 100;
      item.oldPrice = source.price;
      item.discountTag = '8折换购';
      result.push(item);
    }
    return result;
  }

  /** 购物车页 - 更多商品推荐（分页，page 从 1 开始，每页 10 个） */
  export function getRecommendCommodities(page: number = 1): Commodity[] {
    let start = Math.max(0, page - 1) * 10;
    return CommodityRepository.getAll().slice(start, start + 10);
  }

  /** 确认订单页 - 顺手买一件 */
  export function getAlongsideCommodities(): Commodity[] {
    return CommodityRepository.getBySeedIds(['green_onion', 'carrot', 'milk', 'orange']);
  }

  /** 确认订单页 - 收货地址列表 */
  export function getMockAddresses(): AddressBean[] {
    let list: AddressBean[] = [];

    let a1 = new AddressBean();
    a1.id = 'addr_01';
    a1.address = '上海市杨浦区政立路499号国正中心2号楼1楼';
    a1.name = '垚鑫先生';
    a1.phone = '18888888888';
    a1.remark = '联系不上我时放前台';
    a1.tag = '家';
    a1.isDefault = true;
    a1.isCommon = true;
    list.push(a1);

    let a2 = new AddressBean();
    a2.id = 'addr_02';
    a2.address = '上海市杨浦区政立路499号国正中心2号楼2楼';
    a2.name = '垚鑫先生';
    a2.phone = '18888888889';
    a2.tag = '家';
    list.push(a2);

    let a3 = new AddressBean();
    a3.id = 'addr_03';
    a3.address = '上海市杨浦区政立路499号国正中心2号楼3楼';
    a3.name = '垚鑫先生';
    a3.phone = '18888888887';
    a3.tag = '家';
    list.push(a3);

    let a4 = new AddressBean();
    a4.id = 'addr_04';
    a4.address = '上海市杨浦区政立路499号国正中心2号楼5楼';
    a4.name = '兰女士';
    a4.phone = '18888888886';
    list.push(a4);

    return list;
  }

  /** 购物车页 - 失效商品 */
  export function getInvalidItems(): InvalidItem[] {
    let list: InvalidItem[] = [];

    let i1 = new InvalidItem();
    i1.name = '日日严选新鲜猪肝 约300g';
    i1.price = 5.99;
    i1.status = '补货中';
    i1.pic = $r('[module_base].media.img_product3');
    list.push(i1);

    let i2 = new InvalidItem();
    i2.name = '进口山竹 约500g';
    i2.price = 17.5;
    i2.status = '已下架';
    i2.pic = $r('[module_base].media.img_product4');
    list.push(i2);

    return list;
  }
}
