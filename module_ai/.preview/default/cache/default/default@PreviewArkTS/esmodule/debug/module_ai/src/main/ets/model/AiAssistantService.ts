import { CommodityRepository } from "@bundle:com.weioule.hmos/module_base/ets/common/CommodityRepository";
import { AiRecommendation, AiShoppingItem } from "@bundle:com.weioule.hmos/module_ai/ets/bean/AiAssistantBean";
import type { AiMealPlan } from "@bundle:com.weioule.hmos/module_ai/ets/bean/AiAssistantBean";
import { AiLlmClient } from "@bundle:com.weioule.hmos/module_ai/ets/model/AiLlmClient";
import { AiMockData } from "@bundle:com.weioule.hmos/module_ai/ets/model/AiMockData";
/**
 * 买菜助手：优先调用大模型生成结构化推荐，未配置或请求失败时回退到本地规则。
 * 无论走哪条路径，商品价格、库存和加购动作都以本地商品仓库为准。
 */
export class AiAssistantService {
    private llmClient: AiLlmClient = new AiLlmClient();
    /** 页面使用：大模型优先，失败静默回退本地规则 */
    async recommendAsync(input: string): Promise<AiRecommendation> {
        let remote = await this.llmClient.recommend(input);
        if (remote !== null) {
            return remote;
        }
        return this.recommend(input);
    }
    /** 本地规则推荐，无网络或无 Key 时使用 */
    recommend(input: string): AiRecommendation {
        let plan = this.selectPlan(input);
        let recommendation = new AiRecommendation();
        recommendation.title = plan.title;
        recommendation.menu = plan.menu.slice();
        let people = this.readPeople(input);
        let budget = this.readBudget(input);
        for (let i = 0; i < plan.ingredients.length; i++) {
            let ingredient = plan.ingredients[i];
            let commodity = CommodityRepository.getById(ingredient.commodityId);
            if (commodity === null || !commodity.hasStock) {
                continue;
            }
            let item = new AiShoppingItem();
            item.commodity = commodity;
            item.amount = ingredient.amount;
            item.optional = ingredient.optional;
            recommendation.items.push(item);
        }
        let removedOptional = false;
        if (budget > 0) {
            for (let i = recommendation.items.length - 1; i >= 0 && recommendation.totalPrice > budget; i--) {
                if (recommendation.items[i].optional) {
                    recommendation.items.splice(i, 1);
                    removedOptional = true;
                }
            }
        }
        let scene = `${people}人份 · ${plan.description}`;
        if (budget > 0) {
            scene += ` 预算约${budget}元。`;
            if (removedOptional) {
                scene += ' 已优先精简可选食材。';
            }
            if (recommendation.totalPrice > budget) {
                scene += ' 基础食材仍略超预算，可取消不需要的商品。';
            }
        }
        recommendation.summary = scene;
        return recommendation;
    }
    private selectPlan(input: string): AiMealPlan {
        let plans = AiMockData.getMealPlans();
        let planId = 'light';
        if (input.indexOf('早餐') >= 0) {
            planId = 'breakfast';
        }
        else if (input.indexOf('鸡汤') >= 0 || input.indexOf('煲汤') >= 0 || input.indexOf('汤') >= 0) {
            planId = 'chicken_soup';
        }
        else if (input.indexOf('虾') >= 0 || input.indexOf('海鲜') >= 0 || input.indexOf('鱼') >= 0) {
            planId = 'seafood';
        }
        else if (input.indexOf('牛') >= 0 || input.indexOf('土豆') >= 0 || input.indexOf('炖') >= 0) {
            planId = 'beef';
        }
        else if (input.indexOf('面') >= 0) {
            planId = 'noodle';
        }
        else if ((input.indexOf('番茄') >= 0 || input.indexOf('西红柿') >= 0) && input.indexOf('鸡蛋') >= 0) {
            planId = 'tomato_egg';
        }
        else if (input.indexOf('鸡') >= 0) {
            planId = 'chicken';
        }
        else if (input.indexOf('肉丝') >= 0 || input.indexOf('猪肉') >= 0 || input.indexOf('五花') >= 0) {
            planId = input.indexOf('不要猪肉') >= 0 || input.indexOf('不吃猪肉') >= 0 ? 'light' : 'pork';
        }
        for (let i = 0; i < plans.length; i++) {
            if (plans[i].id === planId) {
                return plans[i];
            }
        }
        return plans[0];
    }
    private readPeople(input: string): number {
        let match = input.match(/(\d+)\s*(?:人|口)/);
        if (match !== null && match.length > 1) {
            return Number(match[1]);
        }
        return 2;
    }
    private readBudget(input: string): number {
        let match = input.match(/(\d+(?:\.\d+)?)\s*元/);
        if (match !== null && match.length > 1) {
            return Number(match[1]);
        }
        return 0;
    }
}
