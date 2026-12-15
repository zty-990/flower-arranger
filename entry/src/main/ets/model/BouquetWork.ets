import { FlowerPiece, FlowerPieceJson } from './FlowerPiece';

/** 作品持久化结构（与 toJson 输出一一对应） */
export interface BouquetWorkJson {
  id: string;
  title: string;
  createdAt: number;
  updatedAt: number;
  pieces: FlowerPieceJson[];
}

/**
 * 一束插花作品（编辑对象 + 持久化单元）。
 * @Observed 装饰后，作品标题、花材列表变化可驱动界面刷新。
 */
@Observed
export class BouquetWork {
  /** 作品唯一标识 */
  id: string;
  /** 作品标题 */
  title: string;
  /** 创建时间戳（毫秒） */
  createdAt: number;
  /** 最近更新时间戳（毫秒） */
  updatedAt: number;
  /** 花材列表 */
  pieces: FlowerPiece[] = [];

  constructor(id: string, title: string, createdAt: number, updatedAt: number, pieces: FlowerPiece[]) {
    this.id = id;
    this.title = title;
    this.createdAt = createdAt;
    this.updatedAt = updatedAt;
    this.pieces = pieces;
  }

  /** 花材数量 */
  get pieceCount(): number {
    return this.pieces.length;
  }

  /** 序列化为可持久化对象 */
  toJson(): BouquetWorkJson {
    return {
      id: this.id,
      title: this.title,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      pieces: this.pieces.map((p: FlowerPiece) => p.toJson())
    };
  }

  /** 从持久化对象还原作品实例 */
  static fromJson(raw: Record<string, Object>): BouquetWork {
    const rawPieces: Object[] = (raw.pieces as Object[]) ?? [];
    const pieces: FlowerPiece[] = rawPieces.map((item: Object) =>
      FlowerPiece.fromJson(item as Record<string, Object>));
    return new BouquetWork(
      String(raw.id ?? ''),
      String(raw.title ?? '未命名花束'),
      Number(raw.createdAt ?? Date.now()),
      Number(raw.updatedAt ?? Date.now()),
      pieces
    );
  }
}
