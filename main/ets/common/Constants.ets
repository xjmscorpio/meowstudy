// Constants.ets
// 全局配置常量 —— 集中管理后端地址等应用级配置

// 为 API 对象声明接口
interface ApiPaths {
  login: string;
  register: string;
  home: string;
  captchaRefresh: string;
}

// ★★★ 以后换了 IP 或部署到线上，只需要改这里 ★★★
export const BASE_URL: string = 'http://116.62.51.61';
// export const BASE_URL: string = 'https://meowstudy.xjmtool.top';

export const API: ApiPaths = {
  login: '/api/login',
  register: '/api/register',
  home: '/api/home',
  captchaRefresh: '/captcha/refresh',
};

// Constants.ets 末尾加
export function formatCount(count: number): string {
  if (count < 1000) return count.toString();
  if (count < 10000) return (count / 1000).toFixed(1) + 'K';
  if (count < 1000000) return Math.round(count / 1000).toString() + 'K';
  return (count / 1000000).toFixed(1) + 'M';
}