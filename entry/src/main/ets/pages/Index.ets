import { router, promptAction } from '@kit.ArkUI';
import { BouquetWork } from '../model/BouquetWork';
import { FlowerPiece } from '../model/FlowerPiece';
import { WorkRepository } from '../repository/WorkRepository';
import { PieceCanvas } from '../components/PieceCanvas';
import { FlowerPalette } from '../components/FlowerPalette';

/**
 * 编辑工作台：插花画布、花材/配色选择、花材编辑与作品保存。
 * 课程知识点：状态管理 @State、自定义组件、页面导航、仓储分层、本地持久化。
 */
@Entry
@Component
struct Index {
  private repository: WorkRepository = AppStorage.get<WorkRepository>('repository') as WorkRepository;
  @State workId: string = '';
  @State title: string = '';
  @State pieces: FlowerPiece[] = [];
  @State selectedId: string = '';
  @State selectedTypeId: string = 'rose';
  @State selectedColor: string = '#E56B8A';
  @State canvasW: number = 360;
  @State canvasH: number = 480;

  aboutToAppear(): void {
    const params: Record<string, Object> | undefined = router.getParams() as Record<string, Object>;
    if (params && params.workId) {
      const work: BouquetWork | undefined = this.repository.getWork(String(params.workId));
      if (work) {
        this.workId = work.id;
        this.title = work.title;
        this.pieces = work.pieces.slice();
        return;
      }
    }
    // 无参数时新建一份草稿作品
    const draft: BouquetWork = this.repository.createWork('未命名花束');
    this.workId = draft.id;
    this.title = draft.title;
    this.pieces = [];
  }

  /** 从仓储刷新当前作品到界面状态 */
  private refresh(): void {
    const work: BouquetWork | undefined = this.repository.getWork(this.workId);
    if (work) {
      this.pieces = work.pieces.slice();
      this.title = work.title;
    }
  }

  /** 添加所选花材 */
  private addFlower(): void {
    const res = this.repository.addPiece(this.workId, this.selectedTypeId, this.selectedColor);
    promptAction.showToast({ message: res.message });
    if (res.ok) {
      this.refresh();
    }
  }

  /** 选中花材 */
  private selectPiece(id: string): void {
    this.selectedId = id;
  }

  /** 拖拽花材：vp 位移换算为画布百分比 */
  private onDragPiece = (id: string, dx: number, dy: number): void => {
    const piece: FlowerPiece | undefined = this.pieces.find((p: FlowerPiece) => p.id === id);
    if (!piece) {
      return;
    }
    const nx: number = piece.x + (this.canvasW > 0 ? dx / this.canvasW * 100 : 0);
    const ny: number = piece.y + (this.canvasH > 0 ? dy / this.canvasH * 100 : 0);
    this.repository.updatePiece(this.workId, id, { x: nx, y: ny });
    this.refresh();
  };

  /** 删除选中花材 */
  private deleteSelected(): void {
    if (this.selectedId.length === 0) {
      promptAction.showToast({ message: '请先选中一枝花材' });
      return;
    }
    const res = this.repository.removePiece(this.workId, this.selectedId);
    promptAction.showToast({ message: res.message });
    this.selectedId = '';
    this.refresh();
  }

  /** 清空画布 */
  private clearCanvas(): void {
    this.pieces.forEach((p: FlowerPiece) => {
      this.repository.removePiece(this.workId, p.id);
    });
    this.selectedId = '';
    this.toastMessage('画布已清空');
    this.refresh();
  }

  /** 保存作品（标题 + 花材列表持久化） */
  private saveWork(): void {
    const res = this.repository.saveWork(this.workId, this.title, this.pieces);
    promptAction.showToast({ message: res.message });
  }

  /** 进入作品库 */
  private goGallery(): void {
    router.pushUrl({ url: 'pages/Gallery' });
  }

  private toastMessage(msg: string): void {
    promptAction.showToast({ message: msg });
  }

  build() {
    Column() {
      // 顶部操作栏
      Row({ space: 8 }) {
        Button('←')
          .onClick(() => {
            if (Number(router.getLength()) > 1) {
              router.back();
            } else {
              this.goGallery();
            }
          })
        TextInput({ text: this.title })
          .layoutWeight(1)
          .height(40)
          .onChange((value: string) => {
            this.title = value;
          })
        Text(`${this.pieces.length} 枝`)
          .fontColor($r('app.color.ink_sub'))
      }
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })

      // 插花画布
      PieceCanvas({
        pieces: $pieces,
        selectedId: this.selectedId,
        onSelect: (id: string) => this.selectPiece(id),
        onDragPiece: this.onDragPiece,
        onAreaReady: (w: number, h: number) => {
          this.canvasW = w;
          this.canvasH = h;
        }
      })
      .layoutWeight(1)
      .padding({ left: 12, right: 12 })

      // 花材与配色面板
      FlowerPalette({
        selectedTypeId: this.selectedTypeId,
        selectedColor: this.selectedColor,
        onSelectFlower: (t: string) => { this.selectedTypeId = t; },
        onSelectColor: (c: string) => { this.selectedColor = c; }
      })

      // 底部操作栏
      Row({ space: 10 }) {
        Button('添加花材')
          .layoutWeight(1)
          .backgroundColor($r('app.color.brand_primary'))
          .onClick(() => this.addFlower())
        Button('删除选中')
          .layoutWeight(1)
          .onClick(() => this.deleteSelected())
        Button('清空')
          .layoutWeight(1)
          .onClick(() => this.clearCanvas())
        Button('保存')
          .layoutWeight(1)
          .backgroundColor($r('app.color.brand_green'))
          .onClick(() => this.saveWork())
      }
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })

      // 作品库入口
      Row() {
        Button('打开作品库')
          .width('100%')
          .backgroundColor('#FFFFFF')
          .fontColor($r('app.color.ink_main'))
          .onClick(() => this.goGallery())
      }
      .padding({ left: 12, right: 12, bottom: 12 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF3EF')
  }
}
