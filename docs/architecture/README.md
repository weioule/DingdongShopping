# 项目架构

## 模块划分

`entry` 是应用入口并聚合各业务模块；`module_base` 的 `packageType` 为 `InterfaceHar`，提供跨模块公共代码。业务页面按领域拆分，避免所有页面和资源集中在入口模块。

| 模块 | 职责 | 关键内容 |
| --- | --- | --- |
| `entry` | HAP 入口、主 Tab 聚合 | 首页、分类、购物车、我的等入口 |
| `module_base` | 公共基础能力 | 模型、路由、购物车管理、刷新组件、公共视图、工具、颜色资源 |
| `module_home` | 首页 | `HomePage.ets`、首页 Banner 和瀑布流 |
| `module_classify` | 分类、商品详情、榜单与评价 | `ClassifyPage.ets`、`CommodityDetailPage.ets`、`RankingPage.ets`、`CommodityReviewPage.ets` |
| `module_search` | 搜索 | `PopularSearchesPage.ets`、`SearchListPage.ets` |
| `module_ai` | AI 买菜助手 | 对话页、菜谱与食材清单、批量加购 |
| `module_shopping_cart` | 购物车与订单 | 购物车、确认订单、添加地址及相关组件和 Mock |
| `module_user` | 我的 | 我的主页、设置、消息中心、绿卡会员、订单列表及模块内 Mock 和公共视图 |
| `AppScope` | 应用级配置和资源 | 应用信息、应用图标（业务图片统一放 `module_base`） |

依赖约定：业务模块复用 `module_base`，入口模块聚合业务模块；新增跨模块通用能力优先下沉到 `module_base`，不要在多个页面复制实现。

## 路由机制

路由集中在：

- `module_base/src/main/ets/common/Application.ets`：`MyApp.Module`、`MyApp.Pages` 和 `MyApp.getPageUrl()`。
- `module_base/src/main/ets/common/AppRouter.ets`：所有跨模块跳转方法。
- 各模块 `src/main/resources/base/profile/main_pages.json`：模块内页面注册。

AI 中间 Tab 的页面为 `module_ai/src/main/ets/pages/AiSearchPage.ets`，由 `entry` 直接聚合，不经过跨模块页面路由；其"去购物车"入口复用 `AppRouter.toCartPage()`。商品详情页、评价页的 AI 入口统一 `AppRouter.toAiTab()` 切到该 Tab，不再使用独立半模态。

`AppRouter.toCartPage()` 不再 `pushUrl` 独立购物车页，统一改为：先发 `10003` 切到主 Tab 的购物车（下标 3），若当前处于详情等二级页面（`router.getLength() > 1`）再 `router.back({ url: 'pages/Index' })` 回到主页面。所有购物车入口（详情页底栏、评价页、榜单、搜索、AI、我的）都只调用该方法，避免出现第二份购物车页面。

主 Tab 内部跳转通过 `emitter` 事件与 `entry/Index.ets` 协作，事件号集中在 `AppRouter.toClassifyTab()` 注释中：

| 事件 | 发送方 | 接收方 | 数据 |
| --- | --- | --- | --- |
| `10001` | `ClassifyContentView` 上下拉 | `ClassifyPage` | 目标一级分类下标 |
| `10003` | `AppRouter.toClassifyTab()`、`AppRouter.toCartPage()`、`AppRouter.toAiTab()`、购物车「去逛逛」 | `entry/Index.ets` | 目标 Tab 下标 |
| `10004` | `AppRouter.toClassifyTab(categoryId)` | `ClassifyPage` | 要选中的一级分类 id |

首页 Banner 分类与图标网格统一调用 `AppRouter.toClassifyTab(categoryId)`，先切到分类 Tab 再选中分类；首页「精选」营销卡片和商品瀑布流顶部的营销 Banner（`itemType === 8`）都调用 `AppRouter.toCommodityDetailPage()` 进入对应商品详情页。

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
| `rankingPage` | `module_classify` | `pages/RankingPage` |
| `commodityReviewPage` | `module_classify` | `pages/CommodityReviewPage` |
| `shoppingCartPage` | `module_shopping_cart` | `pages/ShoppingCartPage` |
| `couponPage` | `module_shopping_cart` | `pages/CouponPage` |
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
       Preferences('fresh_mart_cart') 持久化
```

- 内存 Key：`cartInfo`。
- Preferences 名称：`fresh_mart_cart`。
- 商品数组 Key：`cart_items`。
- 组件使用 `@StorageProp('cartInfo')` 单向订阅，不单独维护可写副本。
- 每次修改通过 `saveAndNotify()` 创建新 `CartInfo` 和新 `CartItem` 引用，确保 ArkUI 刷新。
- 首次读取时从 Preferences 恢复；本地数据异常时降级为空购物车。
- AI 食材清单一键加购使用 `CartManager.addCommodities()`，一次处理所有商品后统一执行 `saveAndNotify()`；单商品 `addCommodity()` 也复用该批量入口。
- 底部「更多商品」推荐区复用 `CommodityWaterfallView`（双列瀑布流、统一商品卡），分页数据由 `CartMockData.getRecommendCommodities(page)` 提供，上拉加载沿用 `PullToRefresh.onLoadMore`。
- 全场换购、已选商品（`CartItemView`）、失效商品三个列表均为整卡点击跳商详；卡片根容器挂 `onClick`，内部勾选框、数量步进器、加购、找相似等按钮自带 `onClick` 会消费点击，行为不变（与 `CommodityItemView` 加购卡同一模式）。失效商品直接复用仓库中 `hasStock=false` 的缺货商品（鲜活鲈鱼 / 三鲜水饺），详情页据此禁用加购。

更详细的商品匹配、金额和订单规则见 [购物车与订单数据流](shopping-cart.md)。

### 地址

- 地址列表使用 `AppStorage('addressList')` 在添加地址页和确认订单页之间共享。
- 地址模型位于 `module_shopping_cart/src/main/ets/bean/MockData.ets` 的 `AddressBean`。
- 新增地址保存后通过 `router.back()` 返回，确认订单页在页面显示时重新读取。
- 修改未加 `@Observed` 的地址对象字段后，应创建新实例并重新赋值，避免 UI 不刷新。

### 个人中心

- `module_user/src/main/ets/bean/UserMockData.ets` 集中维护工具入口、消息与订单 Mock，推荐商品从 `CommodityRepository` 按页切片；旧模拟订单保留原始商品快照。
- `UserRecommendView` 直接复用 `CommodityWaterfallView`（双列瀑布流、统一商品卡），嵌套滚动时通过条目量测自适应高度，购物车入口复用公共 `CartEntryView`（`@StorageProp('cartInfo')` 订阅 + `AppRouter.toCartPage()`）。
- 订单删除、消息已读、绿卡套餐及支付方式均为页面内存态，不新增持久化 Key；“再来一单”统一调用 `CartManager.addCommodity()`。
- 我的、设置、消息、绿卡和订单页面分别使用 `user`、`settings`、`message_center`、`green_card`、`order_list` 作为状态栏 `pageTag`。

## 公共模型和组件

| 文件 | 用途 |
| --- | --- |
| `module_base/.../bean/ClassifyBean.ets` | 公共 `Commodity` 商品模型 |
| `module_base/.../common/CommoditySeed.ets` | 64 个生鲜及厨房常备商品的固定种子数据，id、价格、库存不随机 |
| `module_base/.../common/CategorySeed.ets` | 20 个一级分类、33 个二级分类及商品归组，首页、分类、搜索共用 |
| `module_base/.../common/CommodityRepository.ets` | 跨模块稳定商品仓库，支持按 ID、分类和关键词查询 |
| `module_base/.../common/CommodityDetailSeed.ets` | 详情页专属内容类型定义：SKU 规格、推荐理由、评价、菜谱、参数、详情段落、3 张专属图索引 |
| `module_base/.../common/detail/<Cat>DetailSeed.ets` | 8 个分类各一份详情种子文件，共 64 条 `CommodityDetailSeedItem`，id 与 CommoditySeed 一一对应 |
| `module_base/.../common/CommodityDetailSeedRegistry.ets` | 汇总 8 份种子，暴露 `getDetailSeed(id)` 供 CommodityDetailModel 查取，不存在返回 undefined |
| `module_base/.../common/CommodityInfoSeed.ets` | 64 个 SKU 的基本信息与日期种子：保存条件、黄金赏味期、饲养周期、原产国、生产日期、保质期（时长 / 到期日），`getInfoSeed(id)` 查取；生产日期与保质期用 5 种场景循环覆盖 |
| `module_base/.../common/CommodityDetailPicture.ets` | 60 个 SKU × 3 张专属详情图映射，`getCommodityDetailPicture(id, index)` / `getCommodityDetailPictures(commodity)`；首页营销位新增的 4 个 SKU 暂无专属详情图，返回营销主图，详情页按资源 id 去重后只展示一张 |
| `module_base/.../bean/CartBean.ets` | `CartItem`、`CartInfo`、`FullReduction` |
| `module_base/.../view/AddCartButtonView.ets` | 通用加购按钮及数量角标；图标 27vp 且 `borderRadius(30)` 裁成圆形；加购态固定 30x30、角标贴右上向左扩展，数量 9→10 时图标不位移 |
| `module_base/.../view/CartEntryView.ets` | 通用购物车入口（`ic_cart` 图标 + 数量角标 + `AppRouter.toCartPage()`），我的 / 订单列表 / 绿卡 / 凑单页复用 |
| `module_base/.../view/CommodityItemView.ets` | 通用商品条目 |
| `module_base/.../view/CommodityWaterfallView.ets` | 双列商品瀑布流封装（`WaterFlow` + 条目量测自适应高度），卡片固定为 `CommodityItemView`，供「我的」页、订单空态、商品详情猜你喜欢、购物车推荐区复用 |
| `module_base/.../view/PriceView.ets` | 价格展示 |
| `module_base/.../refresh/MyPullToRefresh.ets` | 定制下拉刷新与上拉加载；`PullToRefreshConfigurator.setRefreshTopInset(n)` 让下拉动画顶部避让 `n` vp，沉浸式页面（首页、我的）传 `MyApp.Size.statusBar` 避开状态栏挖孔 |
| `module_shopping_cart/.../view/CartItemView.ets` | 购物车商品条目 |
| `module_shopping_cart/.../view/CartBottomBar.ets` | 全选、合计与结算栏 |
| `module_shopping_cart/.../view/QuantitySelector.ets` | 数量选择器 |

新增相同样式或功能时先检查这些文件，不重复写商品卡片、价格、加购和数量逻辑。

## 商品与分类数据

首页、分类页、搜索页和 AI 助手共用同一份商品数据，不再各写一套 Mock：

```text
CommoditySeed（64 个固定 SKU）
        ↓ 构建
CommodityRepository（稳定 id + 一商品一图）
        ↓ 按 ID / 分类 / 关键词
首页楼层、分类页左右列表、搜索结果与榜单、AI 菜谱
```

- `CategorySeed.ets` 定义 8 个一级分类（蔬菜、肉禽蛋、水产、豆制品、乳品烘焙、水果、主食、调味）和 21 个二级分类；二级分类通过商品种子 id 归组。
- 一级分类图标位于 `module_base/src/main/resources/base/media/img_category_<分类id>.jpg`，由 `getCategoryPicture()` 统一映射。图标为 800×800 真实食物摄影 + 浅色纯色背景，无文字无边框，页面中按圆形（55dp Banner）或大圆角（50dp 图标网格）裁切并 `ImageFit.Cover`。商品图 `img_goods_*.jpg` 与占位图 `img_product1~4.*` 同样位于该目录。
- `CommodityRepository.getByCategoryId()` 支持一级或二级分类；`search()` 同时匹配商品名、卖点和分类名称，例如搜索"蔬菜""水果"可命中整类商品。
- 搜索结果页顶部的一级分类图标 Tab 直接取 `getFirstCategorySeeds()` + `getCategoryPicture()`（与首页、分类页同一份数据、同一套图标），点击后通过 `classifyId` 在当前搜索结果内按分类过滤；「综合/销量/价格」排序由 `querySearchList()` 在过滤后按 `searchType`、`priceSortType` 在结果副本上排序。
- 首页"今日疯抢"优先取带促销标签的商品，商品瀑布流按每页 20 条从仓库分页；分类页二级分类和右侧商品全部来自仓库；搜索热词、热搜榜、联想词和结果列表也来自仓库。
- 新增分类或商品时先改种子文件，保持 id 不变；页面只消费仓库，不直接写死商品字段。

### 商品详情专属化（2026-11-14）

```text
CommoditySeed（id/名称/价格/规格）
        ↓ 同 id 对齐
CommodityDetailSeed（8 份分类种子，60 条：轮播角标、SKU、卖点、营养、评价、菜谱、参数、长文、3 图标题描述）；配料表与营养成分表数值由 `CommodityDetailModel.getIngredients()` / `getNutritionRows()` 按商品名推断类目（蔬菜/水果/肉禽/水产/豆制品/乳品/主食/调味）生成，不逐条配置
        ↓ CommodityDetailSeedRegistry.getDetailSeed(id)
CommodityInfoSeed（60 条：保存条件、赏味期、饲养周期、原产国、生产日期、保质期）
        ↓ getInfoSeed(id)
CommodityDetailModel（全部方法种子驱动，未命中走通用兜底）
        ↓
CommodityDetailPage / DetailSectionViews / CommodityReviewPage
```

- 详情页图片 = 商品主图 + 3 张专属图：`CommodityDetailPicture.getCommodityDetailPicture(id, index)`，资源名 `img_detail_<id>_<0|1|2>.jpg`（900×900，module_base/media）。种子里的 `picIndex` 约定 `-1` = 主图，`0/1/2` = 专属图。
- 轮播图固定 4 张（主图 + 3 张专属图），详情长图固定 3 张（1:1 比例），标题/描述分别取 `seed.imageTitles[index]` / `seed.imageDescs[index]`。
- 新增 SKU 必须同时补：`CommoditySeed` 条目、对应分类的 `<Cat>DetailSeed` 条目、3 张图 + 映射。
- 详情页场景由种子字段直接决定，改种子即可造数据：`oldPrice > price` → 今日疯抢；菜谱数组非空 → 右侧 tab 为「灵感菜谱」；菜谱为空但 `comboPoint` 非空 → 「搭配购买」（二者互斥，菜谱优先）；两者都为空 → 无右侧 tab，轮播只剩图片 + 营养。新增 SKU 时按需让不同分类覆盖这 6 种组合，避免整站商品表现一致。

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
| `ai_light_green` | `#EAF8EE` | AI 标签及浅绿底 |
| `ai_user_bubble` | `#F0ECFB` | AI 对话中用户消息气泡 |
| `ai_purple` | `#7A5BFF` | AI 渐变、停止生成按钮、思考态图标 |
| `ai_quiz_pink` | `#FF5A8A` | 趣味答题标签 |

部分生鲜电商购物页面按设计图使用 `#01c335`、`#019c2a`、`#FFF3F3` 等局部值；若多个模块出现相同语义颜色，应优先收敛为公共资源。

## 状态栏管理

`module_base/src/main/ets/utils/StatusBarUtils.ets` 统一管理状态栏背景和内容颜色。

- 内容颜色使用 `StatusBarContentColor.WHITE` / `BLACK`。
- 页面通过 `setActivePage(pageTag)` 注册当前活跃页面。
- 异步回调执行前校验 `pageTag`，防止 Tab 或路由切换后旧页面修改新页面的状态栏。
- 修改状态栏时必须同时考虑背景色和图标颜色，避免白色背景配白色图标。
- 每次成功设置后按 `pageTag` 记录该页样式；`router` 子页面（详情页、评价页等）返回时，在其 `onPageShow` 或入口 `Index.onPageShow` 调用 `restorePageStatusBar(context, pageTag)` 还原，避免残留子页面的白底状态栏。
- 沉浸式页面的状态栏占位只加在对应标题栏容器上，不要重复给根容器和内容区同时添加。

## ArkUI 结构注意事项

- 一个容器上不要重复绑定多个 `bindSheet`；不同半模态分散到对应子组件。
- 内容高度不固定的半模态优先使用 `SheetSize.FIT_CONTENT`，避免固定高度造成大片空白。
- 带参数 `@Builder` 的按值参数不会随外层状态自动刷新；选中胶囊等样式直接读取 `this` 上的 `@State`。
- 长文本在卡片或列表中明确 `layoutWeight`、`maxLines` 和 `TextOverflow.Ellipsis`，避免溢出。
- 商品瀑布流统一使用 `CommodityWaterfallView`（内置 `WaterFlow` + 高度自测），卡片固定为全局 `CommodityItemView`；不要为某个页面另写卡片或另一套瀑布流测量逻辑。详情页猜你喜欢即直接复用该组件（与「我的」页 `UserRecommendView` 一致），并在页面 `Scroll.onReachEnd` 中分页加载，避免首屏一次性渲染全部商品。
- `ForEach` 的 Key 必须稳定且能区分变化项；不要依赖随机值。

## 商品详情与关联页面

详情页体系位于 `module_classify`，主体数据由 `CommodityRepository.getById()` 按 `commodityId` 驱动；**每个 SKU 的专属文案和详情图索引**由 `CommodityDetailSeedRegistry.getDetailSeed(id)` 提供（8 份分类种子文件汇总），`CommodityDetailModel` 仅做种子到视图的映射，不再硬编码任何商品文案。

| 文件 | 职责 |
| --- | --- |
| `pages/CommodityDetailPage.ets` | 详情主页面：沉浸式轮播、吸顶锚点 Tab（商品/营养/评价/菜谱/详情/推荐）、SKU 横滑、绿卡横幅、单品/搭配购买双模式、底栏与全屏图预览 |
| `pages/RankingPage.ets` | 咚咚买菜榜单（黑金主题）：金色光晕头图、一级/二级 Tab（取真实分类种子）、TOP 排名卡、实时榜/人气榜文案、规则说明；支持详情页与搜索页「全部榜单」两种入口 |
| `pages/CommodityReviewPage.ets` | 商品评价：居中标题、筛选与评价标签合并的单组单选胶囊（宽度随文案自适应、默认 3 行、末尾图标展开/收起）、按 SKU 生成的 AI 划重点卡、评价列表、黑底图预览（返回箭头+居中页码） |
| `view/DetailSectionViews.ets` | 详情各内容区块：五星、绿卡价标、价格行、生产日期/保质期行、产地与推荐理由横滑卡（右侧箭头常驻）、4 列推荐理由、榜单/服务行、配料框（IngredientBoxView）、营养成分表（NutritionTableView）、营养卡、评价卡、相似/一起买横滑、推荐菜谱、详情参数与承诺（价格说明常显）、猜你喜欢双列瀑布流（复用 `CommodityWaterfallView`，上拉加载更多 + 加载/无更多状态） |
| `view/DetailSheetViews.ets` | 半模态内容：基本信息（按商品种子渲染行）、服务说明（退差价 / 生长特性）、商品日期说明、分享海报；`SheetHeaderView` 为统一头部（左标题 + 右关闭） |
| `model/CommodityDetailModel.ets` | 轮播、SKU、推荐理由、评价、相似商品、搭配购清单、菜谱、详情参数、猜你喜欢分页（`getGuessLikePage`）等演示数据 |

页面跳转关系：

```text
首页瀑布/今日疯抢、分类、搜索、订单列表、购物车条目、AI 食材清单
        ↓ AppRouter.toCommodityDetailPage(commodityId)
CommodityDetailPage
        ├─ 榜单行 → AppRouter.toRankingPage(commodityId) → RankingPage（点排名卡回详情）
        ├─ 评价区 → AppRouter.toCommodityReviewPage → CommodityReviewPage
        ├─ 去开通 → AppRouter.toGreenCardPage；底栏购物车 → AppRouter.toCartPage
        ├─ 推荐理由/产地卡 → 基本信息半模态（行数据由 CommodityInfoSeed + 种子理由组装）
        ├─ 生产日期 → 商品日期说明半模态；服务行 → 说明半模态（退差价 / 生长特性）
        ├─ 分享 → 分享海报半模态；Ai → AppRouter.toAiTab() 切到中间 AI Tab
        ├─ 轮播图/评价图 → 页内全屏黑底图预览（非路由）
        ├─ 相似商品/经常一起买/猜你喜欢/搭配购条目 → 再次进入详情页
        └─ 搜索页「全部榜单/查看更多」→ AppRouter.toRankingPage('', rankingName, categoryId) → RankingPage
```

实现约定：

- 详情页 banner 是一个 Swiper：子页为「图片 ×n → 营养成分 → 灵感菜谱/搭配购（有则展示）」，`bannerPage` 为唯一当前页状态；右下角角标页码/高亮与轮播双向联动，滑到灵感菜谱页同步 `isComboMode = true`，滑回图片页恢复单品模式。
- 多个 `bindSheet` 分散挂载：分享挂顶部覆盖层、基本信息挂推荐理由容器、说明挂服务行；底栏 AI 图标与悬浮气泡改为 `AppRouter.toAiTab()`。
- 详情页三个半模态统一 `showClose: false` + `dragBar: false`，由内容自带 `SheetHeaderView` 关闭按钮，避免系统关闭按钮压住标题/内容；底部按 `MyApp.Size.safeArea` 预留安全区，防止footer与输入栏贴住屏幕底边被裁。
- 吸顶 Tab 锚点通过各区块 `onAreaChange` 记录 `globalPosition.y`，配合 `Scroller.currentOffset()` 换算滚动目标；滚动超过轮播高度后切换白色导航栏与深色状态栏（`pageTag` 为 `commodityDetail`）。
- SKU 切换只改展示副本 `displayCommodity()`，不修改仓库原商品对象；搭配购勾选与数量通过替换数组引用触发刷新，一键加购复用 `CartManager.addCommodity()`。
- 「基本信息」半模态与商品名下方的生产日期/保质期全部由 `CommodityInfoSeed` + 详情种子驱动，禁止写死；生产日期可点击打开「说明」，保质期只展示不可点击，两者都为空时整行不渲染。
- 详情模块新增图标放 `module_classify/src/main/resources/base/media`，模块内以 `$r('app.media.*')` 引用；公共图标仍走 `[module_base].media.*`。
- **性能约定**：`build` / `@Builder` 内不要直接调 `CommodityDetailModel.getXxx(commodity)`（每次都新建数组/对象），商品派生数据统一在 `aboutToAppear` 的 `initDerivedData()` 里算一次缓存成私有字段；`DetailDescSection` 同理用 `ensureImages()` 按 `commodityId` 缓存长图与文案。滚动过程中只允许写布尔类 `@State`（`navVisible` / `showFloatActions` / `activeTab`），连续进度类动画交给 `.animation()` 隐式动画，避免每帧整页重建。
- 参数表行间分割线用 `Divider().strokeWidth(0.5)`；不要用「只给底边 + `BorderStyle.Dashed`」的部分边框（多行时只渲染一条），也不要用带百分比端点的 `Line()`（不渲染）。
