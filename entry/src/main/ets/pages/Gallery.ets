import { router, promptAction } from '@kit.ArkUI';
import { BouquetWork } from '../model/BouquetWork';
import { WorkRepository } from '../repository/WorkRepository';

/**
 * 作品库：作品列表、打开编辑、重命名、删除与新建作品。
 * 课程知识点：页面导航、列表渲染、状态管理、仓储调用、持久化数据展示。
 */
@Entry
@Component
struct Gallery {
  private repository: WorkRepository = AppStorage.get<WorkRepository>('repository') as WorkRepository;
  @State works: BouquetWork[] = [];
  @State editingId: string = '';
  @State renameText: string = '';

  aboutToAppear(): void {
    this.refresh();
  }

  /** 从仓储刷新作品列表 */
  private refresh(): void {
    this.works = this.repository.listWorks();
  }

  /** 打开作品进入编辑 */
  private openWork(id: string): void {
    router.pushUrl({ url: 'pages/Index', params: { workId: id } });
  }

  /** 删除作品 */
  private removeWork(id: string): void {
    const res = this.repository.removeWork(id);
    promptAction.showToast({ message: res.message });
    this.refresh();
  }

  /** 进入重命名状态 */
  private startRename(work: BouquetWork): void {
    this.editingId = work.id;
    this.renameText = work.title;
  }

  /** 确认重命名 */
  private confirmRename(id: string): void {
    const res = this.repository.renameWork(id, this.renameText);
    promptAction.showToast({ message: res.message });
    this.editingId = '';
    this.refresh();
  }

  /** 新建作品：跳转编辑页并生成新草稿 */
  private newWork(): void {
    router.replaceUrl({ url: 'pages/Index' });
  }

  /** 时间戳格式化 MM-dd HH:mm */
  private formatTime(ts: number): string {
    const d: Date = new Date(ts);
    const mm: string = `${d.getMonth() + 1}`.padStart(2, '0');
    const dd: string = `${d.getDate()}`.padStart(2, '0');
    const hh: string = `${d.getHours()}`.padStart(2, '0');
    const mi: string = `${d.getMinutes()}`.padStart(2, '0');
    return `${mm}-${dd} ${hh}:${mi}`;
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('我的花束')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
        Button('新建作品')
          .backgroundColor($r('app.color.brand_primary'))
          .onClick(() => this.newWork())
      }
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })

      // 作品列表
      Scroll() {
        Column() {
          if (this.works.length === 0) {
            Text('暂无作品，点击「新建作品」开始插花')
              .fontColor($r('app.color.ink_sub'))
              .margin({ top: 80 })
          }
          ForEach(this.works, (work: BouquetWork) => {
            Column({ space: 8 }) {
              if (this.editingId === work.id) {
                Row({ space: 8 }) {
                  TextInput({ text: this.renameText })
                    .layoutWeight(1)
                    .height(40)
                    .onChange((value: string) => {
                      this.renameText = value;
                    })
                  Button('确认')
                    .backgroundColor($r('app.color.brand_green'))
                    .onClick(() => this.confirmRename(work.id))
                }
              } else {
                Row({ space: 8 }) {
                  Column({ space: 4 }) {
                    Text(work.title)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                    Text(`${work.pieceCount} 枝 · 更新于 ${this.formatTime(work.updatedAt)}`)
                      .fontSize(12)
                      .fontColor($r('app.color.ink_sub'))
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)

                  Button('打开')
                    .onClick(() => this.openWork(work.id))
                  Button('重命名')
                    .onClick(() => this.startRename(work))
                  Button('删除')
                    .fontColor('#D9534F')
                    .onClick(() => this.removeWork(work.id))
                }
              }
            }
            .padding(12)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin({ bottom: 10 })
          }, (work: BouquetWork) => work.id)
        }
        .padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)
      .scrollable(ScrollDirection.Vertical)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF3EF')
  }
}
