import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { MoneyUtils } from 'module_base/src/main/ets/utils/MoneyUtils';
import { AiMealPlan, AiRecommendation, AiReply, AiShoppingItem } from '../bean/AiAssistantBean';
import { AiLlmClient } from './AiLlmClient';
import { AiMockData } from './AiMockData';

/**
 * 买菜助手：优先调用大模型生成结构化推荐，未配置或请求失败时回退到本地规则。
 * 无论走哪条路径，商品价格、库存和加购动作都以本地商品仓库为准。
 */
export class AiAssistantService {
  private llmClient: AiLlmClient = new AiLlmClient();

  /** 页面使用：商品知识问答直接本地回答，其余走菜谱推荐 */
  async replyAsync(input: string, commodity: Commodity | null): Promise<AiReply> {
    let commodityAnswer = this.answerCommodityQuestion(input, commodity);
    let reply = new AiReply();
    if (commodityAnswer.length > 0) {
      reply.content = commodityAnswer;
      reply.commodity = commodity;
      reply.quickQuestions = ['这款怎么保存更新鲜？', '孕妇可以吃吗？', '有什么简单好吃的做法？'];
      return reply;
    }
    reply.content = '根据你的需求，推荐下面这份买菜方案：';
    reply.recommendation = await this.recommendAsync(input);
    reply.quickQuestions = ['换一份更清淡的菜谱', '预算再低一点', '推荐一份40元以内的早餐'];
    return reply;
  }

  /** 大模型优先，失败静默回退本地规则 */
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

  /**
   * 商品知识问答：命中孕妇能不能吃、保存、做法等问题时，直接用仓库里的商品信息回答。
   * 未命中返回空字符串，交给菜谱推荐处理。
   */
  private answerCommodityQuestion(input: string, commodity: Commodity | null): string {
    if (commodity === null) {
      return '';
    }
    //菜谱类需求优先走买菜推荐，避免“家常菜的做法”被当商品做法回答
    if (input.indexOf('菜谱') >= 0 || input.indexOf('家常菜') >= 0 ||
      input.indexOf('一周') >= 0 || input.indexOf('食材') >= 0) {
      return '';
    }
    let name = commodity.commodityName;
    let advice = '';
    if (input.indexOf('孕妇') >= 0 || input.indexOf('能吃') >= 0 || input.indexOf('可以吃') >= 0) {
      advice = `${name}可以适量食用，建议每次一小份，吃之前清洗干净；孕期如有血糖或过敏问题，请先咨询医生。`;
    } else if (input.indexOf('几天') >= 0 || input.indexOf('保存') >= 0 || input.indexOf('保质') >= 0) {
      advice = `${name}建议冷藏保存，2—3天内吃完风味最佳；吃之前再清洗，避免久放影响口感。`;
    } else if (input.indexOf('做法') >= 0 || input.indexOf('怎么吃') >= 0 || input.indexOf('好吃') >= 0) {
      advice = `${name}洗净即可直接食用；也可以冷藏后享用，或搭配酸奶、沙拉，口感更清爽。`;
    } else {
      return '';
    }
    let price = `¥${MoneyUtils.formattedAmount(commodity.price)}`;
    if (commodity.oldPrice > commodity.price) {
      price += `（原价¥${MoneyUtils.formattedAmount(commodity.oldPrice)}）`;
    }
    return `${advice}\n\n商品亮点\n· ${commodity.commoditySubName}\n· 产地直采，新鲜到货\n基本信息\n· 规格：${commodity.commoditySpec}/${commodity.commodityUnit}\n· 售价：${price}\n· 库存：${commodity.hasStock ? '现货充足' : '暂时缺货'}`;
  }

  private selectPlan(input: string): AiMealPlan {
    let plans = AiMockData.getMealPlans();
    let planId = 'light';
    if (input.indexOf('早餐') >= 0) {
      planId = 'breakfast';
    } else if (input.indexOf('鸡汤') >= 0 || input.indexOf('煲汤') >= 0 || input.indexOf('汤') >= 0) {
      planId = 'chicken_soup';
    } else if (input.indexOf('虾') >= 0 || input.indexOf('海鲜') >= 0 || input.indexOf('鱼') >= 0) {
      planId = 'seafood';
    } else if (input.indexOf('牛') >= 0 || input.indexOf('土豆') >= 0 || input.indexOf('炖') >= 0) {
      planId = 'beef';
    } else if (input.indexOf('面') >= 0) {
      planId = 'noodle';
    } else if ((input.indexOf('番茄') >= 0 || input.indexOf('西红柿') >= 0) && input.indexOf('鸡蛋') >= 0) {
      planId = 'tomato_egg';
    } else if (input.indexOf('鸡') >= 0) {
      planId = 'chicken';
    } else if (input.indexOf('肉丝') >= 0 || input.indexOf('猪肉') >= 0 || input.indexOf('五花') >= 0) {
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
