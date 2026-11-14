if (!("finalizeConstruction" in ViewPU.prototype)) {
    Reflect.set(ViewPU.prototype, "finalizeConstruction", () => { });
}
interface AiRecommendationView_Params {
    recommendation?: AiRecommendation;
    messageId?: string;
    onToggleItem?: (messageId: string, commodityId: string, selected: boolean) => void;
    onAdded?: (messageId: string, count: number) => void;
}
import type { Commodity } from "@bundle:com.weioule.hmos/module_base/ets/bean/ClassifyBean";
import { AddCartButtonView } from "@bundle:com.weioule.hmos/module_base/ets/view/AddCartButtonView";
import { PriceView } from "@bundle:com.weioule.hmos/module_base/ets/view/PriceView";
import { AppRouter } from "@bundle:com.weioule.hmos/module_base/ets/common/AppRouter";
import { CartManager } from "@bundle:com.weioule.hmos/module_base/ets/common/CartManager";
import { ToastUtil } from "@bundle:com.weioule.hmos/module_base/ets/utils/ToastUtil";
import { AiRecommendation } from "@bundle:com.weioule.hmos/module_ai/ets/bean/AiAssistantBean";
import type { AiShoppingItem } from "@bundle:com.weioule.hmos/module_ai/ets/bean/AiAssistantBean";
export class AiRecommendationView extends ViewPU {
    constructor(parent, params, __localStorage, elmtId = -1, paramsLambda = undefined, extraInfo) {
        super(parent, __localStorage, elmtId, extraInfo);
        if (typeof paramsLambda === "function") {
            this.paramsGenerator_ = paramsLambda;
        }
        this.__recommendation = new SynchedPropertyObjectOneWayPU(params.recommendation, this, "recommendation");
        this.__messageId = new SynchedPropertySimpleOneWayPU(params.messageId, this, "messageId");
        this.onToggleItem = () => { };
        this.onAdded = () => { };
        this.setInitiallyProvidedValue(params);
        this.finalizeConstruction();
    }
    setInitiallyProvidedValue(params: AiRecommendationView_Params) {
        if (params.recommendation === undefined) {
            this.__recommendation.set(new AiRecommendation());
        }
        if (params.messageId === undefined) {
            this.__messageId.set('');
        }
        if (params.onToggleItem !== undefined) {
            this.onToggleItem = params.onToggleItem;
        }
        if (params.onAdded !== undefined) {
            this.onAdded = params.onAdded;
        }
    }
    updateStateVars(params: AiRecommendationView_Params) {
        this.__recommendation.reset(params.recommendation);
        this.__messageId.reset(params.messageId);
    }
    purgeVariableDependenciesOnElmtId(rmElmtId) {
        this.__recommendation.purgeDependencyOnElmtId(rmElmtId);
        this.__messageId.purgeDependencyOnElmtId(rmElmtId);
    }
    aboutToBeDeleted() {
        this.__recommendation.aboutToBeDeleted();
        this.__messageId.aboutToBeDeleted();
        SubscriberManager.Get().delete(this.id__());
        this.aboutToBeDeletedInternal();
    }
    private __recommendation: SynchedPropertySimpleOneWayPU<AiRecommendation>;
    get recommendation() {
        return this.__recommendation.get();
    }
    set recommendation(newValue: AiRecommendation) {
        this.__recommendation.set(newValue);
    }
    private __messageId: SynchedPropertySimpleOneWayPU<string>;
    get messageId() {
        return this.__messageId.get();
    }
    set messageId(newValue: string) {
        this.__messageId.set(newValue);
    }
    private onToggleItem: (messageId: string, commodityId: string, selected: boolean) => void;
    private onAdded: (messageId: string, count: number) => void;
    private addSelectedCommodities(): void {
        let selectedItems = this.recommendation.selectedItems();
        if (selectedItems.length === 0) {
            ToastUtil.show('请至少选择一件商品');
            return;
        }
        let commodities: Commodity[] = [];
        for (let i = 0; i < selectedItems.length; i++) {
            commodities.push(selectedItems[i].commodity);
        }
        CartManager.addCommodities(commodities);
        this.onAdded(this.messageId, commodities.length);
        ToastUtil.show(`已加购${commodities.length}件商品`);
    }
    initialRender() {
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Column.create();
            Column.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(33:5)", "module_ai");
            Column.width('100%');
            Column.padding(13);
            Column.backgroundColor(Color.White);
            Column.borderRadius(12);
        }, Column);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Text.create(this.recommendation.title);
            Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(34:7)", "module_ai");
            Text.fontSize(17);
            Text.fontWeight(FontWeight.Bold);
            Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
        }, Text);
        Text.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Text.create(this.recommendation.summary);
            Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(39:7)", "module_ai");
            Text.fontSize(12);
            Text.lineHeight(19);
            Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color_666'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
            Text.margin({ top: 7 });
        }, Text);
        Text.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Flex.create({ wrap: FlexWrap.Wrap });
            Flex.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(45:7)", "module_ai");
            Flex.width('100%');
        }, Flex);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            ForEach.create();
            const forEachItemGenFunction = _item => {
                const menuItem = _item;
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Text.create(menuItem);
                    Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(47:11)", "module_ai");
                    Text.fontSize(12);
                    Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.green_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                    Text.backgroundColor({ "id": -1, "type": -1, params: ['[module_base].color.ai_light_green'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                    Text.borderRadius(5);
                    Text.padding({ left: 8, right: 8, top: 5, bottom: 5 });
                    Text.margin({ right: 6, top: 9 });
                }, Text);
                Text.pop();
            };
            this.forEachUpdateFunction(elmtId, this.recommendation.menu, forEachItemGenFunction, (menuItem: string) => menuItem, false, false);
        }, ForEach);
        ForEach.pop();
        Flex.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Row.create();
            Row.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(58:7)", "module_ai");
            Row.width('100%');
            Row.margin({ top: 16, bottom: 2 });
        }, Row);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Text.create('食材购物清单');
            Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(59:9)", "module_ai");
            Text.fontSize(14);
            Text.fontWeight(FontWeight.Medium);
            Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
        }, Text);
        Text.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Blank.create();
            Blank.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(63:9)", "module_ai");
        }, Blank);
        Blank.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Text.create('可取消家中已有的食材');
            Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(64:9)", "module_ai");
            Text.fontSize(11);
            Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color_999'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
        }, Text);
        Text.pop();
        Row.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            ForEach.create();
            const forEachItemGenFunction = _item => {
                const item = _item;
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Row.create();
                    Row.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(72:9)", "module_ai");
                    Row.width('100%');
                    Row.padding({ top: 10, bottom: 10 });
                }, Row);
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Checkbox.create();
                    Checkbox.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(73:11)", "module_ai");
                    Checkbox.width(20);
                    Checkbox.height(20);
                    Checkbox.select(item.selected);
                    Checkbox.selectedColor({ "id": -1, "type": -1, params: ['[module_base].color.green_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                    Checkbox.onChange((selected: boolean) => {
                        this.onToggleItem(this.messageId, item.commodity.commodityId, selected);
                    });
                }, Checkbox);
                Checkbox.pop();
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Image.create(item.commodity.commodityPic);
                    Image.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(82:11)", "module_ai");
                    Image.width(54);
                    Image.height(54);
                    Image.borderRadius(7);
                    Image.objectFit(ImageFit.Cover);
                    Image.margin({ left: 7, right: 8 });
                }, Image);
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Column.create();
                    Column.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(89:11)", "module_ai");
                    Column.layoutWeight(1);
                    Column.alignItems(HorizontalAlign.Start);
                    Column.opacity(item.selected ? 1 : 0.45);
                }, Column);
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Text.create(item.commodity.commodityName);
                    Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(90:13)", "module_ai");
                    Text.fontSize(14);
                    Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                    Text.maxLines(1);
                    Text.textOverflow({ overflow: TextOverflow.Ellipsis });
                }, Text);
                Text.pop();
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Text.create(`${item.commodity.commoditySpec}/${item.commodity.commodityUnit}`);
                    Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(95:13)", "module_ai");
                    Text.fontSize(11);
                    Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color_999'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                    Text.margin({ top: 3 });
                }, Text);
                Text.pop();
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Row.create();
                    Row.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(99:13)", "module_ai");
                    Row.margin({ top: 4 });
                }, Row);
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Text.create(item.amount);
                    Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(100:15)", "module_ai");
                    Text.fontSize(11);
                    Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color_666'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                }, Text);
                Text.pop();
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    If.create();
                    if (item.optional) {
                        this.ifElseBranchUpdateFunction(0, () => {
                            this.observeComponentCreation2((elmtId, isInitialRender) => {
                                Text.create('可选');
                                Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(104:17)", "module_ai");
                                Text.fontSize(9);
                                Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.green_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                Text.backgroundColor({ "id": -1, "type": -1, params: ['[module_base].color.ai_light_green'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                Text.borderRadius(3);
                                Text.padding({ left: 4, right: 4, top: 1, bottom: 1 });
                                Text.margin({ left: 5 });
                            }, Text);
                            Text.pop();
                        });
                    }
                    else {
                        this.ifElseBranchUpdateFunction(1, () => {
                        });
                    }
                }, If);
                If.pop();
                Row.pop();
                Column.pop();
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Column.create();
                    Column.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(119:11)", "module_ai");
                    Column.width(82);
                }, Column);
                {
                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                        if (isInitialRender) {
                            let componentCall = new PriceView(this, { price: item.commodity.price, oldPrice: item.commodity.oldPrice }, undefined, elmtId, () => { }, { page: "module_ai/src/main/ets/view/AiRecommendationView.ets", line: 120, col: 13 });
                            ViewPU.create(componentCall);
                            let paramsLambda = () => {
                                return {
                                    price: item.commodity.price,
                                    oldPrice: item.commodity.oldPrice
                                };
                            };
                            componentCall.paramsGenerator_ = paramsLambda;
                        }
                        else {
                            this.updateStateVarsOfChildByElmtId(elmtId, {
                                price: item.commodity.price, oldPrice: item.commodity.oldPrice
                            });
                        }
                    }, { name: "PriceView" });
                }
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Row.create();
                    Row.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(121:13)", "module_ai");
                    Row.width('100%');
                }, Row);
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Blank.create();
                    Blank.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(122:15)", "module_ai");
                }, Blank);
                Blank.pop();
                {
                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                        if (isInitialRender) {
                            let componentCall = new AddCartButtonView(this, { commodity: item.commodity }, undefined, elmtId, () => { }, { page: "module_ai/src/main/ets/view/AiRecommendationView.ets", line: 123, col: 15 });
                            ViewPU.create(componentCall);
                            let paramsLambda = () => {
                                return {
                                    commodity: item.commodity
                                };
                            };
                            componentCall.paramsGenerator_ = paramsLambda;
                        }
                        else {
                            this.updateStateVarsOfChildByElmtId(elmtId, {
                                commodity: item.commodity
                            });
                        }
                    }, { name: "AddCartButtonView" });
                }
                Row.pop();
                Column.pop();
                Row.pop();
            };
            this.forEachUpdateFunction(elmtId, this.recommendation.items, forEachItemGenFunction, (item: AiShoppingItem) => item.commodity.commodityId, false, false);
        }, ForEach);
        ForEach.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Divider.create();
            Divider.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(133:7)", "module_ai");
            Divider.color({ "id": -1, "type": -1, params: ['[module_base].color.line_gray'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
            Divider.margin({ top: 3, bottom: 10 });
        }, Divider);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Row.create();
            Row.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(137:7)", "module_ai");
            Row.width('100%');
        }, Row);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Text.create('已选商品合计');
            Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(138:9)", "module_ai");
            Text.fontSize(13);
            Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color_666'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
        }, Text);
        Text.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Blank.create();
            Blank.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(141:9)", "module_ai");
        }, Blank);
        Blank.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Text.create(`¥${this.recommendation.totalPrice.toFixed(2)}`);
            Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(142:9)", "module_ai");
            Text.fontSize(19);
            Text.fontWeight(FontWeight.Bold);
            Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.red_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
        }, Text);
        Text.pop();
        Row.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Button.createWithLabel(`一键加购${this.recommendation.selectedItems().length}件商品`);
            Button.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(149:7)", "module_ai");
            Button.width('100%');
            Button.height(42);
            Button.fontSize(15);
            Button.fontColor(Color.White);
            Button.backgroundColor({ "id": -1, "type": -1, params: ['[module_base].color.green_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
            Button.borderRadius(21);
            Button.margin({ top: 12 });
            Button.enabled(this.recommendation.selectedItems().length > 0);
            Button.opacity(this.recommendation.selectedItems().length > 0 ? 1 : 0.45);
            Button.onClick(() => {
                this.addSelectedCommodities();
            });
        }, Button);
        Button.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            If.create();
            if (this.recommendation.added) {
                this.ifElseBranchUpdateFunction(0, () => {
                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                        Row.create();
                        Row.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(164:9)", "module_ai");
                        Row.width('100%');
                        Row.margin({ top: 9 });
                    }, Row);
                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                        Text.create('已同步到购物车');
                        Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(165:11)", "module_ai");
                        Text.fontSize(12);
                        Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.green_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                    }, Text);
                    Text.pop();
                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                        Blank.create();
                        Blank.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(168:11)", "module_ai");
                    }, Blank);
                    Blank.pop();
                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                        Text.create('去购物车结算');
                        Text.debugLine("module_ai/src/main/ets/view/AiRecommendationView.ets(169:11)", "module_ai");
                        Text.fontSize(13);
                        Text.fontWeight(FontWeight.Medium);
                        Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.green_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                        Text.padding({ left: 8, right: 2, top: 6, bottom: 6 });
                        Text.onClick(() => {
                            AppRouter.toCartPage();
                        });
                    }, Text);
                    Text.pop();
                    Row.pop();
                });
            }
            else {
                this.ifElseBranchUpdateFunction(1, () => {
                });
            }
        }, If);
        If.pop();
        Column.pop();
    }
    rerender() {
        this.updateDirtyElements();
    }
}
