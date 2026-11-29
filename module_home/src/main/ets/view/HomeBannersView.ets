import { CategoryBean as CategoryBean } from 'module_base/src/main/ets/bean/CategoryBean';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';

/**
 * @author weioule
 * @date 2025-10-12
 */
@Component
export struct HomeBannersView {
  @State banners: CategoryBean[] = []

  build() {
    List() {
      ForEach(this?.banners, (item: CategoryBean, index: number) => {
        ListItem() {
          Column() {
            Text(item.categoryName)
              .height(34)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .padding({
                left: 10,
                top: 6,
                right: 10,
                bottom: 3
              })

            Image(item.picUrl)
              .width(55)
              .height(55)
              .objectFit(ImageFit.Cover)
              .borderRadius(50)
          }
          .height(100)
          .border({ radius: 10 })
          .backgroundColor(Color.White)
          .padding({
            left: 10,
            right: 10,
            top: 3,
            bottom: 8
          })
          .margin({
            left: index === 0 ? 8 : 4,
            right: index === (this.banners?.length ?? 0) - 1 ? 8 : 4
          })
          .onClick(() => {
            //切换到分类页并选中对应分类
            AppRouter.toClassifyTab(item.categoryId)
          })
        }
      })
    }
    .height(100)
    .width('100%')
    .margin({ top: 100 })
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.None)
    .listDirection(Axis.Horizontal)
  }
}