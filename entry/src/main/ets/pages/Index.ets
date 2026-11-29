import { HomePage } from 'module_home/src/main/ets/pages/HomePage';
import { ClassifyPage } from 'module_classify/src/main/ets/pages/ClassifyPage';
import { ShoppingCartPage } from 'module_shopping_cart/src/main/ets/pages/ShoppingCartPage';
import { UserPage } from 'module_user/src/main/ets/pages/UserPage';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { CartInfo } from 'module_base/src/main/ets/bean/CartBean';
import { AiSearchPage } from 'module_ai/src/main/ets/pages/AiSearchPage';
import { emitter } from '@kit.BasicServicesKit';
import { StatusBarUtils, StatusBarContentColor } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { FlyToCartOverlay } from 'module_base/src/main/ets/view/FlyToCartOverlay';
import { LiveFreshSheetOverlay } from 'module_base/src/main/ets/view/LiveFreshSheetOverlay';
import { SkuSelectOverlay } from 'module_base/src/main/ets/view/SkuSelectOverlay';
import { CartTargetManager } from 'module_base/src/main/ets/common/CartTargetManager';

/**
 * @author weioule
 * @date 2025-02-01
 * 程序主入口
 *
 * 窗口级状态栏集中管理：每个 Tab 切换时由 onChange 重新设置对应的状态栏样式，
 * 避免 aboutToAppear 只在首次 mount 触发导致 Tab 间状态栏状态串台
 *
 * 2026-11-28 改造：
 * - 根节点加 Stack 包裹，嵌入 FlyToCartOverlay 抛物线动画覆盖层
 * - 购物车 Tab 注册屏幕中心坐标到 CartTargetManager
 * - 监听 cartBounce 事件，购物车图标做弹性回弹效果
 */
@Entry
@Component
export struct Index {
  @State currentIndex: number = 0
  @State mainShow: boolean = false;
  @State userShow: boolean = false;
  @State classifyShow: boolean = true;
  @State shopCartShow: boolean = false;
  @State aiSearchShow: boolean = false;
  /** 购物车 Tab 角标：@StorageProp 单向订阅全局购物车，自动刷新 */
  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  /** 购物车 Tab 图标 bounce 回弹状态（触发后短暂放大再缩回） */
  @State cartBounceScale: number = 1;
  /** 页面是否可见：不可见时卸载全局弹层，避免后台页面同时响应 emitter 出现重复弹框 */
  @State overlayActive: boolean = true;

  private static readonly EVENT_BOUNCE: string = 'cartBounce';

  // 保存回调引用，off 时精确移除
  private onGoShopping = (data: emitter.EventData) => {
    let targetIndex = (data as ESObject).data as number;
    this.currentIndex = targetIndex;
    const pageTags: string[] = ['home', 'classify', 'ai', 'cart', 'user'];
    StatusBarUtils.setActivePage(pageTags[targetIndex]);
    if (targetIndex !== 0) {
      StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK, '#00000000', pageTags[targetIndex]);
    }
    this.updateShowState();
  };

  private onCartBounce = (_data: emitter.EventData) => {
    // 抛物线落入终点后图标弹性回弹
    animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
      this.cartBounceScale = 1.3;
    });
    setTimeout(() => {
      animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
        this.cartBounceScale = 0.9;
      });
    }, 120);
    setTimeout(() => {
      animateTo({ duration: 150, curve: Curve.EaseOut }, () => {
        this.cartBounceScale = 1.05;
      });
    }, 300);
    setTimeout(() => {
      animateTo({ duration: 100 }, () => {
        this.cartBounceScale = 1;
      });
    }, 450);
  };

  aboutToAppear(): void {
    emitter.on('10003', this.onGoShopping);
    emitter.on(Index.EVENT_BOUNCE, this.onCartBounce);
  }

  aboutToDisappear(): void {
    emitter.off('10003', this.onGoShopping);
    emitter.off(Index.EVENT_BOUNCE, this.onCartBounce);
  }

  /** 从详情/评价等路由子页面返回时，恢复当前 Tab 的状态栏样式（否则会残留子页面的白底） */
  onPageShow(): void {
    this.overlayActive = true;
    const pageTags: string[] = ['home', 'classify', 'ai', 'cart', 'user'];
    if (this.currentIndex >= 0 && this.currentIndex < pageTags.length) {
      StatusBarUtils.restorePageStatusBar(MyApp.AppUtil.context, pageTags[this.currentIndex]);
    }
  }

  /** 离开本页时卸载全局弹层，防止与目标页面的弹层重复响应 */
  onPageHide(): void {
    this.overlayActive = false;
  }

  /** 购物车商品总数（角标显示用） */
  private totalCartCount(): number {
    let count = 0;
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      count += this.cartInfo.cartItems[i].quantity;
    }
    return count;
  }

  /** 根据 currentIndex 更新各 Tab 的显示状态 */
  private updateShowState(): void {
    this.mainShow = this.currentIndex === 0;
    this.classifyShow = this.currentIndex === 1;
    this.aiSearchShow = this.currentIndex === 2;
    this.shopCartShow = this.currentIndex === 3;
    this.userShow = this.currentIndex === 4;
  }

  build() {
    Stack() {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
        TabContent() {
          HomePage({ mainShow: this.mainShow })
        }
        .tabBar(this.TabBuilder('首页', 0, $r("app.media.ic_home_theme"), $r("app.media.ic_home_gray")))

        TabContent() {
          ClassifyPage({ classifyShow: this.classifyShow })
        }
        .tabBar(this.TabBuilder('分类', 1, $r("app.media.ic_classify_theme"), $r("app.media.ic_classify_gray")))

        TabContent() {
          AiSearchPage({ aiSearchShow: this.aiSearchShow })
        }
        .tabBar(this.TabBuilder('', 2, $r('app.media.ic_ai'),
          $r('app.media.ic_ai')))

        TabContent() {
          ShoppingCartPage()
        }
        .tabBar(this.TabBuilder('购物车', 3, $r("app.media.ic_shopping_cart_theme"),
          $r("app.media.ic_shopping_cart_gray")))

        TabContent() {
          UserPage({ userShow: this.userShow })
        }
        .tabBar(this.TabBuilder('我的', 4, $r("app.media.ic_user_theme"), $r("app.media.ic_user_gray")))

      }
      .animationDuration(0)
      .scrollable(false)
      .margin({
        bottom: MyApp.Size.safeArea
      })
      .onChange((index: number) => {
        if (this.currentIndex == 0) {
          this.mainShow = false
        } else if (this.currentIndex == 1) {
          this.classifyShow = false
        } else if (this.currentIndex == 2) {
          this.aiSearchShow = false
        } else if (this.currentIndex == 3) {
          this.shopCartShow = false
        } else if (this.currentIndex == 4) {
          this.userShow = false
        }

        this.currentIndex = index

        // 窗口级状态栏集中管理：切换 Tab 时先标记活跃页面，再设置样式
        // HomePage 自己管理（动态切换 WHITE/BLACK），其他 Tab 统一深色图标
        const pageTags: string[] = ['home', 'classify', 'ai', 'cart', 'user'];
        StatusBarUtils.setActivePage(pageTags[this.currentIndex]);
        if (this.currentIndex !== 0) {
          StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK, '#00000000', pageTags[this.currentIndex]);
        }

        if (this.currentIndex == 0) {
          this.mainShow = true
        } else if (this.currentIndex == 1) {
          this.classifyShow = true
        } else if (this.currentIndex == 2) {
          this.aiSearchShow = true
        } else if (this.currentIndex == 3) {
          this.shopCartShow = true
        } else if (this.currentIndex == 4) {
          this.userShow = true
        }
      })

      // 抛物线飞入购物车动画覆盖层（Z 轴最高，全屏透明）
      // 主 Tab 页面（首页/分类/AI/我的）终点取 mainTarget（底部 TabBar 购物车图标）；
      // 购物车 Tab 时卸载本层，交由 ShoppingCartPage 自己的动画层负责（非弹层飞底部 Tab 购物车图标、
      // 弹层打开时飞弹层内去结算胶囊），避免两层动画同时响应出现终点不一致。
      if (this.overlayActive) {
        if (this.currentIndex !== 3) {
          FlyToCartOverlay()
        }
        LiveFreshSheetOverlay()
        SkuSelectOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  TabBuilder(title: string, targetIndex: number, selectedImg: Resource, normalImg: Resource) {
    Column() {
      // 购物车 Tab 带角标
      if (targetIndex === 3) {
        Stack() {
          Image(this.currentIndex === targetIndex ? selectedImg : normalImg)
            .width(25)
            .height(25)
            .scale({ x: this.cartBounceScale, y: this.cartBounceScale })

          // 红色角标
          if (this.totalCartCount() > 0) {
            Text(this.totalCartCount() > 99 ? '99+' : `${this.totalCartCount()}`)
              .fontSize(9)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
              .backgroundColor($r('[module_base].color.red_color'))
              .borderRadius(9)
              .constraintSize({ minWidth: 14, minHeight: 14 })
              .padding({ left: 3, right: 3 })
              .textAlign(TextAlign.Center)
              .position({ x: 18, y: -4 })
          }
        }
        .width(25)
        .height(25)
        .onAreaChange((_oldArea: Area, newArea: Area) => {
          // 注册购物车 Tab 图标屏幕中心坐标为抛物线终点
          const gx = Number(newArea.globalPosition.x);
          const gy = Number(newArea.globalPosition.y);
          const w = Number(newArea.width);
          const h = Number(newArea.height);
          CartTargetManager.setMainTarget(gx + w / 2, gy + h / 2);
        })
      } else if (targetIndex === 2) {
        // AI Tab：复用 AI 饮食管家页左上角的渐变 AI 徽章，尺寸保持 35 不变
        this.aiTabBadge(35)
      } else {
        Image(this.currentIndex === targetIndex ? selectedImg : normalImg)
          .size({ width: 25, height: 25 })
      }

      if (title) {
        Text(title)
          .margin({ top: 5 })
          .fontSize(this.currentIndex === targetIndex ? 13 : 12)
          .fontColor(this.currentIndex === targetIndex ? $r("[module_base].color.green_color") :
            $r('[module_base].color.txt_color_999'))
      }
    }
    .height('100%')
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(Color.White)
    .border({ width: { top: 1 }, color: $r('[module_base].color.line_gray') })
  }

  /** AI Tab 图标：与 AI 饮食管家页左上角的渐变 AI 徽章保持一致 */
  @Builder
  aiTabBadge(size: number) {
    Stack() {
      SymbolGlyph($r('sys.symbol.AI'))
        .fontSize(size * 0.52)
        .fontColor([Color.White])
    }
    .width(size)
    .height(size)
    .borderRadius(size / 2)
    .linearGradient({
      angle: 135,
      colors: [['#39D96B', 0.0], ['#7A5BFF', 1.0]]
    })
  }
}
