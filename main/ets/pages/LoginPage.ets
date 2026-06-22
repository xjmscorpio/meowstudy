// LoginPage.ets
// 登录页面 - 邮箱登录 + 协议内嵌版

import { http } from '@kit.NetworkKit';
import { router } from '@kit.ArkUI';
import { preferences } from '@kit.ArkData';
import { BASE_URL } from '../common/Constants';
import { DEFAULT_THEME_KEY } from '../common/AppTheme';
import { formProvider, formBindingData } from '@kit.FormKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

// ============================================================
// 常量定义
// ============================================================
const TAG: string = 'LoginPage';
const DOMAIN: number = 0x0000;

// ============================================================
// 接口定义
// ============================================================
interface UserInfo {
  id: number;
  username: string;
  nickname: string;
  avatar: string;
  gender: string;
  grade: string;
  points: number;
  parent_id: number;
  signature: string;
  theme: string;
}

interface FamilyMember {
  id: number;
  nickname: string;
  avatar: string;
  signature: string;
}

interface LoginData {
  token: string;
  user: UserInfo;
  family_members: FamilyMember[] | null;
}

interface LoginResult {
  code: number;
  message: string;
  data: LoginData;
  need_activate: boolean;
  email: string;
  user_id: number;
}

interface SwitchProfileData {
  token: string;
  user: SwitchProfileUser;
}

interface SwitchProfileUser {
  id: number;
  nickname: string;
  avatar: string;
  is_vip: boolean;
  parent_id: number;
}

interface SwitchProfileResult {
  code: number;
  message: string;
  data: SwitchProfileData;
}

// ============================================================
// LoginPage 组件
// ============================================================
@Entry
@Component
struct LoginPage {
  @State username: string = '';
  @State password: string = '';
  @State errorMessage: string = '';
  @State isLoading: boolean = false;
  @State showFamilyPicker: boolean = false;
  @State familyMembers: FamilyMember[] = [];
  @State pendingToken: string = '';
  @State pendingUser: UserInfo | null = null;
  @State showSuggestions: boolean = false;
  @State filteredSuffixes: string[] = [];
  @State privacyAgreed: boolean = false;
  private emailSuffixes: string[] = ['@qq.com', '@163.com', '@gmail.com', '@outlook.com', '@126.com', '@foxmail.com'];

  async aboutToAppear(): Promise<void> {
    const prefs = await preferences.getPreferences(getContext(), 'user_info');
    const token = await prefs.get('token', '') as string;
    if (token) {
      router.replaceUrl({ url: 'pages/MainPage' });
      return;
    }
    const agreed = await prefs.get('privacy_agreed', false) as boolean;
    this.privacyAgreed = agreed;
  }

  handleEmailChange(value: string): void {
    this.username = value;
    const atIndex = value.indexOf('@');
    if (atIndex >= 0) {
      const suffix = value.substring(atIndex).toLowerCase();
      if (suffix.length > 0) {
        this.filteredSuffixes = this.emailSuffixes.filter(s => s.toLowerCase().startsWith(suffix) && s !== suffix);
      } else {
        this.filteredSuffixes = [...this.emailSuffixes];
      }
      this.showSuggestions = this.filteredSuffixes.length > 0;
    } else {
      this.showSuggestions = false;
    }
  }

  selectSuffix(suffix: string): void {
    const atIndex = this.username.indexOf('@');
    this.username = this.username.substring(0, atIndex) + suffix;
    this.showSuggestions = false;
  }

  async doLogin(): Promise<void> {
    if (!this.privacyAgreed) {
      this.errorMessage = '请先阅读并同意用户协议和隐私政策';
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    try {
      const httpRequest = http.createHttp();
      const response = await httpRequest.request(BASE_URL + '/api/login', {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json' },
        extraData: JSON.stringify({ username: this.username.trim(), password: this.password })
      });

      const result: LoginResult = JSON.parse(response.result as string) as LoginResult;
      httpRequest.destroy();

      if (result.code === 200) {
        const data = result.data;

        if (data.family_members && data.family_members.length > 0) {
          this.pendingToken = data.token;
          this.pendingUser = data.user;
          this.familyMembers = data.family_members;
          this.showFamilyPicker = true;
          this.isLoading = false;
          return;
        }

        await this.goAfterLogin(data.token, data.user);
      } else {
        this.errorMessage = result.message || '登录失败，请检查账号密码';
        if (result.need_activate) {
          router.pushUrl({ url: 'pages/ActivatePage', params: { user_id: result.user_id, email: result.email } })
            .catch((err: Error) => { console.error('[Login] pushUrl ActivatePage failed:', JSON.stringify(err)); });
        }
      }
    } catch (err) {
      console.error('[Login] doLogin error:', JSON.stringify(err));
      this.errorMessage = '无法连接服务器，请检查网络和后端';
    } finally {
      this.isLoading = false;
    }
  }

  // ⭐ 登录成功后执行：保存数据 + 通过 formId 更新卡片
  async goAfterLogin(token: string, user: UserInfo | SwitchProfileUser): Promise<void> {
    hilog.info(DOMAIN, TAG, 'goAfterLogin 被调用');

    // 1. 保存到应用 preferences
    const prefs = await preferences.getPreferences(getContext(), 'user_info');
    await prefs.put('token', token);
    await prefs.put('user_id', user.id);
    await prefs.put('active_profile_id', user.id);
    await prefs.put('privacy_agreed', true);
    await prefs.flush();

    if ((user as UserInfo).signature !== undefined) {
      const u = user as UserInfo;
      await prefs.put('username', u.username);
      await prefs.flush();
      const sigPrefs = await preferences.getPreferences(getContext(), 'settings_' + u.id);
      await sigPrefs.put('signature', u.signature || '');
      await sigPrefs.flush();
      const themePrefs = await preferences.getPreferences(getContext(), 'theme_settings_' + u.id);
      const existingTheme = await themePrefs.get('theme', '') as string;
      if (!existingTheme) {
        await themePrefs.put('theme', DEFAULT_THEME_KEY);
        await themePrefs.flush();
      }
    }

    // 2. ⭐ 从卡片 preferences 读取 formIds（而不是用 getFormsInfo）
    try {
      const cardPrefs = await preferences.getPreferences(getContext(), 'card_prefs');
      const formIdsJson: string = await cardPrefs.get('formIds', '[]') as string;
      const formIds: string[] = JSON.parse(formIdsJson) as string[];

      hilog.info(DOMAIN, TAG, '从卡片 preferences 读取到 formIds: %{public}d 个', formIds.length);

      if (formIds.length > 0) {
        // 获取签到数据
        const httpReq = http.createHttp();
        const res = await httpReq.request(BASE_URL + '/api/home', {
          method: http.RequestMethod.GET,
          header: { 'Authorization': 'Bearer ' + token }
        });
        const homeResult: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
        httpReq.destroy();

        if (homeResult.code === 200) {
          const data = homeResult.data as Record<string, Object>;
          const today = data.today as Record<string, Object>;
          const streakDays: number = (today.streak_days as number) || 0;
          hilog.info(DOMAIN, TAG, 'streakDays: %{public}d', streakDays);

          const formData = formBindingData.createFormBindingData({
            streakDays: streakDays
          });

          for (const formId of formIds) {
            if (formId) {
              await formProvider.updateForm(formId, formData);
              hilog.info(DOMAIN, TAG, '✅ 推送数据到卡片成功: %{public}s', formId);
            }
          }
        }
      } else {
        hilog.warn(DOMAIN, TAG, '⚠️ 没有找到 formIds，跳过推送');
      }
    } catch (err) {
      hilog.error(DOMAIN, TAG, '推送卡片数据失败: %{public}s', JSON.stringify(err));
    }

    // 3. 跳转到主页
    router.replaceUrl({ url: 'pages/MainPage' })
      .catch((err: Error) => {
        hilog.error(DOMAIN, TAG, 'replaceUrl failed: %{public}s', JSON.stringify(err));
      });
  }

  async selectFamilyMember(member: FamilyMember): Promise<void> {
    this.showFamilyPicker = false;
    this.isLoading = true;

    try {
      const httpRequest = http.createHttp();
      const response = await httpRequest.request(BASE_URL + '/api/switch-profile', {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + this.pendingToken },
        extraData: JSON.stringify({ sub_user_id: member.id })
      });
      const result: SwitchProfileResult = JSON.parse(response.result as string) as SwitchProfileResult;
      httpRequest.destroy();

      if (result.code === 200) {
        const data = result.data;
        await this.goAfterLogin(data.token, data.user);
      } else {
        this.errorMessage = '切换失败';
      }
    } catch (err) {
      console.error('[Login] switch-profile error:', JSON.stringify(err));
      this.errorMessage = '网络错误';
    } finally {
      this.isLoading = false;
    }
  }

  async selectMainAccount(): Promise<void> {
    this.showFamilyPicker = false;
    if (this.pendingToken && this.pendingUser) {
      await this.goAfterLogin(this.pendingToken, this.pendingUser);
    }
  }

  handleLogin(): void {
    if (this.username.trim() === '') { this.errorMessage = '请输入邮箱'; return; }
    if (this.password.trim() === '') { this.errorMessage = '请输入密码'; return; }
    this.errorMessage = '';
    this.doLogin();
  }

  @Builder
  AvatarImage(avatar: string) {
    if (avatar && avatar !== 'default' && avatar !== 'default.png' && !this.isLocalAvatar(avatar)) {
      Image(BASE_URL + '/static/avatars/' + avatar)
        .width(36).height(36).borderRadius(18).margin({ right: 10 })
    } else if (avatar && this.isLocalAvatar(avatar)) {
      Image($rawfile(`10_avatars/${avatar}`))
        .width(36).height(36).borderRadius(18).margin({ right: 10 })
    } else {
      Image(BASE_URL + '/static/avatars/default.png')
        .width(36).height(36).borderRadius(18).margin({ right: 10 })
    }
  }

  isLocalAvatar(avatar: string): boolean {
    if (!avatar) return false;
    if (avatar.startsWith('avatar_') && avatar.endsWith('.png')) {
      const num = parseInt(avatar.replace('avatar_', '').replace('.png', ''));
      return !isNaN(num) && num >= 1 && num <= 39;
    }
    return false;
  }

  build() {
    Stack() {
      Column() {
        Text('欢迎回来').fontSize(32).fontWeight(700).fontColor('#4A3728').letterSpacing(3).margin({ top: 40 })
        Text('和小猫一起继续学习吧').fontSize(14).fontColor('#A08672').margin({ top: 8 })

        Column({ space: 14 }) {
          Column() {
            TextInput({ placeholder: '邮箱', text: this.username })
              .width('100%').height(50).fontSize(15).fontColor('#4A3728').placeholderColor('#C4AFA0')
              .backgroundColor('#F5EDE4').borderRadius(14).padding({ left: 16, right: 16 })
              .onChange((value: string) => { this.handleEmailChange(value); this.errorMessage = ''; })

            if (this.showSuggestions) {
              Column() {
                ForEach(this.filteredSuffixes, (suffix: string) => {
                  Row() {
                    Text(suffix).fontSize(14).fontColor('#4A3728').padding({ left: 16, top: 10, bottom: 10 })
                  }
                  .width('100%').backgroundColor('#FFF').borderRadius(8).margin({ bottom: 2 })
                  .onClick(() => { this.selectSuffix(suffix); })
                })
              }
              .width('100%').backgroundColor('#F5EDE4').borderRadius(14).padding(4).margin({ top: 4 })
            }
          }
          .width('100%')

          TextInput({ placeholder: '密码', text: this.password })
            .width('100%').height(50).fontSize(15).fontColor('#4A3728').placeholderColor('#C4AFA0')
            .type(InputType.Password).backgroundColor('#F5EDE4').borderRadius(14)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => { this.password = value; this.errorMessage = ''; })
        }
        .width('100%').margin({ top: 24, bottom: 24 })

        Button(this.isLoading ? '登录中...' : '登录')
          .width('100%').height(50).fontSize(16).fontWeight(600).fontColor(Color.White)
          .backgroundColor(this.privacyAgreed ? '#E8864A' : '#C4AFA0').borderRadius(14).enabled(!this.isLoading)
          .onClick(() => { this.handleLogin(); })

        if (this.errorMessage !== '') {
          Text(this.errorMessage).fontSize(12).fontColor('#D4756B').margin({ top: 16 })
        }

        Row() {
          Toggle({ type: ToggleType.Checkbox, isOn: this.privacyAgreed })
            .width(18).height(18)
            .onChange((value: boolean) => { this.privacyAgreed = value; })
          Text('我已阅读并同意').fontSize(12).fontColor('#A08672').margin({ left: 6 })
          Text('《用户协议》').fontSize(12).fontColor('#E8864A').fontWeight(500)
            .onClick(() => { router.pushUrl({ url: 'pages/WebPage', params: { title: '用户协议', url: 'http://116.62.51.61/static/terms.html' } }); })
          Text('《隐私政策》').fontSize(12).fontColor('#E8864A').fontWeight(500)
            .onClick(() => { router.pushUrl({ url: 'pages/WebPage', params: { title: '隐私政策', url: 'https://agreement-drcn.hispace.dbankcloud.cn/index.html?lang=zh&agreementId=1968445998313273856' } }); })
        }
        .width('100%').margin({ top: 16 })

        Row() {
          Text('立即注册').fontSize(13).fontColor('#E8864A').fontWeight(500)
            .padding({ top: 4, bottom: 8, left: 12 })
            .onClick(() => { router.pushUrl({ url: 'pages/RegisterPage' }); })
          Blank()
          Text('找回密码').fontSize(13).fontColor('#E8864A').fontWeight(500)
            .padding({ top: 4, bottom: 8, right: 12 })
            .onClick(() => { router.pushUrl({ url: 'pages/ForgotPasswordPage' }); })
        }
        .width('100%').margin({ top: 16 })

        Blank()
      }
      .width('100%').height('100%').padding({ left: 36, right: 36, top: 60 }).backgroundColor('#FEF9F3')

      Row() {
        Image($rawfile('1_login/welcome_cat.png')).width('100%').objectFit(ImageFit.Contain)
      }
      .width('100%').position({ x: 0, y: '100%' }).translate({ x: 0, y: '-100%' }).hitTestBehavior(HitTestMode.Transparent)

      if (this.showFamilyPicker) {
        Column() {
          Column() {
            Text('选择学习身份').fontSize(20).fontWeight(700).fontColor('#4A3728').margin({ bottom: 8 })
            Text('检测到多个学习身份，请选择').fontSize(13).fontColor('#A08672').margin({ bottom: 20 })

            Row() {
              this.AvatarImage(this.pendingUser?.avatar || '')
              Text(this.pendingUser?.nickname || '主账号').fontSize(16).fontWeight(500).fontColor('#4A3728')
              Blank()
              Text('主账号').fontSize(11).fontColor('#C4AFA0')
            }
            .width('100%').padding(14).backgroundColor('#F5EDE4').borderRadius(12).margin({ bottom: 4 })
            .onClick(() => { this.selectMainAccount(); })

            ForEach(this.familyMembers, (member: FamilyMember) => {
              Row() {
                this.AvatarImage(member.avatar)
                Text(member.nickname).fontSize(16).fontWeight(500).fontColor('#4A3728')
                Blank()
              }
              .width('100%').padding(14).backgroundColor('#F5EDE4').borderRadius(12).margin({ bottom: 4 })
              .onClick(() => { this.selectFamilyMember(member); })
            })
          }
          .width('80%').padding(24).backgroundColor('#FFFDF9').borderRadius(20).shadow({ radius: 20, color: '#00000015' })
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center).backgroundColor('rgba(0,0,0,0.35)')
      }
    }
    .width('100%').height('100%')
  }
}