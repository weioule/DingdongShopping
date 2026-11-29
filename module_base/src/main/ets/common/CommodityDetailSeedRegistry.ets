import { CommodityDetailSeedItem } from './CommodityDetailSeed';
import { getVegetableDetailSeeds } from './detail/VegetableDetailSeed';
import { getMeatDetailSeeds } from './detail/MeatDetailSeed';
import { getSeafoodDetailSeeds } from './detail/SeafoodDetailSeed';
import { getSoyDetailSeeds } from './detail/SoyDetailSeed';
import { getDairyDetailSeeds } from './detail/DairyDetailSeed';
import { getFruitDetailSeeds } from './detail/FruitDetailSeed';
import { getStapleDetailSeeds } from './detail/StapleDetailSeed';
import { getSeasoningDetailSeeds } from './detail/SeasoningDetailSeed';

const ALL: CommodityDetailSeedItem[] = [
  ...getVegetableDetailSeeds(),
  ...getMeatDetailSeeds(),
  ...getSeafoodDetailSeeds(),
  ...getSoyDetailSeeds(),
  ...getDairyDetailSeeds(),
  ...getFruitDetailSeeds(),
  ...getStapleDetailSeeds(),
  ...getSeasoningDetailSeeds()
];

/** 按商品 id（不带 goods_ 前缀）取专属详情种子，不存在时返回 undefined */
export function getDetailSeed(id: string): CommodityDetailSeedItem | undefined {
  return ALL.find(s => s.id === id);
}
