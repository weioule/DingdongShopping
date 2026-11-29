/**
 * 分类种子数据。
 * 一级分类与 CommoditySeedItem.category 一一对应，二级分类通过商品 id 归组。
 * 首页图标、分类页左右列表共用这一份数据，保证分类名称、顺序和商品归属一致。
 */
export class CategorySeedItem {
  id: string;
  name: string;

  constructor(id: string, name: string) {
    this.id = id;
    this.name = name;
  }
}

export class SubCategorySeedItem {
  id: string;
  name: string;
  parentId: string;
  commodityIds: string[];

  constructor(id: string, name: string, parentId: string, commodityIds: string[]) {
    this.id = id;
    this.name = name;
    this.parentId = parentId;
    this.commodityIds = commodityIds;
  }
}

const FIRST_CATEGORIES: CategorySeedItem[] = [
  new CategorySeedItem('vegetable', '蔬菜'),
  new CategorySeedItem('meat', '肉禽蛋'),
  new CategorySeedItem('seafood', '水产'),
  new CategorySeedItem('soy', '豆制品'),
  new CategorySeedItem('dairy', '乳品烘焙'),
  new CategorySeedItem('fruit', '水果'),
  new CategorySeedItem('staple', '主食'),
  new CategorySeedItem('seasoning', '调味'),
  new CategorySeedItem('hotpot', '火锅食材'),
  new CategorySeedItem('drinks', '酒水饮料'),
  new CategorySeedItem('snack', '休闲零食'),
  new CategorySeedItem('frozen', '速食冻品'),
  new CategorySeedItem('cereal', '粮油干货'),
  new CategorySeedItem('breakfast', '营养早餐'),
  new CategorySeedItem('bbq', '烧烤食材'),
  new CategorySeedItem('salad', '轻食沙拉'),
  new CategorySeedItem('soup', '滋补靓汤'),
  new CategorySeedItem('babyfood', '宝宝辅食'),
  new CategorySeedItem('imported', '进口优选'),
  new CategorySeedItem('prepared', '快手净菜')
];

const SUB_CATEGORIES: SubCategorySeedItem[] = [
  new SubCategorySeedItem('vegetable_leafy', '叶菜类', 'vegetable',
    ['greens', 'spinach', 'lettuce', 'green_onion']),
  new SubCategorySeedItem('vegetable_root', '根茎类', 'vegetable',
    ['carrot', 'potato', 'onion', 'lotus_root', 'garlic', 'bamboo_shoot']),
  new SubCategorySeedItem('vegetable_melon', '茄果瓜类', 'vegetable',
    ['tomato', 'green_pepper', 'cucumber', 'winter_melon', 'corn']),
  new SubCategorySeedItem('vegetable_mushroom', '菌菇花菜', 'vegetable',
    ['enoki', 'broccoli']),

  new SubCategorySeedItem('meat_pork', '猪肉', 'meat',
    ['pork', 'pork_belly', 'ribs']),
  new SubCategorySeedItem('meat_poultry', '禽类', 'meat',
    ['chicken', 'chicken_wing']),
  new SubCategorySeedItem('meat_beef', '牛羊肉', 'meat',
    ['beef_brisket']),
  new SubCategorySeedItem('meat_egg', '蛋类', 'meat',
    ['egg']),

  new SubCategorySeedItem('seafood_fish', '鱼类', 'seafood',
    ['bass', 'basa_fillet']),
  new SubCategorySeedItem('seafood_shell', '虾蟹贝类', 'seafood',
    ['shrimp', 'clam', 'shrimp_skin', 'mantis_shrimp']),
  new SubCategorySeedItem('seafood_algae', '藻类', 'seafood',
    ['seaweed']),

  new SubCategorySeedItem('soy_tofu', '豆腐', 'soy',
    ['tofu', 'north_tofu']),
  new SubCategorySeedItem('soy_dry', '豆干豆皮', 'soy',
    ['dried_tofu', 'yuba', 'tofu_sheet']),

  new SubCategorySeedItem('dairy_milk', '牛奶酸奶', 'dairy',
    ['milk', 'yogurt']),
  new SubCategorySeedItem('dairy_bakery', '烘焙谷物', 'dairy',
    ['toast', 'butter', 'cheese', 'oats']),

  new SubCategorySeedItem('fruit_seasonal', '时令鲜果', 'fruit',
    ['apple', 'banana', 'orange', 'pear', 'watermelon', 'sugar_orange']),
  new SubCategorySeedItem('fruit_berry', '莓果葡萄', 'fruit',
    ['blueberry', 'cherry_tomato', 'grape', 'strawberry']),

  new SubCategorySeedItem('staple_grain', '米面杂粮', 'staple',
    ['rice', 'flour', 'oats']),
  new SubCategorySeedItem('staple_instant', '面点速食', 'staple',
    ['noodles', 'dumpling', 'steamed_bun']),

  new SubCategorySeedItem('seasoning_oil', '油酱调味', 'seasoning',
    ['cooking_oil', 'soy_sauce', 'oyster_sauce']),
  new SubCategorySeedItem('seasoning_spice', '香辛调味', 'seasoning',
    ['salt', 'cooking_wine', 'pepper_powder', 'starch']),

  // 场景/人群向分类，商品复用现有商品 id，一个商品可归属多个分类
  new SubCategorySeedItem('hotpot_shabu', '火锅涮品', 'hotpot',
    ['beef_brisket', 'pork_belly', 'shrimp', 'enoki', 'tofu_sheet', 'tofu', 'lettuce', 'winter_melon', 'clam']),
  new SubCategorySeedItem('drinks_milk', '乳饮水饮', 'drinks',
    ['milk', 'yogurt']),
  new SubCategorySeedItem('snack_dessert', '零食点心', 'snack',
    ['oats', 'toast', 'cheese', 'blueberry', 'grape', 'dried_tofu']),
  new SubCategorySeedItem('frozen_instant', '冻品速食', 'frozen',
    ['dumpling', 'steamed_bun', 'noodles', 'basa_fillet', 'chicken_wing', 'shrimp']),
  new SubCategorySeedItem('cereal_grain', '米面粮油', 'cereal',
    ['rice', 'flour', 'cooking_oil', 'shrimp_skin', 'seaweed', 'yuba', 'starch']),
  new SubCategorySeedItem('breakfast_choice', '早餐优选', 'breakfast',
    ['toast', 'milk', 'egg', 'oats', 'steamed_bun', 'corn']),
  new SubCategorySeedItem('bbq_skewer', '烧烤串烧', 'bbq',
    ['chicken_wing', 'pork_belly', 'beef_brisket', 'corn', 'green_pepper', 'shrimp', 'onion']),
  new SubCategorySeedItem('salad_light', '沙拉轻食', 'salad',
    ['lettuce', 'cucumber', 'tomato', 'cherry_tomato', 'chicken', 'broccoli', 'egg']),
  new SubCategorySeedItem('soup_tonic', '煲汤食材', 'soup',
    ['ribs', 'chicken', 'winter_melon', 'lotus_root', 'corn', 'enoki']),
  new SubCategorySeedItem('babyfood_supp', '辅食食材', 'babyfood',
    ['rice', 'egg', 'carrot', 'broccoli', 'basa_fillet', 'potato']),
  new SubCategorySeedItem('imported_pick', '进口好物', 'imported',
    ['blueberry', 'cherry_tomato', 'basa_fillet', 'butter', 'cheese', 'oats']),
  new SubCategorySeedItem('prepared_clean', '净菜快手', 'prepared',
    ['green_pepper', 'pork', 'shrimp', 'chicken', 'tofu', 'broccoli'])
];

/** 一级分类，顺序即首页图标与分类页 Tab 的展示顺序 */
export function getFirstCategorySeeds(): CategorySeedItem[] {
  return FIRST_CATEGORIES.slice();
}

/** 按一级分类取二级分类，未配置时返回空数组 */
export function getSubCategorySeeds(parentId: string): SubCategorySeedItem[] {
  let result: SubCategorySeedItem[] = [];
  for (let i = 0; i < SUB_CATEGORIES.length; i++) {
    if (SUB_CATEGORIES[i].parentId === parentId) {
      result.push(SUB_CATEGORIES[i]);
    }
  }
  return result;
}

/** 取分类下的商品种子 id，入参可以是一级分类或二级分类 id */
export function getCategoryCommodityIds(categoryId: string): string[] {
  let result: string[] = [];
  for (let i = 0; i < SUB_CATEGORIES.length; i++) {
    let sub = SUB_CATEGORIES[i];
    if (sub.parentId === categoryId || sub.id === categoryId) {
      for (let j = 0; j < sub.commodityIds.length; j++) {
        result.push(sub.commodityIds[j]);
      }
    }
  }
  return result;
}

/** 按关键词匹配分类名称，返回一级与二级分类 id，用于搜索时按分类召回商品 */
export function matchCategoryIds(keyword: string): string[] {
  let result: string[] = [];
  let key = keyword.trim();
  if (key.length === 0) {
    return result;
  }
  for (let i = 0; i < FIRST_CATEGORIES.length; i++) {
    if (FIRST_CATEGORIES[i].name.indexOf(key) >= 0) {
      result.push(FIRST_CATEGORIES[i].id);
    }
  }
  for (let i = 0; i < SUB_CATEGORIES.length; i++) {
    if (SUB_CATEGORIES[i].name.indexOf(key) >= 0) {
      result.push(SUB_CATEGORIES[i].id);
    }
  }
  return result;
}

/** 一级分类图标，文件名与分类 id 对应 */
export function getCategoryPicture(id: string): Resource {
  switch (id) {
    case 'vegetable': return $r('app.media.img_category_vegetable');
    case 'meat': return $r('app.media.img_category_meat');
    case 'seafood': return $r('app.media.img_category_seafood');
    case 'soy': return $r('app.media.img_category_soy');
    case 'dairy': return $r('app.media.img_category_dairy');
    case 'fruit': return $r('app.media.img_category_fruit');
    case 'staple': return $r('app.media.img_category_staple');
    case 'seasoning': return $r('app.media.img_category_seasoning');
    case 'hotpot': return $r('app.media.img_category_hotpot');
    case 'drinks': return $r('app.media.img_category_drinks');
    case 'snack': return $r('app.media.img_category_snack');
    case 'frozen': return $r('app.media.img_category_frozen');
    case 'cereal': return $r('app.media.img_category_cereal');
    case 'breakfast': return $r('app.media.img_category_breakfast');
    case 'bbq': return $r('app.media.img_category_bbq');
    case 'salad': return $r('app.media.img_category_salad');
    case 'soup': return $r('app.media.img_category_soup');
    case 'babyfood': return $r('app.media.img_category_babyfood');
    case 'imported': return $r('app.media.img_category_imported');
    case 'prepared': return $r('app.media.img_category_prepared');
    default: return $r('app.media.img_category_vegetable');
  }
}
