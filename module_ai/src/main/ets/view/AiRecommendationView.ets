import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { AddCartButtonView } from 'module_base/src/main/ets/view/AddCartButtonView';
import { PriceView } from 'module_base/src/main/ets/view/PriceView';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { CartManager, CartAddItem } from 'module_base/src/main/ets/common/CartManager';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { AiRecommendation, AiShoppingItem } from '../bean/AiAssistantBean';

/** 对话中的菜谱及食材购物清单卡片 */
@Component
export struct AiRecommendationView {
  @Prop recommendation: AiRecommendation = new AiRecommendation();
  @Prop messageId: string = '';
  onToggleItem: (messageId: string, commodityId: string, selected: boolean) => void = () => {};
  onAdded: (messageId: string, count: number) => void = () => {};

  private addSelectedCommodities(): void {
    let selectedItems = this.recommendation.selectedItems();
    if (selectedItems.length === 0) {
      ToastUtil.show('请至少选择一件商品');
      return;
    }
    let items: CartAddItem[] = [];
    for (let i = 0; i < selectedItems.length; i++) {
      let item: CartAddItem = new CartAddItem();
      item.commodity = selectedItems[i].commodity;
      items.push(item);
    }
    CartManager.addCommodities(items);
    this.onAdded(this.messageId, items.length);
  }

  build() {
    Column() {
      Text(this.recommendation.title)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('[module_base].color.txt_color'))

      Text(this.recommendation.summary)
        .fontSize(12)
        .lineHeight(19)
        .fontColor($r('[module_base].color.txt_color_666'))
        .margin({ top: 7 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.recommendation.menu, (menuItem: string) => {
          Text(menuItem)
            .fontSize(12)
            .fontColor($r('[module_base].color.green_color'))
            .backgroundColor($r('[module_base].color.ai_light_green'))
            .borderRadius(5)
            .padding({ left: 8, right: 8, top: 5, bottom: 5 })
            .margin({ right: 6, top: 9 })
        }, (menuItem: string) => menuItem)
      }
      .width('100%')

      Row() {
        Text('食材购物清单')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('[module_base].color.txt_color'))
        Blank()
        Text('可取消家中已有的食材')
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_999'))
      }
      .width('100%')
      .margin({ top: 16, bottom: 2 })

      ForEach(this.recommendation.items, (item: AiShoppingItem) => {
        Row() {
          Checkbox()
            .width(20)
            .height(20)
            .select(item.selected)
            .selectedColor($r('[module_base].color.green_color'))
            .onChange((selected: boolean) => {
              this.onToggleItem(this.messageId, item.commodity.commodityId, selected);
            })

          Image(item.commodity.commodityPic)
            .width(54)
            .height(54)
            .borderRadius(7)
            .objectFit(ImageFit.Cover)
            .margin({ left: 7, right: 8 })

          Column() {
            Text(item.commodity.commodityName)
              .fontSize(14)
              .fontColor($r('[module_base].color.txt_color'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(`${item.commodity.commoditySpec}/${item.commodity.commodityUnit}`)
              .fontSize(11)
              .fontColor($r('[module_base].color.txt_color_999'))
              .margin({ top: 3 })
            Row() {
              Text(item.amount)
                .fontSize(11)
                .fontColor($r('[module_base].color.txt_color_666'))
              if (item.optional) {
                Text('可选')
                  .fontSize(9)
                  .fontColor($r('[module_base].color.green_color'))
                  .backgroundColor($r('[module_base].color.ai_light_green'))
                  .borderRadius(3)
                  .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                  .margin({ left: 5 })
              }
            }
            .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .opacity(item.selected ? 1 : 0.45)

          Column() {
            PriceView({ price: item.commodity.price, oldPrice: item.commodity.oldPrice })
            Row() {
              Blank()
              AddCartButtonView({ commodity: item.commodity })
            }
            .width('100%')
          }
          .width(82)
        }
        .width('100%')
        .padding({ top: 10, bottom: 10 })
        .onClick(() => {
          AppRouter.toCommodityDetailPage(item.commodity.commodityId);
        })
      }, (item: AiShoppingItem) => item.commodity.commodityId)

      Divider()
        .color($r('[module_base].color.line_gray'))
        .margin({ top: 3, bottom: 10 })

      Row() {
        Text('已选商品合计')
          .fontSize(13)
          .fontColor($r('[module_base].color.txt_color_666'))
        Blank()
        Text(`¥${this.recommendation.totalPrice.toFixed(2)}`)
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('[module_base].color.red_color'))
      }
      .width('100%')

      Button(`一键加购${this.recommendation.selectedItems().length}件商品`)
        .width('100%')
        .height(42)
        .fontSize(15)
        .fontColor(Color.White)
        .backgroundColor($r('[module_base].color.green_color'))
        .borderRadius(21)
        .margin({ top: 12 })
        .enabled(this.recommendation.selectedItems().length > 0)
        .opacity(this.recommendation.selectedItems().length > 0 ? 1 : 0.45)
        .onClick(() => {
          this.addSelectedCommodities();
        })

      if (this.recommendation.added) {
        Row() {
          Text('已同步到购物车')
            .fontSize(12)
            .fontColor($r('[module_base].color.green_color'))
          Blank()
          Text('去购物车结算')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('[module_base].color.green_color'))
            .padding({ left: 8, right: 2, top: 6, bottom: 6 })
            .onClick(() => {
              AppRouter.toCartPage();
            })
        }
        .width('100%')
        .margin({ top: 9 })
      }
    }
    .width('100%')
    .padding(13)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }
}
