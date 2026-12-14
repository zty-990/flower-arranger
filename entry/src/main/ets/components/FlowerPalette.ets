import { FLOWER_CATALOG, COLOR_PALETTE, FlowerTypeMeta } from '../model/FlowerType';

/**
 * 花材与配色选择面板。
 * 课程知识点：自定义组件、ForEach 列表渲染、状态回调。
 */
@Component
export struct FlowerPalette {
  selectedTypeId: string = 'rose';
  selectedColor: string = '#E56B8A';
  onSelectFlower: (typeId: string) => void = () => { };
  onSelectColor: (color: string) => void = () => { };

  build() {
    Column({ space: 10 }) {
      // 花材类型横滑列表
      Scroll(ScrollDirection.Horizontal) {
        Row({ space: 10 }) {
          ForEach(FLOWER_CATALOG, (meta: FlowerTypeMeta) => {
            Column({ space: 4 }) {
              Text(meta.glyph).fontSize(26)
              Text(meta.name).fontSize(11).fontColor($r('app.color.ink_sub'))
            }
            .padding({ left: 10, right: 10, top: 8, bottom: 8 })
            .borderRadius(14)
            .backgroundColor(this.selectedTypeId === meta.typeId ? '#33E56B8A' : '#F2F2F2')
            .onClick(() => this.onSelectFlower(meta.typeId))
          }, (meta: FlowerTypeMeta) => meta.typeId)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .width('100%')

      // 配色盘
      Row({ space: 10 }) {
        ForEach(COLOR_PALETTE, (color: string) => {
          Circle()
            .width(26)
            .height(26)
            .fill(color)
            .border({ width: this.selectedColor === color ? 2 : 0, color: '#E56B8A' })
            .onClick(() => this.onSelectColor(color))
        }, (color: string) => color)
      }
    }
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
  }
}
