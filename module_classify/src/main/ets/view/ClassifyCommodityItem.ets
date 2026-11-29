import { AddCartButtonView } from 'module_base/src/main/ets/view/AddCartButtonView';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { PriceView } from 'module_base/src/main/ets/view/PriceView';
import { RefreshState } from 'module_base/src/main/ets/refresh/MyPullToRefresh';

/**
 * @author weioule
 * @date 2025-02-01
 * 分类页商品条目
 */
@Component
export struct ClassifyCommodityItem {
  @ObjectLink commodity: Commodity;
  @Prop state: number = 0

  /**
   * 本卡片商品图的实时屏幕中心与尺寸（组件级缓存）。
   * 详情页（CommodityDetailPage.applyDetailFlyStart / 搭配购 onAreaChange）会按同一 commodityId
   * 回写全局 AppStorage 的 fly_src_<cid>，从详情页返回分类页后，列表 onAreaChange 未必能立刻
   * 重新刷新全局缓存，导致加购动画起点仍残留详情页坐标（表现为从页面中部/底部弹出）。
   * 因此加购按钮优先读取本组件实时缓存，避免被其他页面残留的全局坐标污染。
   *
   * 2026-11-29 修复：必须是 @State，不能是普通成员变量。
   * 普通成员变量变化不会触发父组件重新渲染，@Prop 单向同步只会在父组件 build 时取一次值，
   * 导致滚动列表后 onAreaChange 更新了 srcX/srcY，但 AddCartButtonView 的 @Prop 仍是旧值，
   * 加购动画从错误位置起飞（表现为"动画错乱"）。改成 @State 后，setter 触发 build，@Prop 同步。
   */
  @State private srcX: number = 0;
  @State private srcY: number = 0;
  @State private srcW: number = 0;
  @State private srcH: number = 0;

  /** 向 AppStorage 写入本卡片商品图起点（尺寸无效的回调直接忽略，避免写 0 坐标污染缓存）。
   *  加去重：坐标/尺寸变化 < 1vp 时跳过 @State 写入，避免滚动时高频触发 build。 */
  private cacheFlySource(nw: Area): void {
    const w = Number(nw.width);
    const h = Number(nw.height);
    if (w <= 0 || h <= 0) {
      return;
    }
    const gx = Number(nw.globalPosition.x);
    const gy = Number(nw.globalPosition.y);
    const newX = gx + w / 2;
    const newY = gy + h / 2;
    // 去重：值没变化就不写，避免 @State setter 无意义触发 build
    if (Math.abs(newX - this.srcX) < 1 && Math.abs(newY - this.srcY) < 1 &&
        Math.abs(w - this.srcW) < 1 && Math.abs(h - this.srcH) < 1) {
      return;
    }
    this.srcX = newX;
    this.srcY = newY;
    this.srcW = w;
    this.srcH = h;
    const cid = this.commodity.commodityId;
    AppStorage.SetOrCreate('fly_src_x_' + cid, this.srcX);
    AppStorage.SetOrCreate('fly_src_y_' + cid, this.srcY);
    AppStorage.SetOrCreate('fly_src_w_' + cid, this.srcW);
    AppStorage.SetOrCreate('fly_src_h_' + cid, this.srcH);
  }

  aboutToAppear(): void {
  }

  build() {
    Column() {
      Row() {
        Row() {
          Image(this.commodity.commodityPic)
            .height('auto')
            .objectFit(ImageFit.Contain)
            .alignRules({
              top: { anchor: '__container__', align: VerticalAlign.Top },
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
              right: { anchor: '__container__', align: HorizontalAlign.End }
            })
            .onAreaChange((_old: Area, nw: Area) => {
              this.cacheFlySource(nw);
            })
        }
        .width(80)

        Column() {
          Column() {
            Text(this.commodity.commodityName)
              .fontSize(15)
              .fontWeight(4)
              .width('100%')
              .margin({ bottom: 5 })
              .fontColor($r('[module_base].color.txt_color'))

            Text(this.commodity.commoditySubName)
              .width('100%')
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))
          }
          .width('100%')

          Row() {
            PriceView({
              //价格显示
              oldPrice: this.commodity.oldPrice,
              price: this.commodity.price,
              oldPriceLeftMargin: 10,
              fontSizeBig: 17
            }).layoutWeight(1)

            AddCartButtonView({
              commodity: this.commodity,
              srcX: this.srcX,
              srcY: this.srcY,
              srcW: this.srcW,
              srcH: this.srcH
            })
              .visibility(this.commodity.hasStock ? Visibility.Visible : Visibility.Hidden) //购物车按钮
          }.margin({ top: 5 })
        }.layoutWeight(1)
        .margin({ left: 5 })
      }
      .onClick(() => {
        if (this.state == RefreshState.FREE) {
          //解决当内容不满一屏在子条目区域内上拉、下拉抬手时触发点击事件的问题
          AppRouter.toCommodityDetailPage(this.commodity.commodityId);
        }
      })
      .padding(1)
      .width('100%')
      .alignItems(VerticalAlign.Top)

    }
    .width('100%')
    .backgroundColor(Color.White)
    .padding({ top: 10, right: 5, bottom: 5 })
  }
}
