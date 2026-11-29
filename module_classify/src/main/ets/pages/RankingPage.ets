import { emitter } from '@kit.BasicServicesKit';
import { promptAction, router } from '@kit.ArkUI';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CartInfo } from 'module_base/src/main/ets/bean/CartBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { AddCartButtonView } from 'module_base/src/main/ets/view/AddCartButtonView';
import { CartTargetManager } from 'module_base/src/main/ets/common/CartTargetManager';
import { FlyToCartOverlay } from 'module_base/src/main/ets/view/FlyToCartOverlay';
import { LiveFreshSheetOverlay } from 'module_base/src/main/ets/view/LiveFreshSheetOverlay';
import { SkuSelectOverlay } from 'module_base/src/main/ets/view/SkuSelectOverlay';
import { getCategoryCommodityIds, getFirstCategorySeeds, getSubCategorySeeds } from 'module_base/src/main/ets/common/CategorySeed';
import { CommodityDetailModel } from '../model/CommodityDetailModel';

/**
 * @author weioule
 * @date 2026-11-14
 * 精选榜单页（黑金主题）：榜单头图 + 一级/二级分类 + 排名卡 + 规则说明
 * 入口：商品详情页榜单行（带 commodityId）、搜索页「全部榜单」（带 rankingName/categoryId）
 */

interface RankingPageParams {
  commodityId?: string;
  rankingName?: string;
  categoryId?: string;
}

class RankingCategory {
  id: string;
  name: string;
  /** 该 Tab 聚合的一级分类 ID（如「蔬菜豆制品」= vegetable + soy） */
  ids: string[];

  constructor(id: string, name: string, ids: string[]) {
    this.id = id;
    this.name = name;
    this.ids = ids;
  }
}

const PRIMARY_TABS: RankingCategory[] = [
  new RankingCategory('fruit', '水果鲜花', ['fruit']),
  new RankingCategory('vegetable', '蔬菜豆制品', ['vegetable', 'soy']),
  new RankingCategory('meat', '肉禽蛋', ['meat']),
  new RankingCategory('seafood', '水产海鲜', ['seafood']),
  new RankingCategory('dairy', '乳品烘焙', ['dairy']),
  new RankingCategory('staple', '米面主食', ['staple']),
  new RankingCategory('seasoning', '调味干货', ['seasoning'])
];

const PREVIEW_COMMODITY_ID: string = 'banana';

@Entry
@Component
export struct RankingPage {
  @State commodity: Commodity = new Commodity();
  @State items: Commodity[] = [];
  @State primaryIndex: number = 0;
  @State secondaryIndex: number = 0;
  @State rankingName: string = '';
  @State secondaryNames: string[] = ['全部'];
  @State isPopular: boolean = false;
  @StorageProp('cartInfo') cartInfo: CartInfo = new CartInfo();
  private sourceCommodityId: string = '';
  @State bounceScale: number = 1;
  /** 页面是否可见：不可见时卸载全局弹层，避免后台页面同时响应 emitter 出现重复弹框 */
  @State overlayActive: boolean = true;

  private static readonly EVENT_BOUNCE: string = 'cartBounce';

  private onBounce = (_data: emitter.EventData): void => {
    animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
      this.bounceScale = 1.3;
    });
    setTimeout(() => {
      animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
        this.bounceScale = 0.9;
      });
    }, 120);
    setTimeout(() => {
      animateTo({ duration: 150, curve: Curve.EaseOut }, () => {
        this.bounceScale = 1.05;
      });
    }, 300);
    setTimeout(() => {
      animateTo({ duration: 100 }, () => {
        this.bounceScale = 1;
      });
    }, 450);
  };

  aboutToAppear(): void {
    const params = router.getParams() as RankingPageParams;
    const paramId = params?.commodityId ?? '';
    const paramName = params?.rankingName ?? '';
    const paramCategory = params?.categoryId ?? '';
    let foundEntity = CommodityRepository.getById(paramId.length > 0 ? paramId : PREVIEW_COMMODITY_ID);
    let found: Commodity = foundEntity == null ? new Commodity() : foundEntity;
    this.commodity = found;
    this.sourceCommodityId = paramId.length > 0 ? paramId : '';
    this.isPopular = paramName.indexOf('人气') >= 0 || paramName.indexOf('附近') >= 0;

    if (paramCategory.length > 0) {
      this.primaryIndex = this.indexOfCategory(paramCategory);
    } else if (paramId.length > 0) {
      this.primaryIndex = this.indexOfCategory(this.categoryOfCommodity(paramId));
    }
    if (paramName.length > 0) {
      this.rankingName = paramName;
    } else if (paramId.length > 0) {
      this.rankingName = CommodityDetailModel.getRankingTitle(found).replace('入选', '');
    } else {
      this.rankingName = PRIMARY_TABS[this.primaryIndex].name + (this.isPopular ? '人气榜' : '实时榜');
    }
    this.refreshSecondary();
    this.loadItems();
    StatusBarUtils.setActivePage('ranking');
    StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.WHITE,
      '#00000000', 'ranking');
    emitter.on(RankingPage.EVENT_BOUNCE, this.onBounce);
  }

  aboutToDisappear(): void {
    emitter.off(RankingPage.EVENT_BOUNCE, this.onBounce);
  }

  onPageShow(): void {
    this.overlayActive = true;
  }

  /** 离开本页时卸载全局弹层，防止后台页面与目标页同时响应 emitter 出现重复弹框 */
  onPageHide(): void {
    this.overlayActive = false;
  }

  private indexOfCategory(categoryId: string): number {
    for (let i = 0; i < PRIMARY_TABS.length; i++) {
      if (PRIMARY_TABS[i].ids.indexOf(categoryId) >= 0) {
        return i;
      }
    }
    return 0;
  }

  private categoryOfCommodity(commodityId: string): string {
    let firsts = getFirstCategorySeeds();
    for (let i = 0; i < firsts.length; i++) {
      if (getCategoryCommodityIds(firsts[i].id).indexOf(commodityId) >= 0) {
        return firsts[i].id;
      }
    }
    return '';
  }

  private refreshSecondary(): void {
    let names: string[] = ['全部'];
    let ids = PRIMARY_TABS[this.primaryIndex].ids;
    for (let i = 0; i < ids.length; i++) {
      let subs = getSubCategorySeeds(ids[i]);
      for (let j = 0; j < subs.length; j++) {
        names.push(subs[j].name);
      }
    }
    this.secondaryNames = names;
    this.secondaryIndex = 0;
  }

  private loadItems(): void {
    let tab = PRIMARY_TABS[this.primaryIndex];
    let list: Commodity[] = [];
    if (this.secondaryIndex > 0) {
      let subId = this.subSeedId(this.secondaryIndex - 1);
      if (subId.length > 0) {
        list = CommodityRepository.getBySeedIds([subId]);
      }
    } else {
      for (let i = 0; i < tab.ids.length; i++) {
        let part = CommodityRepository.getByCategoryId(tab.ids[i]);
        for (let j = 0; j < part.length; j++) {
          list.push(part[j]);
        }
      }
    }
    if (this.isPopular) {
      list.sort((a: Commodity, b: Commodity) => b.salesVolume - a.salesVolume);
    } else {
      list.sort((a: Commodity, b: Commodity) => b.heat - a.heat);
    }
    // 从详情页进入时，把当前商品排到第一位（对应截图「刚刚看过」）
    if (this.sourceCommodityId.length > 0) {
      for (let i = 0; i < list.length; i++) {
        if (list[i].commodityId == this.sourceCommodityId) {
          let current = list[i];
          list.splice(i, 1);
          list.unshift(current);
          break;
        }
      }
    }
    this.items = list;
  }

  private subSeedId(flatIndex: number): string {
    let ids = PRIMARY_TABS[this.primaryIndex].ids;
    let count = 0;
    for (let i = 0; i < ids.length; i++) {
      let subs = getSubCategorySeeds(ids[i]);
      for (let j = 0; j < subs.length; j++) {
        if (count == flatIndex) {
          return subs[j].id;
        }
        count++;
      }
    }
    return '';
  }

  private rankColor(index: number): string {
    if (index == 0) {
      return '#D9B25A';
    }
    if (index == 1) {
      return '#A8A8A8';
    }
    if (index == 2) {
      return '#B07B4F';
    }
    return '#8A7E6E';
  }

  private rankQuote(item: Commodity): string {
    let reviews = CommodityDetailModel.getReviews(item);
    if (reviews.length > 0) {
      let content = reviews[0].content;
      return content.length > 26 ? content.substring(0, 26) + '…' : content;
    }
    return '很多用户回购后都给出了好评';
  }

  @Builder
  navBar() {
    Stack() {
      Text('精选榜单')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#F3E7C8')

      Row() {
        Image($r('app.media.ic_back_white'))
          .width(22)
          .height(22)
          .onClick(() => {
            router.back();
          })
        Blank()
        Image($r('app.media.ic_share_white'))
          .width(20)
          .height(20)
          .margin({ right: 16 })
          .onClick(() => {
            promptAction.showToast({ message: '榜单分享为演示功能' });
          })
        Stack({ alignContent: Alignment.TopEnd }) {
          Image($r('app.media.ic_cart_white'))
            .width(22)
            .height(22)
            .margin({ top: 2, right: 5 })
            .scale({ x: this.bounceScale, y: this.bounceScale })
          if (this.cartInfo.totalCount > 0) {
            Text(this.cartInfo.totalCount > 99 ? '99+' : `${this.cartInfo.totalCount}`)
              .fontSize(9)
              .fontColor('#2A2118')
              .padding({ left: 4, right: 4 })
              .height(14)
              .borderRadius(7)
              .backgroundColor('#E7C87A')
          }
        }
        .onAreaChange((_old: Area, nw: Area) => {
          const gx = Number(nw.globalPosition.x);
          const gy = Number(nw.globalPosition.y);
          const w = Number(nw.width);
          const h = Number(nw.height);
          CartTargetManager.setPageTarget('ranking', gx + w / 2, gy + h / 2);
        })
        .onClick(() => {
          AppRouter.toCartPage();
        })
      }
      .width('100%')
    }
    .width('100%')
    .height(MyApp.Size.naviBar)
  }

  @Builder
  headerBuilder() {
    Stack({ alignContent: Alignment.Center }) {
      // 金色光晕
      Column()
        .width(260)
        .height(260)
        .borderRadius(130)
        .backgroundColor('#14E7C87A')
      Column()
        .width(170)
        .height(170)
        .borderRadius(85)
        .backgroundColor('#1FE7C87A')
      Column()
        .width(100)
        .height(100)
        .borderRadius(50)
        .backgroundColor('#26E7C87A')

      Column({ space: 8 }) {
        Text('🏆')
          .fontSize(26)
        Text(this.rankingName)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#F3E7C8')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row({ space: 10 }) {
          Text(this.isPopular ? '基于真实购买数据与口碑' : '基于千万用户的真实数据和口碑')
            .fontSize(11)
            .fontColor('#B4A384')
          Text('规则')
            .fontSize(11)
            .fontColor('#C9B48A')
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(10)
            .border({ width: 1, color: '#6B5B3E' })
            .onClick(() => {
              promptAction.showToast({
                message: this.isPopular ? '按销量与回购人数综合排序，每日更新' : '按近 30 天销量、口碑与回购综合排序，每小时更新'
              });
            })
        }
      }
      .padding({ left: 16, right: 16, top: 10, bottom: 22 })
    }
    .width('100%')
    .height(190)
    .clip(true)
  }

  @Builder
  primaryTabs() {
    List({ space: 10 }) {
      ForEach(PRIMARY_TABS, (item: RankingCategory, index: number) => {
        ListItem() {
          Text(item.name)
            .fontSize(13)
            .fontWeight(this.primaryIndex == index ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.primaryIndex == index ? '#2A2118' : '#C9B48A')
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .borderRadius(16)
            .backgroundColor(this.primaryIndex == index ? '#E7C87A' : Color.Transparent)
            .onClick(() => {
              if (this.primaryIndex == index) {
                return;
              }
              this.primaryIndex = index;
              this.rankingName = item.name + (this.isPopular ? '人气榜' : '实时榜');
              this.refreshSecondary();
              this.loadItems();
            })
        }
      }, (item: RankingCategory) => `rank_primary_${item.id}`)
    }
    .listDirection(Axis.Horizontal)
    .scrollBar(BarState.Off)
    .height(44)
    .padding({ left: 16, right: 16 })
  }

  @Builder
  secondaryTabs() {
    List({ space: 20 }) {
      ForEach(this.secondaryNames, (name: string, index: number) => {
        ListItem() {
          Column({ space: 4 }) {
            Text(name)
              .fontSize(12)
              .fontWeight(this.secondaryIndex == index ? FontWeight.Bold : FontWeight.Normal)
              .fontColor(this.secondaryIndex == index ? '#F3E7C8' : '#9C8C70')
            Column()
              .width(16)
              .height(3)
              .borderRadius(2)
              .backgroundColor(this.secondaryIndex == index ? '#E7C87A' : Color.Transparent)
          }
          .onClick(() => {
            if (this.secondaryIndex == index) {
              return;
            }
            this.secondaryIndex = index;
            this.rankingName = name == '全部' ?
              PRIMARY_TABS[this.primaryIndex].name + (this.isPopular ? '人气榜' : '实时榜') :
            name + (this.isPopular ? '人气榜' : '实时榜');
            this.loadItems();
          })
        }
      }, (name: string) => `rank_secondary_${name}`)
    }
    .listDirection(Axis.Horizontal)
    .scrollBar(BarState.Off)
    .height(34)
    .padding({ left: 16, right: 16, top: 2, bottom: 6 })
  }

  @Builder
  rankCard(item: Commodity, index: number) {
    Row({ space: 8 }) {
      Column({ space: 2 }) {
        if (index < 3) {
          Text('TOP')
            .fontSize(8)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .padding({ left: 4, right: 4, top: 1, bottom: 1 })
            .borderRadius(3)
            .backgroundColor(this.rankColor(index))
        }
        Text(`${index + 1}`)
          .fontSize(21)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.rankColor(index))
          .fontStyle(FontStyle.Italic)
      }
      .width(26)
      .alignItems(HorizontalAlign.Center)

      Stack({ alignContent: Alignment.TopEnd }) {
        Image(item.commodityPic)
          .width(92)
          .height(92)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)
          .backgroundColor('#F7F8F7')
          .onAreaChange((_old: Area, nw: Area) => {
            const gx = Number(nw.globalPosition.x);
            const gy = Number(nw.globalPosition.y);
            const w = Number(nw.width);
            const h = Number(nw.height);
            AppStorage.SetOrCreate('fly_src_x_' + item.commodityId, gx + w / 2);
            AppStorage.SetOrCreate('fly_src_y_' + item.commodityId, gy + h / 2);
            AppStorage.SetOrCreate('fly_src_w_' + item.commodityId, w);
            AppStorage.SetOrCreate('fly_src_h_' + item.commodityId, h);
          })
        if (index == 0 && this.sourceCommodityId.length > 0) {
          Text('刚刚看过')
            .fontSize(8)
            .fontColor('#FFFFFF')
            .padding({ left: 5, right: 5, top: 2, bottom: 2 })
            .borderRadius(3)
            .backgroundColor('#996B5B3E')
        }
      }
      .height(92)

      Column({ space: 5 }) {
        Row({ space: 5 }) {
          Text(item.commodityName)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2A2118')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)

        Text(`“${this.rankQuote(item)}”`)
          .fontSize(11)
          .fontColor('#8A7E6E')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Row({ space: 5 }) {
          if (item.oldPrice > item.price) {
            Text('近30天低价')
              .fontSize(9)
              .fontColor('#D4382C')
              .padding({ left: 4, right: 4, top: 1, bottom: 1 })
              .borderRadius(4)
              .backgroundColor('#FCE9E6')
          }
          Text(this.isPopular ? `超过${(item.salesVolume / 100).toFixed(1)}万人已购买` :
            (index == 0 ? '连续入榜 8 周' : `新品热度 ${98 - index * 2}%`))
            .fontSize(9)
            .fontColor('#9C7C3C')
            .padding({ left: 4, right: 4, top: 1, bottom: 1 })
            .borderRadius(4)
            .backgroundColor('#F7EFDD')
        }
        .width('100%')

        Row() {
          Text(`¥${MoneyUtils.formattedAmount(item.price)}`)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#D4382C')
          Text(`/${item.commodityUnit.length > 0 ? item.commodityUnit : '份'}`)
            .fontSize(10)
            .fontColor('#B4A384')
          if (item.oldPrice > item.price) {
            Text(`¥${MoneyUtils.formattedAmount(item.oldPrice)}`)
              .fontSize(10)
              .fontColor('#B4A384')
              .decoration({ type: TextDecorationType.LineThrough, color: '#B4A384' })
              .margin({ left: 4 })
          }
          Blank()
          AddCartButtonView({ commodity: item })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFCF5')
    .borderRadius(12)
    .margin({ bottom: 10 })
    .onClick(() => {
      AppRouter.toCommodityDetailPage(item.commodityId);
    })
  }

  build() {
    Stack() {
      Column() {
        this.navBar()
        Scroll() {
          Column() {
            this.headerBuilder()
            this.primaryTabs()
            this.secondaryTabs()
            Column() {
              if (this.items.length == 0) {
                Text('暂无上榜商品')
                  .fontSize(13)
                  .fontColor('#9C8C70')
                  .margin({ top: 40, bottom: 40 })
              } else {
                ForEach(this.items, (item: Commodity, index: number) => {
                  this.rankCard(item, index)
                }, (item: Commodity, index: number) => `rank_item_${index}_${item.commodityId}`)
              }
            }
            .width('100%')
            .padding({ left: 12, right: 12 })

            Text('榜单规则：根据商品销量、评价、回购等综合计算\n排名每日更新，仅作选购参考')
              .fontSize(11)
              .fontColor('#8A7E6E')
              .textAlign(TextAlign.Center)
              .lineHeight(18)
              .margin({ top: 6, bottom: 24 })
          }
          .width('100%')
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .padding({ top: MyApp.Size.statusBar })
      .linearGradient({
        angle: 180,
        colors: [['#2A2014', 0.0], ['#17120C', 1.0]]
      })

      if (this.overlayActive) {
        FlyToCartOverlay({ pageKey: 'ranking' })
        LiveFreshSheetOverlay()
        SkuSelectOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }
}
