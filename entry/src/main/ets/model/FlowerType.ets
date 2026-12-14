/**
 * 花材目录与配色方案。
 * 课程知识点：接口定义、常量数据结构、面向对象建模。
 */

/** 花材元数据接口 */
export interface FlowerTypeMeta {
  /** 花材类型编号 */
  typeId: string;
  /** 花材显示名称 */
  name: string;
  /** 画布上使用的图形符号（无图片素材时以符号渲染，保证工程可直接运行） */
  glyph: string;
  /** 茎叶颜色 */
  stemColor: string;
}

/** 可选花材目录：玫瑰、郁金香、洋桔梗、向日葵、雏菊、尤加利叶 */
export const FLOWER_CATALOG: FlowerTypeMeta[] = [
  { typeId: 'rose', name: '玫瑰', glyph: '🌹', stemColor: '#5B8C5A' },
  { typeId: 'tulip', name: '郁金香', glyph: '🌷', stemColor: '#5B8C5A' },
  { typeId: 'eustoma', name: '洋桔梗', glyph: '🌸', stemColor: '#6AA86A' },
  { typeId: 'sunflower', name: '向日葵', glyph: '🌻', stemColor: '#5B8C5A' },
  { typeId: 'daisy', name: '雏菊', glyph: '🌼', stemColor: '#6AA86A' },
  { typeId: 'eucalyptus', name: '尤加利叶', glyph: '🌿', stemColor: '#4E7D5B' }
];

/** 可选花头配色盘 */
export const COLOR_PALETTE: string[] = [
  '#E56B8A', '#F4A9C1', '#FFD166', '#FFFFFF',
  '#B39DDB', '#81C784', '#FF8A65', '#90A4AE'
];

/** 单束作品允许的最大花材数量（业务规则：边界限制） */
export const MAX_PIECES_PER_WORK: number = 20;

/** 按 typeId 查找花材元数据，未命中返回目录第一项 */
export function findFlowerMeta(typeId: string): FlowerTypeMeta {
  for (const meta of FLOWER_CATALOG) {
    if (meta.typeId === typeId) {
      return meta;
    }
  }
  return FLOWER_CATALOG[0];
}

/** 按颜色值查找配色，未命中返回配色盘第一项 */
export function findColor(color: string): string {
  for (const c of COLOR_PALETTE) {
    if (c === color) {
      return c;
    }
  }
  return COLOR_PALETTE[0];
}
