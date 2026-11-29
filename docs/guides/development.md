# 开发约定

本文用于约束后续修改，目标是复用现有能力、保持页面统一，并避免重复踩坑。

## 修改前

1. 阅读 [项目简介](../product/overview.md)，确认需求属于哪个业务领域。
2. 阅读 [项目架构](../architecture/README.md)；涉及加购、购物车、地址或订单时再读 [购物车与订单数据流](../architecture/shopping-cart.md)。
3. 阅读目标文件及准备复用的组件，不修改未读过的代码。
4. 先搜索项目是否已有相同功能、模型、颜色、样式、工具或路由。

## 复用规则

- 跨模块页面跳转统一使用 `AppRouter`，URL 常量放在 `MyApp.Pages` / `MyApp.Module`。
- 商品展示优先复用 `CommodityItemView`、`PriceView`、`AddCartButtonView`。
- 购物车读写统一使用 `CartManager` 和 `@StorageProp('cartInfo')`。
- 商品 ID 使用 `CommodityIdUtil.stable()`，禁止时间戳和随机 ID。
- 公共颜色使用 `$r('[module_base].color.xxx')`，不要每次新增近似色值。
- 业务图片放 `module_base/src/main/resources/base/media`，模块内用 `$r('app.media.xxx')`，其他模块用 `$r('[module_base].media.xxx')`；禁止放 `AppScope`，否则会被复制进每个 HAP/HSP，安装包体积成倍放大并可能安装超时。
- 商品图必须为纯白背景（边缘像素 255,255,255）；替换图片内容后需删除各模块 `build` 目录再全量构建，否则 HSP 可能复用旧图。
- 白底处理只能对“与图片边缘连通的背景”做泛洪识别后置白，禁止对整图做亮度阈值/白点推移，否则浅色商品主体（冬瓜、金针菇、盐等）会被一起漂白不可见。
- 相同半模态、空视图、价格、数量选择等样式优先抽用现有组件；只有确实跨页面复用时才下沉公共模块。
- Mock 数据集中在对应模块的数据文件中，页面不重复硬编码业务数据。

## 新增页面步骤

1. 在对应模块 `pages/` 下创建页面。
2. 在该模块 `main_pages.json` 注册。
3. 在 `Application.ets` 的 `MyApp.Pages` 注册常量。
4. 在 `AppRouter.ets` 添加跳转方法。
5. 检查入口参数、返回刷新、状态栏和文档更新。

## ArkTS / ArkUI 注意事项

### 受限标准库

ArkTS 编译可能报 `arkts-limited-stdlib`。不要使用 `Object.assign` 等受限 API；对象复制采用明确的新实例和逐字段赋值。

### 状态刷新

- 未加 `@Observed` 的类，直接修改字段不一定触发 UI 更新。
- 需要刷新时创建新实例并重新赋值；购物车统一由 `saveAndNotify()` 深克隆。
- 展示购物车数量/角标时都要读取组件自己的 `@StorageProp('cartInfo')`（如 `CartManager.getTotalQuantity(this.cartInfo)`）；只声明不读取或用 `CartManager.getTotalCount()` 直读 AppStorage，都不会随购物车变化重建，表现为「加购没反应」。
- 带参数的 `@Builder` 按值传递时，参数变化不保证触发 Builder 内 UI 刷新。选中状态样式应在 build 作用域直接读取 `this` 的 `@State`，或改为支持状态更新的组件参数方式。
- `@State boolean[]` 的元素级修改不可靠触发刷新（常见「计数变了、勾选框不变」）。少量多选项优先用 `@State number` 位掩码表达：`(mask & (1 << index)) !== 0` 判断、`mask ^ (1 << index)` 翻转。
- `ForEach` Key 要稳定并包含能区分目标变化的字段，避免勾选或数量变化后复用错误节点。

### 半模态

- 同一容器上绑定多个 `bindSheet` 可能只有第一个生效；将不同半模态绑定到对应子组件。
- 内容高度不固定时使用 `SheetSize.FIT_CONTENT`，避免 `MEDIUM` / `LARGE` 固定高度留下空白。
- 不要在半模态根容器额外强制 `height('100%')`，除非确实需要全屏内容（如内部有滚动区的说明弹层）。
- 系统关闭按钮会浮在内容上方盖住标题/右上角内容；需要自定义标题的半模态用 `showClose: false`，复用 `DetailSheetViews.ets` 里的 `SheetHeaderView`（左标题 + 右 ✕）。
- 弹层内容底部要预留 `MyApp.Size.safeArea`，否则最后一行文字会贴住屏幕底边被裁。
- 弹层内列表仍要考虑内容超高时的滚动能力。
- `bindSheet` 必须绑定在页面主体内的组件上（如标题栏 `Row`）；绑定到 `build()` 根节点时真机不会弹出，表现为「点击没反应」。

### 列表与滚动

- 公共双列商品瀑布流 `CommodityWaterfallView` **禁止放进 `Scroll` 承载**：内容高度不足一屏时 `Scroll` 会把内容垂直居中，表现为商品数量少时上下大片留白。统一用 `List + ListItem` 承载（见 `CouponPage`、购物车推荐区、我的页/订单页推荐区）。
- 该组件内部已量测高度自适应，外层不要再给它固定高度，也不要在外面再套一层滚动容器。

### 布局与文本

- 状态栏 padding 只添加到对应标题栏包裹容器，避免根容器重复占位。
- 卡片内容明确左右 margin / padding；长文本使用 `layoutWeight(1)` 约束剩余宽度。
- 单行摘要用 `maxLines(1)` 和 `TextOverflow.Ellipsis`，地址列表备注可按设计限制为两行。
- 使用 `Blank()` 与 `layoutWeight()` 时检查是否互相抢占空间。
- 设计图实现后逐项核对背景、卡片归属、间距、圆角、字号、选中态和按钮位置。

### 状态栏

- 页面注册自己的 `pageTag`，异步回调不得污染非活跃页面。
- 背景与内容颜色同时设置，白色背景不能继续使用白色图标。
- 以 `router` 方式打开的页面（详情、评价等）返回后，由返回目标的 `onPageShow` 调 `StatusBarUtils.restorePageStatusBar()` 还原样式，不能依赖旧页面自动恢复。
- Tab 切换和页面返回都要验证，不只验证首次进入。

## 验证要求

代码修改后在 DevEco Studio 执行 **Build → Rebuild Project**，并至少验证：

1. 无 ArkTS 编译错误。
2. 新页面路由可进入、可返回。
3. 相关数据新增、修改、删除和返回刷新正确。
4. 购物车变更时列表、加购角标、Tab 角标和订单金额同步。
5. 半模态展开/收起、长文本、空数据和边界金额表现正常。
6. 首页、分类、购物车 Tab 切换后状态栏不串色。

没有实际运行验证时，修改记录中应明确写“待 Rebuild / 待真机验证”，不能写成已验证通过。

### 真机部署（CLI 直装）

设备接受 unsigned 包，无需配置 `signingConfigs`，可绕过 DevEco Studio 直接命令行部署：

```powershell
$hdc  = "D:\tools\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe"
$root = "D:\project\harmonyOS\DingdongShopping"

# 1. 构建（必须把 DevEco 自带 JBR 加进 PATH，见下方坑点）
$env:DEVECO_SDK_HOME = "D:\tools\DevEco Studio\sdk"
$env:PATH = "D:\tools\DevEco Studio\jbr\bin;D:\tools\DevEco Studio\tools\node;$env:PATH"
& "D:\tools\DevEco Studio\tools\hvigor\bin\hvigorw.bat" assembleApp --no-daemon

# 2. 推送 8 个产物：1 个 entry hap + 7 个 hsp
& $hdc shell "rm -rf /data/local/tmp/ddbundle; mkdir -p /data/local/tmp/ddbundle"
foreach ($m in @("entry","module_base","module_home","module_classify","module_search","module_shopping_cart","module_user","module_ai")) {
  $ext = if ($m -eq "entry") { "hap" } else { "hsp" }
  & $hdc file send "$root\$m\build\default\outputs\default\$m-default-unsigned.$ext" /data/local/tmp/ddbundle/
}

# 3. 安装并启动
& $hdc shell "bm install -p /data/local/tmp/ddbundle/"
& $hdc shell "aa start -a EntryAbility -b com.weioule.hmos"
```

坑点：

- **`PackageHsp` 报 `spawn java ENOENT`（Error Code: 00308018）**：hvigor 打包阶段要调 Java，而 DevEco 自带的 JBR 默认不在系统 PATH 上。必须把 `D:\tools\DevEco Studio\jbr\bin` 加进 `$env:PATH`。`CompileArkTS` 阶段不需要 Java，所以只跑编译检查时不会暴露这个问题 —— 看到 `CompileArkTS` 通过就以为构建成功是误判。
- **推送路径必须取模块根目录下的 `build/`**：`oh_modules` 里有大量嵌套的同名产物副本，用通配符递归搜会一次匹配到几十个文件。只取 `<module>\build\default\outputs\default\` 这一层。
- **`/data/local/tmp/ddbundle` 里必须恰好一个 entry hap**：安装前要先 `rm -rf` 再 `mkdir`，残留旧文件会导致 `install invalid number of entry hap`。
- 部署前用 `hdc list targets` 确认设备在线（模拟器为 `127.0.0.1:5555`）。

### macOS CLI 构建

macOS 上不便用 DevEco Studio 时可用命令行验证（2026-11-14 验证可用）：

```bash
export NODE_HOME=/Applications/DevEco-Studio.app/Contents/tools/node
export DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk
export PATH="$NODE_HOME/bin:$PATH"
/Applications/DevEco-Studio.app/Contents/tools/ohpm/bin/ohpm install
/Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw clean assembleHap -p product=default -p buildMode=debug --no-daemon
```

坑点：

- 未设 `NODE_HOME` 且 PATH 无 node 时，hvigorw 直接报 `NODE_HOME is not set and not 'node' command found`，必须先 export DevEco 自带 node。
- `assembleHap` 不走 Java 打包阶段，无需加 JBR；若改跑 `assembleApp` / HSP 打包报 `spawn java ENOENT`，参照上文 Windows 小节把 JBR 加进 PATH。

## 修改后文档同步

- 页面、路由、模块或存储变化：更新 `docs/architecture/README.md`。
- 加购、订单、地址规则变化：更新 `docs/architecture/shopping-cart.md`。
- 新增公共约定或解决方案：更新本文。
- 功能范围变化：更新 `docs/product/overview.md`。
- 根目录 README 只保留简短项目说明，不追加详细修改日志。
