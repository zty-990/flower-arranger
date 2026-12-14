import { BouquetWork } from '../model/BouquetWork';
import { FlowerPiece } from '../model/FlowerPiece';
import { MAX_PIECES_PER_WORK } from '../model/FlowerType';
import { PreferencesStore } from '../store/PreferencesStore';

/** 业务操作统一返回结构 */
export interface RepositoryResult {
  ok: boolean;
  message: string;
}

/** 添加花材返回结构：在统一结果上附带新增花材 */
export interface AddPieceResult extends RepositoryResult {
  piece?: FlowerPiece;
}

/** 花材局部更新补丁（各字段可选，越界值由模型裁剪） */
export interface PiecePatch {
  typeId?: string;
  color?: string;
  x?: number;
  y?: number;
  scale?: number;
  rotation?: number;
}

/** 花材位置随机范围（画布百分比） */
const RANDOM_X_MIN: number = 30;
const RANDOM_X_MAX: number = 70;
const RANDOM_Y_MIN: number = 35;
const RANDOM_Y_MAX: number = 80;

/**
 * 作品仓储层：承载插花业务规则、作品与花材的增删改查、本地持久化。
 * UI 层只调用仓储接口，不直接操作存储，实现分层解耦。
 */
export class WorkRepository {
  private store: PreferencesStore;
  private works: BouquetWork[] = [];

  constructor(store: PreferencesStore) {
    this.store = store;
  }

  /** 从持久化存储加载全部作品；JSON 异常时回退为空列表（异常处理） */
  loadAll(): BouquetWork[] {
    const json: string = this.store.loadWorks();
    this.works = [];
    if (json.length === 0) {
      return this.works;
    }
    try {
      const rawArr: Object[] = JSON.parse(json) as Object[];
      this.works = rawArr.map((item: Object) =>
        BouquetWork.fromJson(item as Record<string, Object>));
    } catch (err) {
      console.error('[WorkRepository] 作品数据解析失败，已回退为空: ' + JSON.stringify(err));
      this.works = [];
    }
    return this.works;
  }

  /** 获取作品列表（按更新时间倒序） */
  listWorks(): BouquetWork[] {
    return this.works.slice().sort((a: BouquetWork, b: BouquetWork) => b.updatedAt - a.updatedAt);
  }

  /** 按 id 查找作品 */
  getWork(id: string): BouquetWork | undefined {
    return this.works.find((w: BouquetWork) => w.id === id);
  }

  /** 标题规范化：去首尾空格；空标题使用默认名（边界处理） */
  normalizeTitle(title: string): string {
    const trimmed: string = (title ?? '').trim();
    return trimmed.length === 0 ? '未命名花束' : trimmed;
  }

  /** 新建作品并持久化 */
  createWork(title: string): BouquetWork {
    const now: number = Date.now();
    const work: BouquetWork = new BouquetWork(this.genId(), this.normalizeTitle(title), now, now, []);
    this.works.unshift(work);
    this.persist();
    return work;
  }

  /** 保存（覆盖）指定作品的标题与花材 */
  saveWork(id: string, title: string, pieces: FlowerPiece[]): RepositoryResult {
    const work: BouquetWork | undefined = this.getWork(id);
    if (!work) {
      return { ok: false, message: '作品不存在，无法保存' };
    }
    work.title = this.normalizeTitle(title);
    work.pieces = pieces.map((p: FlowerPiece) =>
      new FlowerPiece(p.id, p.typeId, p.color, p.x, p.y, p.scale, p.rotation));
    work.updatedAt = Date.now();
    this.persist();
    return { ok: true, message: '作品已保存' };
  }

  /** 删除作品；作品不存在时返回异常提示 */
  removeWork(id: string): RepositoryResult {
    const index: number = this.works.findIndex((w: BouquetWork) => w.id === id);
    if (index < 0) {
      return { ok: false, message: '作品不存在，无法删除' };
    }
    this.works.splice(index, 1);
    this.persist();
    return { ok: true, message: '作品已删除' };
  }

  /** 重命名作品 */
  renameWork(id: string, title: string): RepositoryResult {
    const work: BouquetWork | undefined = this.getWork(id);
    if (!work) {
      return { ok: false, message: '作品不存在，无法重命名' };
    }
    work.title = this.normalizeTitle(title);
    work.updatedAt = Date.now();
    this.persist();
    return { ok: true, message: '作品已重命名' };
  }

  /** 向作品添加一枝花材；超过数量上限时拒绝（业务规则） */
  addPiece(workId: string, typeId: string, color: string): AddPieceResult {
    const work: BouquetWork | undefined = this.getWork(workId);
    if (!work) {
      return { ok: false, message: '作品不存在，无法添加花材' };
    }
    if (work.pieceCount >= MAX_PIECES_PER_WORK) {
      return { ok: false, message: `单束作品最多 ${MAX_PIECES_PER_WORK} 枝花材` };
    }
    const piece: FlowerPiece = new FlowerPiece(
      this.genId(), typeId, color, this.randomX(), this.randomY(), 1.0, 0);
    work.pieces.push(piece);
    work.updatedAt = Date.now();
    this.persist();
    return { ok: true, message: '已添加花材', piece };
  }

  /** 移除指定花材；花材不存在时返回异常提示 */
  removePiece(workId: string, pieceId: string): RepositoryResult {
    const work: BouquetWork | undefined = this.getWork(workId);
    if (!work) {
      return { ok: false, message: '作品不存在，无法移除花材' };
    }
    const index: number = work.pieces.findIndex((p: FlowerPiece) => p.id === pieceId);
    if (index < 0) {
      return { ok: false, message: '花材不存在，无法移除' };
    }
    work.pieces.splice(index, 1);
    work.updatedAt = Date.now();
    this.persist();
    return { ok: true, message: '已移除花材' };
  }

  /** 更新花材属性（位置 / 颜色 / 尺寸 / 旋转），越界值由模型裁剪 */
  updatePiece(workId: string, pieceId: string, patch: PiecePatch): RepositoryResult {
    const work: BouquetWork | undefined = this.getWork(workId);
    if (!work) {
      return { ok: false, message: '作品不存在，无法更新花材' };
    }
    const target: FlowerPiece | undefined = work.pieces.find((p: FlowerPiece) => p.id === pieceId);
    if (!target) {
      return { ok: false, message: '花材不存在，无法更新' };
    }
    const merged: FlowerPiece = new FlowerPiece(
      target.id,
      patch.typeId ?? target.typeId,
      patch.color ?? target.color,
      patch.x ?? target.x,
      patch.y ?? target.y,
      patch.scale ?? target.scale,
      patch.rotation ?? target.rotation);
    const index: number = work.pieces.findIndex((p: FlowerPiece) => p.id === pieceId);
    work.pieces[index] = merged;
    work.updatedAt = Date.now();
    this.persist();
    return { ok: true, message: '花材已更新' };
  }

  /** 持久化到 Preferences */
  private persist(): void {
    this.store.saveWorks(JSON.stringify(this.works.map((w: BouquetWork) => w.toJson())));
  }

  /** 生成唯一 id */
  private genId(): string {
    const suffix: string = Math.floor(Math.random() * 1_000_000).toString(36);
    return 'w_' + Date.now().toString(36) + '_' + suffix;
  }

  /** 随机横向位置 */
  private randomX(): number {
    return RANDOM_X_MIN + Math.random() * (RANDOM_X_MAX - RANDOM_X_MIN);
  }

  /** 随机纵向位置 */
  private randomY(): number {
    return RANDOM_Y_MIN + Math.random() * (RANDOM_Y_MAX - RANDOM_Y_MIN);
  }
}
