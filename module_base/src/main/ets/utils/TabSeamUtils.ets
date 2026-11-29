/**
 * @author weioule
 * @date 2026-11-22
 * S 形分割 tab 的交界线绘制工具
 * 详情页「单品购买 / 灵感菜谱」与凑单助手「配送费 / 满3减3」共用同一套曲线轮廓
 */

/**
 * 交界 S 曲线的轮廓表：[行内纵向比例 0~1, 相对中线的横向偏移(占行宽比例)]。
 * 数据来自参考图逐行像素采样（顶部 0.381、底部 0.4615，均值 0.4213），
 * 横向偏移已按"参考行高/本行行高"的比例放大，保证倾斜角度与参考图一致。
 */
const TAB_SEAM_PROFILE: number[][] = [
  [0.000, -0.0553], [0.019, -0.0443], [0.038, -0.0382], [0.057, -0.0333],
  [0.095, -0.0247], [0.152, -0.0161], [0.210, -0.0100], [0.267, -0.0063],
  [0.324, -0.0027], [0.381, -0.0002], [0.438, 0.0035], [0.495, 0.0059],
  [0.552, 0.0096], [0.610, 0.0120], [0.667, 0.0157], [0.724, 0.0182],
  [0.781, 0.0218], [0.838, 0.0255], [0.895, 0.0329], [0.952, 0.0427],
  [1.000, 0.0549]
];

/**
 * 绘制选中侧的白色区域：交界线使用 TAB_SEAM_PROFILE 采样轮廓，
 * 再用 Catmull-Rom 转三次贝塞尔平滑连接；右侧选中时整体镜像。
 * @param ctx Canvas 上下文
 * @param w Canvas 宽度
 * @param h Canvas 高度
 * @param rightSelected 是否为右侧 tab 选中
 */
export function drawTabSeam(ctx: CanvasRenderingContext2D, w: number, h: number, rightSelected: boolean): void {
  if (w <= 0 || h <= 0) {
    return;
  }
  const mid: number = w / 2;
  const dir: number = rightSelected ? -1 : 1;
  const xs: number[] = [];
  const ys: number[] = [];
  for (let i = 0; i < TAB_SEAM_PROFILE.length; i++) {
    xs.push(mid + dir * TAB_SEAM_PROFILE[i][1] * w);
    ys.push(TAB_SEAM_PROFILE[i][0] * h);
  }
  ctx.clearRect(0, 0, w, h);
  ctx.beginPath();
  ctx.moveTo(rightSelected ? w : 0, 0);
  ctx.lineTo(xs[0], ys[0]);
  for (let i = 0; i < TAB_SEAM_PROFILE.length - 1; i++) {
    const prev: number = i > 0 ? i - 1 : i;
    const next: number = i + 2 < TAB_SEAM_PROFILE.length ? i + 2 : i + 1;
    const c1x: number = xs[i] + (xs[i + 1] - xs[prev]) / 6;
    const c1y: number = ys[i] + (ys[i + 1] - ys[prev]) / 6;
    const c2x: number = xs[i + 1] - (xs[next] - xs[i]) / 6;
    const c2y: number = ys[i + 1] - (ys[next] - ys[i]) / 6;
    ctx.bezierCurveTo(c1x, c1y, c2x, c2y, xs[i + 1], ys[i + 1]);
  }
  ctx.lineTo(rightSelected ? w : 0, h);
  ctx.closePath();
  ctx.fillStyle = '#FFFFFF';
  ctx.fill();
}
