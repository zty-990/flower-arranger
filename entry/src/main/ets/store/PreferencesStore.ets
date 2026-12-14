import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

/**
 * 本地持久化封装：基于 Preferences 键值存储。
 * 课程知识点：Ability Kit 上下文获取、数据持久化（关闭重启后数据可恢复）。
 */
const STORE_NAME: string = 'flower_arranger_store';
const KEY_WORKS: string = 'bouquet_works';

export class PreferencesStore {
  private pref: preferences.Preferences | null = null;

  /** 在 Ability 初始化时调用，注入应用上下文 */
  init(context: common.UIAbilityContext): void {
    this.pref = preferences.getPreferencesSync(context, { name: STORE_NAME });
  }

  /** 写入全部作品的 JSON 字符串 */
  saveWorks(json: string): void {
    if (!this.pref) {
      return;
    }
    this.pref.putSync(KEY_WORKS, json);
    this.pref.flush().catch((err: Object) => {
      console.error('[PreferencesStore] 持久化写入失败: ' + JSON.stringify(err));
    });
  }

  /** 读取全部作品的 JSON 字符串，无数据时返回空串 */
  loadWorks(): string {
    if (!this.pref) {
      return '';
    }
    const value: preferences.ValueType = this.pref.getSync(KEY_WORKS, '');
    return value as string;
  }
}
