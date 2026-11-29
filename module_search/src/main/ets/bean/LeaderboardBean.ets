import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';

export class LeaderboardBean {
  name: string = ''
  /** 榜单对应的一级分类 ID，空字符串表示全品类 */
  categoryId: string = ''
  list: Commodity[] = []
}

export class LeaderboardDetailBean {
  name: string = ''
  unit: string = ''
  heat: number = 0
  type: number = 0 //0=商品  1=热搜
  price: number = 0
  specifications: string = ''
  picUrl: Resource = $r("[module_base].media.img_product1")
}