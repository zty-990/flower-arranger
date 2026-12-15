import { findFlowerMeta, findColor } from './FlowerType';

/** 花材持久化结构（与 toJson 输出一一对应） */
export interface FlowerPieceJson {
  id: string;
  typeId: string;
  color: string;
  x: number;
  y: number;
  scale: number;
  rotation: number;
}

/**
 * 画布上的一枝花材。
 * 使用 @Observed 装饰，使位置 / 颜色 / 尺寸变化能够驱动 ArkUI 界面刷新。
 * 坐标采用画布百分比：x ∈ [0,100]，y ∈ [0,100]。
 */
@Observed
export class FlowerPiece {
  /** 唯一标识 */
  id: string;
  /** 花材类型编号（对应 FLOWER_CATALOG.typeId） */
  typeId: string;
  /** 花头颜色 */
  color: string;
  /** 横向位置（百分比 0~100） */
  x: number;
  /** 纵向位置（百分比 0~100） */
  y: number;
  /** 缩放系数 0.6 ~ 1.6 */
  scale: number;
  /** 旋转角度（度） */
  rotation: number;

  constructor(id: string, typeId: string, color: string, x: number, y: number,
    scale: number, rotation: number) {
    this.id = id;
    this.typeId = findFlowerMeta(typeId).typeId;
    this.color = findColor(color);
    this.x = FlowerPiece.clampCoord(x);
    this.y = FlowerPiece.clampCoord(y);
    this.scale = FlowerPiece.clampScale(scale);
    this.rotation = rotation;
  }

  /** 将坐标裁剪到画布合法范围 [0,100]（边界处理） */
  private static clampCoord(v: number): number {
    if (Number.isNaN(v)) {
      return 50;
    }
    return Math.max(0, Math.min(100, v));
  }

  /** 将缩放系数裁剪到 [0.6,1.6]（边界处理） */
  private static clampScale(v: number): number {
    if (Number.isNaN(v)) {
      return 1.0;
    }
    return Math.max(0.6, Math.min(1.6, v));
  }

  /** 序列化为可持久化的普通对象 */
  toJson(): FlowerPieceJson {
    return {
      id: this.id,
      typeId: this.typeId,
      color: this.color,
      x: this.x,
      y: this.y,
      scale: this.scale,
      rotation: this.rotation
    };
  }

  /** 从持久化对象还原花材实例 */
  static fromJson(raw: Record<string, Object>): FlowerPiece {
    return new FlowerPiece(
      String(raw.id ?? ''),
      String(raw.typeId ?? 'rose'),
      String(raw.color ?? '#E56B8A'),
      Number(raw.x ?? 50),
      Number(raw.y ?? 50),
      Number(raw.scale ?? 1.0),
      Number(raw.rotation ?? 0)
    );
  }
}
