import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { BASE_URL } from './Constants';

interface BadgeInfo {
  name: string;
  icon: string;
  desc: string;
}

class BadgeChecker {
  private listeners: Array<(badge: BadgeInfo) => void> = [];

  onBadge(listener: (badge: BadgeInfo) => void): void {
    this.listeners.push(listener);
  }

  clearListeners(): void {
    this.listeners = [];
  }

  async check(): Promise<void> {
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'user_info');
      const token: string = await prefs.get('token', '') as string;
      if (!token) return;

      console.info('[Badge] 开始检查待领取勋章');

      const httpRequest = http.createHttp();
      const res = await httpRequest.request(BASE_URL + '/api/pending-badges', {
        method: http.RequestMethod.GET,
        header: { 'Authorization': 'Bearer ' + token }
      });
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      console.info('[Badge] pending-badges 返回:', JSON.stringify(result));
      httpRequest.destroy();

      console.info('[Badge] 接口返回 code:', result.code);

      if (result.code === 200 && result.data) {
        const data: Record<string, Object> = result.data as Record<string, Object>;
        const badges: Array<Record<string, Object>> = (data.pending_badges as Array<Record<string, Object>>) || [];
        console.info('[Badge] 待领取数量:', badges.length);
        if (badges.length > 0) {
          const badge: Record<string, Object> = badges[0];
          const info: BadgeInfo = {
            name: (badge.name as string) || '',
            icon: (badge.icon as string) || '',
            desc: (badge.desc as string) || ''
          };
          for (const listener of this.listeners) {
            listener(info);
          }
        }
      }
    } catch (err) {
      console.error('[Badge] 检查失败:', JSON.stringify(err));
    }
  }
}

export const badgeChecker: BadgeChecker = new BadgeChecker();