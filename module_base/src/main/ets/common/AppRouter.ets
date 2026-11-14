import { router } from '@kit.ArkUI';
import { MyApp } from './Application';
import { PopularSearchesBean } from '../bean/PopularSearchesBean';

/**
 * @author weioule
 * @date 2025-02-02
 * 路由
 */
export namespace AppRouter {
  //搜索关键字页面
  export function toSearchPage(keyword?: string, popularSearches?: PopularSearchesBean, finishSelf?: boolean) {
    if (finishSelf) {
      router.replaceUrl({
        url: MyApp.getPageUrl(MyApp.Module.module_search, MyApp.Pages.popularSearchesPage),
        params: { keyword: keyword, popularSearches: popularSearches }
      }, router.RouterMode.Single)
    } else {
      router.pushUrl({
        url: MyApp.getPageUrl(MyApp.Module.module_search, MyApp.Pages.popularSearchesPage),
        params: { keyword: keyword, popularSearches: popularSearches }
      }, router.RouterMode.Single)
    }
  }

  //搜索商品列表页面
  export function toSearchListPage(searchKey: string) {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_search, MyApp.Pages.searchListPage),
      params: { keyword: searchKey }
    }, router.RouterMode.Single)
  }

  //商品详情页
  export function toCommodityDetailPage(commodityId: string) {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_classify, MyApp.Pages.commodityDetailPage),
      params: {
        commodityId: commodityId
      }
    });
  }

  //购物车
  export function toCartPage() {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_shopping_cart, MyApp.Pages.shoppingCartPage),
      params: {
        isTabPage: false,
      }
    });
  }

  //确认订单页
  export function toConfirmOrderPage() {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_shopping_cart, MyApp.Pages.confirmOrderPage),
      params: {}
    });
  }

  //添加地址页
  export function toAddAddressPage() {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_shopping_cart, MyApp.Pages.addAddressPage),
      params: {}
    });
  }

  //设置页
  export function toSettingsPage() {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_user, MyApp.Pages.settingsPage),
      params: {}
    }, router.RouterMode.Single);
  }

  //消息中心
  export function toMessageCenterPage() {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_user, MyApp.Pages.messageCenterPage),
      params: {}
    }, router.RouterMode.Single);
  }

  //绿卡会员页
  export function toGreenCardPage() {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_user, MyApp.Pages.greenCardPage),
      params: {}
    }, router.RouterMode.Single);
  }

  //订单列表页：0 全部，1 待支付，2 待收货，3 待评价
  export function toOrderListPage(selectedIndex: number = 0) {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_user, MyApp.Pages.orderListPage),
      params: { selectedIndex: selectedIndex }
    }, router.RouterMode.Single);
  }

}