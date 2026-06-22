// CardHelper.ets

import { formProvider, formBindingData } from '@kit.FormKit';
import { preferences } from '@kit.ArkData';
import { http } from '@kit.NetworkKit';
import { BASE_URL } from './Constants';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG: string = 'CardHelper';
const DOMAIN: number = 0x0000;

export class CardHelper {
  /**
   * 刷新所有卡片数据
   * @param context 上下文
   * @param token 认证token
   */
  static async refreshAllCards(context: Context, token: string): Promise<void> {
    try {
      // 1. 读取 formIds
      const cardPrefs = await preferences.getPreferences(context, 'card_prefs');
      const formIdsJson: string = await cardPrefs.get('formIds', '[]') as string;
      const formIds: string[] = JSON.parse(formIdsJson) as string[];

      if (formIds.length === 0) {
        hilog.info(DOMAIN, TAG, '没有卡片需要更新');
        return;
      }

      hilog.info(DOMAIN, TAG, '找到 %{public}d 个卡片', formIds.length);

      // 2. 请求最新数据
      const httpRequest = http.createHttp();
      const response = await httpRequest.request(BASE_URL + '/api/home', {
        method: http.RequestMethod.GET,
        header: { 'Authorization': 'Bearer ' + token }
      });
      const result: Record<string, Object> = JSON.parse(response.result as string) as Record<string, Object>;
      httpRequest.destroy();

      if (result.code !== 200) {
        hilog.warn(DOMAIN, TAG, 'API 返回错误: %{public}d', result.code);
        return;
      }

      const data = result.data as Record<string, Object>;
      const today = data.today as Record<string, Object>;
      const streakDays: number = (today.streak_days as number) || 0;

      const tasks: Array<Record<string, Object>> = (data.recommended_tasks as Array<Record<string, Object>>) || [];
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
      }

      // 3. 推送数据
      const formData = formBindingData.createFormBindingData({
        streakDays: streakDays,
        taskId: taskId,
        taskSubject: taskSubject,
        taskName: taskName,
        taskMinutes: taskMinutes
      });

      for (const formId of formIds) {
        await formProvider.updateForm(formId, formData);
        hilog.info(DOMAIN, TAG, '✅ 卡片 %{public}s 更新成功', formId);
      }
    } catch (err) {
      hilog.error(DOMAIN, TAG, '刷新卡片失败: %{public}s', JSON.stringify(err));
    }
  }
}