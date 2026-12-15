import { FlowerPiece } from '../model/FlowerPiece';
import { findFlowerMeta, FlowerTypeMeta } from '../model/FlowerType';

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

  /** 生成 0..count-1 的序号数组，供花瓣 / 叶片 ForEach 使用 */
  private petalList(count: number): number[] {
    const arr: number[] = [];
    for (let i = 0; i < count; i++) {
      arr.push(i);
    }
    return arr;
  }

  build() {
    Stack() {
      // 花茎
      Column()
        .width(3 * this.piece.scale)
        .height(24 * this.piece.scale)
        .backgroundColor(findFlowerMeta(this.piece.typeId).stemColor)
        .position({ x: '50%', y: findFlowerMeta(this.piece.typeId).headSize * this.piece.scale / 2 })

      // 花头（配叶为叶片簇）
      Stack() {
        if (this.selected) {
          Circle()
            .width(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale * 1.16)
            .height(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale * 1.16)
            .fill('#22E56B8A')
            .border({ width: 2, color: '#E56B8A' })
        }

        if (findFlowerMeta(this.piece.typeId).kind === 'foliage') {
          ForEach(this.petalList(findFlowerMeta(this.piece.typeId).petals), (i: number) => {
            Ellipse()
              .width(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale * 0.52)
              .height(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale * 0.24)
              .fill(findFlowerMeta(this.piece.typeId).centerColor)
              .rotate({ angle: -50 + i * (100 / findFlowerMeta(this.piece.typeId).petals), centerX: '50%', centerY: '50%' })
          }, (i: number) => 'leaf' + i)
        } else {
          ForEach(this.petalList(findFlowerMeta(this.piece.typeId).petals), (i: number) => {
            Ellipse()
              .width(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale * 0.58)
              .height(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale * 0.30)
              .fill(this.piece.color)
              .rotate({ angle: 360 / findFlowerMeta(this.piece.typeId).petals * i, centerX: '50%', centerY: '50%' })
          }, (i: number) => 'petal' + i)
          Circle()
            .width(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale * 0.26)
            .height(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale * 0.26)
            .fill(findFlowerMeta(this.piece.typeId).centerColor)
        }
      }
      .width(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale)
      .height(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale)
      .align(Alignment.Center)
    }
    .width(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale)
    .height(findFlowerMeta(this.piece.typeId).headSize * this.piece.scale + 24 * this.piece.scale)
    .align(Alignment.Top)
    .position({ x: `${this.piece.x}%`, y: `${this.piece.y}%` })
    .markAnchor({ x: '50%', y: '50%' })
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
 * 插花画布：绘制花瓶背景与全部花材节点，负责选中与拖拽交互。
 */
@Component
export struct PieceCanvas {
  @Link pieces: FlowerPiece[];
  selectedId: string = '';
  onSelect: (id: string) => void = () => { };
  onDragPiece: (id: string, dx: number, dy: number) => void = () => { };
  onAreaReady: (w: number, h: number) => void = () => { };

  build() {
    Stack() {
      // 花瓶背景装饰（瓶口 + 瓶身）
      Column() {
        Row()
          .width(48)
          .height(14)
          .backgroundColor('#C7D6DF')
          .borderRadius(6)
        Column()
          .width(100)
          .height(128)
          .borderRadius(34)
          .backgroundColor('#B7CBD6')
          .shadow({ radius: 12, color: '#22000000', offsetY: 4 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.End)
      .alignItems(HorizontalAlign.Center)
      .padding({ bottom: 8 })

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
      this.onAreaReady(Number(newArea.width), Number(newArea.height));
    })
  }
}
