import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { AddCartButtonView } from 'module_base/src/main/ets/view/AddCartButtonView';
import { CommodityWaterfallView } from 'module_base/src/main/ets/view/CommodityWaterfallView';
import { HeaderAndFooter } from 'module_base/src/main/ets/view/HeaderAndFooter';
import { getDetailSeed } from 'module_base/src/main/ets/common/CommodityDetailSeedRegistry';
import {
  CommodityDetailModel,
  DetailAttr,
  NutritionRow,
  ReasonItem,
  RecipeItem,
  ReviewItem,
  ReviewTag
} from '../model/CommodityDetailModel';

/**
 * @author weioule
 * @date 2026-11-14
 * 商品详情页各内容区块组件
 * 严格按设计稿还原：营养成分卡、评价区、相似商品/经常一起买横滑、菜谱卡、详情参数与长图区、猜你喜欢双列
 */

/** 五星评分 */
@Component
export struct DetailStarsView {
  @Prop stars: number = 5;
  @Prop starSize: number = 11;

  build() {
    Row({ space: 1 }) {
      ForEach([1, 2, 3, 4, 5], (item: number) => {
        Image(item <= this.stars ? $r('app.media.ic_star_orange') : $r('app.media.ic_star_gray'))
          .width(this.starSize)
          .height(this.starSize)
      }, (item: number) => `${item}_${this.stars}`)
    }
  }
}

/** 绿卡价标签（浅绿胶囊 + 绿字价格 + 绿卡小标） */
@Component
export struct GreenCardPriceTag {
  @Prop price: number = 0;
  @Prop tagFontSize: number = 11;

  build() {
    Row() {
      Text('绿卡')
        .fontSize(this.tagFontSize - 3)
        .fontColor(Color.White)
        .padding({
          left: 3,
          right: 3,
          top: 1,
          bottom: 1
        })
        .borderRadius({ topLeft: 4, bottomLeft: 4 })
        .backgroundColor('#2BB856')
      Text('¥' + MoneyUtils.formattedAmount(this.price))
        .fontSize(this.tagFontSize)
        .fontColor('#019C2A')
        .fontWeight(FontWeight.Medium)
        .padding({
          left: 3,
          right: 4,
          top: 1,
          bottom: 1
        })
        .backgroundColor('#E4F7E9')
        .borderRadius({ topRight: 4, bottomRight: 4 })
    }
    .borderRadius(4)
    .clip(true)
  }
}

/** 详情页价格行：红色主价 + /份 + 绿卡价 */
@Component
export struct DetailPriceRow {
  @Prop commodity: Commodity = new Commodity();
  @Prop bigSize: number = 24;

  build() {
    Row() {
      Row() {
        Text('¥')
          .fontSize(this.bigSize * 0.55)
          .fontColor($r('[module_base].color.red_color'))
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 2 })
        Text(MoneyUtils.formattedAmount(this.commodity.price).split('.')[0])
          .fontSize(this.bigSize)
          .fontColor($r('[module_base].color.red_color'))
          .fontWeight(FontWeight.Bold)
        Text('.' + MoneyUtils.formattedAmount(this.commodity.price).split('.')[1])
          .fontSize(this.bigSize * 0.55)
          .fontColor($r('[module_base].color.red_color'))
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 2 })
        if (this.commodity.commodityUnit.length > 0) {
          Text('/' + this.commodity.commodityUnit)
            .fontSize(MyApp_Font_Desc())
            .fontColor($r('[module_base].color.txt_color_999'))
            .margin({ bottom: 2, left: 1 })
        }
      }
      .alignItems(VerticalAlign.Bottom)

      if (this.commodity.price > 0) {
        // 截图样式：划线绿卡价 +「绿卡价」小标
        Text('¥' + MoneyUtils.formattedAmount(CommodityDetailModel.getGreenCardPrice(this.commodity.price)))
          .fontSize(this.bigSize * 0.42)
          .fontColor($r('[module_base].color.txt_color_999'))
          .decoration({ type: TextDecorationType.LineThrough, color: '#999999' })
          .margin({ left: 6, bottom: 3 })
        Text('绿卡价')
          .fontSize(this.bigSize * 0.36)
          .fontColor('#019C2A')
          .padding({
            left: 3,
            right: 3,
            top: 1,
            bottom: 1
          })
          .border({ width: 0.5, color: '#2BB856', radius: 3 })
          .margin({ left: 3, bottom: 3 })
      }
    }
    .alignItems(VerticalAlign.Bottom)
  }
}

/** 描述文字统一字号（避免在 struct 内引用命名空间常量的写法歧义） */
function MyApp_Font_Desc(): number {
  return 12;
}

/** 推荐理由 4 等分列（截图样式：主文案 + 小字说明 + 末尾箭头） */
@Component
export struct DetailReasonScroll {
  reasons: ReasonItem[] = [];
  onReasonClick: () => void = () => {
  };

  build() {
    Row() {
      ForEach(this.reasons.slice(0, 4), (item: ReasonItem, index: number) => {
        Row() {
          Column({ space: 3 }) {
            Text(item.title)
              .fontSize(13)
              .fontColor($r('[module_base].color.txt_color'))
              .fontWeight(FontWeight.Bold)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(item.sub)
              .fontSize(10)
              .fontColor($r('[module_base].color.txt_color_999'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          if (index == Math.min(this.reasons.length, 4) - 1) {
            Image($r('app.media.ic_arrow_right_gray'))
              .width(13)
              .height(13)
          }
        }
        .layoutWeight(1)
        .padding({ left: index == 0 ? 0 : 10, right: 8 })
        .border({
          width: { left: index == 0 ? 0 : 0.5 },
          color: $r('[module_base].color.line_gray')
        })
      }, (item: ReasonItem, index: number) => `reason_${index}_${item.title}`)
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .onClick(() => {
      this.onReasonClick();
    })
  }
}

/** 产地 / 推荐理由横滑卡（粗体黑字 + 下方灰字小标，整体可横滑，右侧箭头常驻，点击弹基本信息） */
@Component
export struct DetailOriginReasonCard {
  origin: string = '';
  reasons: ReasonItem[] = [];
  onCardClick: () => void = () => {
  };

  @Builder
  attrColumn(title: string, sub: string) {
    Column({ space: 4 }) {
      Text(title)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('[module_base].color.txt_color'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(sub)
        .fontSize(11)
        .fontColor($r('[module_base].color.txt_color_999'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .alignItems(HorizontalAlign.Start)
    .constraintSize({ maxWidth: 140 })
    .margin({ right: 18 })
  }

  build() {
    Row() {
      Scroll() {
        Row() {
          this.attrColumn(this.origin, '产地')

          ForEach(this.reasons, (item: ReasonItem, index: number) => {
            this.attrColumn(item.title, item.sub)
          }, (item: ReasonItem, index: number) => `origin_reason_${index}_${item.title}`)
        }
        .alignItems(VerticalAlign.Center)
        .padding({
          left: 12,
          right: 4,
          top: 10,
          bottom: 10
        })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .layoutWeight(1)

      // 箭头常驻右侧，不随内容横滑
      Image($r('app.media.ic_arrow_right_gray'))
        .width(14)
        .height(14)
        .margin({ left: 6, right: 12 })
    }
    .alignItems(VerticalAlign.Center)
    .width('100%')
    .backgroundColor($r('[module_base].color.white_f6'))
    .borderRadius(10)
    .clip(true)
    .margin({ top: 8 })
    .onClick(() => {
      this.onCardClick();
    })
  }
}

/** 生产日期 / 保质期行（生产日期可点击查看日期说明；保质期仅展示，不可点击） */
@Component
export struct DetailDateRow {
  produceDate: string = '';
  shelfLife: string = '';
  onProduceClick: () => void = () => {
  };

  build() {
    Row({ space: 8 }) {
      if (this.produceDate.length > 0) {
        Row({ space: 3 }) {
          Image($r('app.media.ic_clock_gray'))
            .width(12)
            .height(12)
          Text(this.produceDate == '昨日' ? '昨日生产' : `生产：${this.produceDate}`)
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_666'))
          Image($r('app.media.ic_arrow_right_gray'))
            .width(11)
            .height(11)
        }
        .alignItems(VerticalAlign.Center)
        .padding({
          left: 6,
          right: 6,
          top: 3,
          bottom: 3
        })
        .border({ width: 0.5, color: $r('[module_base].color.gray_color'), radius: 6 })
        .onClick(() => {
          this.onProduceClick();
        })
      }

      if (this.shelfLife.length > 0) {
        Row({ space: 3 }) {
          Image($r('app.media.ic_clock_gray'))
            .width(12)
            .height(12)
          Text(this.shelfLife)
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_666'))
        }
        .alignItems(VerticalAlign.Center)
        .padding({
          left: 8,
          right: 8,
          top: 4,
          bottom: 4
        })
        .border({ width: 0.5, color: $r('[module_base].color.line_gray'), radius: 6 })
      }
    }
    .width('100%')
    .justifyContent(FlexAlign.Start)
    .alignItems(VerticalAlign.Center)
    .margin({ top: 8 })
  }
}

/** 真诚卡（浅绿底，左侧竖排绿字 + 右侧说明文案） */
@Component
export struct DetailSincerityCard {
  @Prop commodityName: string = '';

  private pureName(): string {
    let idx = this.commodityName.indexOf(' ');
    return idx > 0 ? this.commodityName.substring(0, idx) : this.commodityName;
  }

  build() {
    Row({ space: 10 }) {
      Text('真诚\n卡')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2BAE67')
        .textAlign(TextAlign.Center)
        .lineHeight(20)
      Text(`${this.pureName()}的叶脉口感清脆爽口，并非食材偏老，这是食材本身独特的脆嫩口感，请放心品尝～`)
        .fontSize(11)
        .fontColor('#666666')
        .lineHeight(17)
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .layoutWeight(1)
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding(12)
    // .backgroundColor('#EFF6EC')
    .backgroundColor($r('[module_base].color.ai_light_green'))
    .borderRadius(10)
    .margin({ top: 8 })
  }
}

/** 分类行卡（商品小图 + 分类名 + 逛逛同类商品描边胶囊） */
@Component
export struct DetailCategoryRowCard {
  @Prop commodity: Commodity = new Commodity();
  categoryName: string = '青菜/叶菜';

  build() {
    Row() {
      Image(this.commodity.commodityPic)
        .width(40)
        .height(40)
        .borderRadius(6)
        .objectFit(ImageFit.Cover)
        .backgroundColor('#F7F8F7')
      Column({ space: 3 }) {
        Text(this.categoryName)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.txt_color'))
        Text('新鲜十足 · 营养健康')
          .fontSize(10)
          .fontColor($r('[module_base].color.txt_color_999'))
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 10 })
      .layoutWeight(1)

      Text('逛逛同类商品')
        .fontSize(11)
        .fontColor('#019C2A')
        .padding({
          left: 10,
          right: 10,
          top: 4,
          bottom: 4
        })
        .border({ width: 0.5, color: '#2BB856', radius: 12 })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(10)
    .margin({ top: 8 })
  }
}

/** 榜单行 / 服务行 通用行 */
@Component
export struct DetailInfoRow {
  label: string = '';
  labelBg: string = '#FFF6E5';
  labelColor: string = '#B8860B';
  items: string[] = [];
  showInfoIcon: boolean = false;
  goldTag: string = '';
  onRowClick: () => void = () => {
  };

  build() {
    Row() {
      Text(this.label)
        .fontSize(11)
        .fontColor(this.labelColor)
        .padding({
          left: 5,
          right: 5,
          top: 2,
          bottom: 2
        })
        .backgroundColor(this.labelBg)
        .borderRadius(4)

      if (this.goldTag.length > 0) {
        Text(this.goldTag)
          .fontSize(10)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
          .padding({
            left: 5,
            right: 5,
            top: 2,
            bottom: 2
          })
          .margin({ left: 6 })
          .borderRadius(4)
          .linearGradient({
            angle: 90,
            colors: [['#E7C87A', 0.0], ['#C9A24B', 1.0]]
          })
      }

      Row({ space: 4 }) {
        ForEach(this.items, (item: string, index: number) => {
          Text(item)
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_666'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          if (index < this.items.length - 1) {
            Text('|')
              .fontSize(11)
              .fontColor($r('[module_base].color.line_gray'))
          }
        }, (item: string, index: number) => `${this.label}_${index}`)
      }
      .layoutWeight(1)
      .margin({ left: 8 })
      .justifyContent(FlexAlign.Start)

      if (this.showInfoIcon) {
        Image($r('app.media.ic_info_gray'))
          .width(13)
          .height(13)
          .margin({ right: 2 })
      }

      Image($r('app.media.ic_arrow_right_gray'))
        .width(14)
        .height(14)
    }
    .width('100%')
    .padding({ top: 11, bottom: 11 })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.onRowClick();
    })
  }
}

/** 配料框（浅灰底圆角，banner 营养页与详情营养模块共用） */
@Component
export struct IngredientBoxView {
  text: string = '';
  compact: boolean = false;

  build() {
    Column() {
      Text(this.text)
        .fontSize(this.compact ? 12 : 13)
        .lineHeight(this.compact ? 18 : 20)
        .fontColor($r('[module_base].color.txt_color'))
        .width('100%')
    }
    .width('100%')
    .padding(this.compact ? 10 : 12)
    .backgroundColor('#F5F6F5')
    .borderRadius(this.compact ? 10 : 8)
    .alignItems(HorizontalAlign.Start)
  }
}

/** 营养成分表（banner 用浅绿灰底，详情用白底 + 灰表头；三列：项目 / 每100g / NRV%） */
@Component
export struct NutritionTableView {
  rows: NutritionRow[] = [];
  headLabel: string = '项目';
  compact: boolean = false;
  boxBg: string | ResourceColor = '#FFFFFF';
  headerBg: string | ResourceColor = '#F5F6F5';

  @Builder
  tableRow(name: string, amount: string, nrv: string, isHeader: boolean) {
    Row() {
      Text(name)
        .fontSize(isHeader ? (this.compact ? 11 : 12) : (this.compact ? 12 : 13))
        .fontColor(isHeader ? $r('[module_base].color.txt_color_666') : $r('[module_base].color.txt_color'))
        .layoutWeight(1)
      Text(amount)
        .fontSize(isHeader ? (this.compact ? 11 : 12) : (this.compact ? 12 : 13))
        .fontColor(isHeader ? $r('[module_base].color.txt_color_666') : $r('[module_base].color.txt_color'))
        .width(72)
        .textAlign(TextAlign.Center)
      Text(nrv)
        .fontSize(isHeader ? (this.compact ? 11 : 12) : (this.compact ? 12 : 13))
        .fontColor(isHeader ? $r('[module_base].color.txt_color_666') : $r('[module_base].color.txt_color'))
        .width(56)
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .height(this.compact ? 28 : 34)
    .padding({
      left: this.compact ? 10 : 12,
      right: this.compact ? 10 : 12
    })
    .backgroundColor(isHeader ? this.headerBg : this.boxBg)
  }

  build() {
    Column() {
      this.tableRow(this.headLabel, '每100g', 'NRV%', true)

      ForEach(this.rows, (row: NutritionRow) => {
        this.tableRow(row.name, row.amount, row.nrv, false)
      }, (row: NutritionRow) => `nutrition_row_${row.name}`)
    }
    .width('100%')
    .backgroundColor(this.boxBg)
    .borderRadius(this.compact ? 10 : 8)
    .clip(true)
  }
}

/** 营养成分卡（详情页：配料表 + 营养成分表 + 免责说明） */
@Component
export struct DetailNutritionView {
  @Prop commodity: Commodity = new Commodity();
  onMoreClick: () => void = () => {
  };

  build() {
    Column() {
      Text('配料表')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('[module_base].color.txt_color'))
        .width('100%')

      IngredientBoxView({ text: CommodityDetailModel.getIngredients(this.commodity) })
        .margin({ top: 8 })

      Text('营养成分表')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('[module_base].color.txt_color'))
        .width('100%')
        .margin({ top: 16 })

      NutritionTableView({ rows: CommodityDetailModel.getNutritionRows(this.commodity) })
        .margin({ top: 8 })

      Row() {
        Text(CommodityDetailModel.getNutritionNote())
          .fontSize(10)
          .fontColor($r('[module_base].color.gray_color'))
          .lineHeight(15)
          .layoutWeight(1)
        Row({ space: 2 }) {
          Text('查看更多')
            .fontSize(10)
            .fontColor($r('[module_base].color.txt_color_666'))
          Image($r('app.media.ic_arrow_right_gray'))
            .width(10)
            .height(10)
        }
          .margin({ left: 2 })
          .onClick(() => {
            this.onMoreClick();
          })
      }
      .width('100%')
      .margin({ top: 8 })
      .alignItems(VerticalAlign.Top)
    }
    .width('100%')
    .padding(12)
    .alignItems(HorizontalAlign.Start)
  }
}

/** 单条评价卡 */
@Component
export struct ReviewCardView {
  @Prop review: ReviewItem = new ReviewItem(0, '', '', '', '', 0);
  showDivider: boolean = true;
  /** 评论列表页使用白卡样式（左右内边距 + 圆角 + 白底），详情页保持平铺 */
  cardStyle: boolean = false;
  onImageClick: (pics: Resource[], index: number) => void = () => {
  };

  @Builder
  UserBadge(text: string, color: string, bg: string) {
    Text(text)
      .fontSize(9)
      .fontColor(color)
      .padding({
        left: 4,
        right: 4,
        top: 1,
        bottom: 1
      })
      .backgroundColor(bg)
      .borderRadius(3)
      .margin({ left: 4 })
  }

  build() {
    Column() {
      Row() {
        Stack() {
          Circle()
            .width(30)
            .height(30)
            .fill('#D7EEDD')
          Text(this.review.nick.substring(0, 1))
            .fontSize(13)
            .fontColor('#019C2A')
            .fontWeight(FontWeight.Bold)
        }
        .width(30)
        .height(30)

        Column() {
          Row() {
            Text(this.review.nick)
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))
            if (this.review.isMember) {
              Image($r('app.media.ic_crown_gold'))
                .width(11)
                .height(11)
                .margin({ left: 4 })
            }
            if (this.review.isRegular) {
              this.UserBadge('回头客', '#FF7A00', '#FFF1E3')
            }
          }
          .alignItems(VerticalAlign.Center)

          DetailStarsView({ stars: this.review.stars, starSize: 10 })
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 8 })
        .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Row({ space: 14 }) {
        Text(`口感：${this.review.taste}`)
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_666'))
        Text(`包装：${this.review.package}`)
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_666'))
      }
      .width('100%')
      .margin({ top: 8 })

      Text(this.review.content)
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color'))
        .lineHeight(20)
        .maxLines(5)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ top: 6 })

      if (this.review.pics.length > 0) {
        Row({ space: 6 }) {
          ForEach(this.review.pics, (pic: Resource, index: number) => {
            Image(pic)
              .width(96)
              .height(96)
              .borderRadius(6)
              .objectFit(ImageFit.Cover)
              .onClick(() => {
                this.onImageClick(this.review.pics, index);
              })
          }, (pic: Resource, index: number) => `review_pic_${this.review.id}_${index}`)
        }
        .width('100%')
        .margin({ top: 8 })
        .justifyContent(FlexAlign.Start)
      }

      Row() {
        Text(`${this.review.date}  ${this.review.city}`)
          .fontSize(11)
          .fontColor($r('[module_base].color.gray_color'))
        Blank()
        Image($r('app.media.ic_like_gray'))
          .width(13)
          .height(13)
        Text(`${this.review.likes}`)
          .fontSize(11)
          .fontColor($r('[module_base].color.gray_color'))
          .margin({ left: 3 })
      }
      .width('100%')
      .margin({ top: 9 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding({
      left: this.cardStyle ? 12 : 0,
      right: this.cardStyle ? 12 : 0,
      top: 12,
      bottom: 12
    })
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(this.cardStyle ? Color.White : Color.Transparent)
    .borderRadius(this.cardStyle ? 12 : 0)
    .border({ width: { bottom: this.showDivider ? 0.5 : 0 }, color: $r('[module_base].color.line_gray') })
  }
}

/** 评价区：标题行 + 标签胶囊 + 评价卡列表 */
@Component
export struct DetailReviewSection {
  @Prop commodity: Commodity = new Commodity();
  tags: ReviewTag[] = [];
  reviews: ReviewItem[] = [];
  onMoreClick: () => void = () => {
  };
  onImageClick: (pics: Resource[], index: number) => void = () => {
  };

  build() {
    Column() {
      Row() {
        Text('评价')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.txt_color'))
        Text(`(${CommodityDetailModel.getReviewCountText(this.commodity)})`)
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_999'))
          .margin({ left: 4 })
        Blank()
        Text('好评率 96.82%')
          .fontSize(12)
          .fontColor('#019C2A')
          .margin({ right: 4 })
        Image($r('app.media.ic_arrow_right_gray'))
          .width(15)
          .height(15)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        this.onMoreClick();
      })

      Flex({ wrap: FlexWrap.Wrap }) {
        // 截图首屏只展示 5 个高频标签，避免标签挤成多行
        ForEach(this.tags.slice(0, 5), (item: ReviewTag) => {
          Text(`${item.label} ${item.count}`)
            .fontSize(11)
            .fontColor($r('[module_base].color.txt_color_666'))
            .padding({
              left: 8,
              right: 8,
              top: 4,
              bottom: 4
            })
            .backgroundColor('#F5F6F5')
            .borderRadius(12)
            .margin({ right: 7, top: 9 })
        }, (item: ReviewTag) => `tag_${item.label}`)
      }
      .width('100%')

      ForEach(this.reviews, (item: ReviewItem) => {
        ReviewCardView({ review: item, onImageClick: this.onImageClick, showDivider: false })
      }, (item: ReviewItem) => `review_${item.id}`)
    }
    .width('100%')
    .padding({ left: 12, right: 12, bottom: 4 })
    .backgroundColor(Color.White)
    .alignItems(HorizontalAlign.Start)
  }
}

/** 相似商品 / 经常一起买 横滑卡：图片 + 温层角标 + 标题 + 优惠标签 + 价格 + 加购 */
@Component
export struct SimilarCommodityCard {
  @Prop commodity: Commodity = new Commodity();
  /** 标题是否追加「/单位」：相似商品只展示规格，经常一起买展示「规格/单位」 */
  titleWithUnit: boolean = false;
  onItemClick: (commodity: Commodity) => void = () => {
  };
  private cardWidth: number = 94;
  /** 本卡片商品图的屏幕坐标（每个列表项独立缓存，避免同一商品在页面多处渲染时互相覆盖） */
  private srcX: number = 0;
  private srcY: number = 0;
  private srcW: number = 0;
  private srcH: number = 0;

  /** 手指按下时把本卡片的坐标写入全局缓存；卡片未布局时用触点兜底，保证动画一定从被点的卡片飞出 */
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

  /** 标题：商品名 + 规格（+ /单位） */
  private titleText(): string {
    let unit = this.titleWithUnit && this.commodity.commodityUnit.length > 0 ?
      '/' + this.commodity.commodityUnit : '';
    if (this.commodity.commoditySpec.length === 0) {
      return this.commodity.commodityName + unit;
    }
    return this.commodity.commodityName + ' ' + this.commodity.commoditySpec + unit;
  }

  /** 纯数字折扣（如「8.08折」）用红底「折」标签，其余营销词用浅粉胶囊 */
  private isNumberDiscount(): boolean {
    let tag = this.commodity.discountTag;
    if (tag.length < 2 || tag.charAt(tag.length - 1) !== '折') {
      return false;
    }
    return Number.parseFloat(tag.substring(0, tag.length - 1)) > 0;
  }

  build() {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Image(this.commodity.commodityPic)
          .width(this.cardWidth)
          .height(this.cardWidth)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)
          .backgroundColor('#F7F8F7')
          .onAreaChange((_old: Area, nw: Area) => {
            // 缓存商品图屏幕中心与尺寸，作为加购抛物线起点（只存本卡片，点击时再写入全局）
            const gx = Number(nw.globalPosition.x);
            const gy = Number(nw.globalPosition.y);
            const w = Number(nw.width);
            const h = Number(nw.height);
            this.srcX = gx + w / 2;
            this.srcY = gy + h / 2;
            this.srcW = w;
            this.srcH = h;
          })

        if (CommodityDetailModel.getStorageShortTag(this.commodity).length > 0) {
          Text(CommodityDetailModel.getStorageShortTag(this.commodity))
            .fontSize(9)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
            .height(16)
            .padding({ left: 6, right: 6 })
            .backgroundColor('#2A5CE8')
            .borderRadius({ topRight: 8, bottomLeft: 8 })
        }
      }
      .width(this.cardWidth)
      .height(this.cardWidth)
      .onClick(() => {
        this.onItemClick(this.commodity);
      })

      Text(this.titleText())
        .fontSize(13)
        .fontColor($r('[module_base].color.txt_color'))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .lineHeight(17)
        .height(34)
        .width(this.cardWidth)
        .align(Alignment.Top)
        .margin({ top: 7 })
        .onClick(() => {
          this.onItemClick(this.commodity);
        })

      // Text(this.titleText())
      //   .fontSize(13)
      //   .fontColor($r('[module_base].color.txt_color'))
      //   .maxLines(2)
      //   .textOverflow({ overflow: TextOverflow.Ellipsis })
      //   .lineHeight(17)
      //   .width(this.cardWidth)
      //   .margin({ top: 7 })
      //   .onClick(() => {
      //     this.onItemClick(this.commodity);
      //   })


      Row() {
        if (this.commodity.discountTag.length > 0) {
          if (this.isNumberDiscount()) {
            Text('折')
              .width(16)
              .height(16)
              .fontSize(10)
              .fontColor(Color.White)
              .textAlign(TextAlign.Center)
              .fontWeight(FontWeight.Medium)
              .borderRadius({ topLeft: 3, bottomLeft: 3 })
              .backgroundColor($r('[module_base].color.red_color'))
            Text(this.commodity.discountTag)
              .height(16)
              .fontSize(9)
              .backgroundColor('#11ff0000')
              .padding({ left: 4, right: 4 })
              .fontColor($r('[module_base].color.red_color'))
              .border({
                width: 0.5,
                color: $r('[module_base].color.red_color'),
                radius: { topRight: 3, bottomRight: 3 }
              })
          } else {
            Text(this.commodity.discountTag)
              .height(16)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .fontSize(9)
              .fontColor($r('[module_base].color.red_color'))
              .padding({ left: 4, right: 4 })
              .backgroundColor('#FFF0F1')
              .borderRadius(3)
          }
        }
      }
      .width(this.cardWidth)
      .height(16)
      .margin({ top: 4 })

      Row() {
        Column() {
          Row() {
            Text('¥')
              .fontSize(11)
              .fontColor($r('[module_base].color.red_color'))
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 1 })
            Text(MoneyUtils.formattedAmount(this.commodity.price).split('.')[0])
              .fontSize(16)
              .fontColor($r('[module_base].color.red_color'))
              .fontWeight(FontWeight.Bold)
            Text('.' + MoneyUtils.formattedAmount(this.commodity.price).split('.')[1])
              .fontSize(11)
              .fontColor($r('[module_base].color.red_color'))
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 1 })
            if (this.commodity.commodityUnit.length > 0) {
              Text('/' + this.commodity.commodityUnit)
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color_999'))
                .margin({ bottom: 1, left: 2 })
            }
          }
          .alignItems(VerticalAlign.Bottom)

          if (this.commodity.oldPrice > this.commodity.price) {
            Text('¥' + MoneyUtils.formattedAmount(this.commodity.oldPrice))
              .fontSize(11)
              .fontColor($r('[module_base].color.txt_color_999'))
              .decoration({ type: TextDecorationType.LineThrough, color: '#999999' })
              .margin({ top: 1 })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        if (this.commodity.hasStock) {
          AddCartButtonView({ commodity: this.commodity })
        } else {
          Text('补货中')
            .fontSize(10)
            .fontColor($r('[module_base].color.txt_color_999'))
            .padding({ left: 6, right: 6, top: 3, bottom: 3 })
            .backgroundColor('#F5F5F5')
            .borderRadius(9)
        }
      }
      .width(this.cardWidth)
      .margin({ top: 5 })
      .alignItems(VerticalAlign.Bottom)
    }
    .width(this.cardWidth)
    .alignItems(HorizontalAlign.Start)
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.cacheFlySource(event);
      }
    })
  }
}

/** 横滑商品区块（相似商品 / 经常一起买） */
@Component
export struct DetailSimilarSection {
  title: string = '';
  commodities: Commodity[] = [];
  /** 标题是否展示「规格/单位」，经常一起买为 true */
  showUnit: boolean = false;
  onItemClick: (commodity: Commodity) => void = () => {
  };

  build() {
    Column() {
      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('[module_base].color.txt_color'))
        .width('100%')

      List({ space: 9 }) {
        ForEach(this.commodities, (item: Commodity) => {
          ListItem() {
            SimilarCommodityCard({
              commodity: item,
              titleWithUnit: this.showUnit,
              onItemClick: this.onItemClick
            })
          }
        }, (item: Commodity) => `similar_${item.commodityId}`)
      }
      .listDirection(Axis.Horizontal)
      .alignListItem(ListItemAlign.Start)
      .scrollBar(BarState.Off)
      .height(202)
      .width('100%')
      .margin({ top: 10 })
    }
    .width('100%')
    .padding({
      left: 12,
      right: 12,
      top: 14,
      bottom: 10
    })
    .backgroundColor(Color.White)
    .borderRadius(10)
    .margin({ top: 8 })
    .alignItems(HorizontalAlign.Start)
  }
}

/** 菜谱区块 */
@Component
export struct DetailRecipeSection {
  recipes: RecipeItem[] = [];

  build() {
    Column() {
      Text('推荐菜谱')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('[module_base].color.txt_color'))
        .width('100%')

      List({ space: 9 }) {
        ForEach(this.recipes, (item: RecipeItem) => {
          ListItem() {
            Column() {
              Image(item.pic)
                .width(150)
                .height(100)
                .borderRadius(10)
                .objectFit(ImageFit.Cover)

              Text(item.title)
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('[module_base].color.txt_color'))
                .maxLines(2)
                .width(150)
                .margin({ top: 7 })

              Row({ space: 4 }) {
                Image($r('app.media.ic_clock_gray'))
                  .width(11)
                  .height(11)
                Text(item.duration)
                  .fontSize(10)
                  .fontColor($r('[module_base].color.txt_color_999'))
                Text(item.level)
                  .fontSize(10)
                  .fontColor($r('[module_base].color.txt_color_999'))
                Text(item.tool)
                  .fontSize(10)
                  .fontColor($r('[module_base].color.txt_color_999'))
              }
              .width(150)
              .margin({ top: 5 })

              Row({ space: 5 }) {
                Circle()
                  .width(16)
                  .height(16)
                  .fill('#D7EEDD')
                Text(item.author)
                  .fontSize(10)
                  .fontColor($r('[module_base].color.txt_color_999'))
              }
              .width(150)
              .margin({ top: 7 })
            }
            .width(150)
            .alignItems(HorizontalAlign.Start)
          }
        }, (item: RecipeItem) => `recipe_${item.title}`)
      }
      .listDirection(Axis.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .margin({ top: 10 })
    }
    .width('100%')
    .padding({
      left: 12,
      right: 12,
      top: 10,
      bottom: 10
    })
    .backgroundColor(Color.White)
    .borderRadius(10)
    .margin({ top: 8 })
    .alignItems(HorizontalAlign.Start)
  }
}

/** 详情：参数表白卡 + 通栏长图区 + 品牌承诺 + 价格说明 */
@Component
export struct DetailDescSection {
  @Prop commodity: Commodity = new Commodity();
  attrs: DetailAttr[] = [];
  sections: string[] = [];
  priceNotes: string[] = [];

  aboutToAppear(): void {
    this.ensureImages();
  }

  @Builder
  private imageScreen(pic: Resource, title: string, desc: string) {
    Column() {
      // 截图样式：详情长图通栏铺满，不圆角、不压字；文案独立放在图下
      Image(pic)
        .width('100%')
        .aspectRatio(1)
        .objectFit(ImageFit.Cover)
      if (title.length > 0 || desc.length > 0) {
        Column({ space: 4 }) {
          if (title.length > 0) {
            Text(title)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('[module_base].color.txt_color'))
          }
          if (desc.length > 0) {
            Text(desc)
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))
              .lineHeight(19)
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({
          left: 14,
          right: 14,
          top: 12,
          bottom: 16
        })
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  private imgs: Resource[] = [];
  private imgTitles: string[] = [];
  private imgDescs: string[] = [];
  private cachedId: string = '';

  /** 长图与文案只按商品解析一次：build 内反复查种子会在滚动重建时反复分配数组 */
  private ensureImages(): void {
    if (this.cachedId == this.commodity.commodityId) {
      return;
    }
    this.cachedId = this.commodity.commodityId;
    this.imgs = CommodityDetailModel.getDetailImages(this.commodity);
    let id = this.cachedId.startsWith('goods_') ? this.cachedId.substring(6) : this.cachedId;
    let seed = getDetailSeed(id);
    this.imgTitles = seed != undefined && seed.imageTitles.length > 0 ? seed.imageTitles : [];
    this.imgDescs = seed != undefined && seed.imageDescs.length > 0 ? seed.imageDescs : [];
  }

  build() {
    Column() {
      // 「详情」标题 + 参数表：同一张白卡（外层 Row 提供 12vp 水平内缩）
      Column() {
        Text('详情')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.txt_color'))
          .width('100%')

        ForEach(this.attrs, (item: DetailAttr, index: number) => {
          Column() {
            Row() {
              Text(item.label)
                .fontSize(12)
                .fontColor($r('[module_base].color.txt_color_666'))
                .width(84)
              Column({ space: 2 }) {
                Row() {
                  Text(item.value)
                    .fontSize(12)
                    .fontColor($r('[module_base].color.txt_color'))
                  // 短备注（如「时间以实物为准」）紧跟在数值后，长备注另起一行
                  if (item.note.length > 0 && item.note.length <= 10) {
                    Text(`${item.note}`)
                      .fontSize(11)
                      .fontColor($r('[module_base].color.gray_color'))
                      .margin({ left: 2 })
                  }
                }
                .alignItems(VerticalAlign.Bottom)

                if (item.note.length > 10) {
                  Text(item.note)
                    .fontSize(11)
                    .fontColor($r('[module_base].color.gray_color'))
                }
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding({ top: 12, bottom: index < this.attrs.length - 1 ? 12 : 0 })
            .alignItems(VerticalAlign.Top)

            // 行间分割线用 Divider 绘制：部分边框 + Dashed、以及 Line 的百分比端点在本机都不渲染
            if (index < this.attrs.length - 1) {
              Divider()
                .width('100%')
                .color($r('[module_base].color.line_gray'))
                .strokeWidth(0.5)
            }
          }
          .width('100%')
        }, (item: DetailAttr, index: number) => `attr_${index}_${item.label}`)
      }
      .width('100%')
      .padding(15)
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 10, topRight: 10 })
      .alignItems(HorizontalAlign.Start)

      // 有专属长图的商品展示图文长图（通栏无外边距），其余商品回退为文字段落
      if (this.imgs.length > 0) {
        Column() {
          ForEach(this.imgs, (item: Resource, index: number) => {
            this.imageScreen(item, this.imgTitles[index] ?? '', this.imgDescs[index] ?? '')
          }, (item: Resource, index: number) => `detail_img_${index}`)
        }
        .width('100%')

      } else {
        Column({ space: 0 }) {
          ForEach(this.sections, (item: string, index: number) => {
            Text(item)
              .fontSize(13)
              .fontColor($r('[module_base].color.txt_color_666'))
              .lineHeight(21)
              .width('100%')
          }, (item: string, index: number) => `desc_${index}`)
        }
        .width('100%')
        .padding({ left: 12, right: 12 })
        .alignItems(HorizontalAlign.Start)
      }

      // 品牌承诺（静态统一内容，不随商品变化）
      Column() {
        Text('致力于食品健康、美味与创新，\n让人们吃得好，让生活更美好。')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2E7D32')
          .lineHeight(24)
          .textAlign(TextAlign.Center)
          .width('100%')
          .margin({ bottom: 8 })

        ForEach(['品', '源', '快', '服'], (icon: string, index: number) => {
          Row({ space: 10 }) {
            Text(['品', '源', '快', '服'][index])
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .textAlign(TextAlign.Center)
              .width(30)
              .height(30)
              .borderRadius(15)
              .backgroundColor('#2BAE67')
            Column({ space: 3 }) {
              Text(['8+2 品控流程', '坚持产地直采', '最快28分钟送达', '售后无忧'][index])
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('[module_base].color.txt_color'))
              Text([
                '从产地、仓储、配送到家共 8 个环节到售后服务全方位品控，为消费者提供品质确定的新鲜食材',
                '生鲜直供产地 3500+，基地直采占比超过 90%，深入源头减少中间环节成本',
                '采用智能调度和骑行路径优化系统，高效配送，抢鲜到家',
                '如购买的商品有任何问题，请联系在线客服或拨打热线电话：100****88，客服将为您妥善解决'
              ][index])
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color_999'))
                .lineHeight(16)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding({ top: 10, bottom: 10 })
          .alignItems(VerticalAlign.Top)
        }, (icon: string) => `promise_${icon}`)
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)
      .alignItems(HorizontalAlign.Start)

      Row() {
        Column() {
          Text('价格说明')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('[module_base].color.txt_color_666'))

          ForEach(this.priceNotes, (item: string, index: number) => {
            Text(item)
              .fontSize(10)
              .fontColor($r('[module_base].color.gray_color'))
              .lineHeight(16)
              .width('100%')
              .margin({ top: 5 })
          }, (item: string, index: number) => `price_note_${index}`)
        }
        .width('100%')
        .padding(10)
        .backgroundColor('#F5F6F5')
        .borderRadius(10)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .backgroundColor(Color.White)
      .padding({ left: 15, right: 15, bottom: 20 })
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .alignItems(HorizontalAlign.Start)
  }
}

/** 猜你喜欢区块：复用全局双列瀑布流 CommodityWaterfallView（与「我的」等页面同款商品卡）+ 上拉加载更多 */
@Component
export struct DetailGuessLikeSection {
  @Prop commodities: Commodity[] = [];
  /** 正在加载下一页 */
  @Prop loading: boolean = false;
  /** 是否还有下一页 */
  @Prop hasMore: boolean = true;

  build() {
    Column() {
      // 统一复用公共 HeaderAndFooter（分割线 + 矢量菱形），与首页/搜索页/购物车页一致
      HeaderAndFooter({ name: '猜你喜欢' })

      // contentPadding 用默认 10：CommodityItemView 卡片按 (屏宽-30)/2 固定宽度，与其他页面保持一致
      CommodityWaterfallView({
        commodities: this.commodities
      })

      Row({ space: 6 }) {
        if (this.loading) {
          LoadingProgress()
            .width(16)
            .height(16)
            .color($r('[module_base].color.txt_color_999'))
          Text('正在加载...')
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_999'))
        } else if (!this.hasMore) {
          Text('— 没有更多了 —')
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_999'))
        }
      }
      .width('100%')
      .height(36)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding({ bottom: 12 })
    .alignItems(HorizontalAlign.Center)
  }
}
