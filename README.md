# DingdongShopping
这是一个原生鸿蒙版的仿叮咚买菜APP项目

鸿蒙Next发布至今已经有一年多的时间了，但有时候我们想要实现一些复杂的功能或者效果，在开发文档上查阅一些资料还是比较费时的，有可能还找不到我们想要的内容。而社会层面上分享的资料也比较有限，毕竟推出的时间相对安卓和苹果来说还是太短了，但一点也不妨碍大家学习鸿蒙的热情，因为鸿蒙生态大势已成，未来也会有更多的开发者相续分享出自己学习鸿蒙的一些技术与经验。

今天来说一说我在学习鸿蒙的时候遇到的一个小问题，在使用鸿蒙版PullToRefresh框架的时候发现当内容不满一屏时不能上拉加载更多，可能是我想要的效果特殊吧，在不满一屏的时候其实无需上拉。我根据源码定制了自己想要的效果，也是安卓版本的PullToRefresh用惯了，按照安卓的效果做了样式，也支持了内容不满一屏时可以上拉加载。

另外也仿着叮咚买菜搭了一个应用架子，并实现了分类页的效果，以及从上往下弹出的类似半模态转场弹框，后续有时间的时候再往里写一些其他的功能。

下面是分类页实现的效果动图：

![gif1](https://github.com/user-attachments/assets/45ac1ba6-9ed8-463e-90d5-1b45b6e3c6b6)


30/3.<br>
1.新增搜索商品功能<br>
2.分类页输入框新增热门搜索滚动组件

商品搜索功能有搜索关键字和搜索结果页两个页面，搜索关键字页面主要展示搜索记录、搜索推荐、搜索联想关键字。<br>
搜索结果页面比较复杂一些，它涉及到了List的吸顶并与下拉刷新PullToRefresh以及瀑布流WaterFlow的嵌套滚动处理，
瀑布流WaterFlow使用sections实现了单、多列布局并存的跨列布局分组效果。<br><br>
基本实现了叮咚买菜苹果版app的商品搜索功能，目前他们的鸿蒙原生app的商品搜索功能还是比较粗糙的，还没有实现苹果版的效果，当然也有可能是原本就设计如此。<br><br>
下面看下效果图：

![img-ezgif com-resize](https://github.com/user-attachments/assets/4fa7cd76-5eac-4425-b0f8-a6fe8daf0522)


15/11.<br>
新增首页效果实现

首页使用WaterFlow实现多条目列表+吸顶效果，向上滚动时搜索框宽度逐渐缩小，慢慢展示可约配送时间，重点也还是WaterFlowSections的使用。<br>
下面是效果图：

![首页效果](https://github.com/weioule/DingdongShopping/blob/main/AppScope/resources/base/media/img_home.png)
<br><br><br>
03/01/2026.<br>
1首页新增引流banners、商品列表banner功能<br>
2首页顶部、悬浮搜索框与分类页搜索框同步滚动效果实现<br><br>

github有时不稳定，若动图打不开的话，可以到简书上看效果：<br>
https://www.jianshu.com/p/86b08aba8d60


---

## 项目概览

基于 HarmonyOS NEXT、ArkTS 和 ArkUI 开发的仿叮咚买菜学习项目，实现从商品浏览、搜索、加购到确认订单的核心流程。

## 主要功能

- **首页**：引流 Banner、商品 Banner、瀑布流列表、吸顶及搜索框联动。
- **分类与搜索**：分类联动、热门搜索、搜索记录/推荐/联想、搜索结果跨列布局。
- **购物车**：商品勾选与数量管理、优惠券、换购、限量赠品、商品推荐、下拉刷新与上拉加载。
- **确认订单**：地址选择与新增、送达时间、收货备注、费用明细、支付方式及模拟支付。
- **数据联动**：购物车本地持久化，商品加购、底部角标和订单数据跨页面同步。

## 项目结构

```text
entry/                 应用入口
module_base/           公共组件、工具、路由及数据管理
module_home/           首页
module_classify/       分类页
module_search/         商品搜索
module_shopping_cart/  购物车与确认订单
module_user/           用户模块
module_ai/             AI 搜索与商品推荐
AppScope/              应用级资源与配置
```

## 运行项目

1. 使用 DevEco Studio 打开项目根目录。
2. 等待 ohpm 依赖同步及项目构建完成。
3. 选择模拟器或真机，运行 `entry` 模块。

## 项目文档

- [文档导航](docs/README.md)：开发者及 AI 的阅读顺序和文档维护规则。
- [项目简介](docs/product/overview.md)：功能范围、核心流程和数据边界。
- [项目架构](docs/architecture/README.md)：模块、路由、全局状态和公共资源。
- [开发约定](docs/guides/development.md)：代码复用、ArkTS 注意事项和验证流程。
- [修改记录](docs/changelog/README.md)：按日期保存需求背景、改动文件和验证情况。
