/**
 * 商品详情页专属种子数据类型。
 * 每个 SKU 一份，覆盖详情页全部文案区块（轮播角标、SKU 规格、推荐理由、营养、
 * 评价标签与评价、菜谱、参数表、详情段落、榜单名、详情长图标题描述）以及 3 张专属详情图。
 * id 与 CommoditySeed 的种子 id 一一对应，新增商品时在对应分类文件补一条即可。
 * 分类数据拆分在 common/detail 目录下，本文件只做类型定义与注册表。
 */

/** SKU 规格选项。picIndex: -1 表示商品主图，0/1/2 表示 3 张专属详情图 */
export class DetailSkuSeed {
  name: string;
  delta: number;
  picIndex: number;

  constructor(name: string, delta: number, picIndex: number) {
    this.name = name;
    this.delta = delta;
    this.picIndex = picIndex;
  }
}

/** 推荐理由卡（标题 + 说明词） */
export class DetailTextSeed {
  title: string;
  sub: string;

  constructor(title: string, sub: string) {
    this.title = title;
    this.sub = sub;
  }
}

/** 评价标签（文案 + 数量） */
export class DetailTagSeed {
  label: string;
  count: number;

  constructor(label: string, count: number) {
    this.label = label;
    this.count = count;
  }
}

/** 用户评价。picIndexes 取值为 0/1/2，对应 3 张专属详情图 */
export class DetailReviewSeed {
  nick: string;
  content: string;
  date: string;
  city: string;
  likes: number;
  tag: string;
  picIndexes: number[];
  stars: number;
  isMember: boolean;
  isRegular: boolean;

  constructor(nick: string, content: string, date: string, city: string, likes: number, tag: string,
    picIndexes: number[] = [], stars: number = 5, isMember: boolean = false, isRegular: boolean = false) {
    this.nick = nick;
    this.content = content;
    this.date = date;
    this.city = city;
    this.likes = likes;
    this.tag = tag;
    this.picIndexes = picIndexes;
    this.stars = stars;
    this.isMember = isMember;
    this.isRegular = isRegular;
  }
}

/** 单个菜谱步骤 */
export class RecipeStepSeed {
  /** 步骤标题（简短动词） */
  title: string;
  /** 步骤详细说明 */
  content: string;

  constructor(title: string, content: string) {
    this.title = title;
    this.content = content;
  }
}

/** 菜谱卡。picIndex 取值为 0/1/2；steps 为步骤讲解内容，长度 ≥ 2 才有讲解弹框 */
export class DetailRecipeSeed {
  title: string;
  duration: string;
  level: string;
  tool: string;
  author: string;
  picIndex: number;
  steps: RecipeStepSeed[];

  constructor(title: string, duration: string, level: string, tool: string, author: string, picIndex: number,
    steps: RecipeStepSeed[] = []) {
    this.title = title;
    this.duration = duration;
    this.level = level;
    this.tool = tool;
    this.author = author;
    this.picIndex = picIndex;
    this.steps = steps;
  }
}

/** 详情参数表行 */
export class DetailAttrSeed {
  label: string;
  value: string;
  note: string;

  constructor(label: string, value: string, note: string = '') {
    this.label = label;
    this.value = value;
    this.note = note;
  }
}

/** 单个 SKU 的详情页全部专属内容 */
export class CommodityDetailSeedItem {
  /** 种子 id，与 CommoditySeedItem.id 一致，不带 goods_ 前缀 */
  id: string = '';
  /** 轮播角标主文案 */
  bannerSlogan: string = '';
  /** 轮播角标副文案 */
  bannerSub: string = '';
  /** 详情区黑金卡副标题 */
  heroSlogan: string = '';
  /** 榜单行文案 */
  rankingTitle: string = '';
  /** 搭配购清单当前商品的卖点 */
  comboPoint: string = '';
  skuOptions: DetailSkuSeed[] = [];
  reasons: DetailTextSeed[] = [];
  featureNutrients: string[] = [];
  baseNutrients: string[] = [];
  reviewTags: DetailTagSeed[] = [];
  reviews: DetailReviewSeed[] = [];
  recipes: DetailRecipeSeed[] = [];
  attrs: DetailAttrSeed[] = [];
  /** 详情文字段落，无专属长图时兜底展示 */
  sections: string[] = [];
  /** 3 张专属详情图的标题 */
  imageTitles: string[] = [];
  /** 3 张专属详情图的描述 */
  imageDescs: string[] = [];

  constructor(id: string, bannerSlogan: string, bannerSub: string, heroSlogan: string, rankingTitle: string,
    comboPoint: string, skuOptions: DetailSkuSeed[], reasons: DetailTextSeed[], featureNutrients: string[],
    baseNutrients: string[], reviewTags: DetailTagSeed[], reviews: DetailReviewSeed[],
    recipes: DetailRecipeSeed[], attrs: DetailAttrSeed[], sections: string[], imageTitles: string[],
    imageDescs: string[]) {
    this.id = id;
    this.bannerSlogan = bannerSlogan;
    this.bannerSub = bannerSub;
    this.heroSlogan = heroSlogan;
    this.rankingTitle = rankingTitle;
    this.comboPoint = comboPoint;
    this.skuOptions = skuOptions;
    this.reasons = reasons;
    this.featureNutrients = featureNutrients;
    this.baseNutrients = baseNutrients;
    this.reviewTags = reviewTags;
    this.reviews = reviews;
    this.recipes = recipes;
    this.attrs = attrs;
    this.sections = sections;
    this.imageTitles = imageTitles;
    this.imageDescs = imageDescs;
  }
}
