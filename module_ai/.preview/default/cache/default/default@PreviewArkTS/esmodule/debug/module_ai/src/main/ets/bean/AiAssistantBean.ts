import { Commodity } from "@bundle:com.weioule.hmos/module_base/ets/bean/ClassifyBean";
/** 菜谱中的一个食材配置 */
export class AiPlanIngredient {
    commodityId: string = '';
    amount: string = '';
    optional: boolean = false;
    constructor(commodityId: string = '', amount: string = '', optional: boolean = false) {
        this.commodityId = commodityId;
        this.amount = amount;
        this.optional = optional;
    }
}
/** 本地预置菜谱组合 */
export class AiMealPlan {
    id: string = '';
    title: string = '';
    description: string = '';
    menu: string[] = [];
    ingredients: AiPlanIngredient[] = [];
}
/** 对话中可勾选和加购的商品 */
export class AiShoppingItem {
    commodity: Commodity = new Commodity();
    amount: string = '';
    optional: boolean = false;
    selected: boolean = true;
    clone(): AiShoppingItem {
        let item = new AiShoppingItem();
        item.commodity = this.commodity;
        item.amount = this.amount;
        item.optional = this.optional;
        item.selected = this.selected;
        return item;
    }
}
/** AI 返回的结构化买菜建议 */
export class AiRecommendation {
    title: string = '';
    summary: string = '';
    menu: string[] = [];
    items: AiShoppingItem[] = [];
    added: boolean = false;
    get totalPrice(): number {
        let total = 0;
        for (let i = 0; i < this.items.length; i++) {
            if (this.items[i].selected) {
                total += this.items[i].commodity.price;
            }
        }
        return total;
    }
    selectedItems(): AiShoppingItem[] {
        let result: AiShoppingItem[] = [];
        for (let i = 0; i < this.items.length; i++) {
            if (this.items[i].selected) {
                result.push(this.items[i]);
            }
        }
        return result;
    }
    clone(): AiRecommendation {
        let recommendation = new AiRecommendation();
        recommendation.title = this.title;
        recommendation.summary = this.summary;
        recommendation.menu = this.menu.slice();
        recommendation.added = this.added;
        for (let i = 0; i < this.items.length; i++) {
            recommendation.items.push(this.items[i].clone());
        }
        return recommendation;
    }
}
/** 对话消息，推荐消息通过 recommendation 携带商品卡片 */
export class AiChatMessage {
    id: string = '';
    fromUser: boolean = false;
    content: string = '';
    /** 是否处于“AI 正在思考”的占位消息 */
    typing: boolean = false;
    recommendation: AiRecommendation | null = null;
    clone(): AiChatMessage {
        let message = new AiChatMessage();
        message.id = this.id;
        message.fromUser = this.fromUser;
        message.content = this.content;
        message.typing = this.typing;
        message.recommendation = this.recommendation === null ? null : this.recommendation.clone();
        return message;
    }
}
