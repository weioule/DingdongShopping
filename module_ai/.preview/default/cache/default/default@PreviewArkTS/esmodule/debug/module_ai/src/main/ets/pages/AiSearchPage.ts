if (!("finalizeConstruction" in ViewPU.prototype)) {
    Reflect.set(ViewPU.prototype, "finalizeConstruction", () => { });
}
interface AiSearchPage_Params {
    aiSearchShow?: boolean;
    inputText?: string;
    messages?: AiChatMessage[];
    isReplying?: boolean;
    assistantService?: AiAssistantService;
    listScroller?: Scroller;
    messageSequence?: number;
    quickPrompts?: string[];
}
import { MyApp } from "@bundle:com.weioule.hmos/module_base/ets/common/Application";
import { StatusBarContentColor, StatusBarUtils } from "@bundle:com.weioule.hmos/module_base/ets/utils/StatusBarUtils";
import { AiChatMessage } from "@bundle:com.weioule.hmos/module_ai/ets/bean/AiAssistantBean";
import { AiAssistantService } from "@bundle:com.weioule.hmos/module_ai/ets/model/AiAssistantService";
import { AiRecommendationView } from "@bundle:com.weioule.hmos/module_ai/ets/view/AiRecommendationView";
export class AiSearchPage extends ViewPU {
    constructor(parent, params, __localStorage, elmtId = -1, paramsLambda = undefined, extraInfo) {
        super(parent, __localStorage, elmtId, extraInfo);
        if (typeof paramsLambda === "function") {
            this.paramsGenerator_ = paramsLambda;
        }
        this.__aiSearchShow = new SynchedPropertySimpleOneWayPU(params.aiSearchShow, this, "aiSearchShow");
        this.__inputText = new ObservedPropertySimplePU('', this, "inputText");
        this.__messages = new ObservedPropertyObjectPU([], this, "messages");
        this.__isReplying = new ObservedPropertySimplePU(false, this, "isReplying");
        this.assistantService = new AiAssistantService();
        this.listScroller = new Scroller();
        this.messageSequence = 0;
        this.quickPrompts = [
            '两个人，50元预算，不吃辣，推荐两菜一汤',
            '我想喝鸡汤，帮我买齐食材',
            '家里有鸡蛋和番茄，能做什么？',
            '推荐一份40元以内的早餐'
        ];
        this.setInitiallyProvidedValue(params);
        this.declareWatch("aiSearchShow", this.customShow);
        this.finalizeConstruction();
    }
    setInitiallyProvidedValue(params: AiSearchPage_Params) {
        if (params.aiSearchShow === undefined) {
            this.__aiSearchShow.set(false);
        }
        if (params.inputText !== undefined) {
            this.inputText = params.inputText;
        }
        if (params.messages !== undefined) {
            this.messages = params.messages;
        }
        if (params.isReplying !== undefined) {
            this.isReplying = params.isReplying;
        }
        if (params.assistantService !== undefined) {
            this.assistantService = params.assistantService;
        }
        if (params.listScroller !== undefined) {
            this.listScroller = params.listScroller;
        }
        if (params.messageSequence !== undefined) {
            this.messageSequence = params.messageSequence;
        }
        if (params.quickPrompts !== undefined) {
            this.quickPrompts = params.quickPrompts;
        }
    }
    updateStateVars(params: AiSearchPage_Params) {
        this.__aiSearchShow.reset(params.aiSearchShow);
    }
    purgeVariableDependenciesOnElmtId(rmElmtId) {
        this.__aiSearchShow.purgeDependencyOnElmtId(rmElmtId);
        this.__inputText.purgeDependencyOnElmtId(rmElmtId);
        this.__messages.purgeDependencyOnElmtId(rmElmtId);
        this.__isReplying.purgeDependencyOnElmtId(rmElmtId);
    }
    aboutToBeDeleted() {
        this.__aiSearchShow.aboutToBeDeleted();
        this.__inputText.aboutToBeDeleted();
        this.__messages.aboutToBeDeleted();
        this.__isReplying.aboutToBeDeleted();
        SubscriberManager.Get().delete(this.id__());
        this.aboutToBeDeletedInternal();
    }
    private __aiSearchShow: SynchedPropertySimpleOneWayPU<boolean>;
    get aiSearchShow() {
        return this.__aiSearchShow.get();
    }
    set aiSearchShow(newValue: boolean) {
        this.__aiSearchShow.set(newValue);
    }
    private __inputText: ObservedPropertySimplePU<string>;
    get inputText() {
        return this.__inputText.get();
    }
    set inputText(newValue: string) {
        this.__inputText.set(newValue);
    }
    private __messages: ObservedPropertyObjectPU<AiChatMessage[]>;
    get messages() {
        return this.__messages.get();
    }
    set messages(newValue: AiChatMessage[]) {
        this.__messages.set(newValue);
    }
    private __isReplying: ObservedPropertySimplePU<boolean>;
    get isReplying() {
        return this.__isReplying.get();
    }
    set isReplying(newValue: boolean) {
        this.__isReplying.set(newValue);
    }
    private assistantService: AiAssistantService;
    private listScroller: Scroller;
    private messageSequence: number;
    private quickPrompts: string[];
    aboutToAppear(): void {
        if (this.messages.length === 0) {
            let welcome = this.createMessage(false, '你好，我是叮咚AI饮食管家。告诉我人数、预算和口味，我帮你安排菜谱，并把需要的食材加入购物车。');
            this.messages = [welcome];
        }
    }
    customShow(): void {
        if (this.aiSearchShow) {
            StatusBarUtils.setActivePage('ai');
            StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK, '#00000000', 'ai');
            this.scrollToBottom();
        }
    }
    private createMessage(fromUser: boolean, content: string): AiChatMessage {
        let message = new AiChatMessage();
        this.messageSequence++;
        message.id = `ai_message_${this.messageSequence}`;
        message.fromUser = fromUser;
        message.content = content;
        return message;
    }
    private sendCurrentMessage(): void {
        let content = this.inputText.trim();
        if (content.length === 0) {
            return;
        }
        this.sendMessage(content);
    }
    private sendMessage(content: string): void {
        if (this.isReplying) {
            return;
        }
        // 先展示用户消息和 AI 思考占位，稍后再替换为正式回复
        let userMessage = this.createMessage(true, content);
        let typingMessage = this.createMessage(false, '正在为你搭配菜谱…');
        typingMessage.typing = true;
        this.messages = this.messages.concat([userMessage, typingMessage]);
        this.inputText = '';
        this.isReplying = true;
        this.scrollToBottom();
        // 保留最短思考时间，避免本地回退时转圈一闪而过
        setTimeout(() => {
            this.assistantService.recommendAsync(content).then((recommendation) => {
                let answer = this.createMessage(false, '根据你的需求，推荐下面这份买菜方案：');
                answer.recommendation = recommendation;
                this.replaceTypingMessage(typingMessage.id, answer);
            });
        }, 500);
    }
    private replaceTypingMessage(typingId: string, answer: AiChatMessage): void {
        let nextMessages: AiChatMessage[] = [];
        for (let i = 0; i < this.messages.length; i++) {
            if (this.messages[i].id === typingId) {
                nextMessages.push(answer);
            }
            else {
                nextMessages.push(this.messages[i]);
            }
        }
        this.messages = nextMessages;
        this.isReplying = false;
        this.scrollToBottom();
    }
    /** 勾选和加购会改变推荐卡片内容，Key 需要同步变化才能触发 ForEach 重建 */
    private messageKey(message: AiChatMessage): string {
        let recommendation = message.recommendation;
        if (recommendation === null) {
            return message.id;
        }
        let states = '';
        for (let i = 0; i < recommendation.items.length; i++) {
            states += recommendation.items[i].selected ? '1' : '0';
        }
        return `${message.id}_${states}_${recommendation.added ? '1' : '0'}`;
    }
    private changeItemSelection(messageId: string, commodityId: string, selected: boolean): void {
        let nextMessages: AiChatMessage[] = [];
        for (let i = 0; i < this.messages.length; i++) {
            let message = this.messages[i];
            if (message.id !== messageId || message.recommendation === null) {
                nextMessages.push(message);
                continue;
            }
            let nextMessage = message.clone();
            let recommendation = nextMessage.recommendation;
            if (recommendation === null) {
                nextMessages.push(message);
                continue;
            }
            for (let j = 0; j < recommendation.items.length; j++) {
                let item = recommendation.items[j];
                if (item.commodity.commodityId === commodityId) {
                    item.selected = selected;
                    break;
                }
            }
            nextMessages.push(nextMessage);
        }
        this.messages = nextMessages;
    }
    private markAdded(messageId: string, count: number): void {
        let nextMessages: AiChatMessage[] = [];
        for (let i = 0; i < this.messages.length; i++) {
            let message = this.messages[i];
            if (message.id === messageId && message.recommendation !== null) {
                let nextMessage = message.clone();
                let recommendation = nextMessage.recommendation;
                if (recommendation !== null) {
                    recommendation.added = true;
                }
                nextMessages.push(nextMessage);
            }
            else {
                nextMessages.push(message);
            }
        }
        let confirmation = this.createMessage(false, `已把${count}件商品加入购物车，数量和底部购物车角标已同步。你可以继续调整菜谱，或去购物车结算。`);
        this.messages = nextMessages.concat([confirmation]);
        this.scrollToBottom();
    }
    private scrollToBottom(): void {
        setTimeout(() => {
            this.listScroller.scrollEdge(Edge.Bottom);
        }, 60);
    }
    initialRender() {
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Column.create();
            Column.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(163:5)", "module_ai");
            Column.width('100%');
            Column.height('100%');
            Column.backgroundColor({ "id": -1, "type": -1, params: ['[module_base].color.bg_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
        }, Column);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            // 标题栏独占状态栏占位，避免根容器重复 padding
            Row.create();
            Row.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(165:7)", "module_ai");
            // 标题栏独占状态栏占位，避免根容器重复 padding
            Row.width('100%');
            // 标题栏独占状态栏占位，避免根容器重复 padding
            Row.padding({
                top: MyApp.Size.statusBar + 8,
                bottom: 13,
                left: 15,
                right: 15
            });
            // 标题栏独占状态栏占位，避免根容器重复 padding
            Row.backgroundColor(Color.White);
        }, Row);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Stack.create();
            Stack.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(166:9)", "module_ai");
            Stack.width(36);
            Stack.height(36);
            Stack.borderRadius(18);
            Stack.backgroundColor({ "id": -1, "type": -1, params: ['[module_base].color.green_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
        }, Stack);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Text.create('AI');
            Text.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(167:11)", "module_ai");
            Text.fontSize(14);
            Text.fontWeight(FontWeight.Bold);
            Text.fontColor(Color.White);
        }, Text);
        Text.pop();
        Stack.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Column.create();
            Column.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(177:9)", "module_ai");
            Column.alignItems(HorizontalAlign.Start);
            Column.margin({ left: 10 });
        }, Column);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Text.create('叮咚AI饮食管家');
            Text.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(178:11)", "module_ai");
            Text.fontSize(19);
            Text.fontWeight(FontWeight.Bold);
            Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
        }, Text);
        Text.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Text.create('聊几句，菜谱和食材一起准备好');
            Text.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(182:11)", "module_ai");
            Text.fontSize(11);
            Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color_666'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
            Text.margin({ top: 3 });
        }, Text);
        Text.pop();
        Column.pop();
        // 标题栏独占状态栏占位，避免根容器重复 padding
        Row.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            List.create({ scroller: this.listScroller });
            List.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(199:7)", "module_ai");
            List.layoutWeight(1);
            List.width('100%');
            List.padding({ left: 12, right: 12 });
            List.scrollBar(BarState.Off);
            List.edgeEffect(EdgeEffect.Spring);
        }, List);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            ForEach.create();
            const forEachItemGenFunction = _item => {
                const message = _item;
                {
                    const itemCreation = (elmtId, isInitialRender) => {
                        ViewStackProcessor.StartGetAccessRecordingFor(elmtId);
                        ListItem.create(deepRenderFunction, true);
                        if (!isInitialRender) {
                            ListItem.pop();
                        }
                        ViewStackProcessor.StopGetAccessRecording();
                    };
                    const itemCreation2 = (elmtId, isInitialRender) => {
                        ListItem.create(deepRenderFunction, true);
                        ListItem.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(201:11)", "module_ai");
                    };
                    const deepRenderFunction = (elmtId, isInitialRender) => {
                        itemCreation(elmtId, isInitialRender);
                        this.observeComponentCreation2((elmtId, isInitialRender) => {
                            If.create();
                            if (message.fromUser) {
                                this.ifElseBranchUpdateFunction(0, () => {
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        Row.create();
                                        Row.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(203:15)", "module_ai");
                                        Row.width('100%');
                                        Row.margin({ top: 13 });
                                    }, Row);
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        Blank.create();
                                        Blank.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(204:17)", "module_ai");
                                    }, Blank);
                                    Blank.pop();
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        Text.create(message.content);
                                        Text.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(205:17)", "module_ai");
                                        Text.fontSize(14);
                                        Text.lineHeight(21);
                                        Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                        Text.padding({ left: 13, right: 13, top: 10, bottom: 10 });
                                        Text.backgroundColor({ "id": -1, "type": -1, params: ['[module_base].color.ai_light_green'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                        Text.borderRadius({ topLeft: 14, topRight: 3, bottomLeft: 14, bottomRight: 14 });
                                        Text.constraintSize({ maxWidth: '82%' });
                                    }, Text);
                                    Text.pop();
                                    Row.pop();
                                });
                            }
                            else {
                                this.ifElseBranchUpdateFunction(1, () => {
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        Row.create();
                                        Row.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(217:15)", "module_ai");
                                        Row.width('100%');
                                        Row.alignItems(VerticalAlign.Top);
                                        Row.margin({ top: 13 });
                                    }, Row);
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        Stack.create();
                                        Stack.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(218:17)", "module_ai");
                                        Stack.width(28);
                                        Stack.height(28);
                                        Stack.borderRadius(14);
                                        Stack.backgroundColor({ "id": -1, "type": -1, params: ['[module_base].color.green_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                        Stack.margin({ right: 8 });
                                    }, Stack);
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        Text.create('AI');
                                        Text.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(219:19)", "module_ai");
                                        Text.fontSize(10);
                                        Text.fontWeight(FontWeight.Bold);
                                        Text.fontColor(Color.White);
                                    }, Text);
                                    Text.pop();
                                    Stack.pop();
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        Column.create();
                                        Column.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(230:17)", "module_ai");
                                        Column.layoutWeight(1);
                                        Column.alignItems(HorizontalAlign.Start);
                                    }, Column);
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        If.create();
                                        if (message.typing) {
                                            this.ifElseBranchUpdateFunction(0, () => {
                                                this.observeComponentCreation2((elmtId, isInitialRender) => {
                                                    Row.create();
                                                    Row.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(232:21)", "module_ai");
                                                }, Row);
                                                this.observeComponentCreation2((elmtId, isInitialRender) => {
                                                    LoadingProgress.create();
                                                    LoadingProgress.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(233:23)", "module_ai");
                                                    LoadingProgress.width(16);
                                                    LoadingProgress.height(16);
                                                    LoadingProgress.color({ "id": -1, "type": -1, params: ['[module_base].color.green_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                                }, LoadingProgress);
                                                this.observeComponentCreation2((elmtId, isInitialRender) => {
                                                    Text.create(message.content);
                                                    Text.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(237:23)", "module_ai");
                                                    Text.fontSize(13);
                                                    Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color_666'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                                    Text.margin({ left: 6 });
                                                }, Text);
                                                Text.pop();
                                                Row.pop();
                                            });
                                        }
                                        else {
                                            this.ifElseBranchUpdateFunction(1, () => {
                                                this.observeComponentCreation2((elmtId, isInitialRender) => {
                                                    Text.create(message.content);
                                                    Text.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(243:21)", "module_ai");
                                                    Text.fontSize(14);
                                                    Text.lineHeight(21);
                                                    Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                                    Text.width('100%');
                                                }, Text);
                                                Text.pop();
                                            });
                                        }
                                    }, If);
                                    If.pop();
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        If.create();
                                        if (message.recommendation !== null) {
                                            this.ifElseBranchUpdateFunction(0, () => {
                                                this.observeComponentCreation2((elmtId, isInitialRender) => {
                                                    __Common__.create();
                                                    __Common__.margin({ top: 10 });
                                                }, __Common__);
                                                {
                                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                                        if (isInitialRender) {
                                                            let componentCall = new AiRecommendationView(this, {
                                                                recommendation: message.recommendation,
                                                                messageId: message.id,
                                                                onToggleItem: (id: string, commodityId: string, selected: boolean) => {
                                                                    this.changeItemSelection(id, commodityId, selected);
                                                                },
                                                                onAdded: (id: string, count: number) => {
                                                                    this.markAdded(id, count);
                                                                }
                                                            }, undefined, elmtId, () => { }, { page: "module_ai/src/main/ets/pages/AiSearchPage.ets", line: 250, col: 21 });
                                                            ViewPU.create(componentCall);
                                                            let paramsLambda = () => {
                                                                return {
                                                                    recommendation: message.recommendation,
                                                                    messageId: message.id,
                                                                    onToggleItem: (id: string, commodityId: string, selected: boolean) => {
                                                                        this.changeItemSelection(id, commodityId, selected);
                                                                    },
                                                                    onAdded: (id: string, count: number) => {
                                                                        this.markAdded(id, count);
                                                                    }
                                                                };
                                                            };
                                                            componentCall.paramsGenerator_ = paramsLambda;
                                                        }
                                                        else {
                                                            this.updateStateVarsOfChildByElmtId(elmtId, {
                                                                recommendation: message.recommendation,
                                                                messageId: message.id
                                                            });
                                                        }
                                                    }, { name: "AiRecommendationView" });
                                                }
                                                __Common__.pop();
                                            });
                                        }
                                        else {
                                            this.ifElseBranchUpdateFunction(1, () => {
                                            });
                                        }
                                    }, If);
                                    If.pop();
                                    Column.pop();
                                    Row.pop();
                                });
                            }
                        }, If);
                        If.pop();
                        ListItem.pop();
                    };
                    this.observeComponentCreation2(itemCreation2, ListItem);
                    ListItem.pop();
                }
            };
            this.forEachUpdateFunction(elmtId, this.messages, forEachItemGenFunction, (message: AiChatMessage) => this.messageKey(message), false, false);
        }, ForEach);
        ForEach.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            If.create();
            if (this.messages.length === 1) {
                this.ifElseBranchUpdateFunction(0, () => {
                    {
                        const itemCreation = (elmtId, isInitialRender) => {
                            ViewStackProcessor.StartGetAccessRecordingFor(elmtId);
                            ListItem.create(deepRenderFunction, true);
                            if (!isInitialRender) {
                                ListItem.pop();
                            }
                            ViewStackProcessor.StopGetAccessRecording();
                        };
                        const itemCreation2 = (elmtId, isInitialRender) => {
                            ListItem.create(deepRenderFunction, true);
                            ListItem.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(274:11)", "module_ai");
                        };
                        const deepRenderFunction = (elmtId, isInitialRender) => {
                            itemCreation(elmtId, isInitialRender);
                            this.observeComponentCreation2((elmtId, isInitialRender) => {
                                Column.create();
                                Column.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(275:13)", "module_ai");
                                Column.width('100%');
                                Column.alignItems(HorizontalAlign.Start);
                            }, Column);
                            this.observeComponentCreation2((elmtId, isInitialRender) => {
                                Text.create('试试这样问我');
                                Text.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(276:15)", "module_ai");
                                Text.fontSize(13);
                                Text.fontWeight(FontWeight.Medium);
                                Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color_666'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                Text.margin({ top: 20, bottom: 9 });
                            }, Text);
                            Text.pop();
                            this.observeComponentCreation2((elmtId, isInitialRender) => {
                                ForEach.create();
                                const forEachItemGenFunction = _item => {
                                    const prompt = _item;
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        Row.create();
                                        Row.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(282:17)", "module_ai");
                                        Row.width('100%');
                                        Row.padding(12);
                                        Row.margin({ bottom: 8 });
                                        Row.backgroundColor(Color.White);
                                        Row.borderRadius(10);
                                        Row.onClick(() => {
                                            this.sendMessage(prompt);
                                        });
                                    }, Row);
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        Text.create(prompt);
                                        Text.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(283:19)", "module_ai");
                                        Text.fontSize(13);
                                        Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                        Text.layoutWeight(1);
                                    }, Text);
                                    Text.pop();
                                    this.observeComponentCreation2((elmtId, isInitialRender) => {
                                        Text.create('›');
                                        Text.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(287:19)", "module_ai");
                                        Text.fontSize(20);
                                        Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.green_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                        Text.margin({ left: 8 });
                                    }, Text);
                                    Text.pop();
                                    Row.pop();
                                };
                                this.forEachUpdateFunction(elmtId, this.quickPrompts, forEachItemGenFunction, (prompt: string) => prompt, false, false);
                            }, ForEach);
                            ForEach.pop();
                            this.observeComponentCreation2((elmtId, isInitialRender) => {
                                Text.create('当前为本地智能推荐，商品价格以购物车内展示为准');
                                Text.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(301:15)", "module_ai");
                                Text.fontSize(10);
                                Text.fontColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color_999'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
                                Text.margin({ top: 4, bottom: 8 });
                            }, Text);
                            Text.pop();
                            Column.pop();
                            ListItem.pop();
                        };
                        this.observeComponentCreation2(itemCreation2, ListItem);
                        ListItem.pop();
                    }
                });
            }
            else {
                this.ifElseBranchUpdateFunction(1, () => {
                });
            }
        }, If);
        If.pop();
        {
            const itemCreation = (elmtId, isInitialRender) => {
                ViewStackProcessor.StartGetAccessRecordingFor(elmtId);
                ListItem.create(deepRenderFunction, true);
                if (!isInitialRender) {
                    ListItem.pop();
                }
                ViewStackProcessor.StopGetAccessRecording();
            };
            const itemCreation2 = (elmtId, isInitialRender) => {
                ListItem.create(deepRenderFunction, true);
                ListItem.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(311:9)", "module_ai");
            };
            const deepRenderFunction = (elmtId, isInitialRender) => {
                itemCreation(elmtId, isInitialRender);
                this.observeComponentCreation2((elmtId, isInitialRender) => {
                    Column.create();
                    Column.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(312:11)", "module_ai");
                    Column.height(12);
                    Column.width('100%');
                }, Column);
                Column.pop();
                ListItem.pop();
            };
            this.observeComponentCreation2(itemCreation2, ListItem);
            ListItem.pop();
        }
        List.pop();
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Row.create();
            Row.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(321:7)", "module_ai");
            Row.width('100%');
            Row.padding({ left: 12, right: 12, top: 9, bottom: 9 });
            Row.backgroundColor(Color.White);
        }, Row);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            TextInput.create({ text: { value: this.inputText, changeEvent: newValue => { this.inputText = newValue; } }, placeholder: '输入人数、预算、口味或想吃的菜' });
            TextInput.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(322:9)", "module_ai");
            TextInput.layoutWeight(1);
            TextInput.height(42);
            TextInput.fontSize(14);
            TextInput.backgroundColor({ "id": -1, "type": -1, params: ['[module_base].color.white_f6'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
            TextInput.borderRadius(21);
            TextInput.padding({ left: 15, right: 10 });
            TextInput.placeholderColor({ "id": -1, "type": -1, params: ['[module_base].color.txt_color_999'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
            TextInput.onSubmit(() => {
                this.sendCurrentMessage();
            });
        }, TextInput);
        this.observeComponentCreation2((elmtId, isInitialRender) => {
            Button.createWithLabel('发送');
            Button.debugLine("module_ai/src/main/ets/pages/AiSearchPage.ets(334:9)", "module_ai");
            Button.width(66);
            Button.height(40);
            Button.fontSize(14);
            Button.fontColor(Color.White);
            Button.backgroundColor({ "id": -1, "type": -1, params: ['[module_base].color.green_color'], "bundleName": "com.weioule.hmos", "moduleName": "module_base" });
            Button.borderRadius(20);
            Button.margin({ left: 9 });
            Button.enabled(!this.isReplying && this.inputText.trim().length > 0);
            Button.opacity(!this.isReplying && this.inputText.trim().length > 0 ? 1 : 0.45);
            Button.onClick(() => {
                this.sendCurrentMessage();
            });
        }, Button);
        Button.pop();
        Row.pop();
        Column.pop();
    }
    rerender() {
        this.updateDirtyElements();
    }
    static getEntryName(): string {
        return "AiSearchPage";
    }
}
registerNamedRoute(() => new AiSearchPage(undefined, {}), "", { bundleName: "com.weioule.hmos", moduleName: "module_ai", pagePath: "pages/AiSearchPage", pageFullPath: "module_ai/src/main/ets/pages/AiSearchPage", integratedHsp: "false", moduleType: "sharedHsp" });
