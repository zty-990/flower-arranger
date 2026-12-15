import { FLOWER_CATALOG, COLOR_PALETTE, FlowerTypeMeta } from '../model/FlowerType';

/**
 * 花材与配色选择面板。
 * 课程知识点：自定义组件、ForEach 列表渲染、状态回调。
 */
@Component
export struct FlowerPalette {
  @Prop selectedTypeId: string;
  @Prop selectedColor: string;
  onSelectFlower: (typeId: string) => void = () => { };
  onSelectColor: (color: string) => void = () => { };

  build() {
    Column({ space: 10 }) {
      // 花材类型：流式网格，两行排列
      Scroll() {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(FLOWER_CATALOG, (meta: FlowerTypeMeta) => {
            Column({ space: 4 }) {
              Text(meta.glyph).fontSize(24)
              Text(meta.name).fontSize(11).fontColor($r('app.color.ink_sub'))
            }
            .margin({ left: 6, right: 6, top: 4, bottom: 4 })
            .padding({ left: 10, right: 10, top: 8, bottom: 8 })
            .borderRadius(14)
            .backgroundColor(this.selectedTypeId === meta.typeId ? '#33E56B8A' : '#F2F2F2')
            .onClick(() => this.onSelectFlower(meta.typeId))
          }, (meta: FlowerTypeMeta) => meta.typeId)
        }
      }
      .scrollable(ScrollDirection.Vertical)
      .width('100%')
      .constraintSize({ maxHeight: 108 })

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
