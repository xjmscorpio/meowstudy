// ProfileContent.ets
// 我的页面内容组件，供 MainPage 调用
import { router, promptAction } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { buffer } from '@kit.ArkTS';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { fileIo } from '@kit.CoreFileKit';
import { getHomeGradient } from '../common/AppStyles';
import { currentTheme, switchTheme, ThemeConfig, THEME_MAP, DEFAULT_THEME_KEY, getTextOnBg } from '../common/AppTheme';
import { BASE_URL, formatCount } from '../common/Constants';
import { reminderAgent } from '@kit.BackgroundTasksKit';
import { McBarChart, Options } from '@mcui/mccharts';
import { soundManager } from '../common/SoundManager';
import { pasteboard } from '@kit.BasicServicesKit';

interface DayTaskData {
  label: string;
  completed: number;
  uncompleted: number;
}

interface SubjectDetail {
  name: string;
  completed: number;
  uncompleted: number;
  totalTime: string;
}
interface UserProfile {
  nickname: string;
  avatar: string;
  userLevel: number;
  userTitle: string;
  daysToNext: number;
  nextLevel: number;
  signature: string;
}

interface ThemeEntry {
  name: string;
  key: string;
}

interface FamilyMember {
  id: number;
  nickname: string;
  avatar: string;
  signature: string;
}

interface MemberStats {
  totalMinutes: number;
  totalTasks: number;
  totalPomodoros: number;
  completionRate: number;
  totalHours: number;
  dailyTaskData: DayTaskData[];
  todaySubjectData: SubjectDetail[];
}

@Component
export struct ProfileContent {
  @State user: UserProfile = {
    nickname: '加载中...',
    avatar: 'default',
    userLevel: 1,
    userTitle: '见习书童',
    daysToNext: 0,
    nextLevel: 0,
    signature: ''
  };
  @State isLoading: boolean = true;
  @State isVip: boolean = false;
  @State vipExpireAt: string | null = null;
  @State parentId: number = 0;
  @Consume @Watch('onRefreshFlagChange') refreshFlag: number;
  @Consume activePageGlobal: string;
  @State showAvatarPicker: boolean = false;
  @State showPasswordModal: boolean = false;
  @State showNicknameModal: boolean = false;
  @State showSignatureModal: boolean = false;
  @State showReminderModal: boolean = false;
  @State showThemeModal: boolean = false;
  @State editNickname: string = '';
  @State editSignature: string = '';
  @State oldPassword: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State reminderEnabled: boolean = false;
  @State reminderHour: number = 8;
  @State reminderMinute: number = 0;
  @State currentThemeIndex: number = 0;
  @State showSoundModal: boolean = false;
  @State soundEnabled: boolean = true;
  @State vibrateEnabled: boolean = true;
  @State showAboutModal: boolean = false;
  @State showFamilyModal: boolean = false;
  @State familyMembers: FamilyMember[] = [];
  @State newFamilyNickname: string = '';
  @State showMemberStats: boolean = false;
  @State memberStats: MemberStats = {
    totalMinutes: 0,
    totalTasks: 0,
    totalPomodoros: 0,
    completionRate: 0,
    totalHours: 0,
    dailyTaskData: [],
    todaySubjectData: []
  };
  @State memberStatsName: string = '';
  @State dailyChartOptions: Options = new Options({});
  @State taskCountChartOptions: Options = new Options({});
  @State showVipSettingsModal: boolean = false;

  @State showRedeemModal: boolean = false;
  @State redeemCode: string = '';

  @State showInviteModal: boolean = false;
  @State inviteCode: string = '';
  @State invitedCount: number = 0;
  @State totalDays: number = 0;

  async loadInviteInfo(): Promise<void> {
    try {
      const token: string = await this.getToken();
      const h = http.createHttp();
      const res = await h.request(BASE_URL + '/api/invite-info', {
        method: http.RequestMethod.GET,
        header: { 'Authorization': 'Bearer ' + token }
      });
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      h.destroy();
      console.info('[Profile] invite-info 返回:', JSON.stringify(result));
      if (result.code === 200) {
        const data: Record<string, Object> = result.data as Record<string, Object>;
        this.inviteCode = (data.invite_code as string) || '';
        this.invitedCount = (data.invited_count as number) || 0;
        this.totalDays = (data.total_days as number) || 0;
        console.info('[Profile] invitedCount:', this.invitedCount, 'totalDays:', this.totalDays);
      }
    } catch (e) {}
  }

  private defaultAvatars: string[] = this.buildDefaultAvatars();
  private hourRange: string[] = ['00','01','02','03','04','05','06','07','08','09','10','11','12','13','14','15','16','17','18','19','20','21','22','23'];
  private minuteRange: string[] = ['00','05','10','15','20','25','30','35','40','45','50','55'];
  private themeEntries: ThemeEntry[] = [];
  private themeNames: string[] = [];
  private themeKeys: string[] = [];
  private themeIndexBeforeEdit: number = 0;
  private themeFreeFlags: boolean[] = [];

  private buildDefaultAvatars(): string[] {
    const list: string[] = [];
    for (let i = 1; i <= 39; i++) {
      list.push(`avatar_${i}.png`);
    }
    return list;
  }

  onRefreshFlagChange() {
    if (this.activePageGlobal === 'profile') {
      this.loadProfile();
    }
  }

  getDefaultTheme(): string {
    return DEFAULT_THEME_KEY;
  }

  async submitRedeem(): Promise<void> {
    const code: string = this.redeemCode.trim();
    if (!code) {
      AlertDialog.show({ message: '请输入兑换码' });
      return;
    }
    try {
      const token: string = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(BASE_URL + '/api/redeem', {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
        extraData: JSON.stringify({ code: code })
      });
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      httpRequest.destroy();
      if (result.code === 200) {
        AlertDialog.show({
          message: (result.message as string) || '兑换成功',
          alignment: DialogAlignment.Center,
          buttons: [{ value: '好的', fontColor: currentTheme.primaryActive, action: () => {} }]
        });
        this.showRedeemModal = false;
        this.redeemCode = '';
        this.loadProfile();
      } else {
        AlertDialog.show({ message: (result.message as string) || '兑换失败' });
      }
    } catch (err) {
      AlertDialog.show({ message: '网络错误' });
    }
  }

  async viewMemberStats(member: FamilyMember) {
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(BASE_URL + '/api/member-stats', {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
        extraData: JSON.stringify({ sub_user_id: member.id })
      });
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      httpRequest.destroy();

      if (result.code === 200 && result.data) {
        const d = result.data as Record<string, Object>;
        this.memberStats.totalMinutes = (d.totalMinutes as number) || 0;
        this.memberStats.totalPomodoros = (d.totalPomodoros as number) || 0;
        this.memberStats.totalTasks = (d.totalTasks as number) || 0;
        this.memberStats.totalHours = (d.totalHours as number) || 0;
        this.memberStats.dailyTaskData = (d.dailyTaskData as DayTaskData[]) || [];
        this.memberStats.todaySubjectData = (d.todaySubjectData as SubjectDetail[]) || [];
        this.memberStatsName = member.nickname;
        this.showMemberStats = true;
      }
    } catch (e) {
      console.error('[Profile] viewMemberStats error:', JSON.stringify(e));
    }
    this.memberStatsName = member.nickname;
    this.showMemberStats = true;
    this.initDailyChart();
    this.initTaskCountChart();
  }

  async getUserId(): Promise<string> {
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('user_id', '') as string;
    } catch (e) {
      return '';
    }
  }

  async getToken(): Promise<string> {
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('token', '') as string;
    } catch (e) {
      return '';
    }
  }

  async loadProfile() {
    this.isLoading = true;
    try {
      const token: string = await this.getToken();
      if (!token) {
        this.isLoading = false;
        return;
      }
      const httpRequest = http.createHttp();
      const response = await httpRequest.request(BASE_URL + '/api/profile', {
        method: http.RequestMethod.GET,
        header: { 'Authorization': 'Bearer ' + token }
      });
      const result: Record<string, Object> = JSON.parse(response.result as string) as Record<string, Object>;
      httpRequest.destroy();

      if (result.code === 200) {
        const data: Record<string, Object> = result.data as Record<string, Object>;
        this.user.nickname = (data.nickname as string) || '学友';
        this.user.avatar = (data.avatar as string) || 'default';
        this.user.userLevel = (data.current_level as number) || 1;
        this.user.userTitle = (data.user_title as string) || '见习书童';
        this.user.daysToNext = (data.days_to_next as number) || 0;
        this.user.nextLevel = (data.next_level as number) || 1;
        this.isVip = (data.is_vip as boolean) || false;
        this.vipExpireAt = (data.vip_expire_at as string) || null;
        this.parentId = (data.parent_id as number) || 0;

        const soundEnabled: boolean = (data.sound_enabled as boolean) || false;
        this.soundEnabled = soundEnabled;
        soundManager.setEnabled(soundEnabled);
        console.info('[Profile] loadProfile 同步音效:', soundEnabled);
        // 预加载家庭成员
        if (this.isVip && this.parentId === 0) {
          this.loadFamilyMembers();
        }
      }

      // 加载签名
      const userId: string = await this.getUserId();
      const sigPrefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'settings_' + userId);
      this.user.signature = await sigPrefs.get('signature', '') as string;

      // 加载主题
      const themePrefs = await preferences.getPreferences(getContext(), 'theme_settings_' + userId);
      const defaultTheme: string = DEFAULT_THEME_KEY;
      const savedTheme = await themePrefs.get('theme', defaultTheme) as string;
      console.info('[Profile] 加载主题, userId:', userId, 'theme:', savedTheme);  // ← 加这行
      const idx: number = this.themeKeys.indexOf(savedTheme);
      if (idx >= 0) {
        this.currentThemeIndex = idx;
      }
    } catch (e) {
      console.error('[Profile] loadProfile error:', JSON.stringify(e));
    } finally {
      this.isLoading = false;
    }
  }

  async loadThemeSetting(): Promise<void> {
    const userId: string = await this.getUserId();
    const themePrefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'theme_settings_' + userId);
    const defaultTheme: string = DEFAULT_THEME_KEY;
    const saved = await themePrefs.get('theme', defaultTheme) as string;
    console.info('[Profile] loadThemeSetting, userId:', userId, 'saved:', saved);
    const idx: number = this.themeKeys.indexOf(saved);
    if (idx >= 0) {
      this.currentThemeIndex = idx;
    }
  }


  async loadReminderSetting(): Promise<void> {
    try {
      const userId: string = await this.getUserId();
      const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'settings_' + userId);
      this.reminderEnabled = await prefs.get('reminderEnabled', false) as boolean;
      this.reminderHour = await prefs.get('reminderHour', 8) as number;
      this.reminderMinute = await prefs.get('reminderMinute', 0) as number;
    } catch (e) {}
  }

  async publishReminder(hour: number, minute: number): Promise<void> {
    try {
      // 先取消已有提醒
      let reminderPrefs = await preferences.getPreferences(getContext(), 'reminder_info');
      let existingId = await reminderPrefs.get('reminder_id', -1) as number;
      if (existingId !== -1) {
        await reminderAgent.cancelReminder(existingId);
      }

      // 创建新提醒
      let alarmReq: reminderAgent.ReminderRequestAlarm = {
        reminderType: reminderAgent.ReminderType.REMINDER_TYPE_ALARM,
        title: '喵学提醒',
        content: '该学习啦！小猫在等你哦 🐱',
        hour: hour,
        minute: minute,
        daysOfWeek: [0, 1, 2, 3, 4, 5, 6],
        ringDuration: 5,
        snoozeTimes: 2
      };

      let reminderId = await reminderAgent.publishReminder(alarmReq);
      console.info('[Reminder] 已创建提醒, id:', reminderId);

      await reminderPrefs.put('reminder_id', reminderId);
      await reminderPrefs.flush();
    } catch (e) {
      console.error('[Reminder] publish error:', JSON.stringify(e));
    }
  }

  async cancelReminder(): Promise<void> {
    try {
      let reminderPrefs = await preferences.getPreferences(getContext(), 'reminder_info');
      let existingId = await reminderPrefs.get('reminder_id', -1) as number;
      if (existingId !== -1) {
        await reminderAgent.cancelReminder(existingId);
        await reminderPrefs.put('reminder_id', -1);
        await reminderPrefs.flush();
      }
    } catch (e) {
      console.error('[Reminder] cancel error:', JSON.stringify(e));
    }
  }

  async loadFamilyMembers() {
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(BASE_URL + '/api/family', {
        method: http.RequestMethod.GET,
        header: { 'Authorization': 'Bearer ' + token }
      });
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      httpRequest.destroy();
      if (result.code === 200 && result.data) {
        const data = result.data as Record<string, Object>;
        this.familyMembers = (data.family as FamilyMember[]) || [];
        console.info('[Family] members:', JSON.stringify(this.familyMembers));
      }
    } catch (e) {}
  }

  async addFamilyMember() {
    const nickname = this.newFamilyNickname.trim();
    if (!nickname) return;
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(BASE_URL + '/api/family/add', {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
        extraData: JSON.stringify({ nickname: nickname })
      });
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      httpRequest.destroy();
      if (result.code === 200) {
        this.newFamilyNickname = '';
        this.loadFamilyMembers();
        promptAction.showToast({ message: '添加成功' });
      } else {
        promptAction.showToast({ message: (result.message as string) || '添加失败' });
      }
    } catch (e) {
      promptAction.showToast({ message: '网络错误' });
    }
  }

  async deleteFamilyMember(member: FamilyMember) {
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      await httpRequest.request(BASE_URL + '/api/family/delete', {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
        extraData: JSON.stringify({ sub_user_id: member.id })
      });
      httpRequest.destroy();
      this.loadFamilyMembers();
      promptAction.showToast({ message: '已删除' });
    } catch (e) {
      promptAction.showToast({ message: '网络错误' });
    }
  }

  initDailyChart(): void {
    const completedData: number[] = [];
    const uncompletedData: number[] = [];
    const labels: string[] = [];
    for (let day of this.memberStats.dailyTaskData) {
      labels.push(day.label);
      completedData.push(day.completed);
      uncompletedData.push(day.uncompleted);
    }
    this.dailyChartOptions = new Options({
      color: ['#5B9BD5', '#E57373'],
      xAxis: { data: labels },
      yAxis: { name: '个' },
      legend: { show: true },
      series: [
        { name: '已完成', data: completedData },
        { name: '未完成', data: uncompletedData }
      ],
      tooltip: { show: true }
    });
  }

  initTaskCountChart(): void {
    const data: number[] = [];
    const labels: string[] = [];
    for (let day of this.memberStats.dailyTaskData) {
      labels.push(day.label);
      data.push(day.completed);
    }
    this.taskCountChartOptions = new Options({
      color: ['#5B9BD5'],
      xAxis: { data: labels },
      yAxis: { name: '个' },
      legend: { show: false },
      series: [{ data: data, type: 'bar', barStyle: { borderRadius: [4, 4, 0, 0] } }],
      tooltip: { show: true }
    });
  }

  getVipRemainingDays(): string {
    if (!this.vipExpireAt) return '未知';
    const now = new Date().getTime();
    const expire = new Date(this.vipExpireAt).getTime();
    const days = Math.ceil((expire - now) / (1000 * 60 * 60 * 24));
    return days > 0 ? days.toString() : '已过期';
  }

  async selectDefaultAvatar(avatar: string) {
    this.user.avatar = avatar;
    this.showAvatarPicker = false;
    try {
      const token: string = await this.getToken();
      const h = http.createHttp();
      await h.request(`${BASE_URL}/api/settings`, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
        extraData: JSON.stringify({ avatar: avatar })
      });
      h.destroy();
    } catch (e) {}
  }

  async selectFromGallery() {
    this.showAvatarPicker = false;
    try {
      const photoPicker = new photoAccessHelper.PhotoViewPicker();
      const result = await photoPicker.select({
        MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      });
      if (result && result.photoUris.length > 0) {
        await this.uploadAvatar(result.photoUris[0]);
      }
    } catch (err) {
      AlertDialog.show({ message: '选择图片失败' });
    }
  }

  async uploadAvatar(uri: string) {
    try {
      const file = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
      const stat = fileIo.statSync(uri);
      if (stat.size > 2 * 1024 * 1024) {
        AlertDialog.show({ message: '图片不能超过 2MB' });
        fileIo.closeSync(file);
        return;
      }
      const arrayBuffer = new ArrayBuffer(1024 * 1024);
      const readLen = fileIo.readSync(file.fd, arrayBuffer);
      fileIo.closeSync(file);
      if (readLen === 0) {
        AlertDialog.show({ message: '读取图片失败' });
        return;
      }
      const token: string = await this.getToken();
      const httpRequest = http.createHttp();
      const boundary = '----WebKitFormBoundary' + Math.random().toString(36).substring(2);
      const fileName = `avatar_${Date.now()}.jpg`;
      const header = `--${boundary}\r\nContent-Disposition: form-data; name="avatar"; filename="${fileName}"\r\nContent-Type: image/jpeg\r\n\r\n`;
      const footer = `\r\n--${boundary}--\r\n`;
      const headerBuffer = buffer.from(header, 'utf-8').buffer;
      const footerBuffer = buffer.from(footer, 'utf-8').buffer;
      const fileBuffer = arrayBuffer.slice(0, readLen);
      const totalLength = headerBuffer.byteLength + fileBuffer.byteLength + footerBuffer.byteLength;
      const uploadBuffer = new ArrayBuffer(totalLength);
      const uploadArray = new Uint8Array(uploadBuffer);
      uploadArray.set(new Uint8Array(headerBuffer), 0);
      uploadArray.set(new Uint8Array(fileBuffer), headerBuffer.byteLength);
      uploadArray.set(new Uint8Array(footerBuffer), headerBuffer.byteLength + fileBuffer.byteLength);
      const res = await httpRequest.request(`${BASE_URL}/upload-avatar`, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': `multipart/form-data; boundary=${boundary}`,
          'Authorization': 'Bearer ' + token,
          'Content-Length': totalLength.toString()
        },
        extraData: uploadBuffer,
        expectDataType: http.HttpDataType.STRING,
      });
      if (res.responseCode === 200 || res.responseCode === 302) {
        await this.loadProfile();
        AlertDialog.show({ message: '头像更换成功' });
      } else {
        AlertDialog.show({ message: '上传失败' });
      }
      httpRequest.destroy();
    } catch (err) {
      AlertDialog.show({ message: '上传头像失败' });
    }
  }

  async changePassword() {
    if (!this.oldPassword || !this.newPassword) {
      AlertDialog.show({ message: '请填写旧密码和新密码' });
      return;
    }
    if (this.newPassword !== this.confirmPassword) {
      AlertDialog.show({ message: '两次新密码不一致' });
      return;
    }
    try {
      const token: string = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(`${BASE_URL}/api/settings`, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
        extraData: JSON.stringify({ old_password: this.oldPassword, new_password: this.newPassword })
      });
      httpRequest.destroy();
      if (res.responseCode === 200) {
        this.showPasswordModal = false;
        promptAction.showToast({ message: '密码修改成功' });
      }
    } catch (e) {
      promptAction.showToast({ message: '网络异常' });
    }
  }

  logout() {
    AlertDialog.show({
      title: '退出登录',
      message: '确定退出当前账号吗？',
      buttons: [
        { value: '取消', fontColor: currentTheme.textSecondary, action: () => {} },
        {
          value: '退出',
          fontColor: '#FFFFFF',
          backgroundColor: '#FF5A52',
          action: async () => {
            const prefs = await preferences.getPreferences(getContext(), 'user_info');
            await prefs.delete('token');
            await prefs.flush();
            router.clear();
            router.pushUrl({ url: 'pages/LoginPage' });
          }
        }
      ]
    });
  }

  aboutToAppear(): void {
    this.loadProfile();
    this.loadThemeList();
    this.loadReminderSetting();

    setTimeout(async () => {
      if (this.reminderEnabled) {
        await this.publishReminder(this.reminderHour, this.reminderMinute);
      }
    }, 500);
  }

  loadThemeList(): void {
    this.themeEntries = [];
    this.themeNames = [];
    this.themeKeys = [];
    this.themeFreeFlags = [];
    const keys: string[] = Object.keys(THEME_MAP);
    for (let i = 0; i < keys.length; i++) {
      const key: string = keys[i];
      const cfg: ThemeConfig = THEME_MAP[key];
      this.themeKeys.push(key);
      this.themeNames.push(cfg.displayName);
      this.themeEntries.push({ name: cfg.displayName, key: key });
      this.themeFreeFlags.push(key === 'SeaSaltTheme' || key === 'NightLampTheme');
    }
  }

  @Builder
  MenuItem(icon: Resource, label: string) {
    Row() {
      Image(icon).width(20).height(20).objectFit(ImageFit.Contain).margin({ right: 8 })
      Text(label).fontSize(15).fontWeight(500).fontColor(currentTheme.textPrimary).layoutWeight(1)
      Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
    }
    .width('100%')
    .padding({ top: 14, bottom: 14, left: 18, right: 18 })
    .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })
  }

  build() {
    Stack() {
      Column() {
        if (this.isLoading) {
          Column() {
            LoadingProgress().width(48).height(48).color(currentTheme.primaryActive)
          }.width('100%').height('100%').justifyContent(FlexAlign.Center)
        } else {
          Scroll() {
            Column() {
              // ====== 卡片1：个人中心 ======
              Row() {
                Stack({ alignContent: Alignment.Center }) {
                  if (this.user.avatar && this.user.avatar !== 'default' && this.user.avatar !== 'default.png' && !this.defaultAvatars.includes(this.user.avatar)) {
                    Image(BASE_URL + '/static/avatars/' + this.user.avatar)
                      .width(80).height(80).borderRadius(40)
                      .border({ width: 3, color: this.isVip ? '#FFB347' : currentTheme.primary })
                      .shadow({ radius: 12, color: currentTheme.shadowMedium, offsetY: 4 })
                  } else if (this.user.avatar && this.defaultAvatars.includes(this.user.avatar)) {
                    Image($rawfile(`10_avatars/${this.user.avatar}`))
                      .width(80).height(80).borderRadius(40)
                      .border({ width: 3, color: this.isVip ? '#FFB347' : currentTheme.primary })
                      .shadow({ radius: 12, color: currentTheme.shadowMedium, offsetY: 4 })
                  } else {
                    Image(BASE_URL + '/static/avatars/default.png?v=' + Date.now())
                      .width(80).height(80).borderRadius(40)
                      .border({ width: 3, color: this.isVip ? '#FFB347' : currentTheme.primary })
                      .shadow({ radius: 12, color: currentTheme.shadowMedium, offsetY: 4 })
                  }
                }
                .width(86).height(86)  // 80 + 3*2 边框
                .flexShrink(0).onClick(() => { this.showAvatarPicker = true; })

                Column({ space: 6 }) {
                  Row({ space: 8 }) {
                    Text(this.user.nickname).fontSize(18).fontWeight(700).fontColor(currentTheme.textPrimary)
                    Text(this.isVip ? 'PRO' : '未激活')
                      .fontSize(9).fontWeight(600)
                      .fontColor(this.isVip ? '#FFFFFF' : currentTheme.textTertiary)
                      .backgroundColor(this.isVip ? '#FFB347' : currentTheme.bgCircle)
                      .padding({ left: 6, right: 6, top: 1, bottom: 1 }).borderRadius(4)
                  }
                  Row() {
                    Text('LV.' + this.user.userLevel)
                      .fontSize(12).fontWeight(500).fontColor(getTextOnBg(currentTheme.isDark, currentTheme.textPrimary))
                      .backgroundColor(currentTheme.primary)
                      .padding({ left: 8, right: 8, top: 2, bottom: 2 }).borderRadius(10)
                    Text(this.user.userTitle)
                      .fontSize(12).fontWeight(500).fontColor(getTextOnBg(currentTheme.isDark, currentTheme.textPrimary))
                      .backgroundColor(currentTheme.primary)
                      .padding({ left: 10, right: 10, top: 2, bottom: 2 }).borderRadius(12)
                      .margin({ left: 6 })
                  }
                  Text('还需连续学习 ' + this.user.daysToNext + ' 天升级到 LV.' + this.user.nextLevel)
                    .fontSize(13).fontColor(currentTheme.textSecondary)
                }
                .alignItems(HorizontalAlign.Start).margin({ left: 14 }).layoutWeight(1)
              }
              .width('92%').padding(18)
              .margin({ top: 16 }).alignSelf(ItemAlign.Center)

              // ====== 卡片2：推广（非VIP可见）======
              if (!this.isVip) {
                Row() {
                  Column() {
                    Text('喵喵伴学 Pro').fontSize(16).fontWeight(700).fontColor('#FFFFFF')
                    Text('解锁更多专属道具和主题').fontSize(12).fontColor('rgba(255,255,255,0.85)').margin({ top: 4 })
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                  Image($rawfile('7_profile/cute_cat.png')).width(80).objectFit(ImageFit.Contain).flexShrink(0)
                }
                .width('92%').padding(18)
                .linearGradient({ direction: GradientDirection.Right, colors: [['#FF8C00', 0.0], ['#FFB347', 1.0]] })
                .borderRadius(currentTheme.radiusLarge)
                .shadow({ radius: currentTheme.shadowRadiusMedium, color: currentTheme.shadowSoft, offsetY: 8 })
                .margin({ top: 18 }).alignSelf(ItemAlign.Center)
                .onClick(() => { router.pushUrl({ url: 'pages/ProPage' }); })
              }



              // ====== VIP功能设置入口卡片（VIP可见）======
              if (this.isVip && this.parentId === 0) {
                Column() {
                  Row() {
                    Image($rawfile('7_profile/vip_settings.png')).width(36).height(36).objectFit(ImageFit.Contain).margin({ right: 14 })
                    Column({ space: 4 }) {
                      Text('VIP功能设置').fontSize(15).fontWeight(600).fontColor(currentTheme.textPrimary)
                      Text('Pro会员 · 剩余 ' + this.getVipRemainingDays() + ' 天').fontSize(12).fontColor(currentTheme.textSecondary)
                    }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                    Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
                  }
                  .width('92%').padding(16)
                  .backgroundColor(currentTheme.glassLight)
                  .borderRadius(currentTheme.radiusLarge)
                  .shadow({ radius: currentTheme.shadowRadiusMedium, color: currentTheme.shadowSoft, offsetY: 8 })
                  .margin({ top: 18 }).alignSelf(ItemAlign.Center)
                  .onClick(() => { this.showVipSettingsModal = true; })
                }
              }

              // ====== 卡片4.5：喵币商店 ======
              Column() {
                Row() {
                  Image($rawfile('7_profile/shop.png'))
                    .width(27).height(27).objectFit(ImageFit.Contain).margin({ right: 8 })
                  Text('喵喵集市')
                    .fontSize(15).fontWeight(500).fontColor(currentTheme.textPrimary).layoutWeight(1)
                  Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
                }
                .width('100%').padding({ top: 14, bottom: 14, left: 18, right: 18 })
                .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })
                .onClick(() => { router.pushUrl({ url: 'pages/ShopPage' }); })
              }
              .width('92%')
              .backgroundColor(currentTheme.glassLight)
              .borderRadius(currentTheme.radiusLarge)
              .shadow({ radius: currentTheme.shadowRadiusMedium, color: currentTheme.shadowSoft, offsetY: 8 })
              .margin({ top: 18 }).alignSelf(ItemAlign.Center)

              // ====== 卡片3：个人设置 ======
              Column() {
                if (this.parentId === 0) {
                  Row() {
                    Image($rawfile('7_profile/account.png')).width(27).height(27).objectFit(ImageFit.Contain).margin({ right: 8 })
                    Text('昵称').fontSize(15).fontWeight(500).fontColor(currentTheme.textPrimary).layoutWeight(1)
                    Text(this.user.nickname).fontSize(14).fontColor(currentTheme.textSecondary).margin({ right: 8 })
                    Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
                  }.width('100%').padding({ top: 14, bottom: 14, left: 18, right: 18 })
                  .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })
                  .onClick(() => { this.editNickname = this.user.nickname; this.showNicknameModal = true; })
                }

                Row() {
                  Image($rawfile('7_profile/sign.png')).width(27).height(27).objectFit(ImageFit.Contain).margin({ right: 8 })
                  Text('签名').fontSize(15).fontWeight(500).fontColor(currentTheme.textPrimary).layoutWeight(1)
                  Text(this.user.signature || '未设置').fontSize(14).fontColor(currentTheme.textSecondary).margin({ right: 8 })
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
                }.width('100%').padding({ top: 14, bottom: 14, left: 18, right: 18 })
                .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })
                .onClick(() => { this.editSignature = this.user.signature; this.showSignatureModal = true; })

                if (this.parentId === 0) {
                  Row() {
                    Image($rawfile('7_profile/privacy.png')).width(27).height(27).objectFit(ImageFit.Contain).margin({ right: 8 })
                    Text('修改密码').fontSize(15).fontWeight(500).fontColor(currentTheme.textPrimary).layoutWeight(1)
                    Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
                  }.width('100%').padding({ top: 14, bottom: 14, left: 18, right: 18 })
                  .onClick(() => { this.showPasswordModal = true; })
                }
              }
              .width('92%')
              .backgroundColor(currentTheme.glassLight)
              .borderRadius(currentTheme.radiusLarge)
              .shadow({ radius: currentTheme.shadowRadiusMedium, color: currentTheme.shadowSoft, offsetY: 8 })
              .margin({ top: 18 }).alignSelf(ItemAlign.Center)

              // ====== 卡片4：个性设置 ======
              Column() {
                Row() {
                  Image($rawfile('7_profile/reminder.png')).width(27).height(27).objectFit(ImageFit.Contain).margin({ right: 8 })
                  Text('提醒设置').fontSize(15).fontWeight(500).fontColor(currentTheme.textPrimary).layoutWeight(1)
                  if (this.reminderEnabled) {
                    Text(`${this.reminderHour.toString().padStart(2, '0')}:${this.reminderMinute.toString().padStart(2, '0')}`)
                      .fontSize(13).fontColor(currentTheme.textSecondary).margin({ right: 8 })
                  }
                  Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
                }
                .width('100%').padding({ top: 14, bottom: 14, left: 18, right: 18 }).alignItems(VerticalAlign.Center)
                .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })
                .onClick(() => { this.showReminderModal = true; })

                Row() {
                  Image($rawfile('7_profile/theme.png')).width(27).height(27).objectFit(ImageFit.Contain).margin({ right: 8 })
                  Text('主题风格').fontSize(15).fontWeight(500).fontColor(currentTheme.textPrimary).layoutWeight(1)
                  Text(this.themeNames[this.currentThemeIndex]).fontSize(13).fontColor(currentTheme.textSecondary).margin({ right: 8 })
                  Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
                }.width('100%').padding({ top: 14, bottom: 14, left: 18, right: 18 })
                .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })
                .onClick(() => {
                  this.themeIndexBeforeEdit = this.currentThemeIndex;
                  this.showThemeModal = true;
                })
              }
              .width('92%')
              .backgroundColor(currentTheme.glassLight)
              .borderRadius(currentTheme.radiusLarge)
              .shadow({ radius: currentTheme.shadowRadiusMedium, color: currentTheme.shadowSoft, offsetY: 8 })
              .margin({ top: 18 }).alignSelf(ItemAlign.Center)

              // ====== 卡片5：关于我们 + 兑换码 + 邀请码 ======
              Column() {
                Row() {
                  Image($rawfile('7_profile/about.png')).width(27).height(27).objectFit(ImageFit.Contain).margin({ right: 8 })
                  Text('关于我们').fontSize(15).fontWeight(500).fontColor(currentTheme.textPrimary).layoutWeight(1)
                  Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
                }
                .width('100%').padding({ top: 14, bottom: 14, left: 18, right: 18 })
                .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })
                .onClick(() => { this.showAboutModal = true; })

                if (this.parentId === 0) {
                  Row() {
                    Image($rawfile('7_profile/gift_card.png')).width(27).height(27).objectFit(ImageFit.Contain).margin({ right: 8 })
                    Text('兑换码').fontSize(15).fontWeight(500).fontColor(currentTheme.textPrimary).layoutWeight(1)
                    Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
                  }
                  .width('100%').padding({ top: 14, bottom: 14, left: 18, right: 18 })
                  .onClick(() => { this.showRedeemModal = true; })
                }

                // ====== 邀请有礼（主账号可见）======
                if (this.parentId === 0) {
                  Row() {
                    Image($rawfile('7_profile/invite.png'))
                      .width(27).height(27).objectFit(ImageFit.Contain).margin({ right: 8 })
                    Text('邀请有礼')
                      .fontSize(15).fontWeight(500).fontColor(currentTheme.textPrimary).layoutWeight(1)
                    Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
                  }
                  .width('100%').padding({ top: 14, bottom: 14, left: 18, right: 18 })
                  .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })
                  .onClick(() => { this.loadInviteInfo(); this.showInviteModal = true; })
                }
              }
              .width('92%')
              .backgroundColor(currentTheme.glassLight)
              .borderRadius(currentTheme.radiusLarge)
              .shadow({ radius: currentTheme.shadowRadiusMedium, color: currentTheme.shadowSoft, offsetY: 8 })
              .margin({ top: 18 }).alignSelf(ItemAlign.Center)

              // ====== 退出账号 ======
              Button('退出账号')
                .width('92%').height(50)
                .fontSize(16).fontWeight(500)
                .fontColor('#FF5A52')
                .backgroundColor('#FFF5F5')
                .border({ width: 1.5, color: '#FFB3AE' })
                .borderRadius(currentTheme.radiusLarge)
                .margin({ top: 24, bottom: 40 })
                .onClick(() => { this.logout(); })
            }
            .width('100%').alignItems(HorizontalAlign.Center).justifyContent(FlexAlign.Start)
          }
          .width('100%').layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top).padding({ bottom: 20 })
        }
      }
      .width('100%').height('100%')
      .linearGradient({ direction: GradientDirection.Top, colors: getHomeGradient() })

      // ========== 头像选择弹窗 ==========
      if (this.showAvatarPicker) {
        Column() {
          Stack() {
            Column() {
              Grid() {
                ForEach(this.defaultAvatars, (avatar: string) => {
                  GridItem() {
                    Image($rawfile(`10_avatars/${avatar}`))
                      .width(80).borderRadius(12)
                      .border({ width: this.user.avatar === avatar ? 3 : 0, color: currentTheme.primaryActive })
                      .objectFit(ImageFit.Contain)
                      .onClick(() => { this.selectDefaultAvatar(avatar); })
                  }
                })
              }
              .columnsTemplate('1fr 1fr 1fr').columnsGap(10).rowsGap(10)
              .width('100%').height(300).padding(12)

              Divider().color(currentTheme.borderLight).margin({ top: 16, bottom: 16 })

              Row() {
                Button('取消').fontSize(14).fontColor(currentTheme.textSecondary)
                  .backgroundColor(currentTheme.bgCircle).layoutWeight(1).height(44).borderRadius(12)
                  .onClick(() => { this.showAvatarPicker = false; })
                Button('从相册选择').fontSize(14).fontColor('#FFFFFF')
                  .backgroundColor(currentTheme.primaryActive).layoutWeight(1).height(44)
                  .margin({ left: 10 }).borderRadius(12)
                  .onClick(() => { this.selectFromGallery(); })
              }.width('100%')
            }
            .width('95%').padding(20).backgroundColor(currentTheme.glassHeavy).borderRadius(24)
            .shadow({ radius: 20, color: currentTheme.shadowSoft })

            Button() { Image($rawfile('13_common/close.png')).width(48).height(48) }
            .width(32).height(32).backgroundColor(Color.Transparent)
            .position({ x: '100%', y: 0 }).translate({ x: -36, y: -8 })
            .onClick(() => { this.showAvatarPicker = false; })
          }
          .width('95%')
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(100)
      }

      // ========== 昵称修改弹窗 ==========
      if (this.showNicknameModal) {
        Column() {
          Column() {
            Text('修改昵称').fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 18 })
            TextInput({ placeholder: '请输入昵称', text: this.editNickname })
              .fontColor(currentTheme.textPrimary)
              .placeholderColor(currentTheme.textTertiary)
              .height(48).borderRadius(12).backgroundColor(currentTheme.bgCircle)
              .margin({ bottom: 18 }).onChange((v: string) => { this.editNickname = v; })
            Row() {
              Button('取消').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary).borderRadius(12)
                .onClick(() => { this.showNicknameModal = false; })
              Button('确认').layoutWeight(1).height(44).margin({ left: 10 }).backgroundColor(currentTheme.primaryActive)
                .fontColor('#FFFFFF').borderRadius(12)
                .onClick(() => {
                  this.user.nickname = this.editNickname;
                  this.showNicknameModal = false;
                  this.getToken().then(token => {
                    const h = http.createHttp();
                    h.request(`${BASE_URL}/api/settings`, {
                      method: http.RequestMethod.POST,
                      header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
                      extraData: JSON.stringify({ nickname: this.editNickname })
                    });
                    h.destroy();
                  });
                  promptAction.showToast({ message: '昵称已保存', duration: 1500 });
                })
            }
          }
          .width('86%').padding(22).backgroundColor(currentTheme.glassHeavy).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(100)
      }

      // ========== 签名修改弹窗 ==========
      if (this.showSignatureModal) {
        Column() {
          Column() {
            Text('修改签名').fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 18 })
            TextInput({ placeholder: '设置个性签名（最多10字）', text: this.editSignature })
              .fontColor(currentTheme.textPrimary)
              .height(48).borderRadius(12).backgroundColor(currentTheme.bgCircle)
              .maxLength(10).margin({ bottom: 18 }).onChange((v: string) => { this.editSignature = v; })
              .placeholderColor(currentTheme.textTertiary)
            Row() {
              Button('取消').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary).borderRadius(12)
                .onClick(() => { this.showSignatureModal = false; })
              Button('确认').layoutWeight(1).height(44).margin({ left: 10 }).backgroundColor(currentTheme.primaryActive)
                .fontColor('#FFFFFF').borderRadius(12)
                .onClick(async () => {
                  this.user.signature = this.editSignature;
                  this.showSignatureModal = false;
                  const userId: string = await this.getUserId();
                  const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'settings_' + userId);
                  await prefs.put('signature', this.editSignature);
                  await prefs.flush();

                  // 同步后端
                  try {
                    const token: string = await this.getToken();
                    const h = http.createHttp();
                    await h.request(`${BASE_URL}/api/settings`, {
                      method: http.RequestMethod.POST,
                      header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
                      extraData: JSON.stringify({ signature: this.editSignature })
                    });
                    h.destroy();
                  } catch (e) {}

                  promptAction.showToast({ message: '签名已保存', duration: 1500 });
                })
            }
          }
          .width('86%').padding(22).backgroundColor(currentTheme.glassHeavy).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(100)
      }

      // ========== 密码修改弹窗 ==========
      if (this.showPasswordModal) {
        Column() {
          Column() {
            Text('修改密码').fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 18 })
            TextInput({ placeholder: '旧密码', text: this.oldPassword }).type(InputType.Password)
              .fontColor(currentTheme.textPrimary)
              .height(48).borderRadius(12).backgroundColor(currentTheme.bgCircle)
              .margin({ bottom: 12 }).onChange((v: string) => { this.oldPassword = v; })
              .placeholderColor(currentTheme.textTertiary)
            TextInput({ placeholder: '新密码', text: this.newPassword }).type(InputType.Password)
              .fontColor(currentTheme.textPrimary)
              .height(48).borderRadius(12).backgroundColor(currentTheme.bgCircle)
              .margin({ bottom: 12 }).onChange((v: string) => { this.newPassword = v; })
              .placeholderColor(currentTheme.textTertiary)
            TextInput({ placeholder: '确认新密码', text: this.confirmPassword }).type(InputType.Password)
              .fontColor(currentTheme.textPrimary)
              .height(48).borderRadius(12).backgroundColor(currentTheme.bgCircle)
              .margin({ bottom: 18 }).onChange((v: string) => { this.confirmPassword = v; })
              .placeholderColor(currentTheme.textTertiary)
            Row() {
              Button('取消').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary).borderRadius(12)
                .onClick(() => { this.showPasswordModal = false; })
              Button('确认').layoutWeight(1).height(44).margin({ left: 10 }).backgroundColor(currentTheme.primaryActive)
                .fontColor('#FFFFFF').borderRadius(12)
                .onClick(() => { this.changePassword(); })
            }
          }
          .width('86%').padding(22).backgroundColor(currentTheme.glassHeavy).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(100)
      }

      // ========== 提醒设置弹窗 ==========
      if (this.showReminderModal) {
        Column() {
          Column() {
            Text('提醒设置').fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 20 })
            Row() {
              Text('每日学习提醒').fontSize(15).fontColor(currentTheme.textPrimary).layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.reminderEnabled })
                .onChange((value: boolean) => { this.reminderEnabled = value; })
            }
            .width('100%').padding({ top: 12, bottom: 12 })
            .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })

            if (this.reminderEnabled) {
              Row() {
                Text('提醒时间').fontSize(15).fontColor(currentTheme.textPrimary).layoutWeight(1)
                TextPicker({ range: this.hourRange, selected: this.reminderHour })
                  .onChange((value: string | string[], index: number | number[]) => {
                    this.reminderHour = typeof index === 'number' ? index : 0;
                  }).width(60)
                Text(':').fontSize(15).fontColor(currentTheme.textPrimary).margin({ left: 4, right: 4 })
                TextPicker({ range: this.minuteRange, selected: this.reminderMinute / 5 })
                  .onChange((value: string | string[], index: number | number[]) => {
                    this.reminderMinute = (typeof index === 'number' ? index : 0) * 5;
                  }).width(60)
              }.width('100%').padding({ top: 14, bottom: 14 })
            }

            Row() {
              Button('取消').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary).borderRadius(12)
                .onClick(() => { this.showReminderModal = false; })
              Button('保存').layoutWeight(1).height(44).margin({ left: 10 }).backgroundColor(currentTheme.primaryActive)
                .fontColor('#FFFFFF').borderRadius(12)
                .onClick(async () => {
                  this.showReminderModal = false;
                  try {
                    const userId: string = await this.getUserId();
                    const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'settings_' + userId);
                    await prefs.put('reminderEnabled', this.reminderEnabled);
                    await prefs.put('reminderHour', this.reminderHour);
                    await prefs.put('reminderMinute', this.reminderMinute);
                    await prefs.flush();

                    // ← 加下面这段
                    if (this.reminderEnabled) {
                      await this.publishReminder(this.reminderHour, this.reminderMinute);
                      promptAction.showToast({ message: '提醒已开启', duration: 1500 });
                    } else {
                      await this.cancelReminder();
                      promptAction.showToast({ message: '提醒已关闭', duration: 1500 });
                    }
                  } catch (e) {
                    promptAction.showToast({ message: '保存失败', duration: 1500 });
                  }
                })
            }.width('100%').margin({ top: 16 })
          }
          .width('86%').padding(22).backgroundColor(currentTheme.glassHeavy).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(100)
      }

      // ========== 声音与震动弹窗 ==========
      if (this.showSoundModal) {
        Column() {
          Column() {
            Text('声音与震动').fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 20 })

            Row() {
              Text('任务完成提示音').fontSize(15).fontColor(currentTheme.textPrimary).layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.soundEnabled })
                .onChange((value: boolean) => { this.soundEnabled = value; })
            }
            .width('100%').padding({ top: 12, bottom: 12 })
            .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })

            Row() {
              Text('震动反馈').fontSize(15).fontColor(currentTheme.textPrimary).layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.vibrateEnabled })
                .onChange((value: boolean) => { this.vibrateEnabled = value; })
            }
            .width('100%').padding({ top: 12, bottom: 12 })
            .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })

            Row() {
              Button('取消').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary).borderRadius(12)
                .onClick(() => { this.showSoundModal = false; })
              Button('保存').layoutWeight(1).height(44).margin({ left: 10 }).backgroundColor(currentTheme.primaryActive)
                .fontColor('#FFFFFF').borderRadius(12)
                .onClick(async () => {
                  this.showSoundModal = false;
                  try {
                    const userId: string = await this.getUserId();
                    const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'settings_' + userId);
                    await prefs.put('soundEnabled', this.soundEnabled);
                    await prefs.put('vibrateEnabled', this.vibrateEnabled);
                    await prefs.flush();
                    promptAction.showToast({ message: '声音与震动设置已保存', duration: 1500 });
                  } catch (e) {
                    promptAction.showToast({ message: '保存失败', duration: 1500 });
                  }
                })
            }.width('100%').margin({ top: 16 })
          }
          .width('86%').padding(22).backgroundColor(currentTheme.glassHeavy).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(100)
      }

      // ========== 主题风格弹窗 ==========
      if (this.showThemeModal) {
        Column() {
          Column() {
            Text('主题风格').fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 20 })

            ForEach(this.themeEntries, (entry: ThemeEntry, index: number) => {
              Row() {
                Row({ space: 6 }) {
                  Text(entry.name)
                    .fontSize(15)
                    .fontColor(this.themeFreeFlags[index] || this.isVip ? currentTheme.textPrimary : currentTheme.textTertiary)
                  if (!this.themeFreeFlags[index]) {
                    Text('Pro').fontSize(9).fontColor('#FFB347')
                      .padding({ left: 5, right: 5, top: 1, bottom: 1 })
                      .border({ width: 1, color: '#FFB347' }).borderRadius(4)
                  }
                }
                .layoutWeight(1)
                if (this.currentThemeIndex === index) {
                  Text('✓').fontSize(18).fontColor(currentTheme.primary)
                }
              }
              .width('100%').padding({ top: 14, bottom: 14, left: 18, right: 18 })
              .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })
              .onClick(() => {
                if (this.themeFreeFlags[index] || this.isVip) {
                  this.currentThemeIndex = index;
                }
              })
            })

            Row() {
              Button('取消').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary).borderRadius(12)
                .onClick(() => {
                  this.currentThemeIndex = this.themeIndexBeforeEdit;
                  this.showThemeModal = false;
                })
              Button('应用').layoutWeight(1).height(44).margin({ left: 10 }).backgroundColor(currentTheme.primaryActive)
                .fontColor('#FFFFFF').borderRadius(12)
                .onClick(async () => {
                  this.showThemeModal = false;
                  const key: string = this.themeKeys[this.currentThemeIndex];
                  const userId: string = await this.getUserId();
                  const themePrefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'theme_settings_' + userId);
                  await themePrefs.put('theme', key);
                  await themePrefs.flush();

                  // 同步后端
                  try {
                    const token: string = await this.getToken();
                    const h = http.createHttp();
                    await h.request(`${BASE_URL}/api/settings`, {
                      method: http.RequestMethod.POST,
                      header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
                      extraData: JSON.stringify({ theme: key })
                    });
                    h.destroy();
                  } catch (e) {}

                  await new Promise<void>(resolve => setTimeout(resolve, 100));
                  switchTheme(key);
                  router.replaceUrl({ url: 'pages/MainPage', params: { selectedTab: 'profile' } });
                })
            }.width('100%').margin({ top: 16 })
          }
          .width('86%').padding(22).backgroundColor(currentTheme.surfaceFloating).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(100)
      }

      // ========== 家庭管理弹窗 ==========
      if (this.showFamilyModal) {
        Column() {
          Column() {
            Text('家庭管理').fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 16 })
            // 成员列表
            Column({ space: 8 }) {
              ForEach(this.familyMembers, (member: FamilyMember) => {
                Row() {
                  if (member.avatar && member.avatar !== 'default' && member.avatar !== 'default.png') {
                    if (member.avatar.startsWith('http') || member.avatar.includes('/')) {
                      Image(BASE_URL + '/static/avatars/' + member.avatar)
                        .width(36).height(36).borderRadius(18).margin({ right: 10 })
                    } else {
                      Image($rawfile(`10_avatars/${member.avatar}`))
                        .width(36).height(36).borderRadius(18).margin({ right: 10 })
                    }
                  } else {
                    Image(BASE_URL + '/static/avatars/' + (member.avatar || 'default.png'))
                      .width(36).height(36).borderRadius(18).margin({ right: 10 })
                  }
                  Text(member.nickname).fontSize(15).fontColor(currentTheme.textPrimary).layoutWeight(1)
                  Row({ space: 4 }) {
                    Text('查看')
                      .fontSize(12).fontColor(currentTheme.primaryActive)
                      .backgroundColor(currentTheme.glassLight).borderRadius(8)
                      .padding({ left: 10, right: 10, top: 3, bottom: 3 })
                      .margin({ right: 8 })
                      .onClick(() => { this.viewMemberStats(member); })

                      Text('删除').fontSize(12).fontColor(currentTheme.textSecondary)
                  }
                  .onClick(() => {
                    AlertDialog.show({
                      title: '确认删除',
                      message: `确定要删除【${member.nickname}】吗？删除后数据不可恢复！`,
                      autoCancel: false,
                      alignment: DialogAlignment.Center,
                      buttons: [
                        { value: '取消', fontColor: currentTheme.textSecondary, action: () => {} },
                        { value: '删除', fontColor: '#FFFFFF', backgroundColor: '#FF3B30',
                          action: () => { this.deleteFamilyMember(member); } }
                      ]
                    });
                  })
                }
                .width('100%').padding({ top: 10, bottom: 10, left: 12, right: 12 })
                .backgroundColor(currentTheme.glassLight).borderRadius(12)
              })
            }
            .width('100%').margin({ bottom: 12 })

            // 添加区域
            if (this.familyMembers.length < 5) {
              Row({ space: 8 }) {
                TextInput({ placeholder: '输入昵称添加成员', text: this.newFamilyNickname })
                  .fontColor(currentTheme.textPrimary).placeholderColor(currentTheme.textTertiary)
                  .backgroundColor(currentTheme.bgCircle).borderRadius(8).height(40).layoutWeight(1)
                  .onChange((v: string) => { this.newFamilyNickname = v; })
                Button('添加')
                  .fontSize(13).fontColor('#FFFFFF').backgroundColor(currentTheme.primaryActive)
                  .borderRadius(8).height(40).padding({ left: 14, right: 14 })
                  .onClick(() => { this.addFamilyMember(); })
              }.width('100%').margin({ bottom: 8 })
            } else {
              Text('已达到上限（5个）').fontSize(12).fontColor(currentTheme.textTertiary).margin({ bottom: 8 })
            }

            Button('关闭')
              .width('100%').height(44).backgroundColor(currentTheme.bgCircle)
              .fontColor(currentTheme.textSecondary).borderRadius(12)
              .onClick(() => { this.showFamilyModal = false; })
          }
          .width('86%').padding(22).backgroundColor(currentTheme.surfaceFloating).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(100)
        .onClick(() => { this.showFamilyModal = false; })
      }
      // ========== 关于我们弹窗 ==========
      if (this.showAboutModal) {
        Column() {
          Column() {
            Text('关于喵喵伴学').fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 12 })

            Image($rawfile('7_profile/cute_cat.png')).width(80).height(80).objectFit(ImageFit.Contain).margin({ bottom: 12 })

            Text('喵喵伴学 MeowStudy').fontSize(16).fontWeight(600).fontColor(currentTheme.textPrimary).margin({ bottom: 8 })
            Text('一只小猫陪你学习成长').fontSize(14).fontColor(currentTheme.textSecondary).margin({ bottom: 4 })

            Text('喵喵伴学是一款专为学生打造的学习陪伴应用。'
              + '通过任务管理、番茄钟专注计时和猫咪养成等趣味机制，'
              + '帮助你建立自律的学习习惯，让每一次专注都充满温暖陪伴。')
              .fontSize(12).fontColor(currentTheme.textSecondary).lineHeight(20)
              .padding({ left: 8, right: 8 }).margin({ bottom: 12 })

            Text('核心功能：')
              .fontSize(12).fontWeight(600).fontColor(currentTheme.textPrimary)
              .alignSelf(ItemAlign.Start).margin({ bottom: 4 })

            Text('• 任务管理与学科定制\n• 番茄钟专注计时\n• 猫咪养成与道具收集\n• 勋章成就与学习统计\n• 多主题切换与家庭管理')
              .fontSize(11).fontColor(currentTheme.textSecondary).lineHeight(18)
              .alignSelf(ItemAlign.Start).margin({ bottom: 12 })

            Text('版本 1.0.0').fontSize(12).fontColor(currentTheme.textSecondary).margin({ bottom: 12 })

            Row({ space: 12 }) {
              Button('用户协议')
                .layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.primaryActive).borderRadius(12)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/WebPage', params: { title: '用户协议', url: 'http://116.62.51.61/static/terms.html' } })
                    .catch((err: Error) => { console.error('[Profile] pushUrl failed:', JSON.stringify(err)); });
                })
              Button('隐私政策')
                .layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.primaryActive).borderRadius(12)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/WebPage', params: { title: '隐私政策', url: 'https://agreement-drcn.hispace.dbankcloud.cn/index.html?lang=zh&agreementId=1968445998313273856' } })
                    .catch((err: Error) => { console.error('[Profile] pushUrl failed:', JSON.stringify(err)); });
                })
            }
            .width('100%').margin({ top: 12, bottom: 12 })

            Button('知道了').width('100%').height(44).backgroundColor(currentTheme.primaryActive)
              .fontColor('#FFFFFF').borderRadius(12)
              .onClick(() => { this.showAboutModal = false; })
          }
          .width('86%').padding(22).backgroundColor(currentTheme.glassHeavy).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(100)
      }

      // ========== VIP功能设置弹窗 ==========
      if (this.showVipSettingsModal) {
        Column() {
          Column() {
            Text('VIP功能设置').fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 20 })

            // 家庭管理入口
            Row() {
              Image($rawfile('7_profile/family.png')).width(20).height(20).objectFit(ImageFit.Contain).margin({ right: 8 })
              Text('家庭管理').fontSize(15).fontColor(currentTheme.textPrimary).layoutWeight(1)
              Text(`${this.familyMembers.length}/5人`).fontSize(13).fontColor(currentTheme.textSecondary).margin({ right: 8 })
              Text('›').fontSize(16).fontColor(currentTheme.textSecondary)
            }
            .width('100%').padding({ top: 14, bottom: 14, left: 0, right: 0 })
            .onClick(() => {
              this.showVipSettingsModal = false;
              this.showFamilyModal = true;
              this.loadFamilyMembers();
            })

            // 音效开关
            Row() {
              Image($rawfile('7_profile/sound.png'))
                .width(20).height(20).objectFit(ImageFit.Contain).margin({ right: 8 })
              Text('音效开关')
                .fontSize(15).fontColor(currentTheme.textPrimary).layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.soundEnabled })
                .onChange(async (value: boolean) => {
                  this.soundEnabled = value;
                  soundManager.setEnabled(value);
                  if (value) {
                    soundManager.init();
                  }
                  promptAction.showToast({ message: value ? '音效已开启' : '音效已关闭', duration: 1500 });
                  try {
                    const userId: string = await this.getUserId();
                    const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'settings_' + userId);
                    await prefs.put('soundEnabled', value);
                    await prefs.flush();
                    // 同步后端
                    const token: string = await this.getToken();
                    const h = http.createHttp();
                    await h.request(BASE_URL + '/api/settings', {
                      method: http.RequestMethod.POST,
                      header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
                      extraData: JSON.stringify({ sound_enabled: value })
                    });
                    h.destroy();
                  } catch (e) {}
                })
            }.width('100%').padding({ top: 12, bottom: 12 })

            Row() {
              Button('关闭').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary).borderRadius(12)
                .onClick(() => { this.showVipSettingsModal = false; })
            }.width('100%').margin({ top: 16 })
          }
          .width('86%').padding(22).backgroundColor(currentTheme.surfaceFloating).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong).position({ x: 0, y: 0 }).zIndex(100)
      }

      // ========== 兑换码弹窗 ==========
      if (this.showRedeemModal) {
        Column() {
          Column() {
            Text('输入兑换码').fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 18 })
            TextInput({ placeholder: '请输入兑换码', text: this.redeemCode })
              .fontColor(currentTheme.textPrimary)
              .placeholderColor(currentTheme.textTertiary)
              .height(48).borderRadius(12).backgroundColor(currentTheme.bgCircle)
              .margin({ bottom: 18 }).onChange((v: string) => { this.redeemCode = v; })
            Row() {
              Button('取消').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary).borderRadius(12)
                .onClick(() => { this.showRedeemModal = false; })
              Button('兑换').layoutWeight(1).height(44).margin({ left: 10 }).backgroundColor(currentTheme.primaryActive)
                .fontColor('#FFFFFF').borderRadius(12)
                .onClick(() => { this.submitRedeem(); })
            }
          }
          .width('86%').padding(22).backgroundColor(currentTheme.glassHeavy).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(100)
      }

      // ====== 子用户学习数据弹窗（滑动图表版）=====
      if (this.showMemberStats) {
        Column() {
          Column() {
            Text(`${this.memberStatsName}的学习报告`)
              .fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 16 })
            Swiper() {
              // ====== 第1页：今日各学科（保持原样）======
              Scroll() {
                Column({ space: 12 }) {
                  Text('今日各学科').fontSize(14).fontWeight(600).fontColor(currentTheme.textPrimary)
                  if (this.memberStats.todaySubjectData && this.memberStats.todaySubjectData.length > 0) {
                    ForEach(this.memberStats.todaySubjectData, (subj: SubjectDetail) => {
                      Row() {
                        Text(subj.name).fontSize(13).fontColor(currentTheme.textPrimary).width(50)
                        Column({ space: 2 }) {
                          Row({ space: 4 }) {
                            Text(`完成 ${subj.completed}`).fontSize(10).fontColor('#5B9BD5')
                            Text(`未完成 ${subj.uncompleted}`).fontSize(10).fontColor('#E57373')
                            Text(`耗时 ${subj.totalTime}`).fontSize(10).fontColor(currentTheme.textTertiary)
                          }
                          Row() {
                            Row().width(`${subj.completed / Math.max(subj.completed + subj.uncompleted, 1) * 100}%`).height(6)
                              .backgroundColor('#5B9BD5').borderRadius(3)
                            Row().layoutWeight(1).height(6).backgroundColor('#E57373').borderRadius(3)
                          }.width('100%')
                        }.layoutWeight(1)
                      }.width('100%').padding({ top: 6, bottom: 6 })
                      .border({ width: { bottom: 0.5 }, color: currentTheme.borderLight })
                    })
                  } else {
                    Text('暂无数据').fontSize(13).fontColor(currentTheme.textTertiary).padding(20)
                  }
                }
                .width('100%').padding(12).backgroundColor(currentTheme.glassLight).borderRadius(currentTheme.radiusMedium)
              }
              // ====== 第2页：7天任务完成情况 ======
              Column({ space: 12 }) {
                Text('近7天任务完成情况').fontSize(14).fontWeight(600).fontColor(currentTheme.textPrimary)
                if (this.memberStats.dailyTaskData && this.memberStats.dailyTaskData.length > 0) {
                  McBarChart({ options: this.dailyChartOptions }).width('100%').height(180)
                } else {
                  Text('暂无数据').fontSize(13).fontColor(currentTheme.textTertiary).padding(20)
                }
              }
              .width('100%').padding(12).backgroundColor("#ffffff").borderRadius(currentTheme.radiusMedium)

              // ====== 第3页：7天完成任务数 ======
              Column({ space: 12 }) {
                Text('近7天完成任务数').fontSize(14).fontWeight(600).fontColor(currentTheme.textPrimary)
                if (this.memberStats.dailyTaskData && this.memberStats.dailyTaskData.length > 0) {
                  McBarChart({ options: this.taskCountChartOptions }).width('100%').height(180)
                } else {
                  Text('暂无数据').fontSize(13).fontColor(currentTheme.textTertiary).padding(20)
                }
              }
              .width('100%').padding(12).backgroundColor(currentTheme.glassLight).borderRadius(currentTheme.radiusMedium)
            }
            .width('100%').height(250)
            .indicator(true)

            Row() {
              Button('关闭').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary).borderRadius(12)
                .onClick(() => { this.showMemberStats = false; })
            }.width('100%').margin({ top: 16 })
          }
          .width('86%').padding(22).backgroundColor(currentTheme.surfaceFloating).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(200)
        .onClick(() => { this.showMemberStats = false; })
      }

      // ========== 邀请有礼弹窗 ==========
      if (this.showInviteModal) {
        Column() {
          Column() {
            Text('邀请有礼').fontSize(20).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 16 })

            // 你的专属邀请码 + 邀请码在同一行
            Row({ space: 8 }) {
              Text('你的专属邀请码：').fontSize(14).fontColor(currentTheme.textSecondary)
              Text(this.inviteCode).fontSize(18).fontWeight(700).fontColor(currentTheme.primaryActive).letterSpacing(3)
            }
            .justifyContent(FlexAlign.Center)
            .width('100%').margin({ bottom: 16 })

            Row() {
              Column() {
                Text(this.invitedCount.toString()).fontSize(22).fontWeight(700).fontColor(currentTheme.textPrimary)
                Text('已邀请人数').fontSize(11).fontColor(currentTheme.textSecondary).margin({ top: 4 })
              }.layoutWeight(1).alignItems(HorizontalAlign.Center)
              Column() {
                Text(this.totalDays.toString()).fontSize(22).fontWeight(700).fontColor(currentTheme.primaryActive)
                Text('获赠天数').fontSize(11).fontColor(currentTheme.textSecondary).margin({ top: 4 })
              }.layoutWeight(1).alignItems(HorizontalAlign.Center)
            }.width('100%').margin({ bottom: 20 })

            Text('每成功邀请一位好友，获赠 7 天 VIP').fontSize(12).fontColor(currentTheme.textTertiary).margin({ bottom: 16 })

            // 复制 + 关闭按钮左右排列
            Row({ space: 12 }) {
              Button('关闭')
                .layoutWeight(1).height(44).fontSize(14).fontWeight(600)
                .fontColor(currentTheme.textSecondary).backgroundColor(currentTheme.bgCircle).borderRadius(12)
                .onClick(() => { this.showInviteModal = false; })

              Button('复制邀请码')
                .layoutWeight(1).height(44).fontSize(14).fontWeight(600)
                .fontColor('#FFFFFF').backgroundColor(currentTheme.primaryActive).borderRadius(12)
                .onClick(() => {
                  const pasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.inviteCode);
                  pasteboard.getSystemPasteboard().setData(pasteData);
                  promptAction.showToast({ message: '邀请码已复制', duration: 1500 });
                })
            }.width('100%')
          }
          .width('86%').padding(22).backgroundColor(currentTheme.surfaceFloating).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong).position({ x: 0, y: 0 }).zIndex(100)
      }
    }
    .width('100%').height('100%')
  }
}