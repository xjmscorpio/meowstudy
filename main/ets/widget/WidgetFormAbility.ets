// WidgetFormAbility.ets

import { formBindingData, FormExtensionAbility, formProvider } from '@kit.FormKit';
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG: string = 'WidgetFormAbility';
const DOMAIN: number = 0x0000;

// ==================== 类型定义 ====================
interface TodayData {
  streak_days: number;
}

interface ApiData {
  today: TodayData;
  recommended_tasks?: Array<Record<string, Object>>;
  user?: Record<string, Object>;
}

interface ApiResponse {
  code: number;
  message?: string;
  data: ApiData;
}

// ==================== WidgetFormAbility ====================
export default class WidgetFormAbility extends FormExtensionAbility {
  private formIds: string[] = [];

  onCreate(): void {
    hilog.info(DOMAIN, TAG, '===== WidgetFormAbility onCreate =====');
    this.loadFormIds();
  }

  async loadFormIds(): Promise<void> {
    try {
      const prefs = await preferences.getPreferences(this.context, 'card_prefs');
      const formIdsJson: string = await prefs.get('formIds', '[]') as string;
      this.formIds = JSON.parse(formIdsJson) as string[];
      hilog.info(DOMAIN, TAG, '加载已有 formIds: %{public}d 个', this.formIds.length);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'loadFormIds error: %{public}s', JSON.stringify(err));
    }
  }

  async saveFormIds(): Promise<void> {
    try {
      const prefs = await preferences.getPreferences(this.context, 'card_prefs');
      await prefs.put('formIds', JSON.stringify(this.formIds));
      await prefs.flush();
      hilog.info(DOMAIN, TAG, '保存 formIds: %{public}d 个', this.formIds.length);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'saveFormIds error: %{public}s', JSON.stringify(err));
    }
  }

  onAddForm(want: Record<string, Object>): formBindingData.FormBindingData {
    hilog.info(DOMAIN, TAG, '===== onAddForm 被调用 =====');

    const parameters: Record<string, Object> | undefined = want.parameters as Record<string, Object> | undefined;
    const formId: string = (parameters?.['ohos.extra.param.key.form_identity'] as string) || '';

    hilog.info(DOMAIN, TAG, 'formId: %{public}s', formId);

    if (formId) {
      if (!this.formIds.includes(formId)) {
        this.formIds.push(formId);
        this.saveFormIds();
      }
      hilog.info(DOMAIN, TAG, 'formIds 数量: %{public}d', this.formIds.length);

      // 卡片添加后立即更新数据（内部会清除缓存）
      this.updateFormData();
    }

    return formBindingData.createFormBindingData({
      streakDays: 0
    });
  }

  onRemoveForm(formId: string): void {
    hilog.info(DOMAIN, TAG, '===== onRemoveForm 被调用, formId: %{public}s', formId);
    const idx: number = this.formIds.indexOf(formId);
    if (idx >= 0) {
      this.formIds.splice(idx, 1);
      this.saveFormIds();
    }
  }

  onUpdateForm(formId: string): void {
    hilog.info(DOMAIN, TAG, '===== onUpdateForm 被调用, formId: %{public}s', formId);
    // 定时更新时刷新数据（内部会清除缓存）
    this.updateFormData();
  }

  async updateFormData(): Promise<void> {
    hilog.info(DOMAIN, TAG, '===== updateFormData 开始执行 =====');

    try {
      // ⭐ 步骤1：清除缓存（同步执行）
      const options: preferences.Options = { name: 'user_info' };
      preferences.removePreferencesFromCacheSync(this.context, options);
      hilog.info(DOMAIN, TAG, '已清除 preferences 缓存');

      // ⭐ 步骤2：重新读取（此时会从持久化文件加载最新数据）
      const prefs = await preferences.getPreferences(this.context, 'user_info');
      const token: string = await prefs.get('token', '') as string;

      if (!token) {
        hilog.warn(DOMAIN, TAG, '⚠️ token 为空，等待登录');
        const emptyFormData = formBindingData.createFormBindingData({
          streakDays: 0,
          taskId: 0,
          taskSubject: '',
          taskName: '',
          taskMinutes: 0
        });
        for (const id of this.formIds) {
          formProvider.updateForm(id, emptyFormData).catch((err: BusinessError) => {
            hilog.error(DOMAIN, TAG, 'updateForm error: %{public}s', err.message);
          });
        }
        return;
      }

      hilog.info(DOMAIN, TAG, 'token 存在，开始请求 API');

      const httpRequest = http.createHttp();
      const response = await httpRequest.request('http://116.62.51.61/api/home', {
        method: http.RequestMethod.GET,
        header: { 'Authorization': 'Bearer ' + token }
      });

      const result: ApiResponse = JSON.parse(response.result as string) as ApiResponse;
      httpRequest.destroy();

      if (result.code === 200) {
        const streakDays: number = result.data?.today?.streak_days || 0;
        hilog.info(DOMAIN, TAG, '获取到 streakDays: %{public}d', streakDays);

        const tasks: Array<Record<string, Object>> = result.data?.recommended_tasks || [];
        let taskId: number = 0;
        let taskSubject: string = '';
        let taskName: string = '';
        let taskMinutes: number = 0;

        if (tasks.length > 0) {
          const randomIndex: number = Math.floor(Math.random() * tasks.length);
          const task: Record<string, Object> = tasks[randomIndex];
          taskId = (task.id as number) || 0;
          taskSubject = (task.subject as string) || '';
          taskName = (task.task_name as string) || '';
          taskMinutes = (task.target_minutes as number) || 0;
          hilog.info(DOMAIN, TAG, '随机选中任务: %{public}s', taskName);
        } else {
          hilog.info(DOMAIN, TAG, '没有未开始的任务');
        }

        const formData: formBindingData.FormBindingData = formBindingData.createFormBindingData({
          streakDays: streakDays,
          taskId: taskId,
          taskSubject: taskSubject,
          taskName: taskName,
          taskMinutes: taskMinutes
        });

        for (const id of this.formIds) {
          formProvider.updateForm(id, formData).catch((err: BusinessError) => {
            hilog.error(DOMAIN, TAG, 'updateForm error: %{public}s', err.message);
          });
        }
        hilog.info(DOMAIN, TAG, '✅ 数据推送完成，共 %{public}d 张卡片', this.formIds.length);
      } else {
        hilog.warn(DOMAIN, TAG, 'API 返回错误 code: %{public}d', result.code);
      }
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'updateFormData error: %{public}s', JSON.stringify(err));
    }
  }
}