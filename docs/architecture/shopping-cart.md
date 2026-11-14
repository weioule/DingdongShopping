# 购物车与订单数据流

修改商品加购、数量、勾选、金额、结算、地址或备注前，应先理解本文，避免破坏跨页面联动。

## 核心模型

### Commodity

定义于 `module_base/src/main/ets/bean/ClassifyBean.ets`，是首页、分类、搜索、榜单和 AI 推荐共用的商品模型。重要字段包括 `commodityId`、名称、图片、价格、原价、库存和最小购买数量。AI 菜谱通过 `module_base/src/main/ets/common/CommodityRepository.ets` 获取固定 ID 的商品，不在页面复制商品数据。仓库数据来自 `CommoditySeed.ets` 的 60 条固定种子：id、价格、规格和库存都写死，不用随机数或时间戳，保证每次启动、加购和历史记录一致。需要上新或改价时修改种子文件，但要保持 `id` 不变。

### CartItem 与 CartInfo

定义于 `module_base/src/main/ets/bean/CartBean.ets`。

- `CartItem`：保存商品快照、数量、勾选状态、库存、规格、折扣标签等。
- `CartInfo`：保存购物车条目、全选状态、配送费、免配送门槛和满减规则，并提供选中数量、选中金额和实付金额等计算。
- `FullReduction`：描述满减门槛和优惠金额。

`module_shopping_cart/src/main/ets/bean/CartBean.ets` 还存在购物车模块自己的页面模型；修改模型前先确认引用来源，不要混淆两个文件。

## 商品 ID 规则

统一使用 `CommodityIdUtil.stable(prefix, segments)` 生成确定 ID。

```text
稳定 ID = 业务前缀 + 能稳定区分商品的维度
```

要求：

1. 同一商品在任意页面、任意刷新后必须生成相同 ID。
2. 禁止使用时间戳或随机数。
3. 加购数量查询和新增/累加必须使用同一套匹配规则。
4. `CartManager` 优先按 ID 精确匹配；对改造前的历史随机 ID，按商品名称兜底匹配。
5. 新增稳定 ID 前缀时，检查 `CartManager.STABLE_ID_PREFIXES` 是否也需要同步。

当前稳定前缀包括 `goods_`、`home_diversion_`、`classify_goods_`、`hot_goods_`、`exchange_`、`recommend_`、`alongside_`。

购物车和个人中心的推荐商品按仓库顺序分页，不通过修改 SKU 生成重复商品。换购商品复制仓库商品并在副本上设置活动价格，不修改仓库；同 SKU 已在购物车时仍沿用购物车现有快照价格。旧稳定 ID 的条目不会自动合并或删除。模拟历史订单保留原商品快照，“再来一单”只加购仓库中能按原 ID 找到且有库存的商品，无法确认对应关系的商品提示下架。

## 加购流程

```text
用户点击 AddCartButtonView
  → CartManager.addCommodity(commodity)
  → findItemIndex() 按 ID / 历史名称查找
  → 已存在：数量 +1，并强制勾选
  → 不存在：创建 CartItem，数量取 minBuyQuantity 或 1
  → refreshAllChecked()
  → saveAndNotify()
  → AppStorage 新引用通知所有订阅组件
  → Preferences 持久化 cart_items
```

`AddCartButtonView` 通过 `@StorageProp('cartInfo')` 获取新状态，再调用 `getCommodityQuantity(cartInfo, commodity)` 显示角标。不要在按钮组件内另存一份数量作为真实数据源。

AI 食材清单的批量加购调用 `CartManager.addCommodities(commodities)`。批量入口逐项执行与单商品相同的 ID 匹配、数量累加和勾选逻辑，最后只执行一次 `refreshAllChecked()`、`saveAndNotify()` 和 Preferences 持久化；`addCommodity()` 内部也复用该入口。

## 修改与刷新规则

`saveAndNotify()` 不只修改字段，而是：

1. 新建 `CartInfo`。
2. 复制配送费、免配送门槛、全选状态和满减数组。
3. 逐项新建 `CartItem` 并复制字段。
4. 写回 `AppStorage('cartInfo')`。
5. 同步写入 Preferences。

这样做是为了让 `@StorageProp`、`@Prop` 和 `ForEach` 子组件都能观察到引用变化。新增 `CartItem` 字段时，要同时检查构造、持久化恢复和克隆复制是否完整。

## 勾选、删除与金额

- 数量、勾选、删除等操作统一由 `CartManager` 处理后通知。
- 每次变更重新计算全选状态。
- 结算只针对已勾选商品。
- 金额由 `CartInfo` 的选中商品总额、满减、包装费、配送费、余额抵扣等共同决定。
- 确认订单页订阅同一个 `cartInfo`，不重新创建一份购物车商品。
- 模拟支付完成后清空已购商品并触发同样的全局刷新。

## 购物车页面组成

主页面：`module_shopping_cart/src/main/ets/pages/ShoppingCartPage.ets`。

主要组件：

- `CartItemView.ets`：商品勾选、图片、价格、数量和删除。
- `QuantitySelector.ets`：数量增减。
- `CartBottomBar.ets`：全选、合计和去结算。
- `EmptyCartView.ets`：空购物车状态。

页面还包含地址栏、会员开卡、换购、失效商品、推荐列表、优惠券和凑单助手。修改布局时注意开卡栏吸顶、状态栏颜色和底部提示条的互斥关系。

## 限量赠品规则

- 选中金额不足 59 元时不展示小葱赠品。
- 达到 59 元后弹出“选择赠品 / 不需要 / 小葱”提示。
- 提示约 10 秒自动隐藏。
- 点击小葱后在购物车内容区显示赠品。
- 金额跌破 59 元时自动回收赠品。
- 赠品提示与凑单助手同位互斥，不能同时叠加占用两处。

## 确认订单页

主页面：`module_shopping_cart/src/main/ets/pages/ConfirmOrderPage.ets`。

页面直接订阅 `cartInfo`，主要区域为：

1. 地址卡片与地址选择半模态。
2. 送达时间选择。
3. 商品明细和顺手买一件。
4. 费用明细、支付方式和安心保障。
5. 收货备注与底部支付栏。

地址吸顶通过滚动偏移判断；吸顶后标题切换为地址。送达时间不是固定 Mock 文案，而是根据当前时间生成。

## 地址与收货备注

地址模型 `AddressBean` 位于 `module_shopping_cart/src/main/ets/bean/MockData.ets`，字段包括：

- `id`、`address`、`name`、`phone`
- `remark`、`tag`
- `isDefault`、`isCommon`

添加地址页：`AddAddressPage.ets`。

保存流程：

```text
校验姓名 / 11 位手机号 / 收货地址
  → 创建 AddressBean
  → 写入 AppStorage('addressList')
  → router.back()
  → ConfirmOrderPage.onPageShow() 重新读取
```

剪贴板识别顺序：手机号 → 姓名与性别 → 剩余地址 → 按“号楼 / 单元 / 室”等规则拆门牌号。识别逻辑为本地规则解析，不是地图或 AI 服务。

收货备注支持电话联系、敲门、指定位置、缺货处理和其他说明。保存到地址对象时，如果对象未使用 `@Observed`，必须手动新建实例并逐字段复制；不要依赖 `Object.assign`。

## 修改检查清单

- 商品 ID 是否仍然稳定？
- 是否统一调用 `CartManager`，而不是页面私改数组？
- 新字段是否覆盖构造、克隆和本地恢复？
- AppStorage 是否写入新引用？
- 购物车、加购角标、Tab 角标和确认订单是否同步？
- 金额、全选、赠品和结算是否只使用选中商品？
- 地址返回后是否刷新，备注是否仍能显示？
- 是否执行 Rebuild 并验证关键页面？
