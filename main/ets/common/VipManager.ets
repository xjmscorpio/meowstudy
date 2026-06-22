// common/VipManager.ets
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { BASE_URL } from './Constants';

interface VipStatusResponse {
  code: number;
  data: VipStatusData;
}

interface VipStatusData {
  is_vip: boolean;
  expire_at: string | null;
}

interface GeneratedTypeLiteralInterface_1 {
  isVip: boolean;
  expireAt: string | null;
}

export class VipManager {
  static async isVip(): Promise<boolean> {
    try {
      const token: string = await VipManager.getToken();
      const httpRequest = http.createHttp();
      const response = await httpRequest.request(
        BASE_URL + '/api/vip-status',
        { method: http.RequestMethod.GET, header: { 'Authorization': 'Bearer ' + token } }
      );
      const result: VipStatusResponse = JSON.parse(response.result as string) as VipStatusResponse;
      httpRequest.destroy();
      if (result.code === 200) {
        return result.data.is_vip;
      }
      return false;
    } catch (err) {
      return false;
    }
  }

  static async getVipInfo(): Promise<GeneratedTypeLiteralInterface_1> {
    try {
      const token: string = await VipManager.getToken();
      const httpRequest = http.createHttp();
      const response = await httpRequest.request(
        BASE_URL + '/api/vip-status',
        { method: http.RequestMethod.GET, header: { 'Authorization': 'Bearer ' + token } }
      );
      const result: VipStatusResponse = JSON.parse(response.result as string) as VipStatusResponse;
      httpRequest.destroy();
      if (result.code === 200) {
        return { isVip: result.data.is_vip, expireAt: result.data.expire_at };
      }
      return { isVip: false, expireAt: null };
    } catch (err) {
      return { isVip: false, expireAt: null };
    }
  }

  static async activate(): Promise<boolean> {
    return false;
  }

  static isThemeLocked(themeIndex: number): boolean {
    return themeIndex >= 2;
  }

  private static async getToken(): Promise<string> {
    const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'user_info');
    return await prefs.get('token', '') as string;
  }
}