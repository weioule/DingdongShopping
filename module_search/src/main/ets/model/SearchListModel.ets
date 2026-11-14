import { Observable } from 'rxjs/internal/Observable';
import { SearchCategoryBean as SearchCategoryBean } from '../bean/SearchCategoryBean';
import { ResultParams } from '../pages/SearchListPage';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { CategorySeedItem, getFirstCategorySeeds, matchCategoryIds } from 'module_base/src/main/ets/common/CategorySeed';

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

  /** 搜索页顶部的分类筛选 Tab，用 CategorySeed 真实分类名 */
  querySearchCategoryList(kw: string): Promise<string> {
    return new Promise((resolve, reject) => {
      let list: SearchCategoryBean[] = [];
      let matchedIds: string[] = matchCategoryIds(kw);
      let categories: CategorySeedItem[] = getFirstCategorySeeds();

      // 如果关键词能命中分类，优先展示匹配的分类
      if (matchedIds.length > 0) {
        for (let i = 0; i < categories.length; i++) {
          let fc: CategorySeedItem = categories[i];
          // 只取一级分类
          if (matchedIds.indexOf(fc.id) >= 0 || kw.length === 0) {
            let bean = new SearchCategoryBean();
            bean.classifyId = fc.id;
            bean.classifyName = fc.name;
            list.push(bean);
          }
        }
        // 至少保留一个兜底
        if (list.length === 0) {
          let bean = new SearchCategoryBean();
          bean.classifyId = 'all';
          bean.classifyName = '全部';
          list.push(bean);
        }
      } else {
        // 没命中分类时，显示全部分类作为筛选
        for (let i = 0; i < categories.length; i++) {
          let bean = new SearchCategoryBean();
          bean.classifyId = categories[i].id;
          bean.classifyName = categories[i].name;
          list.push(bean);
        }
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

      let totalSize = this.lastFullResult.length;
      let pageSize = params.pageSize;
      let maxPage = Math.max(1, Math.ceil(totalSize / pageSize));
      let hasNextPage = params.pageNo < maxPage;

      let searchList: Commodity[] = [];
      let guessYouLikeList: Commodity[] = [];

      // 当前页的切片
      let start = (params.pageNo - 1) * pageSize;
      let end = Math.min(start + pageSize, totalSize);
      if (start < totalSize) {
        searchList = this.lastFullResult.slice(start, end);
      }

      // 最后一页：补猜你喜欢（仓库里所有商品，不含已命中的）
      if (params.pageNo >= maxPage) {
        let allRepo = CommodityRepository.getAll();
        let hitIds: Set<string> = new Set();
        for (let i = 0; i < this.lastFullResult.length; i++) {
          hitIds.add(this.lastFullResult[i].commodityId);
        }
        for (let i = 0; i < allRepo.length && guessYouLikeList.length < pageSize; i++) {
          if (!hitIds.has(allRepo[i].commodityId)) {
            guessYouLikeList.push(allRepo[i]);
          }
        }
        hasNextPage = guessYouLikeList.length > 0;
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
