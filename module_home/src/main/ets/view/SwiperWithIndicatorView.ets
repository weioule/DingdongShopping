import { MyApp } from 'module_base/src/main/ets/common/Application';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';

@Component
export struct SwiperWithIndicatorView {
  @State currentIndex: number = 0;
  @State banners: Commodity[] = [];

  build() {
    Column() {
      Swiper() {
        ForEach(this.banners, (banner: Commodity, index: number) => {
          Image(banner.commodityPic)
            .width('100%')
            .height(150)
            .borderRadius(10)
            .onClick(() => {
              //跳转到当前展示商品的详情页
              AppRouter.toCommodityDetailPage(banner.commodityId)
            })
        })
      }
      .loop(true)
      .autoPlay(true)
      .interval(3000)
      // 与商品卡一致的卡片样式：白底 + 10vp 圆角，图片白边融入卡片
      .backgroundColor(Color.White)
      .borderRadius(10)
      .width((MyApp.Size.screenWidth - 30) / 2)
      .indicator(new DotIndicator()
        .itemWidth(5)
        .itemHeight(5)
        .selectedItemWidth(5)
        .selectedItemHeight(5)
        .color(Color.White)
        .selectedColor($r('[module_base].color.green_color')))
      .onChange((index: number) => {
        this.currentIndex = index
      })
    }
  }
}