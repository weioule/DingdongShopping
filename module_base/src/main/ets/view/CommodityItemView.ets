import { PriceView } from './PriceView';
import { Commodity } from '../bean/ClassifyBean';
import { AddCartButtonView } from './AddCartButtonView';
import { AppRouter } from '../common/AppRouter';
import { MyApp } from '../common/Application';
import { RefreshState } from '../refresh/MyPullToRefresh';
import { App } from '@kit.ArkUI';

/**
 * @author weioule
 * @date 2025-02-23
 * 猜你喜欢列表item组件
 */
@Component
export struct CommodityItemView {
  @Prop commodity: Commodity;
  @Prop state: number = 0
  /** 标记本卡片在弹层内（凑单助手/优惠券 sheet）：弹层打开时 onAreaChange 忽略 cover_active 拦截，始终写抛物线起点 */
  @Prop flyToTab: boolean = false;
  /** 卡片点击回调：默认直接跳详情页；弹层内由父级接管（先隐藏弹层再跳详情，返回时恢复弹层） */
  onItemClick: (commodity: Commodity) => void = (c: Commodity) => {
    AppRouter.toCommodityDetailPage(c.commodityId);
  };
  /** 本卡片商品图的屏幕坐标（每个列表项独立缓存，避免同一商品在页面多处渲染时互相覆盖） */
  private srcX: number = 0;
  private srcY: number = 0;
  private srcW: number = 0;
  private srcH: number = 0;

  /** 手指按下时把本卡片的坐标写入全局缓存；卡片未布局时用触点兜底，保证动画一定从当前卡片飞出 */
  private cacheFlySource(event: TouchEvent): void {
    let x = this.srcX;
    let y = this.srcY;
    let w = this.srcW;
    let h = this.srcH;
    if (x <= 0 || y <= 0) {
      if (event.touches.length == 0) {
        return;
      }
      x = event.touches[0].windowX;
      y = event.touches[0].windowY;
      if (w <= 0) {
        w = 40;
      }
      if (h <= 0) {
        h = 40;
      }
    }
    const cid = this.commodity.commodityId;
    AppStorage.SetOrCreate('fly_src_x_' + cid, x);
    AppStorage.SetOrCreate('fly_src_y_' + cid, y);
    AppStorage.SetOrCreate('fly_src_w_' + cid, w);
    AppStorage.SetOrCreate('fly_src_h_' + cid, h);
  }

  aboutToAppear(): void {
    App.setImageRawDataCacheSize(1024 * 1024 * 1000); // 避免图片渲染闪缩使用缓存 解码前数据上限，单位为字节；约等于9.53M
    App.setImageCacheCount(1000); // 设置内存中缓存解码后图片的数量上限
  }

  build() {
    Column() {
      Image(this.commodity.commodityPic)
        .height('auto')
        .objectFit(ImageFit.Auto)
        .backgroundColor(Color.White)
        .border({ radius: { topLeft: 10, topRight: 10 } })
        .interpolation(ImageInterpolation.None) // 禁用插值
        .onAreaChange((_old: Area, nw: Area) => {
          // 缓存商品图屏幕中心与尺寸：同时写组件变量（TouchDown 兜底用）和 AppStorage（滑动时自动刷新抛物起点）
          const gx = Number(nw.globalPosition.x);
          const gy = Number(nw.globalPosition.y);
          const w = Number(nw.width);
          const h = Number(nw.height);
          const cx = gx + w / 2;
          const cy = gy + h / 2;
          this.srcX = cx;
          this.srcY = cy;
          this.srcW = w;
          this.srcH = h;
          // contentCover 弹层打开时，后台主页面的 CommodityItemView 必须停止写 fly_src_，
          // 否则会覆盖弹层内同 commodityId 的正确起点坐标。
          // 弹层内的 CommodityItemView 靠 TouchDown → cacheFlySource() 兜底写入；
          // 若明确标记为弹层内卡片（flyToTab），则不拦截，直接实时写坐标，保证加购动画起点准确。
          if ((AppStorage.Get<string>('cover_active') ?? '') !== '' && !this.flyToTab) {
            return;
          }
          const cid = this.commodity.commodityId;
          AppStorage.SetOrCreate('fly_src_x_' + cid, cx);
          AppStorage.SetOrCreate('fly_src_y_' + cid, cy);
          AppStorage.SetOrCreate('fly_src_w_' + cid, w);
          AppStorage.SetOrCreate('fly_src_h_' + cid, h);
        })

      Text(this.commodity.commodityName)
        .fontSize(15)
        .fontColor($r('app.color.txt_color'))
        .margin({ left: 10, right: 5, top: 5 })

      Text(this.commodity.commoditySubName)
        .fontSize(12)
        .fontColor($r('app.color.txt_color_666'))
        .margin({ left: 10, right: 5, top: 5 })

      if (this.commodity.discountTag.length > 0) {
        Row() {
          Text('折')
            .width(16)
            .height(16)
            .fontSize(11)
            .fontColor(Color.White)
            .textAlign(TextAlign.Center)
            .fontWeight(FontWeight.Medium)
            .borderRadius({ topLeft: 3, bottomLeft: 3 })
            .backgroundColor($r('app.color.red_color'))

          Text(this.commodity.discountTag)
            .height(16)
            .fontSize(10)
            .backgroundColor('#11ff0000')
            .padding({ left: 3, right: 3 })
            .fontColor($r('app.color.red_color'))
            .border({
              width: 0.5,
              color: $r('app.color.red_color'),
              radius: { topRight: 3, bottomRight: 3 }
            })
        }
        .margin({ left: 10, top: 5 })
      }

      Flex({ direction: FlexDirection.Row }) {
        PriceView({
          fontSizeBig: 18,
          price: this.commodity.price,
          oldPrice: this.commodity.oldPrice,
        })
        if (this.commodity.hasStock) {
          AddCartButtonView({ commodity: this.commodity }) //购物车按钮
        } else {
          Text('补货中')
            .fontSize(10)
            .fontColor($r('[module_base].color.txt_color_999'))
            .padding({ left: 6, right: 6, top: 3, bottom: 3 })
            .backgroundColor('#F5F5F5')
            .borderRadius(9)
        }
      }.padding({ left: 10, top: 10, right: 10 }).width((MyApp.Size.screenWidth - 30) / 2)
    }
    .width('auto')
    .border({ radius: 10 })
    .padding({ bottom: 10 })
    .backgroundColor(Color.White)
    .alignItems(HorizontalAlign.Start)
    .onClick(async () => {
      if (this.state == RefreshState.FREE) {
        //解决当内容不满一屏上拉、下拉抬手时偶现触发点击事件的问题
        this.onItemClick(this.commodity);
      }
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.cacheFlySource(event);
      }
    })
  }
}