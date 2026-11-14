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

/**
 * @author weioule
 * @date 2025-02-01
 * 程序主入口
 *
 * 窗口级状态栏集中管理：每个 Tab 切换时由 onChange 重新设置对应的状态栏样式，
 * 避免 aboutToAppear 只在首次 mount 触发导致 Tab 间状态栏状态串台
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

  aboutToAppear(): void {
    emitter.on('10003', this.onGoShopping);
  }

  aboutToDisappear(): void {
    emitter.off('10003', this.onGoShopping);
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
  }

  @Builder
  TabBuilder(title: string, targetIndex: number, selectedImg: Resource, normalImg: Resource) {
    Column() {
      // 购物车 Tab 带角标
      if (targetIndex === 3) {
        Stack() {
          Image(this.currentIndex === targetIndex ? selectedImg : normalImg)
            .size({ width: 25, height: 25 })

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
      } else {
        Image(this.currentIndex === targetIndex ? selectedImg : normalImg)
          .size({ width: targetIndex == 2 ? 35 : 25, height: targetIndex == 2 ? 35 : 25 })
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
}


