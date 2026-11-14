/**
 * @author weioule
 * @date 2026-11-01
 * 商品 id 生成工具
 * 同一商品在任意页面、任意时刻都必须生成相同的 id，购物车数量才能正确匹配。
 * 严禁使用时间戳 / 随机数作为 id：每次刷新都会变，导致加购数量对不上、购物车里出现重复商品。
 */
export class CommodityIdUtil {
  /**
   * 生成稳定的商品 id
   * @param prefix 业务前缀，如 home_goods / classify_goods / search_goods
   * @param segments 能稳定区分该商品的维度（列表索引、分类 id、搜索关键字等）
   */
  static stable(prefix: string, segments: Array<string>): string {
    let id: string = prefix;
    for (let i = 0; i < segments.length; i++) {
      id = id + '_' + segments[i];
    }
    return id;
  }
}
