// HttpClient.ets
// 通用网络请求工具类 - 封装 BaseURL + Token 自动注入

import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { BASE_URL, formatCount } from '../common/Constants';

class HttpClient {
  // ★★★ 以后换了 IP 或部署到线上，只需要改这里 ★★★
  private baseUrl: string = BASE_URL;

  // 获取存储的 Token
  async getToken(): Promise<string> {
    try {
      let prefs = await preferences.getPreferences(getContext(), 'user_info');
      let token = await prefs.get('token', '');
      return token as string;
    } catch (err) {
      return '';
    }
  }

  // GET 请求
  async get<T>(path: string): Promise<T> {
    let httpRequest = http.createHttp();
    let token = await this.getToken();

    let header: Record<string, string> = {
      'Content-Type': 'application/json'
    };
    if (token !== '') {
      header['Authorization'] = 'Bearer ' + token;
    }

    let response = await httpRequest.request(
      this.baseUrl + path,
      {
        method: http.RequestMethod.GET,
        header: header
      }
    );

    let result: T = JSON.parse(response.result as string) as T;
    httpRequest.destroy();
    return result;
  }

  // POST 请求
  async post<T>(path: string, body: object): Promise<T> {
    let httpRequest = http.createHttp();
    let token = await this.getToken();

    let header: Record<string, string> = {
      'Content-Type': 'application/json'
    };
    if (token !== '') {
      header['Authorization'] = 'Bearer ' + token;
    }

    let response = await httpRequest.request(
      this.baseUrl + path,
      {
        method: http.RequestMethod.POST,
        header: header,
        extraData: JSON.stringify(body)
      }
    );

    let result: T = JSON.parse(response.result as string) as T;
    httpRequest.destroy();
    return result;
  }
}

// 导出单例，其他页面直接 import 使用
export default new HttpClient();