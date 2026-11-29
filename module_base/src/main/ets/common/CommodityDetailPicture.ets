import { Commodity } from '../bean/ClassifyBean';

/**
 * 商品专属详情图映射。
 * 每个商品 3 张图，命名 img_detail_<id>_<n>.jpg（n = 0/1/2），
 * 与 CommodityDetailSeed 中 picIndex 的约定一致。
 */
export function getCommodityDetailPicture(id: string, index: number): Resource {
  switch (id) {
    case 'milk':
      if (index === 1) {
        return $r('app.media.img_detail_milk_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_milk_2');
      }
      return $r('app.media.img_detail_milk_0');
    case 'toast':
      if (index === 1) {
        return $r('app.media.img_detail_toast_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_toast_2');
      }
      return $r('app.media.img_detail_toast_0');
    case 'yogurt':
      if (index === 1) {
        return $r('app.media.img_detail_yogurt_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_yogurt_2');
      }
      return $r('app.media.img_detail_yogurt_0');
    case 'butter':
      if (index === 1) {
        return $r('app.media.img_detail_butter_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_butter_2');
      }
      return $r('app.media.img_detail_butter_0');
    case 'cheese':
      if (index === 1) {
        return $r('app.media.img_detail_cheese_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_cheese_2');
      }
      return $r('app.media.img_detail_cheese_0');
    case 'oats':
      if (index === 1) {
        return $r('app.media.img_detail_oats_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_oats_2');
      }
      return $r('app.media.img_detail_oats_0');
    case 'apple':
      if (index === 1) {
        return $r('app.media.img_detail_apple_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_apple_2');
      }
      return $r('app.media.img_detail_apple_0');
    case 'banana':
      if (index === 1) {
        return $r('app.media.img_detail_banana_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_banana_2');
      }
      return $r('app.media.img_detail_banana_0');
    case 'orange':
      if (index === 1) {
        return $r('app.media.img_detail_orange_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_orange_2');
      }
      return $r('app.media.img_detail_orange_0');
    case 'blueberry':
      if (index === 1) {
        return $r('app.media.img_detail_blueberry_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_blueberry_2');
      }
      return $r('app.media.img_detail_blueberry_0');
    case 'cherry_tomato':
      if (index === 1) {
        return $r('app.media.img_detail_cherry_tomato_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_cherry_tomato_2');
      }
      return $r('app.media.img_detail_cherry_tomato_0');
    case 'grape':
      if (index === 1) {
        return $r('app.media.img_detail_grape_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_grape_2');
      }
      return $r('app.media.img_detail_grape_0');
    case 'pear':
      if (index === 1) {
        return $r('app.media.img_detail_pear_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_pear_2');
      }
      return $r('app.media.img_detail_pear_0');
    case 'watermelon':
      if (index === 1) {
        return $r('app.media.img_detail_watermelon_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_watermelon_2');
      }
      return $r('app.media.img_detail_watermelon_0');
    case 'egg':
      if (index === 1) {
        return $r('app.media.img_detail_egg_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_egg_2');
      }
      return $r('app.media.img_detail_egg_0');
    case 'pork':
      if (index === 1) {
        return $r('app.media.img_detail_pork_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_pork_2');
      }
      return $r('app.media.img_detail_pork_0');
    case 'chicken':
      if (index === 1) {
        return $r('app.media.img_detail_chicken_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_chicken_2');
      }
      return $r('app.media.img_detail_chicken_0');
    case 'pork_belly':
      if (index === 1) {
        return $r('app.media.img_detail_pork_belly_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_pork_belly_2');
      }
      return $r('app.media.img_detail_pork_belly_0');
    case 'ribs':
      if (index === 1) {
        return $r('app.media.img_detail_ribs_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_ribs_2');
      }
      return $r('app.media.img_detail_ribs_0');
    case 'beef_brisket':
      if (index === 1) {
        return $r('app.media.img_detail_beef_brisket_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_beef_brisket_2');
      }
      return $r('app.media.img_detail_beef_brisket_0');
    case 'chicken_wing':
      if (index === 1) {
        return $r('app.media.img_detail_chicken_wing_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_chicken_wing_2');
      }
      return $r('app.media.img_detail_chicken_wing_0');
    case 'shrimp_skin':
      if (index === 1) {
        return $r('app.media.img_detail_shrimp_skin_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_shrimp_skin_2');
      }
      return $r('app.media.img_detail_shrimp_skin_0');
    case 'shrimp':
      if (index === 1) {
        return $r('app.media.img_detail_shrimp_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_shrimp_2');
      }
      return $r('app.media.img_detail_shrimp_0');
    case 'bass':
      if (index === 1) {
        return $r('app.media.img_detail_bass_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_bass_2');
      }
      return $r('app.media.img_detail_bass_0');
    case 'basa_fillet':
      if (index === 1) {
        return $r('app.media.img_detail_basa_fillet_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_basa_fillet_2');
      }
      return $r('app.media.img_detail_basa_fillet_0');
    case 'clam':
      if (index === 1) {
        return $r('app.media.img_detail_clam_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_clam_2');
      }
      return $r('app.media.img_detail_clam_0');
    case 'seaweed':
      if (index === 1) {
        return $r('app.media.img_detail_seaweed_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_seaweed_2');
      }
      return $r('app.media.img_detail_seaweed_0');
    case 'salt':
      if (index === 1) {
        return $r('app.media.img_detail_salt_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_salt_2');
      }
      return $r('app.media.img_detail_salt_0');
    case 'soy_sauce':
      if (index === 1) {
        return $r('app.media.img_detail_soy_sauce_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_soy_sauce_2');
      }
      return $r('app.media.img_detail_soy_sauce_0');
    case 'oyster_sauce':
      if (index === 1) {
        return $r('app.media.img_detail_oyster_sauce_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_oyster_sauce_2');
      }
      return $r('app.media.img_detail_oyster_sauce_0');
    case 'cooking_wine':
      if (index === 1) {
        return $r('app.media.img_detail_cooking_wine_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_cooking_wine_2');
      }
      return $r('app.media.img_detail_cooking_wine_0');
    case 'cooking_oil':
      if (index === 1) {
        return $r('app.media.img_detail_cooking_oil_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_cooking_oil_2');
      }
      return $r('app.media.img_detail_cooking_oil_0');
    case 'pepper_powder':
      if (index === 1) {
        return $r('app.media.img_detail_pepper_powder_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_pepper_powder_2');
      }
      return $r('app.media.img_detail_pepper_powder_0');
    case 'starch':
      if (index === 1) {
        return $r('app.media.img_detail_starch_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_starch_2');
      }
      return $r('app.media.img_detail_starch_0');
    case 'tofu':
      if (index === 1) {
        return $r('app.media.img_detail_tofu_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_tofu_2');
      }
      return $r('app.media.img_detail_tofu_0');
    case 'north_tofu':
      if (index === 1) {
        return $r('app.media.img_detail_north_tofu_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_north_tofu_2');
      }
      return $r('app.media.img_detail_north_tofu_0');
    case 'dried_tofu':
      if (index === 1) {
        return $r('app.media.img_detail_dried_tofu_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_dried_tofu_2');
      }
      return $r('app.media.img_detail_dried_tofu_0');
    case 'yuba':
      if (index === 1) {
        return $r('app.media.img_detail_yuba_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_yuba_2');
      }
      return $r('app.media.img_detail_yuba_0');
    case 'tofu_sheet':
      if (index === 1) {
        return $r('app.media.img_detail_tofu_sheet_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_tofu_sheet_2');
      }
      return $r('app.media.img_detail_tofu_sheet_0');
    case 'noodles':
      if (index === 1) {
        return $r('app.media.img_detail_noodles_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_noodles_2');
      }
      return $r('app.media.img_detail_noodles_0');
    case 'rice':
      if (index === 1) {
        return $r('app.media.img_detail_rice_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_rice_2');
      }
      return $r('app.media.img_detail_rice_0');
    case 'flour':
      if (index === 1) {
        return $r('app.media.img_detail_flour_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_flour_2');
      }
      return $r('app.media.img_detail_flour_0');
    case 'dumpling':
      if (index === 1) {
        return $r('app.media.img_detail_dumpling_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_dumpling_2');
      }
      return $r('app.media.img_detail_dumpling_0');
    case 'steamed_bun':
      if (index === 1) {
        return $r('app.media.img_detail_steamed_bun_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_steamed_bun_2');
      }
      return $r('app.media.img_detail_steamed_bun_0');
    case 'tomato':
      if (index === 1) {
        return $r('app.media.img_detail_tomato_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_tomato_2');
      }
      return $r('app.media.img_detail_tomato_0');
    case 'greens':
      if (index === 1) {
        return $r('app.media.img_detail_greens_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_greens_2');
      }
      return $r('app.media.img_detail_greens_0');
    case 'winter_melon':
      if (index === 1) {
        return $r('app.media.img_detail_winter_melon_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_winter_melon_2');
      }
      return $r('app.media.img_detail_winter_melon_0');
    case 'green_pepper':
      if (index === 1) {
        return $r('app.media.img_detail_green_pepper_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_green_pepper_2');
      }
      return $r('app.media.img_detail_green_pepper_0');
    case 'broccoli':
      if (index === 1) {
        return $r('app.media.img_detail_broccoli_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_broccoli_2');
      }
      return $r('app.media.img_detail_broccoli_0');
    case 'carrot':
      if (index === 1) {
        return $r('app.media.img_detail_carrot_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_carrot_2');
      }
      return $r('app.media.img_detail_carrot_0');
    case 'corn':
      if (index === 1) {
        return $r('app.media.img_detail_corn_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_corn_2');
      }
      return $r('app.media.img_detail_corn_0');
    case 'cucumber':
      if (index === 1) {
        return $r('app.media.img_detail_cucumber_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_cucumber_2');
      }
      return $r('app.media.img_detail_cucumber_0');
    case 'green_onion':
      if (index === 1) {
        return $r('app.media.img_detail_green_onion_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_green_onion_2');
      }
      return $r('app.media.img_detail_green_onion_0');
    case 'garlic':
      if (index === 1) {
        return $r('app.media.img_detail_garlic_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_garlic_2');
      }
      return $r('app.media.img_detail_garlic_0');
    case 'potato':
      if (index === 1) {
        return $r('app.media.img_detail_potato_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_potato_2');
      }
      return $r('app.media.img_detail_potato_0');
    case 'onion':
      if (index === 1) {
        return $r('app.media.img_detail_onion_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_onion_2');
      }
      return $r('app.media.img_detail_onion_0');
    case 'lettuce':
      if (index === 1) {
        return $r('app.media.img_detail_lettuce_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_lettuce_2');
      }
      return $r('app.media.img_detail_lettuce_0');
    case 'spinach':
      if (index === 1) {
        return $r('app.media.img_detail_spinach_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_spinach_2');
      }
      return $r('app.media.img_detail_spinach_0');
    case 'enoki':
      if (index === 1) {
        return $r('app.media.img_detail_enoki_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_enoki_2');
      }
      return $r('app.media.img_detail_enoki_0');
    case 'lotus_root':
      if (index === 1) {
        return $r('app.media.img_detail_lotus_root_1');
      }
      if (index === 2) {
        return $r('app.media.img_detail_lotus_root_2');
      }
      return $r('app.media.img_detail_lotus_root_0');
    // 新增 SKU 暂无专属详情图，先复用商品主图，详情页按去重逻辑只展示一张
    case 'bamboo_shoot':
      return $r('app.media.img_diversion1');
    case 'strawberry':
      return $r('app.media.img_diversion2');
    case 'sugar_orange':
      return $r('app.media.img_diversion3');
    case 'mantis_shrimp':
      return $r('app.media.img_diversion4');
    default:
      return $r('app.media.img_product1');
  }
}

/** 取某个商品的 3 张专属详情图，顺序为 0/1/2 */
export function getCommodityDetailPictures(commodity: Commodity): Resource[] {
  let id = commodity.commodityId.startsWith('goods_') ? commodity.commodityId.substring(6) : commodity.commodityId;
  return [getCommodityDetailPicture(id, 0), getCommodityDetailPicture(id, 1), getCommodityDetailPicture(id, 2)];
}