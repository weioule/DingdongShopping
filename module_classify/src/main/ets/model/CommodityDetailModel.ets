import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { getCategoryCommodityIds, getFirstCategorySeeds } from 'module_base/src/main/ets/common/CategorySeed';
import { getDetailSeed } from 'module_base/src/main/ets/common/CommodityDetailSeedRegistry';
import {
  getCommodityDetailPicture,
  getCommodityDetailPictures
} from 'module_base/src/main/ets/common/CommodityDetailPicture';
import { CommodityDetailSeedItem } from 'module_base/src/main/ets/common/CommodityDetailSeed';
import { getInfoSeed, getStorageShortTag as baseGetStorageShortTag } from 'module_base/src/main/ets/common/CommodityInfoSeed';

/**
 * @author weioule
 * @date 2026-11-14
 * @date 2026-11-14 改为种子驱动：全量60 SKU的详情页专属内容由 CommodityDetailSeed 提供
 * 商品详情页演示数据模型
 * 页面主体数据由 CommodityRepository 按 commodityId 动态驱动，
 * 专属内容（轮播角标、SKU规格、推荐理由、营养、评价、菜谱、详情长文等）由种子数据按商品id匹配
 */

/** 轮播图上的营销文案 */
export class BannerSlogan {
  text: string = '';
  sub: string = '';

  constructor(text: string, sub: string) {
    this.text = text;
    this.sub = sub;
  }
}

/**
 * 轮播单页：图片 + 该图自带文案。
 * 文案作为图片的一部分渲染在轮播子项内，随图片一起滑入滑出；
 * 文字深浅由图片明暗决定，不需要再给文字加半透明底衬。
 */
export class BannerSlide {
  pic: Resource = $r('app.media.img_product1');
  title: string = '';
  sub: string = '';
  /** true=图片偏暗用白色文字；false=图片偏亮用深色文字 */
  lightText: boolean = true;
  /** 白字是否需要在文字下方补一层柔和的暗色渐变（背景明亮、杂乱的实景图才需要） */

  constructor(pic: Resource, title: string, sub: string, lightText: boolean) {
    this.pic = pic;
    this.title = title;
    this.sub = sub;
    this.lightText = lightText;
  }
}

/** SKU 规格选项 */
export class SkuOption {
  name: string = '';
  pic: Resource = $r('app.media.img_product1');
  delta: number = 0; // 相对基准价的差价

  constructor(name: string, pic: Resource, delta: number = 0) {
    this.name = name;
    this.pic = pic;
    this.delta = delta;
  }
}

/** 推荐理由卡（标题 + 副标题） */
export class ReasonItem {
  title: string = '';
  sub: string = '';

  constructor(title: string, sub: string) {
    this.title = title;
    this.sub = sub;
  }
}

/** 评价标签（文案 + 数量） */
export class ReviewTag {
  label: string = '';
  count: number = 0;

  constructor(label: string, count: number) {
    this.label = label;
    this.count = count;
  }
}

/** 用户评价 */
export class ReviewItem {
  id: number = 0;
  nick: string = '';
  isMember: boolean = false;
  isRegular: boolean = false;
  stars: number = 5;
  taste: string = '很满意';
  fresh: string = '很满意';
  package: string = '很满意';
  content: string = '';
  pics: Resource[] = [];
  date: string = '';
  city: string = '';
  likes: number = 0;
  tag: string = '';

  constructor(id: number, nick: string, content: string, date: string, city: string, likes: number) {
    this.id = id;
    this.nick = nick;
    this.content = content;
    this.date = date;
    this.city = city;
    this.likes = likes;
  }
}

/** 菜谱步骤条目（运行时，来自种子 steps 映射） */
export class RecipeStep {
  title: string = '';
  content: string = '';

  constructor(title: string, content: string) {
    this.title = title;
    this.content = content;
  }
}

/** 菜谱卡 */
export class RecipeItem {
  title: string = '';
  duration: string = '';
  level: string = '';
  tool: string = '';
  author: string = '';
  pic: Resource = $r('app.media.img_product1');
  steps: RecipeStep[] = [];

  constructor(title: string, duration: string, level: string, tool: string, author: string, pic: Resource,
    steps: RecipeStep[] = []) {
    this.title = title;
    this.duration = duration;
    this.level = level;
    this.tool = tool;
    this.author = author;
    this.pic = pic;
    this.steps = steps;
  }
}

/** 详情参数表行 */
export class DetailAttr {
  label: string = '';
  value: string = '';
  note: string = '';

  constructor(label: string, value: string, note: string = '') {
    this.label = label;
    this.value = value;
    this.note = note;
  }
}

/** 品牌承诺项 */
export class PromiseItem {
  icon: string = '';
  text: string = '';

  constructor(icon: string, text: string) {
    this.icon = icon;
    this.text = text;
  }
}

/** 搭配购清单行 */
export class ComboItem {
  commodity: Commodity = new Commodity();
  point: string = '';
  boughtNote: string = '';
  checked: boolean = false;
  isCurrent: boolean = false;
  isWorryFree: boolean = false; // 省心价·闭眼买
  seasonTag: string = '';

  constructor(commodity: Commodity, point: string, boughtNote: string, isCurrent: boolean = false) {
    this.commodity = commodity;
    this.point = point;
    this.boughtNote = boughtNote;
    this.isCurrent = isCurrent;
    // 默认只勾选当前商品，其余搭配项由用户自行勾选
    this.checked = isCurrent;
  }
}

/** 营养成分表行（名称 / 每100g / NRV%） */
export class NutritionRow {
  name: string = '';
  amount: string = '';
  nrv: string = '';

  constructor(name: string, amount: string, nrv: string) {
    this.name = name;
    this.amount = amount;
    this.nrv = nrv;
  }
}

/** 营养成分表固定的五项指标 */
const NUTRIENT_NAMES: string[] = ['能量', '蛋白质', '脂肪', '碳水化合物', '钠'];

/** 各类目营养成分模板：能量kj/NRV、蛋白质g/NRV、脂肪g/NRV、碳水g/NRV、钠mg/NRV */
const NUTRITION_TEMPLATES: string[][] = [
  ['105kJ', '1%', '1.8g', '3%', '0.2g', '0%', '5.2g', '2%', '12mg', '1%'],
  ['218kJ', '3%', '0.6g', '1%', '0.3g', '1%', '12.8g', '4%', '2mg', '0%'],
  ['598kJ', '7%', '20.3g', '34%', '6.2g', '10%', '0.0g', '0%', '58mg', '3%'],
  ['389kJ', '5%', '18.6g', '31%', '1.2g', '2%', '0.0g', '0%', '96mg', '5%'],
  ['460kJ', '5%', '8.1g', '14%', '3.7g', '6%', '4.2g', '1%', '7mg', '0%'],
  ['268kJ', '3%', '3.2g', '5%', '3.6g', '6%', '4.8g', '2%', '42mg', '2%'],
  ['1030kJ', '12%', '7.9g', '13%', '1.1g', '2%', '51.2g', '17%', '3mg', '0%'],
  ['167kJ', '2%', '0.9g', '2%', '0.1g', '0%', '8.6g', '3%', '6200mg', '310%']
];

/** 商品名是否命中任一关键词 */
function _nameContains(name: string, keys: string[]): boolean {
  for (let i = 0; i < keys.length; i++) {
    if (name.indexOf(keys[i]) >= 0) {
      return true;
    }
  }
  return false;
}

/** 营养数据类目：0 蔬菜 1 水果 2 肉禽 3 水产 4 豆制品 5 乳品 6 主食 7 调味 */
function nutritionCategory(commodity: Commodity): number {
  let name = commodity.commodityName;
  if (_nameContains(name, ['酱油', '盐', '蚝油', '淀粉', '食用油', '醋', '白糖', '料酒'])) {
    return 7;
  }
  if (_nameContains(name, ['米', '面粉', '面条', '吐司', '面包', '馒头', '饺子', '年糕', '燕麦'])) {
    return 6;
  }
  if (_nameContains(name, ['牛奶', '酸奶', '奶酪', '黄油', '芝士'])) {
    return 5;
  }
  if (_nameContains(name, ['豆腐', '腐竹', '豆皮', '豆干', '素鸡', '千张', '油豆腐'])) {
    return 4;
  }
  if (_nameContains(name, ['鱼', '虾', '蛤', '蟹', '贝', '海带', '紫菜', '鱿', '虾蛄', '皮皮'])) {
    return 3;
  }
  if (_nameContains(name, ['猪', '牛', '鸡', '鸭', '羊', '排骨', '五花', '里脊'])) {
    return 2;
  }
  if (_nameContains(name, ['苹果', '香蕉', '蓝莓', '葡萄', '西瓜', '橙', '樱桃', '柠檬', '桃', '梨', '莓', '橘', '橙', '砂糖'])) {
    return 1;
  }
  return 0;
}

/** 是否生鲜类（蔬菜/水果/肉禽/水产）——用「特色成分 + 基础成分」模式；其余用「配料 + 营养成分表」 */
function isFreshCategory(commodity: Commodity): boolean {
  let cat = nutritionCategory(commodity);
  return cat >= 0 && cat <= 3;
}

export namespace CommodityDetailModel {

  /** 从 Commodity 取对应详情种子，不存在时返回 undefined */
  function _getSeed(commodity: Commodity): CommodityDetailSeedItem | undefined {
    let id = commodity.commodityId.startsWith('goods_') ? commodity.commodityId.substring(6) : commodity.commodityId;
    return getDetailSeed(id);
  }

  /** 按种子 id 取商品 id（去掉 goods_ 前缀） */
  function _seedId(commodity: Commodity): string {
    return commodity.commodityId.startsWith('goods_') ? commodity.commodityId.substring(6) : commodity.commodityId;
  }

  /** 根据 picIndex 取图片资源。-1=商品主图，0/1/2=该 SKU 的专属详情图 */
  function _pic(commodity: Commodity, picIndex: number): Resource {
    if (picIndex === -1) {
      return commodity.commodityPic;
    }
    return getCommodityDetailPicture(_seedId(commodity), picIndex);
  }

  /**
   * 轮播页：商品主图 + 3 张专属详情图，每页自带文案。
   * 所有图片统一用白色文字 + 双层 shadow + 局部光斑兜底：
   * 白字带近描边（radius:1, 实黑 offsetY:2）+ 远柔光（radius:12, 半透明黑），
   * 浅色/深色背景都能形成明确轮廓；光斑只在文案下方，中心 #80000000，边缘完全淡出，
   * 既增强对比度又不产生"底衬条"的分层感。
   * 暂无专属详情图（详情图复用主图）的 SKU 会去重，避免同一张图重复滑四次。
   */
  export function getBannerSlides(commodity: Commodity): BannerSlide[] {
    let seed = _getSeed(commodity);
    let slogan = getBannerSlogan(commodity);
    let slides: BannerSlide[] = [];
    let pics: Resource[] = [];
    addBannerSlide(slides, pics, new BannerSlide(commodity.commodityPic, slogan.text, slogan.sub, true));
    let detailPics = getCommodityDetailPictures(commodity);
    for (let i = 0; i < detailPics.length; i++) {
      let title = seed != undefined && seed.imageTitles.length > i && seed.imageTitles[i].length > 0 ?
        seed.imageTitles[i] : slogan.text;
      addBannerSlide(slides, pics, new BannerSlide(detailPics[i], title, slogan.sub, true));
    }
    return slides;
  }

  /** 按图片资源去重后追加一页轮播 */
  function addBannerSlide(slides: BannerSlide[], pics: Resource[], slide: BannerSlide): void {
    if (isSamePicture(pics, slide.pic)) {
      return;
    }
    pics.push(slide.pic);
    slides.push(slide);
  }

  /** 判断图片列表里是否已包含同一张资源图 */
  function isSamePicture(list: Resource[], pic: Resource): boolean {
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === pic.id) {
        return true;
      }
    }
    return false;
  }

  /** 轮播营销文案（种子驱动，兜底商品副标题） */
  export function getBannerSlogan(commodity: Commodity): BannerSlogan {
    let seed = _getSeed(commodity);
    let text = seed?.bannerSlogan ?? '当季好货 · 产地直采 · 冷链到家';
    let sub = seed?.bannerSub ?? (commodity.commoditySubName.length > 0 ? commodity.commoditySubName : '品质保障');
    return new BannerSlogan(text, sub);
  }

  /** SKU 规格胶囊（种子驱动，兜底商品默认规格） */
  export function getSkuOptions(commodity: Commodity): SkuOption[] {
    let seed = _getSeed(commodity);
    let options: SkuOption[] = [];
    if (seed != undefined && seed.skuOptions.length > 0) {
      for (let i = 0; i < seed.skuOptions.length; i++) {
        let s = seed.skuOptions[i];
        options.push(new SkuOption(s.name, _pic(commodity, s.picIndex), s.delta));
      }
    } else {
      let spec = commodity.commoditySpec.length > 0 ? commodity.commoditySpec : '标准装';
      options.push(new SkuOption(spec, commodity.commodityPic, 0));
      options.push(new SkuOption('约1.5kg', $r('app.media.img_product1'), -60));
      options.push(new SkuOption('约4.5kg', $r('app.media.img_product2'), 80));
      options.push(new SkuOption('整箱约9kg', $r('app.media.img_product3'), 260));
    }
    return options;
  }

  /** 推荐理由横滑卡（种子驱动，兜底产地/鲜采） */
  export function getReasons(commodity: Commodity): ReasonItem[] {
    let seed = _getSeed(commodity);
    let reasons: ReasonItem[] = [];
    if (seed != undefined && seed.reasons.length > 0) {
      for (let i = 0; i < seed.reasons.length; i++) {
        reasons.push(new ReasonItem(seed.reasons[i].title, seed.reasons[i].sub));
      }
    } else {
      reasons.push(new ReasonItem('产地直采', '原料产地'));
      reasons.push(new ReasonItem('当日鲜采', '推荐理由'));
      reasons.push(new ReasonItem('冷链到家', '推荐理由'));
      reasons.push(new ReasonItem('品质保障', '推荐理由'));
    }
    return reasons;
  }

  /** 生产日期展示值（如「昨日」「2026.11.12」），空串表示该商品无生产日期 */
  export function getProduceDate(commodity: Commodity): string {
    let info = getInfoSeed(_seedId(commodity));
    return info?.produceDate ?? '';
  }

  /** 保质期文案（「保质期：540天」或「保质期至：2026.11.20」），空串表示无保质期 */
  export function getShelfLifeText(commodity: Commodity): string {
    let info = getInfoSeed(_seedId(commodity));
    if (info == undefined) {
      return '';
    }
    if (info.shelfLifeEnd.length > 0) {
      return '保质期至：' + info.shelfLifeEnd;
    }
    if (info.shelfLife.length > 0) {
      return '保质期：' + info.shelfLife;
    }
    return '';
  }

  /**
   * 列表卡片温层角标：规则已下沉至 module_base 的 CommodityInfoSeed.getStorageShortTag，
   * 各模块列表卡片共用同一判断，避免规则分叉。
   */
  export function getStorageShortTag(commodity: Commodity): string {
    return baseGetStorageShortTag(commodity);
  }

  /** 是否有生产日期或保质期信息 */
  export function hasDateInfo(commodity: Commodity): boolean {
    return CommodityDetailModel.getProduceDate(commodity).length > 0 ||
      CommodityDetailModel.getShelfLifeText(commodity).length > 0;
  }

  /** 基本信息半模态行：保存条件 → 推荐理由 → 饲养周期 → 产地/原产国 → 黄金赏味期，均按商品种子取值 */
  export function getBaseInfoRows(commodity: Commodity): DetailAttr[] {
    let info = getInfoSeed(_seedId(commodity));
    let seed = _getSeed(commodity);
    let rows: DetailAttr[] = [];
    if (info != undefined && info.storage.length > 0) {
      rows.push(new DetailAttr('保存条件', info.storage));
    }
    if (seed != undefined) {
      for (let i = 0; i < seed.reasons.length; i++) {
        rows.push(new DetailAttr('推荐理由', seed.reasons[i].title));
      }
    }
    if (info != undefined && info.raisingDays.length > 0) {
      rows.push(new DetailAttr('饲养周期', info.raisingDays));
    }
    if (info != undefined && info.originCountry.length > 0) {
      rows.push(new DetailAttr('原产国', info.originCountry));
    } else {
      let attrs = CommodityDetailModel.getDetailAttrs(commodity);
      for (let i = 0; i < attrs.length; i++) {
        if (attrs[i].label == '产地') {
          rows.push(new DetailAttr('产地', attrs[i].value));
          break;
        }
      }
    }
    if (info != undefined && info.bestPeriod.length > 0) {
      rows.push(new DetailAttr('黄金赏味期', info.bestPeriod));
    }
    return rows;
  }

  /** 绿卡预计可省金额 */
  export function getGreenCardSave(price: number): number {
    return Math.round(price * 0.05 * 100) / 100;
  }

  /** 绿卡价（95 折） */
  export function getGreenCardPrice(price: number): number {
    return Math.round(price * 0.95 * 100) / 100;
  }

  /** 营养成分免责说明 */
  export function getNutritionNote(): string {
    return '营养数据仅供参考，实际以产品为准。营养范围数据参考《GB28050-2011 预包装食品营养标签通则》及《中国居民膳食指南2022》。';
  }

  /** 营养成分表行（名称 / 每100g / NRV%） */
  export function getNutritionRows(commodity: Commodity): NutritionRow[] {
    let template: string[] = NUTRITION_TEMPLATES[nutritionCategory(commodity)];
    let rows: NutritionRow[] = [];
    for (let i = 0; i < NUTRIENT_NAMES.length; i++) {
      rows.push(new NutritionRow(NUTRIENT_NAMES[i], template[i * 2], template[i * 2 + 1]));
    }
    return rows;
  }

  /** 配料表（按商品分类生成，不含「配料：」前缀） */
  export function getIngredients(commodity: Commodity): string {
    let name = commodity.commodityName;
    let spaceIndex = name.indexOf(' ');
    let pureName = spaceIndex > 0 ? name.substring(0, spaceIndex) : name;
    switch (nutritionCategory(commodity)) {
      case 1:
        return pureName;
      case 2:
        return `${pureName}、饮用水、食用盐、香辛料`;
      case 3:
        return `${pureName}、饮用水、食用盐`;
      case 4:
        return `大豆、饮用水、${pureName}`;
      case 5:
        return `生牛乳、${pureName}`;
      case 6:
        return `小麦粉、${pureName}、饮用水、食用盐`;
      case 7:
        return `${pureName}、饮用水、食用盐`;
      default:
        return pureName;
    }
  }

  /** 生鲜/加工：banner 和详情页营养区用哪种两卡片模式 */
  export function isFresh(commodity: Commodity): boolean {
    return isFreshCategory(commodity);
  }

  /** 第一张卡片的标题：生鲜=特色成分，加工=配料 */
  export function getFeatureIngredientLabel(commodity: Commodity): string {
    return isFreshCategory(commodity) ? '特色成分' : '配料';
  }

  /** 第一张卡片的内容文本：生鲜取特色成分，加工取配料表 */
  export function getFeatureIngredientText(commodity: Commodity): string {
    if (!isFreshCategory(commodity)) {
      return getIngredients(commodity);
    }
    let seed = _getSeed(commodity);
    if (seed != undefined && seed.featureNutrients.length > 0) {
      return seed.featureNutrients.join('、');
    }
    // 按分类给默认特色成分
    switch (nutritionCategory(commodity)) {
      case 1:
        return '花青素、维生素C、果胶、膳食纤维';
      case 2:
        return '优质蛋白、铁、维生素B族';
      case 3:
        return '优质蛋白、DHA、锌';
      default:
        return '叶酸、维生素C、膳食纤维、钾';
    }
  }

  /** 第二张卡片的标题：生鲜=基础成分，加工=营养成分 */
  export function getBaseNutritionLabel(commodity: Commodity): string {
    return isFreshCategory(commodity) ? '基础成分' : '营养成分';
  }

  /** 生鲜第二张卡片的内容：基础成分汇总文本（加工品类直接用营养表，不从这里取） */
  export function getBaseNutritionText(commodity: Commodity): string {
    let seed = _getSeed(commodity);
    if (seed != undefined && seed.baseNutrients.length > 0) {
      return seed.baseNutrients.join('、');
    }
    switch (nutritionCategory(commodity)) {
      case 1:
        return '蛋白质、碳水化合物、胡萝卜素、维生素C、膳食纤维、微量元素';
      case 2:
        return '蛋白质、脂肪、维生素B族、铁、锌、硒';
      case 3:
        return '蛋白质、碳水化合物、维生素A、维生素D、矿物质、微量元素';
      default:
        return '碳水化合物、蛋白质、膳食纤维、维生素C、钾、钠';
    }
  }

  /** 评价标签（种子驱动） */
  export function getReviewTags(commodity: Commodity): ReviewTag[] {
    let seed = _getSeed(commodity);
    let tags: ReviewTag[] = [];
    if (seed != undefined && seed.reviewTags.length > 0) {
      for (let i = 0; i < seed.reviewTags.length; i++) {
        tags.push(new ReviewTag(seed.reviewTags[i].label, seed.reviewTags[i].count));
      }
    } else {
      tags.push(new ReviewTag('新鲜', 100));
      tags.push(new ReviewTag('好吃', 80));
      tags.push(new ReviewTag('包装好', 60));
    }
    return tags;
  }

  /** 评价总数文案 */
  export function getReviewCountText(commodity: Commodity): string {
    return commodity.salesVolume > 0 ? `${commodity.salesVolume}+` : '2000+';
  }

  /** 演示评价列表（种子驱动，兜底通用评价） */
  export function getReviews(commodity: Commodity): ReviewItem[] {
    let seed = _getSeed(commodity);
    let reviews: ReviewItem[] = [];
    if (seed != undefined && seed.reviews.length > 0) {
      for (let i = 0; i < seed.reviews.length; i++) {
        let s = seed.reviews[i];
        let item = new ReviewItem(i + 1, s.nick, s.content, s.date, s.city, s.likes);
        item.stars = s.stars;
        item.isMember = s.isMember;
        item.isRegular = s.isRegular;
        item.tag = s.tag;
        item.pics = [];
        for (let j = 0; j < s.picIndexes.length; j++) {
          item.pics.push(_pic(commodity, s.picIndexes[j]));
        }
        reviews.push(item);
      }
    } else {
      let r1 = new ReviewItem(1, '甜***子', '新鲜好吃，下次还会回购！', '2026-09-06', '来自上海', 31);
      r1.isMember = true;
      r1.isRegular = true;
      r1.tag = '新鲜';
      reviews.push(r1);
      let r2 = new ReviewItem(2, '吃***货', '包装仔细，冷链配送很及时。', '2026-09-05', '来自杭州', 18);
      r2.isMember = true;
      r2.tag = '包装好';
      reviews.push(r2);
    }
    return reviews;
  }

  /** 评价列表模拟总条数：种子只有几条，分页加载时循环补足，用于演示上拉加载（5 页，每页 5 条） */
  const REVIEW_TOTAL_COUNT: number = 25;

  /** 日期往前推 days 天，格式保持 yyyy-MM-dd */
  function _shiftDate(date: string, days: number): string {
    let d = new Date(date.replace(/-/g, '/'));
    if (Number.isNaN(d.getTime())) {
      return date;
    }
    d.setDate(d.getDate() - days);
    let month = d.getMonth() + 1;
    let day = d.getDate();
    return `${d.getFullYear()}-${month < 10 ? '0' + month : month}-${day < 10 ? '0' + day : day}`;
  }

  /**
   * 分页获取评价，page 从 1 开始。
   * 种子评价不足一页时按种子循环生成后续页（id、日期、点赞做差异化），
   * 超过 REVIEW_TOTAL_COUNT 返回空数组，表示没有更多。
   */
  export function getReviewsPage(commodity: Commodity, page: number, pageSize: number): ReviewItem[] {
    let base = getReviews(commodity);
    let result: ReviewItem[] = [];
    if (base.length == 0 || pageSize <= 0) {
      return result;
    }
    let start = (page - 1) * pageSize;
    if (start >= REVIEW_TOTAL_COUNT) {
      return result;
    }
    let end = Math.min(start + pageSize, REVIEW_TOTAL_COUNT);
    for (let i = start; i < end; i++) {
      if (i < base.length) {
        result.push(base[i]);
        continue;
      }
      let src = base[i % base.length];
      let offset = i - base.length + 1;
      let item = new ReviewItem(i + 1, src.nick, src.content, _shiftDate(src.date, offset), src.city,
        Math.max(1, src.likes - offset));
      item.stars = src.stars;
      item.isMember = src.isMember;
      item.isRegular = src.isRegular;
      item.taste = src.taste;
      item.fresh = src.fresh;
      item.package = src.package;
      item.tag = src.tag;
      item.pics = src.pics;
      result.push(item);
    }
    return result;
  }

  /** 商品 id 列表（用于同页面多列表去重） */
  export function commodityIds(list: Commodity[]): string[] {
    let ids: string[] = [];
    for (let i = 0; i < list.length; i++) {
      ids.push(list[i].commodityId);
    }
    return ids;
  }

  /** 相似商品（同分类优先，不足补全量；excludeIds 为同页面其他列表已展示的商品，避免页面内重复） */
  export function getSimilarCommodities(commodity: Commodity, count: number,
    excludeIds: string[] = []): Commodity[] {
    let result: Commodity[] = [];
    let seedId = commodity.commodityId.startsWith('goods_') ? commodity.commodityId.substring(6) : commodity.commodityId;
    let firstCategories = getFirstCategorySeeds();
    for (let i = 0; i < firstCategories.length; i++) {
      let ids = getCategoryCommodityIds(firstCategories[i].id);
      if (ids.indexOf(seedId) < 0) {
        continue;
      }
      for (let j = 0; j < ids.length && result.length < count; j++) {
        if (ids[j] == seedId || excludeIds.indexOf('goods_' + ids[j]) >= 0) {
          continue;
        }
        let item = CommodityRepository.getById('goods_' + ids[j]);
        if (item != null && result.indexOf(item) < 0) {
          result.push(item);
        }
      }
    }
    let all = CommodityRepository.getAll();
    for (let i = 0; i < all.length && result.length < count; i++) {
      if (all[i].commodityId != commodity.commodityId && result.indexOf(all[i]) < 0 &&
        excludeIds.indexOf(all[i].commodityId) < 0) {
        result.push(all[i]);
      }
    }
    return result.slice(0, count);
  }

  /** 经常一起买：取相似商品的后续候选并排除已展示的，避免同一页面列表重复 */
  export function getBoughtTogether(commodity: Commodity, excludeIds: string[]): Commodity[] {
    return CommodityDetailModel.getSimilarCommodities(commodity, 12, excludeIds).slice(0, 4);
  }

  /** 猜你喜欢分页结果：items 为当前页商品，hasMore 表示后面是否还有 */
  export interface GuessLikeResult {
    items: Commodity[];
    hasMore: boolean;
  }

  /**
   * 猜你喜欢分页（排除当前商品与 excludeIds，page 从 1 开始；
   * 按当前商品位置轮转起点，避免每个详情页推荐列表都一样）
   */
  export function getGuessLikePage(commodity: Commodity, page: number, count: number,
    excludeIds: string[] = []): GuessLikeResult {
    let all = CommodityRepository.getAll();
    let pool: Commodity[] = [];
    let currentIndex = 0;
    for (let i = 0; i < all.length; i++) {
      if (all[i].commodityId == commodity.commodityId) {
        currentIndex = i;
        continue;
      }
      if (excludeIds.indexOf(all[i].commodityId) >= 0) {
        continue;
      }
      pool.push(all[i]);
    }
    let items: Commodity[] = [];
    let result: GuessLikeResult = { items: items, hasMore: false };
    if (pool.length == 0) {
      return result;
    }
    let offset = currentIndex % pool.length;
    let start = Math.max(0, page - 1) * count;
    for (let i = start; i < pool.length && items.length < count; i++) {
      items.push(pool[(offset + i) % pool.length]);
    }
    result.items = items;
    result.hasMore = start + count < pool.length;
    return result;
  }

  /** 是否有搭配购买：种子 comboPoint 非空 */
  export function hasCombo(commodity: Commodity): boolean {
    let seed = _getSeed(commodity);
    return seed != undefined && seed.comboPoint.length > 0;
  }

  /** 搭配购清单（种子驱动当前商品卖点；excludeIds 用于排除同页面其他列表已展示的商品） */
  export function getComboItems(commodity: Commodity, excludeIds: string[] = []): ComboItem[] {
    let seed = _getSeed(commodity);
    let items: ComboItem[] = [];
    let point = seed?.comboPoint ?? '当季好货';
    let current = new ComboItem(commodity, point, '近半年买过2次', true);
    items.push(current);

    let others = CommodityDetailModel.getSimilarCommodities(commodity, 4, excludeIds);
    let points: string[] = ['当季时令', '产地地标', '省心价', '黄金赏味期'];
    let notes: string[] = ['42%的人买了又买', '近半年买过1次', '86%的人买了又买', ''];
    for (let i = 0; i < others.length; i++) {
      let item = new ComboItem(others[i], points[i % points.length], notes[i % notes.length]);
      item.isWorryFree = i == 2;
      item.seasonTag = i == 0 ? '时令' : (i == 1 ? '地标' : '');
      items.push(item);
    }
    return items;
  }

  /** 菜谱卡（种子驱动；种子无菜谱时返回空数组，详情页据此隐藏灵感菜谱入口） */
  export function getRecipes(commodity: Commodity): RecipeItem[] {
    let seed = _getSeed(commodity);
    let recipes: RecipeItem[] = [];
    if (seed != undefined && seed.recipes.length > 0) {
      for (let i = 0; i < seed.recipes.length; i++) {
        let s = seed.recipes[i];
        let stepList: RecipeStep[] = [];
        if (s.steps != undefined) {
          for (let j = 0; j < s.steps.length; j++) {
            stepList.push(new RecipeStep(s.steps[j].title, s.steps[j].content));
          }
        }
        recipes.push(new RecipeItem(s.title, s.duration, s.level, s.tool, s.author, _pic(commodity, s.picIndex), stepList));
      }
    }
    return recipes;
  }

  /** 详情参数表（种子驱动） */
  export function getDetailAttrs(commodity: Commodity): DetailAttr[] {
    let seed = _getSeed(commodity);
    let attrs: DetailAttr[] = [];
    if (seed != undefined && seed.attrs.length > 0) {
      for (let i = 0; i < seed.attrs.length; i++) {
        attrs.push(new DetailAttr(seed.attrs[i].label, seed.attrs[i].value, seed.attrs[i].note));
      }
    } else {
      attrs.push(new DetailAttr('生产日期', '昨日', '(时间以实物为准)'));
      attrs.push(new DetailAttr('净含量', commodity.commoditySpec.length > 0 ? commodity.commoditySpec : '标准装', ''));
      attrs.push(new DetailAttr('产地', '产地直采', ''));
    }
    return attrs;
  }

  /** 品牌承诺 */
  export function getPromises(): PromiseItem[] {
    let promises: PromiseItem[] = [];
    promises.push(new PromiseItem('✅', '严选源头好货'));
    promises.push(new PromiseItem('🌱', '新鲜品质保障'));
    promises.push(new PromiseItem('⚖️', '称重退差价'));
    promises.push(new PromiseItem('🚚', '最快29分钟达'));
    return promises;
  }

  /** 价格说明长文 */
  export function getPriceNotes(): string[] {
    let notes: string[] = [];
    notes.push('1. 划线价格：划线价格并非原价，而是商品的建议零售价或曾展示过的销售价格，仅供理解商品价值提供参考，并非原价。');
    notes.push('2. 未划线价格：商品的实时标价，不因表述方式改变商品性质。具体成交价格根据商品参加活动或使用优惠券等发生变化，最终以订单结算价为准。');
    notes.push('3. 商品信息：本页面商品信息（含价格、活动、图文详情等）具有时效性，可能随时发生变更，请以订单结算页展示信息为准。');
    return notes;
  }

  /** 详情长图区段落（种子驱动） */
  export function getDetailSections(commodity: Commodity): string[] {
    let seed = _getSeed(commodity);
    if (seed != undefined && seed.sections.length > 0) {
      return seed.sections;
    }
    return ['【品质】产地直采，新鲜到家。', '【营养】富含多种营养成分。', '【保鲜】全程冷链锁鲜，品质有保障。', '【食用建议】收到后请尽快食用完毕。'];
  }

  /**
   * 详情图文长图：每个 SKU 3 张专属图。
   * 暂无专属详情图的 SKU 返回空数组，详情页回退为文字段落，不重复贴商品主图。
   */
  export function getDetailImages(commodity: Commodity): Resource[] {
    let pics = getCommodityDetailPictures(commodity);
    let result: Resource[] = [];
    for (let i = 0; i < pics.length; i++) {
      if (pics[i].id !== commodity.commodityPic.id) {
        result.push(pics[i]);
      }
    }
    return result;
  }

  /** 榜单名称（种子驱动） */
  export function getRankingTitle(commodity: Commodity): string {
    let seed = _getSeed(commodity);
    return seed?.rankingTitle ?? '入选实时热销榜';
  }

  /** AI 饮食管家气泡文案 */
  export function getAiBubbleText(commodity: Commodity): string {
    let name = commodity.commodityName;
    if (name.length > 6) {
      name = name.substring(0, 6);
    }
    return `这款${name}建议几天内吃完?`;
  }
}
