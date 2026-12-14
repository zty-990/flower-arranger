import { FlowerPiece } from '../model/FlowerPiece';
import { findFlowerMeta } from '../model/FlowerType';

/**
 * 画布上的单个花材节点。
 * @ObjectLink 装饰：花材位置 / 颜色 / 尺寸变化可驱动节点刷新。
 */
@Component
struct PieceNode {
  @ObjectLink piece: FlowerPiece;
  selected: boolean = false;
  onTap: (id: string) => void = () => { };
  onDrag: (id: string, dx: number, dy: number) => void = () => { };
  private lastX: number = 0;
  private lastY: number = 0;

  build() {
    Stack() {
      Text(findFlowerMeta(this.piece.typeId).glyph)
        .fontSize(28 * this.piece.scale)
    }
    .width(52)
    .height(52)
    .borderRadius(26)
    .backgroundColor(this.selected ? '#33E56B8A' : '#14000000')
    .border({ width: this.selected ? 2 : 0, color: '#E56B8A' })
    .position({ x: `${this.piece.x}%`, y: `${this.piece.y}%` })
    .markAnchor({ x: '50%', y: '50%' })
    .rotation(this.piece.rotation)
    .onClick(() => this.onTap(this.piece.id))
    .gesture(
      PanGesture({ direction: PanDirection.All, distance: 5 })
        .onActionStart(() => {
          this.lastX = 0;
          this.lastY = 0;
        })
        .onActionUpdate((event: GestureEvent) => {
          const dx: number = event.offsetX - this.lastX;
          const dy: number = event.offsetY - this.lastY;
          this.lastX = event.offsetX;
          this.lastY = event.offsetY;
          this.onDrag(this.piece.id, dx, dy);
        })
    )
  }
}

/**
 * 插花画布：展示花瓶背景与全部花材节点，负责选中与拖拽交互。
 */
@Component
export struct PieceCanvas {
  pieces: FlowerPiece[] = [];
  selectedId: string = '';
  onSelect: (id: string) => void = () => { };
  onDragPiece: (id: string, dx: number, dy: number) => void = () => { };
  onAreaReady: (w: number, h: number) => void = () => { };

  build() {
    Stack() {
      // 花瓶背景装饰
      Column() {
        Text('🏺')
          .fontSize(72)
          .opacity(0.18)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.End)
      .padding({ bottom: 20 })

      // 花材节点层
      ForEach(this.pieces, (piece: FlowerPiece) => {
        PieceNode({
          piece: piece,
          selected: piece.id === this.selectedId,
          onTap: this.onSelect,
          onDrag: this.onDragPiece
        })
      }, (piece: FlowerPiece) => piece.id)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.canvas_bg'))
    .borderRadius(20)
    .onAreaChange((_: Area, newArea: Area) => {
      this.onAreaReady(newArea.width, newArea.height);
    })
  }
}
