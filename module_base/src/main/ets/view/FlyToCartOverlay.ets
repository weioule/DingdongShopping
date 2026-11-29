import { emitter } from '@kit.BasicServicesKit';
import { CartTargetManager, Point } from '../common/CartTargetManager';

/**
 * @author weioule
 * @date 2026-11-28
 * 抛物线飞入购物车动画组件
 *
 * 全屏透明覆盖层，通过 emitter 事件 + AppStorage 中转驱动动画。
 *
 * 触发流程：
 *   加购按钮 → AppStorage.Set('flyStartX/Y/Img', ...) → emitter.emit('flyToCart', { data: true })
 *   FlyOverlay 收到事件 → 从 AppStorage 读起点和图片 → 从 CartTargetManager 读终点 → 抛物线飞行
 *
 * 2026-11-28 改为并行多飞行体：
 *   原先单飞行体（if (flying) return）导致快速连点加购时，后几次点击被丢弃、无动画。
 *   现在每个 emitter 事件都启动一个独立飞行实例（FlyInstanceView），多个小图可同时并行飞向购物车（生鲜电商体验）。
 */

/** 抛物线总时长 */
const FLY_DURATION: number = 600;
/** 飞行图片尺寸（Image 组件固有大小，实际显示通过 scale 控制） */
const FLY_SIZE: number = 40;
/** 向上抬升的最小额外高度 */
const RISE_EXTRA: number = 80;
/** 飞行终点缩放 */
const END_SCALE: number = 0.25;
/** 飞行起始相对商品原图的缩放比例：列表商品图很大，起始飞行图若铺满原图会显得突兀，统一缩小一档 */
const START_SRC_RATIO: number = 0.6;

/** emitter 事件 */
const EVENT_FLY: string = 'flyToCart';
const EVENT_BOUNCE: string = 'cartBounce';

/** AppStorage 中转键 */
const KEY_IMG: string = 'fly_start_img';
const KEY_X: string = 'fly_start_x';
const KEY_Y: string = 'fly_start_y';
/** 商品图片实际展示宽高（用于初始 scale 计算） */
const KEY_SRC_W: string = 'fly_start_w';
const KEY_SRC_H: string = 'fly_start_h';

/** 单个飞行体的数据（纯数据对象，不参与观察；UI 由 FlyInstanceView 驱动） */
@Observed
export class FlyInstance {
  /** 唯一 id（用于 key） */
  id: number = 0;
  /** 是否正在飞行 */
  flying: boolean = false;
  /** 飞行图片 */
  img: Resource | null = null;
  /** 当前位置 X */
  x: number = 0;
  /** 当前位置 Y */
  y: number = 0;
  /** 当前缩放 */
  scale: number = 1;
  /** 当前透明度 */
  opacity: number = 1;
  /** 飞行动画 timer（不参与 UI 观察） */
  rafTimer: number = -1;
}

/** 自增 id（不用 Date.now 避免快速连点时重复） */
let flyInstanceIdSeq: number = 0;

/** 单个飞行体的视图组件：通过 @ObjectLink 观察 FlyInstance 字段变化驱动 Image 刷新 */
@Component
struct FlyInstanceView {
  @ObjectLink fly: FlyInstance;

  build() {
    Image(this.fly.img as Resource)
      .width(FLY_SIZE)
      .height(FLY_SIZE)
      .objectFit(ImageFit.Cover)
      .borderRadius(FLY_SIZE / 2)
      .border({ width: 2, color: Color.White })
      .shadow({ radius: 6, color: 'rgba(0,0,0,0.35)', offsetX: 0, offsetY: 3 })
      .opacity(this.fly.opacity)
      .scale({ x: this.fly.scale, y: this.fly.scale })
      .position({ x: this.fly.x, y: this.fly.y })
  }
}

@Component
export struct FlyToCartOverlay {
  /** 所属页面标识：只读取本页注册的购物车终点，避免被其他页面覆盖；主 Tab 不传（用 mainTarget） */
  @Prop pageKey: string = '';
  /** 并行飞行体列表（@Observed 类数组，push/splice 触发 ForEach 重渲染） */
  @State private flies: FlyInstance[] = [];

  aboutToAppear(): void {
    emitter.on(EVENT_FLY, this.handleFly);
  }

  aboutToDisappear(): void {
    emitter.off(EVENT_FLY, this.handleFly);
    // 清理所有飞行体 timer
    for (let i = 0; i < this.flies.length; i++) {
      this.stopRaf(this.flies[i]);
    }
  }

  private stopRaf(fly: FlyInstance): void {
    if (fly.rafTimer >= 0) {
      clearInterval(fly.rafTimer);
      fly.rafTimer = -1;
    }
  }

  /** emitter 回调：从 AppStorage 读起点和图片，启动一个新的并行飞行 */
  private handleFly = (_data: emitter.EventData): void => {
    const img = AppStorage.Get<Resource>(KEY_IMG);
    const sx = AppStorage.Get<number>(KEY_X) ?? 0;
    const sy = AppStorage.Get<number>(KEY_Y) ?? 0;
    if (img == null || (sx === 0 && sy === 0)) {
      return;
    }
    const target = CartTargetManager.getTarget(this.pageKey);
    if (target == null) {
      return;
    }
    // 读商品图片实际展示宽高（没存到的话用 FLY_SIZE 兜底，初始 scale=1）
    const srcW = AppStorage.Get<number>(KEY_SRC_W) ?? FLY_SIZE;
    const srcH = AppStorage.Get<number>(KEY_SRC_H) ?? FLY_SIZE;

    // 创建独立飞行体，追加到列表；旧飞行体不受影响，并行飞向购物车
    const fly = new FlyInstance();
    fly.id = ++flyInstanceIdSeq;
    this.flies.push(fly);
    this.startFly(fly, img, sx, sy, target, srcW, srcH);
  };

  /** 二次贝塞尔：t ∈ [0,1] */
  private quadBezier(t: number, p0: number, p1: number, p2: number): number {
    const oneM = 1 - t;
    return oneM * oneM * p0 + 2 * oneM * t * p1 + t * t * p2;
  }

  private startFly(fly: FlyInstance, img: Resource, sx: number, sy: number, target: Point, srcW: number, srcH: number): void {
    const ex = target.x;
    const ey = target.y;
    const midX = (sx + ex) / 2;
    const riseHeight = Math.max(Math.abs(sy - ey) * 0.4, RISE_EXTRA);
    const midY = Math.min(sy, ey) - riseHeight;

    // 初始 scale：让 FLY_SIZE(40) 的 Image 显示成「缩小后的商品图大小」，避免铺满原图显得突兀
    const startScale = Math.max(srcW, srcH) / FLY_SIZE * START_SRC_RATIO;

    fly.img = img;
    fly.flying = true;
    // 初始：缩小后的商品图，从原图中心位置起飞
    fly.scale = startScale;
    fly.opacity = 1;
    fly.x = sx - FLY_SIZE / 2;
    fly.y = sy - FLY_SIZE / 2;

    const startTime = Date.now();
    fly.rafTimer = setInterval(() => {
      const elapsed = Date.now() - startTime;
      const t = Math.min(elapsed / FLY_DURATION, 1);

      // 边飞边缩：从真实大小(startScale) 线性缩到 END_SCALE
      const bx = this.quadBezier(t, sx, midX, ex);
      const by = this.quadBezier(t, sy, midY, ey);
      const newScale = startScale - (startScale - END_SCALE) * t;
      const newOpacity = t < 0.7 ? 1 : 1 - (t - 0.7) * 1.3;

      fly.x = bx - FLY_SIZE / 2;
      fly.y = by - FLY_SIZE / 2;
      fly.opacity = newOpacity;
      fly.scale = newScale;

      if (t >= 1) {
        this.stopRaf(fly);
        emitter.emit(EVENT_BOUNCE, { data: true });
        setTimeout(() => {
          fly.flying = false;
          fly.opacity = 0;
          fly.scale = 1;
          // 动画结束后从列表移除该飞行体，避免列表无限增长
          setTimeout(() => {
            const idx = this.flies.indexOf(fly);
            if (idx >= 0) {
              this.flies.splice(idx, 1);
            }
          }, 120);
        }, 30);
      }
    }, 16);
  }

  build() {
    // 单一根节点 Stack：无飞行体时渲染透明空容器，有飞行体时并行渲染所有飞行体
    Stack({ alignContent: Alignment.TopStart }) {
      if (this.flies.length === 0) {
        // 空占位（占满全屏、完全穿透）
      } else {
        ForEach(this.flies, (fly: FlyInstance) => {
          if (fly.flying && fly.img) {
            FlyInstanceView({ fly: fly })
          }
        }, (fly: FlyInstance) => fly.id.toString())
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Transparent)
    .hitTestBehavior(HitTestMode.None)
    .align(Alignment.TopStart)
  }
}
