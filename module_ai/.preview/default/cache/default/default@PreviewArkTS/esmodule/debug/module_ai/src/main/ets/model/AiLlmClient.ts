import http from "@ohos:net.http";
import type { Commodity } from "@bundle:com.weioule.hmos/module_base/ets/bean/ClassifyBean";
import { CommodityRepository } from "@bundle:com.weioule.hmos/module_base/ets/common/CommodityRepository";
import { AiRecommendation, AiShoppingItem } from "@bundle:com.weioule.hmos/module_ai/ets/bean/AiAssistantBean";
import { AiModelConfig } from "@bundle:com.weioule.hmos/module_ai/ets/model/AiModelConfig";
interface LlmRequestMessage {
    role: string;
    content: string;
}
interface LlmRequestBody {
    model: string;
    messages: LlmRequestMessage[];
    temperature: number;
    stream: boolean;
}
interface LlmResponseMessage {
    content?: string;
}
interface LlmResponseChoice {
    message?: LlmResponseMessage;
}
interface LlmResponse {
    choices?: LlmResponseChoice[];
}
interface LlmPlanItem {
    commodityId?: string;
    amount?: string;
    optional?: boolean;
}
interface LlmPlan {
    title?: string;
    summary?: string;
    menu?: string[];
    items?: LlmPlanItem[];
}
/**
 * OpenAI 兼容接口的大模型客户端。
 * 只负责请求和结构化解析，商品价格、库存和加购动作仍以本地商品仓库为准。
 */
export class AiLlmClient {
    async recommend(input: string): Promise<AiRecommendation | null> {
        if (!AiModelConfig.isConfigured()) {
            return null;
        }
        let httpRequest = http.createHttp();
        try {
            let body: LlmRequestBody = {
                model: AiModelConfig.MODEL,
                messages: [
                    { role: 'system', content: this.buildSystemPrompt() },
                    { role: 'user', content: input }
                ],
                temperature: 0.5,
                stream: false
            };
            let header: Record<string, string> = {
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${AiModelConfig.API_KEY}`
            };
            let options: http.HttpRequestOptions = {
                method: http.RequestMethod.POST,
                header: header,
                extraData: JSON.stringify(body),
                expectDataType: http.HttpDataType.STRING,
                connectTimeout: 15000,
                readTimeout: AiModelConfig.TIMEOUT_MS
            };
            let response = await httpRequest.request(`${AiModelConfig.BASE_URL}/chat/completions`, options);
            if (response.responseCode !== 200) {
                console.error(`[AiLlmClient] http ${response.responseCode}`);
                return null;
            }
            let content = this.readContent(response.result as string);
            if (content.length === 0) {
                return null;
            }
            return this.parseRecommendation(content);
        }
        catch (error) {
            console.error(`[AiLlmClient] request failed: ${JSON.stringify(error)}`);
            return null;
        }
        finally {
            httpRequest.destroy();
        }
    }
    /** 把商品池写进系统提示，模型只能从真实商品中选择 */
    private buildSystemPrompt(): string {
        let lines: string[] = [
            '你是叮咚买菜的 AI 饮食管家，根据用户的人数、预算、口味和家里已有食材推荐菜谱，并给出可直接购买的食材清单。',
            '只能从下面的商品池中选择，commodityId 必须原样返回，禁止编造商品或价格：',
            'commodityId|商品名|规格|单价'
        ];
        let commodities: Commodity[] = CommodityRepository.getAll();
        for (let i = 0; i < commodities.length; i++) {
            let commodity = commodities[i];
            if (!commodity.hasStock) {
                continue;
            }
            lines.push(`${commodity.commodityId}|${commodity.commodityName}|${commodity.commoditySpec}|${commodity.price}元`);
        }
        lines.push('输出要求：只返回一个 JSON 对象，不要 markdown 代码块，不要任何额外解释。');
        lines.push('JSON 结构：{"title":"方案标题","summary":"说明人数、口味和预算如何满足",' +
            '"menu":["菜名1","菜名2"],"items":[{"commodityId":"goods_xxx","amount":"番茄2个","optional":false}]}');
        lines.push('规则：menu 2—4 道菜；items 5—10 个；optional 表示可有可无的辅料；不要输出价格字段，价格由系统计算。');
        lines.push('用户说家里已有某食材时，不要重复推荐该主料，可以围绕它设计菜谱。');
        return lines.join('\n');
    }
    /** 兼容部分服务返回 markdown 代码块的情况 */
    private readContent(responseText: string): string {
        let response = JSON.parse(responseText) as LlmResponse;
        let choices = response.choices;
        if (choices === undefined || choices.length === 0 || choices[0].message === undefined) {
            return '';
        }
        let content = choices[0].message?.content;
        if (content === undefined) {
            return '';
        }
        return content.trim();
    }
    private parseRecommendation(content: string): AiRecommendation | null {
        let jsonText = this.extractJson(content);
        if (jsonText.length === 0) {
            return null;
        }
        let plan = JSON.parse(jsonText) as LlmPlan;
        let recommendation = new AiRecommendation();
        recommendation.title = plan.title === undefined || plan.title.length === 0 ? 'AI 为你搭配的买菜方案' : plan.title;
        recommendation.summary = plan.summary === undefined ? '' : plan.summary;
        recommendation.menu = plan.menu === undefined ? [] : plan.menu;
        let planItems = plan.items;
        if (planItems === undefined) {
            return null;
        }
        let usedIds: string[] = [];
        for (let i = 0; i < planItems.length; i++) {
            let planItem = planItems[i];
            let commodityId = planItem.commodityId;
            if (commodityId === undefined || usedIds.indexOf(commodityId) >= 0) {
                continue;
            }
            let commodity = CommodityRepository.getById(commodityId);
            if (commodity === null || !commodity.hasStock) {
                continue;
            }
            usedIds.push(commodityId);
            let item = new AiShoppingItem();
            item.commodity = commodity;
            item.amount = planItem.amount === undefined || planItem.amount.length === 0 ?
                `${commodity.commoditySpec}` : planItem.amount;
            item.optional = planItem.optional === true;
            recommendation.items.push(item);
        }
        if (recommendation.items.length === 0) {
            return null;
        }
        if (recommendation.summary.length === 0) {
            recommendation.summary = '已根据你的需求搭配菜谱和食材，可按家里已有的食材取消勾选。';
        }
        return recommendation;
    }
    private extractJson(content: string): string {
        let start = content.indexOf('{');
        let end = content.lastIndexOf('}');
        if (start < 0 || end <= start) {
            return '';
        }
        return content.substring(start, end + 1);
    }
}
