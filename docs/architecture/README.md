# 项目架构

## 模块划分

`entry` 是应用入口并聚合各业务模块；`module_base` 的 `packageType` 为 `InterfaceHar`，提供跨模块公共代码。业务页面按领域拆分，避免所有页面和资源集中在入口模块。

| 模块 | 职责 | 关键内容 |
| --- | --- | --- |
| `entry` | HAP 入口、主 Tab 聚合 | 首页、分类、购物车、我的等入口 |
| `module_base` | 公共基础能力 | 模型、路由、购物车管理、刷新组件、公共视图、工具、颜色资源 |
| `module_home` | 首页 | `HomePage.ets`、首页 Banner 和瀑布流 |
| `module_classify` | 分类与商品详情入口 | `ClassifyPage.ets` |
| `module_search` | 搜索 | `PopularSearchesPage.ets`、`SearchListPage.ets` |
| `module_ai` | AI 买菜助手 | 对话页、大模型优先 + 本地规则回退、菜谱与食材清单、批量加购（详见 [AI 买菜助手](ai-search.md)） |
| `module_shopping_cart` | 购物车与订单 | 购物车、确认订单、添加地址及相关组件和 Mock |
| `module_user` | 我的 | 我的主页、设置、消息中心、绿卡会员、订单列表及模块内 Mock 和公共视图 |
| `AppScope` | 应用级配置和资源 | 应用信息、应用图标（业务图片统一放 `module_base`） |

依赖约定：业务模块复用 `module_base`，入口模块聚合业务模块；新增跨模块通用能力优先下沉到 `module_base`，不要在多个页面复制实现。

## 路由机制

路由集中在：

- `module_base/src/main/ets/common/Application.ets`：`MyApp.Module`、`MyApp.Pages` 和 `MyApp.getPageUrl()`。
- `module_base/src/main/ets/common/AppRouter.ets`：所有跨模块跳转方法。
- 各模块 `src/main/resources/base/profile/main_pages.json`：模块内页面注册。

AI 中间 Tab 的页面为 `module_ai/src/main/ets/pages/AiSearchPage.ets`，由 `entry` 直接聚合，不经过跨模块页面路由；其"去购物车"入口复用 `AppRouter.toCartPage()`。

跨模块 URL 格式：

```text
@bundle:<bundleName>/<moduleName>/ets/<pageName>
```

新增页面需要同时完成：

1. 在所属模块 `main_pages.json` 注册页面路径。
2. 在 `MyApp.Pages` 增加页面常量；如新模块还需增加 `MyApp.Module`。
3. 在 `AppRouter` 增加统一跳转方法并传递参数。
4. 页面调用 `AppRouter`，不要在业务组件里重复拼 URL。

现有主要页面：

| 页面常量 | 模块 | 页面路径 |
| --- | --- | --- |
| `popularSearchesPage` | `module_search` | `pages/PopularSearchesPage` |
| `searchListPage` | `module_search` | `pages/SearchListPage` |
| `classifyPage` | `module_classify` | `pages/ClassifyPage` |
| `commodityDetailPage` | `module_classify` | `pages/CommodityDetailPage` |
| `shoppingCartPage` | `module_shopping_cart` | `pages/ShoppingCartPage` |
| `confirmOrderPage` | `module_shopping_cart` | `pages/ConfirmOrderPage` |
| `addAddressPage` | `module_shopping_cart` | `pages/AddAddressPage` |
| `userPage` | `module_user` | `pages/UserPage` |
| `settingsPage` | `module_user` | `pages/SettingsPage` |
| `messageCenterPage` | `module_user` | `pages/MessageCenterPage` |
| `greenCardPage` | `module_user` | `pages/GreenCardPage` |
| `orderListPage` | `module_user` | `pages/OrderListPage` |

## 全局状态与持久化

### 购物车

核心入口是 `module_base/src/main/ets/common/CartManager.ets`。

```text
AddCartButtonView / 商品列表 / 购物车组件
                  ↓ 调用
             CartManager
                  ↓ 深克隆并写入新引用
        AppStorage.SetOrCreate('cartInfo', next)
                  ↓
 @StorageProp('cartInfo') 的页面和组件自动刷新
                  ↓
       Preferences('dingdong_cart') 持久化
```

- 内存 Key：`cartInfo`。
- Preferences 名称：`dingdong_cart`。
- 商品数组 Key：`cart_items`。
- 组件使用 `@StorageProp('cartInfo')` 单向订阅，不单独维护可写副本。
- 每次修改通过 `saveAndNotify()` 创建新 `CartInfo` 和新 `CartItem` 引用，确保 ArkUI 刷新。
- 首次读取时从 Preferences 恢复；本地数据异常时降级为空购物车。
- AI 食材清单一键加购使用 `CartManager.addCommodities()`，一次处理所有商品后统一执行 `saveAndNotify()`；单商品 `addCommodity()` 也复用该批量入口。

更详细的商品匹配、金额和订单规则见 [购物车与订单数据流](shopping-cart.md)。

### 地址

- 地址列表使用 `AppStorage('addressList')` 在添加地址页和确认订单页之间共享。
- 地址模型位于 `module_shopping_cart/src/main/ets/bean/MockData.ets` 的 `AddressBean`。
- 新增地址保存后通过 `router.back()` 返回，确认订单页在页面显示时重新读取。
- 修改未加 `@Observed` 的地址对象字段后，应创建新实例并重新赋值，避免 UI 不刷新。

### 个人中心

- `module_user/src/main/ets/bean/UserMockData.ets` 集中维护工具入口、消息与订单 Mock，推荐商品从 `CommodityRepository` 按页切片；旧模拟订单保留原始商品快照。
- `UserRecommendView` 为两列 `WaterFlow` 瀑布流并复用 `CommodityItemView`，嵌套滚动时通过条目量测自适应高度，`CartEntryView` 通过 `@StorageProp('cartInfo')` 订阅购物车并复用 `AppRouter.toCartPage()`。
- 订单删除、消息已读、绿卡套餐及支付方式均为页面内存态，不新增持久化 Key；“再来一单”统一调用 `CartManager.addCommodity()`。
- 我的、设置、消息、绿卡和订单页面分别使用 `user`、`settings`、`message_center`、`green_card`、`order_list` 作为状态栏 `pageTag`。

## 公共模型和组件

| 文件 | 用途 |
| --- | --- |
| `module_base/.../bean/ClassifyBean.ets` | 公共 `Commodity` 商品模型 |
| `module_base/.../common/CommoditySeed.ets` | 60 个生鲜及厨房常备商品的固定种子数据，id、价格、库存不随机 |
| `module_base/.../common/CategorySeed.ets` | 8 个一级分类、21 个二级分类及商品归组，首页、分类、搜索共用 |
| `module_base/.../common/CommodityRepository.ets` | 跨模块稳定商品仓库，支持按 ID、分类和关键词查询 |
| `module_base/.../bean/CartBean.ets` | `CartItem`、`CartInfo`、`FullReduction` |
| `module_base/.../view/AddCartButtonView.ets` | 通用加购按钮及数量角标 |
| `module_base/.../view/CommodityItemView.ets` | 通用商品条目 |
| `module_base/.../view/PriceView.ets` | 价格展示 |
| `module_base/.../refresh/MyPullToRefresh.ets` | 定制下拉刷新与上拉加载 |
| `module_shopping_cart/.../view/CartItemView.ets` | 购物车商品条目 |
| `module_shopping_cart/.../view/CartBottomBar.ets` | 全选、合计与结算栏 |
| `module_shopping_cart/.../view/QuantitySelector.ets` | 数量选择器 |

新增相同样式或功能时先检查这些文件，不重复写商品卡片、价格、加购和数量逻辑。

## 商品与分类数据

首页、分类页、搜索页和 AI 助手共用同一份商品数据，不再各写一套 Mock：

```text
CommoditySeed（60 个固定 SKU）
        ↓ 构建
CommodityRepository（稳定 id + 一商品一图）
        ↓ 按 ID / 分类 / 关键词
首页楼层、分类页左右列表、搜索结果与榜单、AI 菜谱
```

- `CategorySeed.ets` 定义 8 个一级分类（蔬菜、肉禽蛋、水产、豆制品、乳品烘焙、水果、主食、调味）和 21 个二级分类；二级分类通过商品种子 id 归组。
- 一级分类图标位于 `module_base/src/main/resources/base/media/img_category_<分类id>.jpg`，由 `getCategoryPicture()` 统一映射。图标为 800×800 真实食物摄影 + 浅色纯色背景，无文字无边框，页面中按圆形（55dp Banner）或大圆角（50dp 图标网格）裁切并 `ImageFit.Cover`。商品图 `img_goods_*.jpg` 与占位图 `img_product1~4.*` 同样位于该目录。
- `CommodityRepository.getByCategoryId()` 支持一级或二级分类；`search()` 同时匹配商品名、卖点和分类名称，例如搜索"蔬菜""水果"可命中整类商品。
- 首页"今日疯抢"优先取带促销标签的商品，商品瀑布流按每页 20 条从仓库分页；分类页二级分类和右侧商品全部来自仓库；搜索热词、热搜榜、联想词和结果列表也来自仓库。
- 新增分类或商品时先改种子文件，保持 id 不变；页面只消费仓库，不直接写死商品字段。

## 公共资源与样式

公共颜色位于 `module_base/src/main/resources/base/element/color.json`，通过 `$r('[module_base].color.xxx')` 引用。

业务图片（商品图、分类图、占位图）统一放在 `module_base/src/main/resources/base/media`：模块内用 `$r('app.media.xxx')`，其他模块用 `$r('[module_base].media.xxx')`。**不要把业务图片放进 `AppScope`**，AppScope 资源会被复制进每个 HAP/HSP，8 个模块会产生 8 倍体积，导致安装超时。

共用图标（`ic_back`、`ic_search`、`ic_hot01~03`、`ic_next_white` 等）与占位图 `img_product1~4.*` 也统一放在该目录。注意：`$r('[module_base].media.xxx')` 只认 `module_base` 自己的资源目录，AppScope 里的同名副本不能替代。2026-11-14 曾发生占位图与共用图标共 10 个资源在源目录缺失（仅剩 AppScope 与构建缓存副本）、运行时报"资源找不到"的事故，已从 AppScope 补回。规则：**凡被模块限定引用的资源，源文件必须存在于对应模块的 `src/main/resources/base/media`**。

| 资源名 | 当前值 | 常见用途 |
| --- | --- | --- |
| `bg_color` | `#f4f5f4` | 页面灰色背景 |
| `white_f6` | `#f6f6f6` | 输入或粘贴区域浅灰背景 |
| `white` | `#ffffff` | 卡片及标题栏 |
| `txt_color` | `#333333` | 主文本 |
| `txt_color_666` | `#666666` | 次级文本 |
| `txt_color_999` | `#999999` | 占位及辅助文本 |
| `line_gray` | `#e7e7e7` | 分隔线 |
| `green_color` | `#2bb856` | 通用绿色 |
| `ai_light_green` | `#EAF8EE` | AI 标签及浅绿气泡背景 |

部分叮咚购物页面按设计图使用 `#01c335`、`#019c2a`、`#FFF3F3` 等局部值；若多个模块出现相同语义颜色，应优先收敛为公共资源。

## 状态栏管理

`module_base/src/main/ets/utils/StatusBarUtils.ets` 统一管理状态栏背景和内容颜色。

- 内容颜色使用 `StatusBarContentColor.WHITE` / `BLACK`。
- 页面通过 `setActivePage(pageTag)` 注册当前活跃页面。
- 异步回调执行前校验 `pageTag`，防止 Tab 或路由切换后旧页面修改新页面的状态栏。
- 修改状态栏时必须同时考虑背景色和图标颜色，避免白色背景配白色图标。
- 沉浸式页面的状态栏占位只加在对应标题栏容器上，不要重复给根容器和内容区同时添加。

## ArkUI 结构注意事项

- 一个容器上不要重复绑定多个 `bindSheet`；不同半模态分散到对应子组件。
- 内容高度不固定的半模态优先使用 `SheetSize.FIT_CONTENT`，避免固定高度造成大片空白。
- 带参数 `@Builder` 的按值参数不会随外层状态自动刷新；选中胶囊等样式直接读取 `this` 上的 `@State`。
- 长文本在卡片或列表中明确 `layoutWeight`、`maxLines` 和 `TextOverflow.Ellipsis`，避免溢出。
- `ForEach` 的 Key 必须稳定且能区分变化项；不要依赖随机值。
