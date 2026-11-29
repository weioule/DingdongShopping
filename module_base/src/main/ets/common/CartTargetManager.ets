/**
 * @author weioule
 * @date 2026-11-28
 * 购物车终点坐标管理器
 *
 * 不同页面购物车图标的位置不同：
 * - 主 Tab（Index）：底部 TabBar 第 4 个 tab（index=3）的图标位置
 * - 二级页面（详情页、评价页等）：页面自己的购物车图标
 *
 * 2026-11-22 改造：
 * - pageTarget 由「全局唯一」改为「按 pageKey 隔离的坐标表」。
 *   旧方案中任意页面的图标 onAreaChange 都会覆盖全局 pageTarget，
 *   从详情页返回搜索页后终点常被覆盖成详情页/主 Tab 位置，且依赖
 *   onPageShow/aboutToDisappear 的清理-恢复时序，无法彻底避免错乱。
 *   现在每个页面的 FlyToCartOverlay 只读取自己 pageKey 的坐标，
 *   页面之间互不干扰，不再需要清理/恢复逻辑。
 */
export class CartTargetManager {
  /** 主 Tab 购物车图标屏幕中心坐标 */
  private static mainTarget: Point | null = null;
  /** 各二级页面购物车图标屏幕中心坐标（key = 页面标识） */
  private static pageTargets: Map<string, Point> = new Map();

  static setMainTarget(x: number, y: number): void {
    CartTargetManager.mainTarget = new Point(x, y);
  }

  /** 注册某个二级页面的购物车终点坐标；pageKey 为空时忽略（主 Tab 用 setMainTarget） */
  static setPageTarget(pageKey: string, x: number, y: number): void {
    if (pageKey === '') {
      return;
    }
    CartTargetManager.pageTargets.set(pageKey, new Point(x, y));
  }

  /** 有 pageKey 时优先取本页坐标，取不到或未传 pageKey 时回退主 Tab 坐标 */
  static getTarget(pageKey: string = ''): Point | null {
    if (pageKey !== '') {
      const target = CartTargetManager.pageTargets.get(pageKey);
      if (target) {
        return target;
      }
    }
    return CartTargetManager.mainTarget;
  }
}

/** 坐标点（ArkTS 禁止对象字面量作为类型，必须显式 class） */
export class Point {
  x: number = 0;
  y: number = 0;
  constructor(x: number = 0, y: number = 0) {
    this.x = x;
    this.y = y;
  }
}
