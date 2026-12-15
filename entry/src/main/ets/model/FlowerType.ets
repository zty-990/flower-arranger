/**
 * 花材目录与配色方案。
 * 课程知识点：接口定义、常量数据结构、面向对象建模。
 */

/** 花材类别：开花花材 / 配叶枝材 */
export type FlowerKind = 'bloom' | 'foliage';

/** 花材元数据接口 */
export interface FlowerTypeMeta {
  /** 花材类型编号 */
  typeId: string;
  /** 花材显示名称 */
  name: string;
  /** 面板图标（画布花头由形状按元数据绘制，emoji 仅用于选择面板） */
  glyph: string;
  /** 花材类别：开花花材 / 配叶 */
  kind: FlowerKind;
  /** 花瓣数量（配叶为叶片数量） */
  petals: number;
  /** 花头直径（vp） */
  headSize: number;
  /** 茎叶颜色 */
  stemColor: string;
  /** 花心 / 叶片主色 */
  centerColor: string;
}

/**
 * 可选花材目录（参照真实花艺搭配：主花、线条花、配花与叶材）。
 * 主花：玫瑰、百合、洋桔梗、朱顶红、绣球、康乃馨、向日葵；
 * 配花：蝴蝶兰、波斯菊、雏菊、勿忘草；叶材：尤加利叶。
 */
export const FLOWER_CATALOG: FlowerTypeMeta[] = [
  { typeId: 'rose', name: '玫瑰', glyph: '🌹', kind: 'bloom', petals: 5, headSize: 46, stemColor: '#5B8C5A', centerColor: '#FFD166' },
  { typeId: 'lily', name: '百合', glyph: '🌸', kind: 'bloom', petals: 6, headSize: 52, stemColor: '#5B8C5A', centerColor: '#F7D774' },
  { typeId: 'eustoma', name: '洋桔梗', glyph: '🌺', kind: 'bloom', petals: 5, headSize: 42, stemColor: '#6AA86A', centerColor: '#FFFFFF' },
  { typeId: 'amaryllis', name: '朱顶红', glyph: '🌷', kind: 'bloom', petals: 6, headSize: 46, stemColor: '#5B8C5A', centerColor: '#FFE08A' },
  { typeId: 'phalaenopsis', name: '蝴蝶兰', glyph: '🦋', kind: 'bloom', petals: 5, headSize: 40, stemColor: '#6AA86A', centerColor: '#F4A9C1' },
  { typeId: 'hydrangea', name: '绣球', glyph: '💐', kind: 'bloom', petals: 8, headSize: 54, stemColor: '#5B8C5A', centerColor: '#FFFFFF' },
  { typeId: 'carnation', name: '康乃馨', glyph: '🌷', kind: 'bloom', petals: 5, headSize: 40, stemColor: '#6AA86A', centerColor: '#FFD166' },
  { typeId: 'cosmos', name: '波斯菊', glyph: '🌼', kind: 'bloom', petals: 8, headSize: 42, stemColor: '#6AA86A', centerColor: '#FFD166' },
  { typeId: 'daisy', name: '雏菊', glyph: '🌼', kind: 'bloom', petals: 10, headSize: 36, stemColor: '#6AA86A', centerColor: '#FFC93C' },
  { typeId: 'forgetmenot', name: '勿忘草', glyph: '💜', kind: 'bloom', petals: 5, headSize: 28, stemColor: '#6AA86A', centerColor: '#FFFFFF' },
  { typeId: 'sunflower', name: '向日葵', glyph: '🌻', kind: 'bloom', petals: 12, headSize: 48, stemColor: '#5B8C5A', centerColor: '#8D5A2B' },
  { typeId: 'eucalyptus', name: '尤加利叶', glyph: '🌿', kind: 'foliage', petals: 4, headSize: 44, stemColor: '#4E7D5B', centerColor: '#7FA88F' }
];

/** 可选花头配色盘（参照花艺常用色系：粉、白、黄、紫、蓝、绿、橙、香槟） */
export const COLOR_PALETTE: string[] = [
  '#E56B8A', '#F4A9C1', '#FFD166', '#FFFFFF',
  '#B39DDB', '#7E9FE0', '#81C784', '#FF8A65',
  '#E89B9B', '#90A4AE', '#D7B98E', '#6AA86A'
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
