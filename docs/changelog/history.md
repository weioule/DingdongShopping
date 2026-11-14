# 早期功能记录

本文保存尚未按完整日期拆分的早期记录，包括分类页、刷新框架、商品搜索、首页和首页 Banner。

## 分类页与刷新框架

### 实现内容

- 搭建原生鸿蒙应用模块结构。
- 实现分类页商品展示。
- 实现从上往下弹出的类似半模态转场弹框。
- 定制 PullToRefresh，在内容不满一屏时也支持上拉加载，并参考 Android 端交互调整样式。

### 技术背景

原 PullToRefresh 在内容不足一屏时不触发上拉加载。项目根据源码调整该行为，为后续搜索结果和商品列表的嵌套滚动、刷新加载提供基础。

![分类页效果](https://github.com/user-attachments/assets/45ac1ba6-9ed8-463e-90d5-1b45b6e3c6b6)

## 商品搜索

### 实现内容

- 新增搜索商品功能。
- 分类页输入框新增热门搜索滚动组件。
- 搜索关键字页展示搜索记录、搜索推荐和搜索联想关键字。
- 搜索结果页处理 List 吸顶、PullToRefresh 和 WaterFlow 的嵌套滚动。
- 使用 WaterFlowSections 实现单列、多列布局并存的跨列分组效果。

### 页面划分

- `PopularSearchesPage.ets`：搜索关键字、历史、推荐和联想。
- `SearchListPage.ets`：搜索结果、吸顶和瀑布流列表。

![搜索效果](https://github.com/user-attachments/assets/4fa7cd76-5eac-4425-b0f8-a6fe8daf0522)

## 首页

### 实现内容

- 使用 WaterFlow 实现多条目列表和吸顶效果。
- 向上滚动时搜索框宽度逐渐缩小。
- 搜索区域逐步展示可预约配送时间。
- 重点使用 WaterFlowSections 组织不同分组和跨列布局。

![首页效果](../assets/img_home.png)

## 2026-01-03 首页 Banner 与搜索联动

1. 首页新增引流 Banners。
2. 首页商品列表新增 Banner。
3. 实现首页顶部、悬浮搜索框与分类页搜索框的同步滚动效果。

效果演示：https://www.jianshu.com/p/86b08aba8d60

## 对后续开发的约束

- 首页、搜索等复杂列表优先沿用现有 WaterFlowSections 和刷新组件，不另起一套嵌套滚动方案。
- 搜索页保持关键字页和结果页的职责分离。
- 新增商品数据时使用稳定商品 ID，确保后续加购能正确匹配。
