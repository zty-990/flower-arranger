import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { PreferencesStore } from '../store/PreferencesStore';
import { WorkRepository } from '../repository/WorkRepository';

const DOMAIN: number = 0x0000;
const TAG: string = 'FlowerArranger';

/**
 * 应用入口 Ability。
 * 负责初始化本地持久化存储、作品仓储单例，并通过 AppStorage 共享给各页面。
 */
export default class EntryAbility extends UIAbility {
  private store: PreferencesStore = new PreferencesStore();
  private repository: WorkRepository = new WorkRepository(this.store);

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, 'Ability onWindowStageCreate');
    // 初始化 Preferences 并从本地恢复作品数据
    this.store.init(this.context);
    this.repository.loadAll();
    // 仓储单例放入 AppStorage，供页面跨页面共享
    AppStorage.setOrCreate<WorkRepository>('repository', this.repository);

    windowStage.loadContent('pages/Index', (err: { code: number; message: string }) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, '加载页面失败: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      hilog.info(DOMAIN, TAG, '页面加载成功');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, 'Ability onBackground');
  }
}
