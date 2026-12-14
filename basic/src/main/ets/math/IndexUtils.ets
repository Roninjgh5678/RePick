/** 空列表返回 0；非法数字和越界值统一收敛到合法索引。 */
export function clampIndex(index: number, count: number): number {
  if (count <= 0 || !Number.isFinite(index)) {
    return 0;
  }
  return Math.min(Math.max(Math.trunc(index), 0), count - 1);
}
