/**
 * 配送时间管理器：跨模块共享「用户已选送达时段」
 * - 首页点击「可约xx配送」标签弹出选择弹框，选中后写入 AppStorage
 * - 确认订单页进入时自动读取并校验过期，未过期则作为默认送达时间
 * - 时段文案与 ConfirmOrderPage 保持一致：今天=尽快送达+每30分钟；明天=08:00起每30分钟
 *
 * @author weioule
 * @date 2026-11-29
 */

/** 已选时段 */
export class SelectedSlot {
  dateIndex: number = 0;
  slot: string = '';

  constructor(dateIndex: number, slot: string) {
    this.dateIndex = dateIndex;
    this.slot = slot;
  }
}

export class DeliveryTimeManager {
  /** AppStorage key：当前选中的送达时段（含日期列索引） */
  static readonly STORAGE_KEY: string = 'deliveryTimeSlot';
  /** 日期列索引：0=今天 1=明天 */
  static readonly DATE_TODAY: number = 0;
  static readonly DATE_TOMORROW: number = 1;

  /** 两位数字格式化 */
  private static fmtTime(d: Date): string {
    let h = d.getHours();
    let m = d.getMinutes();
    return (h < 10 ? '0' + h : '' + h) + ':' + (m < 10 ? '0' + m : '' + m);
  }

  /** 今天的时段：尽快送达=当前时间+10~20分钟，后续每30分钟一段到22:00 */
  static buildTodaySlots(): string[] {
    let now = new Date();
    let slots: string[] = ['尽快送达（' + DeliveryTimeManager.fmtTime(new Date(now.getTime() + 10 * 60000)) + '-' +
      DeliveryTimeManager.fmtTime(new Date(now.getTime() + 20 * 60000)) + '）'];
    let start = new Date(now);
    if (now.getMinutes() < 30) {
      start.setMinutes(30, 0, 0);
    } else {
      start.setHours(start.getHours() + 1, 0, 0, 0);
    }
    while (start.getHours() < 22) {
      let end = new Date(start.getTime() + 30 * 60000);
      slots.push(DeliveryTimeManager.fmtTime(start) + '-' + DeliveryTimeManager.fmtTime(end));
      start = end;
    }
    return slots;
  }

  /** 明天的时段：08:00 起每 30 分钟一段，到 22:00 */
  static buildTomorrowSlots(): string[] {
    let slots: string[] = [];
    let start = new Date();
    start.setHours(8, 0, 0, 0);
    while (start.getHours() < 22) {
      let end = new Date(start.getTime() + 30 * 60000);
      slots.push(DeliveryTimeManager.fmtTime(start) + '-' + DeliveryTimeManager.fmtTime(end));
      start = end;
    }
    return slots;
  }

  /** 从时段文案中解析起始时刻（HH:mm），失败返回 -1 */
  private static parseStartMinutes(slot: string): number {
    let m = slot.match(/(\d{2}):(\d{2})/);
    if (!m || m.length < 3) {
      return -1;
    }
    let h = parseInt(m[1], 10);
    let min = parseInt(m[2], 10);
    if (isNaN(h) || isNaN(min)) {
      return -1;
    }
    return h * 60 + min;
  }

  /** 判断某个时段对指定日期列是否已过期（仅「今天」会过期；「明天」永远有效） */
  static isSlotExpired(dateIndex: number, slot: string): boolean {
    if (dateIndex !== DeliveryTimeManager.DATE_TODAY) {
      return false;
    }
    let startMin = DeliveryTimeManager.parseStartMinutes(slot);
    if (startMin < 0) {
      // 解析失败时按未过期处理，避免误清用户已选时段
      return false;
    }
    let now = new Date();
    let nowMin = now.getHours() * 60 + now.getMinutes();
    // 起始时刻已过 5 分钟以上视为过期（宽容边界，避免边界抖动）
    return nowMin - startMin > 5;
  }

  /** 读取 AppStorage 中已保存的选择；若已过期则清空并返回 null */
  static loadSelected(): SelectedSlot | null {
    let raw = AppStorage.get<string>(DeliveryTimeManager.STORAGE_KEY);
    if (!raw) {
      return null;
    }
    // 存储格式：dateIndex|slot，例如 "0|14:30-15:00"
    let sep = raw.indexOf('|');
    if (sep <= 0) {
      AppStorage.setOrCreate(DeliveryTimeManager.STORAGE_KEY, '');
      return null;
    }
    let dateIndex = parseInt(raw.substring(0, sep), 10);
    let slot = raw.substring(sep + 1);
    if (isNaN(dateIndex) || slot.length === 0) {
      AppStorage.setOrCreate(DeliveryTimeManager.STORAGE_KEY, '');
      return null;
    }
    if (DeliveryTimeManager.isSlotExpired(dateIndex, slot)) {
      AppStorage.setOrCreate(DeliveryTimeManager.STORAGE_KEY, '');
      return null;
    }
    return new SelectedSlot(dateIndex, slot);
  }

  /** 把用户选择写入 AppStorage */
  static saveSelected(dateIndex: number, slot: string): void {
    AppStorage.setOrCreate(DeliveryTimeManager.STORAGE_KEY, dateIndex + '|' + slot);
  }

  /** 清除已保存的选择 */
  static clearSelected(): void {
    AppStorage.setOrCreate(DeliveryTimeManager.STORAGE_KEY, '');
  }

  /** 提取「HH:mm」用于首页标签显示，失败返回空串 */
  static extractHourMinute(slot: string): string {
    let m = slot.match(/(\d{2}):(\d{2})/);
    if (!m || m.length < 3) {
      return '';
    }
    return m[1] + ':' + m[2];
  }

  /** 首页标签未选择时展示的默认文案：取下一个最近可约时段的 HH:mm */
  static defaultLabelText(): string {
    let slots = DeliveryTimeManager.buildTodaySlots();
    // 跳过「尽快送达」项，取下一个整点/半点
    for (let i = 1; i < slots.length; i++) {
      let hm = DeliveryTimeManager.extractHourMinute(slots[i]);
      if (hm.length > 0) {
        return '可约' + hm + '配送';
      }
    }
    return '可约配送';
  }
}
