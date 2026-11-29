# AI 买菜助手

对话式买菜入口，位于中间 Tab。用户用自然语言描述人数、预算、口味或想吃的菜，助手返回菜谱、食材清单和合计价格；支持勾选家中已有的食材，一键批量加购。

Tab 内融合了原商品详情页「AI 饮食管家」的对话样式：渐变 AI 标题栏、消息操作条（朗读/反馈/复制/分享）、商品卡、追问建议、趣味答题、快捷功能胶囊、思考卡片和停止生成。详情页、评价页的 AI 入口不再弹半模态，统一 `AppRouter.toAiTab()` 切到中间 Tab。

AI 助手不自己维护商品数据，全部菜品和商品价格都以公共 `CommodityRepository` 为准（与首页、分类、搜索共用 64 个固定 SKU）。

## 文件结构

```text
module_ai/src/main/ets/
├─ bean/
│  └─ AiAssistantBean.ets     # AiChatMessage、AiReply、AiRecommendation、AiShoppingItem、AiMealPlan
├─ model/
│  ├─ AiAssistantService.ets  # 入口：商品问答本地回答，其余大模型优先 + 本地回退
│  ├─ AiLlmClient.ets         # 网络请求：REST /v1/chat/completions
│  ├─ AiMockData.ets          # 本地规则引擎（固定菜谱 + 关键词匹配）
│  └─ AiModelConfig.ets       # BASE_URL / API_KEY / MODEL / TIMEOUT 四个常量
├─ pages/
│  └─ AiSearchPage.ets        # @Entry 页面：标题栏、消息流、商品卡、快捷功能、输入栏
└─ view/
   └─ AiRecommendationView.ets # 菜谱卡片：菜单标签、食材清单、合计、一键加购
```

## 核心模型

### AiChatMessage

对话单元，`fromUser` 区分方向，`typing: true` 用于 AI 回复前的"正在思考"占位。`recommendation` 非空时表示这条 AI 回复包含结构化菜谱，由 `AiRecommendationView` 负责渲染。

融合详情页管家后新增三个展示字段：

- `commodity`：消息附带的商品卡（欢迎语、商品问答使用），点击可进详情、可直接加购。
- `quickQuestions`：追问建议，点击直接发送。
- `quizQuestion`：趣味答题题目，非空时展示答题卡和「换一批」。

`messageKey()` 把 `commodity.commodityId`、`recommendation.items[i].selected` 和 `recommendation.added` 拼进 Key，这样勾选、加购或「换一批」后 ArkUI 的 `ForEach` 才会重建对应卡片。

### AiReply

`AiAssistantService.replyAsync()` 的返回值：`content` 文字回答、`recommendation` 可选菜谱、`commodity` 可选商品卡、`quickQuestions` 追问建议。

### AiRecommendation

一条 AI 回复的结构化结果。`title` 菜谱名称、`summary` 一句话描述、`menu: string[]` 菜名标签数组、`items: AiShoppingItem[]` 食材清单、`added` 是否已加购。

- `totalPrice` 在 `items` 上累加计算，`price × amount`。
- `selectedItems()` 返回勾选为 true 的商品数组，用于一键加购。

### AiShoppingItem

单个食材条目，包装一个 `Commodity` 加上购买量 `amount` 和 `optional` 可选标记。

`amount` 是单位量（如"500g""3 个"），只作为展示提示；真正加购到购物车时数量固定为 1，用户可在购物车里改数量。

### AiMealPlan

本地规则引擎返回的中间结构：`name` 菜谱名、`dishes: string[]` 菜名、`ingredientNames: string[]` 食材关键词。由 `AiMockData` 维护，不直接暴露给 UI。

## 请求链路

```text
用户发送 / 点击追问 / 点击快捷功能
            ↓
   AiSearchPage.sendMessage(content)
            ↓
   插入用户消息 + typing 占位，500ms 最短思考时间
            ↓
   AiAssistantService.replyAsync(content, featuredCommodity)
            ↓
   ┌────────┴────────┐
   ↓                 ↓
商品问答命中？        否
   ↓                 ↓
本地商品回答     AiAssistantService.recommendAsync(content)
   ↓                 ↓
商品卡 + 追问    ┌────┴────┐
                ↓         ↓
           AI 已配置？   否 → AiAssistantService.recommend() 本地规则
                ↓
           AiLlmClient.recommend(content)
                ↓
           HTTP /v1/chat/completions
                ↓
           200 → 解析 JSON 为 AiRecommendation
           网络异常 / JSON 非法 / 超时 → 返回 null → 自动回退本地规则
```

关键约束：

- **商品问答优先**。`answerCommodityQuestion()` 只在输入命中"孕妇/能吃/几天/保存/做法"等商品知识问题、且不含"菜谱/家常菜/一周/食材"时生效，避免"家常菜的做法"被当成商品做法回答。
- **大模型与本地回退对调用方完全透明**。`recommendAsync()` 永远返回 `AiRecommendation`，调用方不用也不应该判断是否走了大模型。
- **本地回退静默**。网络失败不弹窗、不 Toast，直接走本地规则；大模型返回的"正在为你搭配菜谱…"占位保留 500ms 再替换，避免本地规则回退时 UI 一闪而过。
- **商品以仓库为准**。无论是大模型返回的食材还是本地规则匹配的，最终都通过 `CommodityRepository.getById()` 拿到稳定商品 id、价格、规格和图片；大模型可以自由生成菜名和食材名，但永远拿不到真实商品数据。

## AiModelConfig

四个静态常量，全部留空时 `isConfigured()` 返回 false，`AiLlmClient` 直接返回 null：

```ts
static readonly BASE_URL: string = '';   // 例如 https://api.deepseek.com/v1
static readonly API_KEY: string = '';
static readonly MODEL: string = 'deepseek-chat';
static readonly TIMEOUT_MS: number = 20000;
```

注意：真实 Key 不要提交到仓库，填了之后只在本地调试用。

## 本地规则引擎

`AiMockData.ets` 维护一份固定菜谱，每条包含：

- `keywords: string[]` — 用户输入命中任一即匹配（模糊匹配，不区分大小写）
- `mealPlan: AiMealPlan` — 菜谱名 + 菜品名 + 食材关键词

匹配到菜谱后，`AiAssistantService.recommend()` 执行：

1. 遍历 `ingredient.commodityId` → `CommodityRepository.getById()` 找商品。
2. 匹配到且有库存就填进 `AiShoppingItem`，默认勾选；没匹配到或缺货直接跳过（不进清单）。
3. 根据用户描述推断预算和口味（仅做简单关键词提取，不做预算核算）。

当前内置菜谱覆盖：鸡汤、番茄鸡蛋、红烧肉、红烧排骨、水煮鱼、番茄牛腩、早餐（吐司/牛奶/鸡蛋/苹果）、两人/三人/四人餐等常见组合。

## 页面组成

`AiSearchPage` 的 `build()` 结构（对齐详情页 AI 饮食管家截图）：

```text
Column（页面底色 bg_color）
├─ Row（渐变标题栏，白底 + 状态栏 padding）
│   ├─ 渐变圆形 AI 徽标
│   ├─ "AI饮食管家" 渐变文字 + "+ 订阅" 胶囊
│   └─ 右侧购物车（带角标）/ 更多
├─ List（对话消息流）       ← layoutWeight(1)，Spring 回弹，无滚动条
│   ├─ fromUser=true  → 浅紫气泡右对齐（ai_user_bubble）
│   └─ fromUser=false → 白色回答卡：正文 + "AI生成仅供参考" + 操作条
│       ├─ recommendation 非空 → AiRecommendationView
│       ├─ commodity 非空 → 商品卡（图片/名称/价格/加购 + 更多时令好物）
│       ├─ quickQuestions 非空 → 追问建议（点击直接发送）
│       └─ quizQuestion 非空 → 趣味答题卡 + 换一批
│   └─ typing=true → 思考卡：sparkle + "AI 正在思考" + 渐变进度条 + "AI 助手正在思考…"
├─ Scroll 横向快捷功能       ← 菜谱做法 / 临期清单 / 今日新品 / 一周好菜
└─ Row（底部输入区，白底）
    ├─ 相机图标 + TextInput / "点击右侧按钮停止生成回答" + 麦克风图标
    └─ 圆形按钮：空输入为加号，有输入为发送箭头，生成中为紫色停止块
```

- **滚动到底**：每条消息加入队列后调用 `scrollToBottom()`（setTimeout 60ms 等 ArkUI 刷新后再滚）。
- **停止生成**：`replySequence` 自增丢弃迟到回复，移除 typing 占位并 Toast「已停止生成回答」，输入栏恢复可输入。
- **禁用重发**：生成中点击追问、快捷功能或发送都会被 `isReplying` 拦截，防止并发请求。
- **换一批**：轮换欢迎语里的时令商品 id，重建欢迎消息，商品卡、追问和答题同步刷新。
- **状态栏**：页面首次显示时调 `StatusBarUtils.setStatusBarContentColor(..., 'ai')`，页面离开不主动恢复，由 entry Tab 切换时的下一个页面接管。

## 商品卡与入口

- 商品卡复用 `PriceView`、`AddCartButtonView`；点击图片/名称进商品详情，点击「更多时令好物」切到分类 Tab 的水果分类。
- 标题栏购物车角标订阅 `@StorageProp('cartInfo')`，点击切到购物车 Tab。
- 商品详情页、评价页底栏 AI 按钮、详情页悬浮 AI 气泡统一调 `AppRouter.toAiTab()`：先发 10003 切到 AI Tab，若在二级页面再 `router.back` 回主页面。

## AiRecommendationView

一张白色圆角卡片，内部自上而下列：

```text
Text(title)                    ← 菜谱大标题
Text(summary)                  ← 一行简介
Flex(green pills)              ← menu 数组渲染为"青椒炒肉""紫菜蛋汤"等标签
Row(食材清单标题 + 提示文字)
ForEach(AiShoppingItem)
  ├─ Checkbox（可勾选/取消）
  ├─ Image 54×54
  ├─ Column（商品名 / 规格 / amount + 可选 badge）
  └─ Column（PriceView + AddCartButtonView）
Divider
Row(合计金额)
Button(一键加购 N 件商品)
Row(已同步到购物车 / 去购物车结算)  ← 仅 added=true 时显示
```

### 勾选与加购

- **勾选状态**存在 `AiChatMessage.recommendation.items[i].selected` 上，UI 不持久化。
- `Checkbox.onChange` 调父组件 `onToggleItem()`，父组件 `changeItemSelection()` 深克隆整条 message → clone → 改 selected → 替换进 messages 数组 → 触发 ForEach 重建（靠 `messageKey()` 拼入 selected 状态）。
- **一键加购**：遍历 `recommendation.selectedItems()`，取其中 `commodity` 数组，调 `CartManager.addCommodities(commodities)`（批量入口），一次 saveAndNotify()。加购后 `recommendation.added = true`，底部显示"已同步到购物车 / 去购物车结算"。
- **去购物车**：`AppRouter.toCartPage()` 跳转；CartManager 的 localStorage + AppStorage 里 `cartInfo` 已同步，购物车页打开即看到新加购的商品。

### 加购数量

一键加购时 `CartManager.addCommodities()` 对每个商品固定加 1 件。`AiShoppingItem.amount` 仅作展示（如"500g×2"），不参与数量计算。用户要改数量需去购物车页。

## 与其他模块的边界

| 依赖 | 是否双向 | 说明 |
|---|---|---|
| `CommodityRepository`（module_base） | 单向读 | AI 助手永远不写商品数据 |
| `CartManager`（module_base） | 单向调用 | 批量加购后由 CartManager 负责持久化和刷新 |
| `AppRouter.toAiTab()` / `toCartPage()` / `toClassifyTab()` / `toCommodityDetailPage()`（module_base） | 单向调用 | 详情/评价页进 AI Tab，AI 页内跳购物车、分类、商品详情 |
| `StatusBarUtils`（module_base） | 单向调用 | 页面注册/切换 |
| `AddCartButtonView` / `PriceView`（module_base） | 单向引用 | 菜谱卡片、商品卡内加购按钮和价格展示 |
| module_base 公共颜色 | 单向引用 | `bg_color` / `txt_color` / `ai_light_green` / `ai_user_bubble` / `ai_purple` / `ai_quiz_pink` / `green_color` / `red_color` |

AI 助手不被其他模块反向依赖；只有 `entry` 的 `Index.ets` 在 Tab 聚合时引入它。详情页、评价页通过 `AppRouter.toAiTab()` 单向跳转，不再引用 AI 半模态组件。

## 修改检查清单

- 新增内置菜谱时先改 `AiMockData.ets`，保证每个 `commodityId` 都能在 `CommodityRepository` 命中。
- 修改大模型请求格式后记得在 `AiLlmClient.parseRecommendation()` 里同步改解析；不要只改 prompt 不接字段。
- 改 `AiShoppingItem` / `AiRecommendation` 字段时，同步更新 `AiRecommendationView` 的 ForEach Key 和 `AiChatMessage.clone()` 深拷贝。
- 改 `AiChatMessage` 展示字段（`commodity` / `quickQuestions` / `quizQuestion`）时，同步更新 `messageKey()`，否则消息不会重建。
- 不要在 `AiModelConfig` 填了 Key 之后提交到仓库；Key 只在本地调试验证用。
- 新增 AI 入口一律用 `AppRouter.toAiTab()`，不要再写半模态，避免和中间 Tab 出现两套对话 UI。
