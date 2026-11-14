import { CartItem } from 'module_base/src/main/ets/bean/CartBean';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { promptAction } from '@kit.ArkUI';

/**
 * @author weioule
 * @date 2025-11-05
 * 购物车数量选择器（纯展示+操作组件，所有修改走 CartManager）
 */
@Component
export struct QuantitySelector {
  @Prop item: CartItem = new CartItem();
  @Prop isEditing: boolean = false;

  build() {
    Row() {
      // 减号按钮（灰圈）
      Stack() {
        Text('-')
          .fontSize(16)
          .fontColor(this.item.quantity > 1 ? $r('[module_base].color.txt_color') : $r('[module_base].color.txt_color_999'))
      }
      .width(26)
      .height(26)
      .borderRadius(13)
      .backgroundColor(Color.White)
      .border({
        width: 1,
        color: $r('[module_base].color.line_gray'),
        radius: 13
      })
      .alignContent(Alignment.Center)
      .onClick(() => {
        if (this.item.quantity > 1) {
          CartManager.decreaseQuantity(this.item.commodityId);
        } else {
          // 数量为1，弹出确认删除对话框
          this.showDeleteConfirm();
        }
      })

      // 数量显示
      Text(`${this.item.quantity}`)
        .width(30)
        .textAlign(TextAlign.Center)
        .fontSize(16)
        .fontColor($r('[module_base].color.txt_color'))

      // 加号按钮（绿圈）
      Stack() {
        Text('+')
          .fontSize(16)
          .fontColor($r('[module_base].color.green_color'))
      }
      .width(26)
      .height(26)
      .borderRadius(13)
      .backgroundColor(Color.White)
      .border({
        width: 1,
        color: $r('[module_base].color.green_color'),
        radius: 13
      })
      .alignContent(Alignment.Center)
      .onClick(() => {
        CartManager.increaseQuantity(this.item.commodityId);
      })
    }
    .height(28)
    .alignItems(VerticalAlign.Center)
  }

  /** 弹出删除确认对话框 */
  private showDeleteConfirm() {
    promptAction.showDialog({
      title: '提示',
      message: `确定要删除 "${this.item.commodityName}" 吗？`,
      buttons: [
        {
          text: '删除',
          // showDialog 的 button color 对跨模块 $r 资源引用解析失败会回退为黑色，直接传色值字符串
          color: '#ff0000'
        },
        {
          text: '取消',
          color: '#999999'
        }
      ]
    }).then((result) => {
      if (result.index === 0) {
        CartManager.removeCommodity(this.item.commodityId);
      }
    });
  }
}
