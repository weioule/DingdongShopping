import { AiMealPlan, AiPlanIngredient } from "@bundle:com.weioule.hmos/module_ai/ets/bean/AiAssistantBean";
/** AI 第一版使用的本地菜谱数据，页面不直接硬编码商品或菜单。 */
export class AiMockData {
    static getMealPlans(): AiMealPlan[] {
        let plans: AiMealPlan[] = [];
        let light = AiMockData.plan('light', '清淡两菜一汤', '酸甜下饭、清爽少油，备菜和烹饪都比较简单。', ['番茄炒蛋', '清炒上海青', '冬瓜虾皮汤']);
        light.ingredients = [
            new AiPlanIngredient('goods_tomato', '番茄约500g'),
            new AiPlanIngredient('goods_egg', '鸡蛋3—4枚'),
            new AiPlanIngredient('goods_greens', '上海青约300g'),
            new AiPlanIngredient('goods_winter_melon', '冬瓜约400g'),
            new AiPlanIngredient('goods_shrimp_skin', '虾皮少许'),
            new AiPlanIngredient('goods_green_onion', '小葱少许', true)
        ];
        plans.push(light);
        let pork = AiMockData.plan('pork', '家常两菜一汤', '青椒肉丝搭配番茄炒蛋，再配一碗紫菜蛋花汤。', ['青椒肉丝', '番茄炒蛋', '紫菜蛋花汤']);
        pork.ingredients = [
            new AiPlanIngredient('goods_pork', '瘦肉丝约200g'),
            new AiPlanIngredient('goods_green_pepper', '青椒2个'),
            new AiPlanIngredient('goods_tomato', '番茄2个'),
            new AiPlanIngredient('goods_egg', '鸡蛋4枚'),
            new AiPlanIngredient('goods_seaweed', '紫菜少许'),
            new AiPlanIngredient('goods_green_onion', '小葱少许', true)
        ];
        plans.push(pork);
        let chicken = AiMockData.plan('chicken', '鸡肉时蔬套餐', '鸡肉搭配两种时蔬，营养均衡，适合家庭晚餐。', ['香菇鸡丁', '蒜蓉西兰花', '玉米胡萝卜汤']);
        chicken.ingredients = [
            new AiPlanIngredient('goods_chicken', '鸡腿肉丁约300g'),
            new AiPlanIngredient('goods_mushroom', '鲜香菇5朵'),
            new AiPlanIngredient('goods_broccoli', '西兰花半颗'),
            new AiPlanIngredient('goods_carrot', '胡萝卜1根'),
            new AiPlanIngredient('goods_corn', '甜玉米1根'),
            new AiPlanIngredient('goods_garlic', '蒜蓉少许', true),
            new AiPlanIngredient('goods_green_onion', '小葱少许', true)
        ];
        plans.push(chicken);
        let chickenSoup = AiMockData.plan('chicken_soup', '玉米胡萝卜鸡汤', '鸡腿肉搭配玉米和胡萝卜，汤味清甜，食材一锅备齐。', ['玉米胡萝卜鸡汤']);
        chickenSoup.ingredients = [
            new AiPlanIngredient('goods_chicken', '鸡腿肉丁约400g'),
            new AiPlanIngredient('goods_corn', '甜玉米1根'),
            new AiPlanIngredient('goods_carrot', '胡萝卜1根'),
            new AiPlanIngredient('goods_mushroom', '鲜香菇3朵', true),
            new AiPlanIngredient('goods_green_onion', '小葱少许', true)
        ];
        plans.push(chickenSoup);
        let tomatoEgg = AiMockData.plan('tomato_egg', '番茄鸡蛋快手餐', '利用现有的鸡蛋和番茄做主料，再补一份绿叶菜更均衡。', ['番茄炒蛋', '清炒上海青']);
        tomatoEgg.ingredients = [
            new AiPlanIngredient('goods_tomato', '番茄2个'),
            new AiPlanIngredient('goods_egg', '鸡蛋3枚'),
            new AiPlanIngredient('goods_greens', '上海青约300g'),
            new AiPlanIngredient('goods_green_onion', '小葱少许', true)
        ];
        plans.push(tomatoEgg);
        let breakfast = AiMockData.plan('breakfast', '元气早餐组合', '牛奶、吐司和鸡蛋提供基础能量，黄瓜可按需要勾选。', ['鲜牛奶', '鲜奶吐司', '水煮蛋', '水果黄瓜']);
        breakfast.ingredients = [
            new AiPlanIngredient('goods_milk', '鲜牛奶1盒'),
            new AiPlanIngredient('goods_toast', '吐司2片'),
            new AiPlanIngredient('goods_egg', '鸡蛋2枚'),
            new AiPlanIngredient('goods_cucumber', '水果黄瓜1根', true)
        ];
        plans.push(breakfast);
        let seafood = AiMockData.plan('seafood', '虾仁豆腐煲套餐', '鲜虾配嫩豆腐，再补一份绿叶菜，清淡又下饭。', ['虾仁豆腐煲', '清炒菠菜', '米饭']);
        seafood.ingredients = [
            new AiPlanIngredient('goods_shrimp', '基围虾约400g'),
            new AiPlanIngredient('goods_tofu', '内酯豆腐1盒'),
            new AiPlanIngredient('goods_spinach', '菠菜约300g'),
            new AiPlanIngredient('goods_egg', '鸡蛋1枚'),
            new AiPlanIngredient('goods_green_onion', '小葱少许', true),
            new AiPlanIngredient('goods_starch', '淀粉少许', true)
        ];
        plans.push(seafood);
        let beef = AiMockData.plan('beef', '土豆炖牛腩', '牛腩配土豆和胡萝卜慢炖，一锅出菜，适合家庭晚餐。', ['土豆炖牛腩', '清炒上海青']);
        beef.ingredients = [
            new AiPlanIngredient('goods_beef_brisket', '牛腩块约500g'),
            new AiPlanIngredient('goods_potato', '土豆2个'),
            new AiPlanIngredient('goods_carrot', '胡萝卜1根'),
            new AiPlanIngredient('goods_onion', '洋葱半个'),
            new AiPlanIngredient('goods_greens', '上海青约300g'),
            new AiPlanIngredient('goods_green_onion', '小葱少许', true)
        ];
        plans.push(beef);
        let noodle = AiMockData.plan('noodle', '番茄鸡蛋面', '番茄鸡蛋做浇头，配鲜面条，二十多分钟就能吃上。', ['番茄鸡蛋面']);
        noodle.ingredients = [
            new AiPlanIngredient('goods_noodles', '鲜面条400g'),
            new AiPlanIngredient('goods_tomato', '番茄2个'),
            new AiPlanIngredient('goods_egg', '鸡蛋2枚'),
            new AiPlanIngredient('goods_greens', '上海青约200g'),
            new AiPlanIngredient('goods_green_onion', '小葱少许', true)
        ];
        plans.push(noodle);
        return plans;
    }
    private static plan(id: string, title: string, description: string, menu: string[]): AiMealPlan {
        let plan = new AiMealPlan();
        plan.id = id;
        plan.title = title;
        plan.description = description;
        plan.menu = menu;
        return plan;
    }
}
