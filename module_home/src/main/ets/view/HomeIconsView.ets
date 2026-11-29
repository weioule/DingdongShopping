import { RefreshState } from 'module_base/src/main/ets/refresh/MyPullToRefresh';
import { PopularSearchesBean } from 'module_base/src/main/ets/bean/PopularSearchesBean';
import { CategoryBean as CategoryBean } from 'module_base/src/main/ets/bean/CategoryBean';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';

/**
 * @author weioule
 * @date 2025-10-12
 */
@Component
export struct HomeIconsView {
  @State ratio: number = 0
  @State yOffset: number = 0
  @State folded: boolean = false
  @State scrollOffset: number = 0
  @State waterFlowHeight: number = 0
  @State pullToRefreshHeight: number = 0
  @State hasNextPage: boolean | null = null
  @State refreshState: number = RefreshState.FREE
  @State popularSearches: PopularSearchesBean[] = []
  @State icons: CategoryBean[] = [] //图标列表
  private scroller: Scroller = new Scroller()

  build() {
    Column() {
      Grid(this.scroller) {
        ForEach(this.icons, (item: CategoryBean) => {
          GridItem() {
            Column() {
              Image(item.picUrl)
                .width(50)
                .height(50)
                .objectFit(ImageFit.Cover)
                .borderRadius(20)

              Text(item.categoryName)
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color'))
                .padding({ left: 5, right: 5 })
                .margin({ top: 3 })
            }
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              //切换到分类页并选中对应分类
              AppRouter.toClassifyTab(item.categoryId)
            })
          }
        })
      }
      .rowsGap(4)
      .id('icons')
      .height(170)
      .width('100%')
      .columnsGap(4)
      .scrollBar(BarState.Off)
      .rowsTemplate('1fr 1fr')
      .edgeEffect(EdgeEffect.None)
      .padding({ left: 8, right: 8 })
      .layoutDirection(GridDirection.Row)
      .margin({
        left: -8,
        top: 10,
        right: -8,
        bottom: 5
      }) // 使用负边距让内容可以滑出padding区域

      ScrollBar({ scroller: this.scroller, direction: ScrollBarDirection.Horizontal, state: BarState.On }) {
        Column()
          .width(15)
          .height(4)
          .borderRadius(3)
          .backgroundColor(Color.Green)
      }
      .width(30)
      .height(4)
      .id('scrollBar')
      .borderRadius(3)
      .margin({ bottom: 5 })
      .backgroundColor($r('[module_base].color.line_gray'))
    }
    .width('100%')
    .margin({ top: 8 })
    .backgroundColor(Color.White)
    .border({ radius: { topLeft: 10, topRight: 10 } })
    .height(195) //指定精确高度，因外部容器是RelativeContainer，避免渲染时因计算误差出现缝隙
  }
}