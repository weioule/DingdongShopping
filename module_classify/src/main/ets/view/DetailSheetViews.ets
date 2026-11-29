import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { MyApp } from 'module_base/src/main/ets/common/Application';
import { promptAction } from '@kit.ArkUI';
import { DetailStarsView, GreenCardPriceTag } from './DetailSectionViews';
import { CommodityDetailModel, DetailAttr, RecipeStep } from '../model/CommodityDetailModel';
import { PosterShareUtils } from '../utils/PosterShareUtils';

/** 海报卡组件 id：截图保存相册 / 分享时使用 */
const POSTER_CARD_ID: string = 'share_poster_card';

/**
 * @author weioule
 * @date 2026-11-14
 * 详情页半模态内容：基本信息、服务说明、商品日期说明、分享海报
 */

/** 半模态统一头部：左标题 + 右关闭（替代系统关闭按钮，避免盖住内容） */
@Component
export struct SheetHeaderView {
  title: string = '';
  onClose: () => void = () => {
  };

  build() {
    Row() {
      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('[module_base].color.txt_color'))
      Blank()
      Text('✕')
        .fontSize(16)
        .fontColor($r('[module_base].color.txt_color_999'))
        .padding({ left: 12, top: 2, bottom: 2 })
        .onClick(() => {
          this.onClose();
        })
    }
    .width('100%')
    .padding({
      left: 16,
      right: 16,
      top: 22,
      bottom: 12
    })
  }
}

/** 基本信息半模态（按商品种子展示：保存条件 / 推荐理由 / 饲养周期 / 产地或原产国 / 黄金赏味期） */
@Component
export struct BaseInfoSheetView {
  rows: DetailAttr[] = [];
  onClose: () => void = () => {
  };

  build() {
    Column() {
      SheetHeaderView({ title: '基本信息', onClose: this.onClose })

      Column() {
        Column({ space: 18 }) {
          ForEach(this.rows, (item: DetailAttr, index: number) => {
            Row() {
              Text(item.label)
                .fontSize(14)
                .fontColor($r('[module_base].color.txt_color_999'))
              Blank()
              Text(item.value)
                .fontSize(14)
                .fontColor($r('[module_base].color.txt_color'))
                .textAlign(TextAlign.End)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ left: 16 })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }, (item: DetailAttr, index: number) => `base_info_${index}_${item.label}_${item.value}`)
        }
        .width('100%')
        .padding({
          left: 16,
          right: 16,
          top: 18,
          bottom: 18
        })
        .backgroundColor('#F7F7F7')
        .borderRadius(12)
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      Text('以上信息由供应商提供，具体以实物为准')
        .fontSize(11)
        .fontColor($r('[module_base].color.txt_color_999'))
        .margin({
          top: 12,
          bottom: MyApp.Size.safeArea + 8,
          left: 16,
          right: 16
        })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}

/** 服务说明半模态（称重退差价 + 农产品生长特性） */
@Component
export struct PromiseSheetView {
  onClose: () => void = () => {
  };

  build() {
    Column() {
      SheetHeaderView({ title: '说明', onClose: this.onClose })

      Scroll() {
        Column({ space: 16 }) {
          Column({ space: 6 }) {
            Text('称重退差价')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('[module_base].color.txt_color'))
            Text('生鲜称重类商品按实际称重金额结算，多退少补。若实收金额高于下单金额，差额将自动原路退回，无需申请。')
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))
              .lineHeight(19)
          }
          .alignItems(HorizontalAlign.Start)

          Column({ space: 6 }) {
            Text('农产品生长特性')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('[module_base].color.txt_color'))
            Text(
              '农产品为非标品，受产地、气候、光照等自然条件影响，果实大小、形状、颜色、口感可能存在差异，属于正常生长特性，不影响食用品质。图片仅供参考，请以收到的实物为准。')
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))
              .lineHeight(19)
            Text('若收到商品存在腐烂、变质等质量问题，可在订单详情中申请售后，我们将尽快为您处理。')
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))
              .lineHeight(19)
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding({
          left: 16,
          right: 16,
          top: 2,
          bottom: MyApp.Size.safeArea + 12
        })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .constraintSize({ maxHeight: 520 })
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}

/** 商品日期说明半模态（生产日期独立弹层，与退差价说明分开） */
@Component
export struct DateNoteSheetView {
  onClose: () => void = () => {
  };

  build() {
    Column() {
      SheetHeaderView({ title: '说明', onClose: this.onClose })

      Column({ space: 8 }) {
        Row({ space: 6 }) {
          Image($r('app.media.ic_clock_gray'))
            .width(15)
            .height(15)
          Text('商品日期说明')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('[module_base].color.txt_color'))
        }
        .alignItems(VerticalAlign.Center)

        Text('因商品库存实时变动，该日期仅供参考。以实物为准。')
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_666'))
          .lineHeight(19)
          .margin({ left: 21 })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 2,
        bottom: MyApp.Size.safeArea + 12
      })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}

/** 分享海报半模态（海报卡 + 邀请得券 + 分享渠道） */
@Component
export struct SharePosterSheetView {
  @Prop commodity: Commodity = new Commodity();
  onChannelClick: (channel: string) => void = () => {
  };

  /** 保存海报到本地相册（截图当前海报卡后写入系统媒体库） */
  private async savePoster(): Promise<void> {
    try {
      const saved: boolean = await PosterShareUtils.saveToAlbum(MyApp.AppUtil.context, POSTER_CARD_ID);
      promptAction.showToast({ message: saved ? '图片已保存到相册' : '未能保存图片' });
    } catch (err) {
      promptAction.showToast({ message: '保存失败，请重试' });
    }
  }

  /** 调起系统分享面板，选择微信后即可发送给好友或分享到朋友圈 */
  private async sharePoster(): Promise<void> {
    try {
      await PosterShareUtils.shareImage(MyApp.AppUtil.context, POSTER_CARD_ID,
        `${this.commodity.commodityName} · 咚咚买菜`, '好食材 不贵，快来一起拼单');
    } catch (err) {
      promptAction.showToast({ message: '分享失败，请重试' });
    }
  }

  /** 分享渠道项：icon 传图片资源时显示图标，传字符时显示字形 */
  @Builder
  channelItem(icon: ResourceStr, bg: string, label: string) {
    Column({ space: 6 }) {
      Stack() {
        if (typeof icon === 'string') {
          Text(icon)
            .fontSize(22)
        } else {
          Image(icon)
            .width(26)
            .height(26)
            .objectFit(ImageFit.Contain)
        }
      }
      .width(46)
      .height(46)
      .borderRadius(23)
      .backgroundColor(bg)
      Text(label)
        .fontSize(11)
        .fontColor($r('[module_base].color.txt_color_666'))
    }
    .onClick(() => {
      if (label == '保存图片') {
        this.savePoster();
      } else if (label == '微信好友' || label == '朋友圈') {
        this.sharePoster();
      } else {
        this.onChannelClick(label);
      }
    })
  }

  build() {
    Column() {
      // 海报卡
      Column() {
        Column() {
          Image(this.commodity.commodityPic)
            .width('100%')
            .height(210)
            .objectFit(ImageFit.Cover)
            .borderRadius({ topLeft: 12, topRight: 12 })

          Column({ space: 8 }) {
            Text(CommodityDetailModel.getBannerSlogan(this.commodity).text)
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('[module_base].color.txt_color'))
            Text(CommodityDetailModel.getBannerSlogan(this.commodity).sub)
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))

            Row({ space: 12 }) {
              Text('风味浓郁')
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color_666'))
              Row({ space: 3 }) {
                Text('甜度')
                  .fontSize(11)
                  .fontColor($r('[module_base].color.txt_color_666'))
                DetailStarsView({ stars: 4, starSize: 10 })
              }
            }

            Row() {
              GreenCardPriceTag(
                { price: CommodityDetailModel.getGreenCardPrice(this.commodity.price), tagFontSize: 13 })
              Text('¥' + MoneyUtils.formattedAmount(this.commodity.price))
                .fontSize(15)
                .fontColor($r('[module_base].color.red_color'))
                .fontWeight(FontWeight.Bold)
                .margin({ left: 8 })
            }

            Text(this.commodity.commodityName)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('[module_base].color.txt_color'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(this.commodity.commoditySubName)
              .fontSize(11)
              .fontColor($r('[module_base].color.txt_color_999'))
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Row() {
              Column({ space: 3 }) {
                Text('咚咚买菜')
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#019C2A')
                Text('好食材 不贵')
                  .fontSize(10)
                  .fontColor($r('[module_base].color.txt_color_999'))
                Text('价格与库存具有时效性，以页面为准')
                  .fontSize(9)
                  .fontColor($r('[module_base].color.txt_color_999'))
              }
              .alignItems(HorizontalAlign.Start)

              Blank()
              Image($r('app.media.ic_qr_placeholder'))
                .width(58)
                .height(58)
            }
            .width('100%')
            .alignItems(VerticalAlign.Bottom)
          }
          .width('100%')
          .padding(14)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .backgroundColor(Color.White)
        .borderRadius(12)
        .clip(true)
      }
      .width('82%')
      .padding(12)
      .margin({ top: 12 })
      .borderRadius(16)
      .linearGradient({
        angle: 135,
        colors: [['#0E9F45', 0.0], ['#39C26A', 1.0]]
      })
      .id(POSTER_CARD_ID)

      // 邀请得券条
      Row() {
        Text('邀请新朋友下单，得20元优惠券')
          .fontSize(12)
          .fontColor('#7A5B1E')
        Blank()
        Text('立即邀请')
          .fontSize(12)
          .fontColor(Color.White)
          .padding({
            left: 12,
            right: 12,
            top: 4,
            bottom: 4
          })
          .borderRadius(12)
          .backgroundColor('#C9A24B')
      }
      .width('82%')
      .padding({
        left: 12,
        right: 12,
        top: 10,
        bottom: 10
      })
      .margin({ top: 12 })
      .backgroundColor('#FBF3DF')
      .borderRadius(10)
      .onClick(() => {
        this.onChannelClick('邀请得券');
      })

      // 分享渠道（与截图一致：微信好友 / 朋友圈 / 保存图片 / 取消）
      Row({ space: 26 }) {
        this.channelItem($r('app.media.ic_wechat'), '#E7F6EA', '微信好友')
        this.channelItem($r('app.media.ic_wechat_moments'), '#FFF3E0', '朋友圈')
        this.channelItem('⬇️', '#EEF1F4', '保存图片')
        this.channelItem('✕', '#F2F3F2', '取消')
      }
      .margin({ top: 18 })
    }
    .width('100%')
    .padding({ bottom: 18 + MyApp.Size.safeArea })
  }
}

/**
 * 菜谱步骤讲解半模态：标题「步骤讲解 共N步」+ 关闭，每步编号圆圈 + 标题 + 正文，滚动列表
 * 按参考图还原：白底、编号圆圈为 #F5F5F5 背景、深色数字、标题 14sp 加粗、正文 13sp
 */
@Component
export struct RecipeStepSheetView {
  recipeTitle: string = '';
  steps: RecipeStep[] = [];
  onClose: () => void = () => {
  };

  build() {
    Column() {
      SheetHeaderView({
        title: `步骤讲解 共${this.steps.length}步`,
        onClose: this.onClose
      })

      Scroll() {
        Column({ space: 16 }) {
          ForEach(this.steps, (step: RecipeStep, index: number) => {
            Row({ space: 12 }) {
              // 编号圆圈：28×28，#F5F5F5 底，深灰粗体数字
              Text(String(index + 1).padStart(2, '0'))
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor('#C2255C')
                .width(28)
                .height(28)
                .textAlign(TextAlign.Center)
                .borderRadius(14)
                .backgroundColor('#FFF0F5')
                .flexShrink(0)

              Column({ space: 4 }) {
                if (step.title.length > 0) {
                  Text(step.title)
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('[module_base].color.txt_color'))
                    .width('100%')
                }
                Text(step.content)
                  .fontSize(13)
                  .fontColor($r('[module_base].color.txt_color_666'))
                  .lineHeight(20)
                  .width('100%')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
          }, (step: RecipeStep, index: number) => `recipe_step_${index}_${step.title}`)
        }
        .width('100%')
        .padding({
          left: 16,
          right: 16,
          top: 4,
          bottom: MyApp.Size.safeArea + 16
        })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .constraintSize({ maxHeight: 560 })
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}

