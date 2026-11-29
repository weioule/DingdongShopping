import { router } from '@kit.ArkUI';
import { emitter } from '@kit.BasicServicesKit';
import { MyApp } from './Application';
import { PopularSearchesBean } from '../bean/PopularSearchesBean';

/**
 * @author weioule
 * @date 2025-02-02
 * 路由
 */
export namespace AppRouter {
  //切换到分类 Tab 并选中指定一级分类（categoryId 为空时只切换 Tab）
  export function toClassifyTab(categoryId: string = '') {
    //10003：entry 主 Tab 切换，data 为目标 Tab 下标
    emitter.emit('10003', { data: 1 })
    if (categoryId.length > 0) {
      //首次进入时分类页尚未创建，10004 事件会丢失，先暂存待选中的分类 id 供分类页初始化时读取
      AppStorage.setOrCreate('pendingClassifyId', categoryId)
      //10004：分类页选中一级分类，data 为分类 id
      emitter.emit('10004', { data: categoryId })
    }
  }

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

  //榜单页（可由详情页带商品 ID 进入，也可由搜索页按榜单名/分类进入）
  export function toRankingPage(commodityId: string = '', rankingName: string = '', categoryId: string = '') {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_classify, MyApp.Pages.rankingPage),
      params: {
        commodityId: commodityId,
        rankingName: rankingName,
        categoryId: categoryId
      }
    });
  }

  //商品评价页
  export function toCommodityReviewPage(commodityId: string) {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_classify, MyApp.Pages.commodityReviewPage),
      params: {
        commodityId: commodityId
      }
    });
  }

  //购物车：统一切换到主页面（entry）的购物车 Tab，不再压入独立购物车页
  export function toCartPage() {
    //10003：entry 主 Tab 切换，data 为目标 Tab 下标（3 = 购物车）
    emitter.emit('10003', { data: 3 })
    //当前若在商品详情等二级页面，先回到主页面，才能露出底部购物车 Tab
    if (Number.parseInt(router.getLength()) > 1) {
      router.back({ url: 'pages/Index' })
    }
  }

  //AI 饮食管家：统一切换到主页面（entry）的 AI Tab，不再单独弹半模态
  //commodityId：从商品详情/评价页进入时传入，AI Tab 会展示该商品而非默认推荐
  export function toAiTab(commodityId: string = '') {
    if (commodityId.length > 0) {
      AppStorage.setOrCreate('pendingAiCommodityId', commodityId)
    }
    //10003：entry 主 Tab 切换，data 为目标 Tab 下标（2 = AI）
    emitter.emit('10003', { data: 2 })
    //当前若在商品详情等二级页面，先回到主页面，才能露出底部 AI Tab
    if (Number.parseInt(router.getLength()) > 1) {
      router.back({ url: 'pages/Index' })
    }
  }

  //凑单促销商品页：fruit 为水果场景，其余为生鲜场景
  export function toCouponPage(source: string = 'fresh') {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_shopping_cart, MyApp.Pages.couponPage),
      params: { source: source }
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
  //preferredPlanIndex：默认选中的套餐下标（0 包年 / 1 包月 / 2 包季 / 3 年卡）
  //savingHint：从购物车 banner 进入时携带的「本单最多省 ¥x」提示文案
  export function toGreenCardPage(preferredPlanIndex: number = 0, savingHint: string = '') {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_user, MyApp.Pages.greenCardPage),
      params: { preferredPlanIndex: preferredPlanIndex, savingHint: savingHint }
    }, router.RouterMode.Single);
  }

  //订单列表页：0 全部，1 待支付，2 待收货，3 待评价
  export function toOrderListPage(selectedIndex: number = 0) {
    router.pushUrl({
      url: MyApp.getPageUrl(MyApp.Module.module_user, MyApp.Pages.orderListPage),
      params: { selectedIndex: selectedIndex }
    }, router.RouterMode.Single);
  }

  //订单详情页：finishSelf 为 true 时替换当前页（下单后从确认订单页进入，避免返回到空购物车结算页）
  export function toOrderDetailPage(orderId: string, finishSelf: boolean = false) {
    if (finishSelf) {
      router.replaceUrl({
        url: MyApp.getPageUrl(MyApp.Module.module_user, MyApp.Pages.orderDetailPage),
        params: { orderId: orderId }
      }, router.RouterMode.Single);
    } else {
      router.pushUrl({
        url: MyApp.getPageUrl(MyApp.Module.module_user, MyApp.Pages.orderDetailPage),
        params: { orderId: orderId }
      }, router.RouterMode.Single);
    }
  }

}