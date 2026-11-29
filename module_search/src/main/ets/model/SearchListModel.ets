import { Observable } from 'rxjs/internal/Observable';
import { SearchCategoryBean as SearchCategoryBean } from '../bean/SearchCategoryBean';
import { ResultParams } from '../pages/SearchListPage';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { CategorySeedItem, getCategoryPicture, getFirstCategorySeeds } from 'module_base/src/main/ets/common/CategorySeed';

/**
 * @author weioule
 * @date 2025-02-23
 *
 * 搜索数据来自 CommodityRepository.search()，
 * 与首页、分类、AI 买菜共用同一份固定商品仓库，关键词同时匹配商品名和分类名。
 */
export class SearchListModel {
  rx_searchCategoryList: Observable<SearchCategoryBean[]>;
  declare searchCategoryList: (list: SearchCategoryBean[]) => void;
  rx_searchList: Observable<ResultParams>;
  declare searchList: (data: ResultParams) => void;

  // 缓存上一次搜索的全量商品结果，用于分页 + 猜你喜欢衔接
  private lastFullResult: Commodity[] = [];
  private lastKeyword: string = '';

  constructor() {
    this.rx_searchCategoryList = new Observable<SearchCategoryBean[]>((observer) => {
      this.searchCategoryList = (list) => {
        observer.next(list);
      }
    });
    this.rx_searchList = new Observable<ResultParams>((observer) => {
      this.searchList = (data) => {
        observer.next(data);
      }
    });
  }

  /** 搜索页顶部的分类筛选 Tab：名称、顺序、图标全部取自项目分类种子，与首页图标、分类页一致 */
  querySearchCategoryList(kw: string): Promise<string> {
    return new Promise((resolve, reject) => {
      let list: SearchCategoryBean[] = [];
      let categories: CategorySeedItem[] = getFirstCategorySeeds();
      for (let i = 0; i < categories.length; i++) {
        let bean = new SearchCategoryBean();
        bean.classifyId = categories[i].id;
        bean.classifyName = categories[i].name;
        bean.picUrl = getCategoryPicture(categories[i].id);
        list.push(bean);
      }
      this.searchCategoryList(list);
      resolve('');
    })
  }

  /** 搜索结果分页：第一页从仓库 search 取，后续页取缓存 + 猜你喜欢 */
  querySearchList(params: SearchListParams): Promise<string> {
    return new Promise((resolve, reject) => {
      let keyword = params.keyword ?? '';

      // 新关键词或首次搜索，刷新全量结果缓存
      if (this.lastKeyword !== keyword) {
        this.lastKeyword = keyword;
        let repoResult: Commodity[] = CommodityRepository.search(keyword);
        // 如果搜索完全没结果，用猜你喜欢兜底（所有商品）
        if (repoResult.length === 0) {
          repoResult = CommodityRepository.getAll();
        }
        this.lastFullResult = repoResult;
      }

      // 分类 Tab 过滤：按一级分类从仓库取商品 id，筛出当前搜索结果中的对应商品
      let resultList: Commodity[] = this.lastFullResult;
      if (params.classifyId.length > 0) {
        let categoryCommodities: Commodity[] = CommodityRepository.getByCategoryId(params.classifyId);
        let categoryIds: Set<string> = new Set<string>();
        for (let i = 0; i < categoryCommodities.length; i++) {
          categoryIds.add(categoryCommodities[i].commodityId);
        }
        let filtered: Commodity[] = [];
        for (let i = 0; i < resultList.length; i++) {
          if (categoryIds.has(resultList[i].commodityId)) {
            filtered.push(resultList[i]);
          }
        }
        resultList = filtered;
      }

      // 排序：销量、价格升降序，在副本上排序，避免打乱缓存的全量结果顺序
      let sortedList: Commodity[] = resultList.slice();
      if (params.searchType === 1) {
        sortedList.sort((c1: Commodity, c2: Commodity) => c2.salesVolume - c1.salesVolume);
      } else if (params.searchType === 2) {
        if (params.priceSortType === 1) {
          sortedList.sort((c1: Commodity, c2: Commodity) => c1.price - c2.price);
        } else if (params.priceSortType === -1) {
          sortedList.sort((c1: Commodity, c2: Commodity) => c2.price - c1.price);
        }
      }
      resultList = sortedList;

      let totalSize = resultList.length;
      let pageSize = params.pageSize;
      let maxPage = Math.max(1, Math.ceil(totalSize / pageSize));
      let hasNextPage = params.pageNo < maxPage;

      let searchList: Commodity[] = [];
      let guessYouLikeList: Commodity[] = [];

      // 当前页的切片
      let start = (params.pageNo - 1) * pageSize;
      let end = Math.min(start + pageSize, totalSize);
      if (start < totalSize) {
        searchList = resultList.slice(start, end);
      }

      // 最后一页之后：补猜你喜欢（仓库里所有商品，不含已命中的），按页偏移分页避免重复
      if (params.pageNo >= maxPage) {
        let allRepo = CommodityRepository.getAll();
        let hitIds: Set<string> = new Set();
        for (let i = 0; i < resultList.length; i++) {
          hitIds.add(resultList[i].commodityId);
        }
        let candidates: Commodity[] = [];
        for (let i = 0; i < allRepo.length; i++) {
          if (!hitIds.has(allRepo[i].commodityId)) {
            candidates.push(allRepo[i]);
          }
        }
        let guessStart = (params.pageNo - maxPage) * pageSize;
        for (let i = guessStart; i < candidates.length && guessYouLikeList.length < pageSize; i++) {
          guessYouLikeList.push(candidates[i]);
        }
        hasNextPage = guessStart + pageSize < candidates.length;
      }

      resolve('');

      this.searchList({
        searchList: searchList,
        currentPage: params.pageNo,
        guessYouLikeList: guessYouLikeList,
        hasNextPage: hasNextPage
      });
    })
  }
}

export interface SearchListParams {
  pageNo: number;
  keyword: string;
  pageSize: number;
  searchType: number;
  classifyId: string;
  priceSortType: number;
}
