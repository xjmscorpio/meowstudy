// PomodoroContent.ets
import { router, promptAction } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { currentTheme } from '../common/AppTheme';
import { RADIUS, SHADOW, getHomeGradient } from '../common/AppStyles';
import { BASE_URL, formatCount } from '../common/Constants';
import { StatisticsContent } from './StatisticsContent';
import { NumberStepper } from '../components/NumberStepper';
import { getItemImage, getItemRarityText, getGlowImage, getItemEffect } from '../common/ItemConfig';
import { RewardDialog } from '../components/RewardDialog';
import { badgeChecker } from '../common/BadgeChecker';
import { soundManager } from '../common/SoundManager';
import { window } from '@kit.ArkUI';

@Component
export struct PomodoroContent {
  @State currentPage: number = 0;
  @State mode: number = 0;

  @State workMinutes: number = 25;
  @State shortBreakMinutes: number = 5;
  @State longBreakMinutes: number = 15;
  @State totalPomodoros: number = 8;

  @State workDuration: number = this.workMinutes * 60;
  @State shortBreak: number = this.shortBreakMinutes * 60;
  @State longBreak: number = this.longBreakMinutes * 60;
  @State currentSeconds: number = this.workDuration;
  @State isRunning: boolean = false;
  @State completedPomodoros: number = 0;

  private canvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D();
  private intervalId: number = -1;
  private startTime: number = 0;
  private initialSeconds: number = 0;

  @State showTimeSettingsModal: boolean = false;
  @State editWorkMinutes: number = 25;
  @State editShortBreakMinutes: number = 5;
  @State editLongBreakMinutes: number = 15;
  @State editTotalPomodoros: number = 8;

  @State showRewardModal: boolean = false;
  @State rewardText: string = '';
  @State rewardImage: string = '';
  @State rewardRarity: string = '';
  @State rewardEffect: string = '';
  @State rewardGlow: string = 'glow_common.png';
  @State moodText: string = '';
  @State isVip: boolean = false;
  @State showProAdModal: boolean = false;

  @State autoPomodoro: boolean = false;
  @State noRemindToday: boolean = false;

  private resetChecked: boolean = false;

  @Provide statsRefreshKey: number = 0;

  aboutToAppear(): void {
    window.getLastWindow(getContext()).then((win) => {
      win.setWindowKeepScreenOn(true);
    });
    this.initPomodoro();
  }


  aboutToDisappear(): void {
    window.getLastWindow(getContext()).then((win) => {
      win.setWindowKeepScreenOn(false);
    });
    this.clearTimer();
  }

  async initPomodoro(): Promise<void> {
    this.isVip = await this.checkIsVip();
    await this.loadSettings();
    this.refreshDurations();
    await this.checkDailyReset();
    await this.loadTodayProgress();
    this.setMode(this.mode);
  }

  async checkIsVip(): Promise<boolean> {
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(BASE_URL + '/api/vip-status', {
        method: http.RequestMethod.GET,
        header: { 'Authorization': 'Bearer ' + token }
      });
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      httpRequest.destroy();
      if (result.code === 200 && result.data) {
        return (result.data as Record<string, Object>).is_vip as boolean;
      }
    } catch (e) {}
    return false;
  }

  async getUserId(): Promise<string> {
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('user_id', '') as string;
    } catch (e) {
      return '';
    }
  }

  async loadSettings(): Promise<void> {
    try {
      const token = await this.getToken();
      if (token) {
        const httpRequest = http.createHttp();
        const res = await httpRequest.request(
          BASE_URL + '/api/pomodoro-settings',
          {
            method: http.RequestMethod.GET,
            header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token }
          }
        );
        const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
        httpRequest.destroy();

        if (result.code === 200 && result.data) {
          const d = result.data as Record<string, Object>;
          this.workMinutes = (d.workMinutes as number) || 25;
          this.shortBreakMinutes = (d.shortBreakMinutes as number) || 5;
          this.longBreakMinutes = (d.longBreakMinutes as number) || 15;
          this.totalPomodoros = (d.totalPomodoros as number) || 8;
          this.autoPomodoro = (d.autoPomodoro as boolean) || false;
          console.info('[Pomodoro] loadSettings autoPomodoro:', this.autoPomodoro);
          return;
        }
      }
    } catch (e) {
      console.error('[Pomodoro] 加载设置失败', e);
    }

    this.workMinutes = 25;
    this.shortBreakMinutes = 5;
    this.longBreakMinutes = 15;
    this.totalPomodoros = 8;
  }

  refreshDurations(): void {
    this.workDuration = this.workMinutes * 60;
    this.shortBreak = this.shortBreakMinutes * 60;
    this.longBreak = this.longBreakMinutes * 60;
  }

  async checkDailyReset(): Promise<void> {
    if (this.resetChecked) return;
    this.resetChecked = true;
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'pomodoro_info');
      const lastDate: string = await prefs.get('last_reset_date', '') as string;
      const now = new Date();
      const today: string = now.getFullYear() + '-' +
        (now.getMonth() + 1).toString().padStart(2, '0') + '-' +
        now.getDate().toString().padStart(2, '0');
      if (lastDate !== today) {
        this.completedPomodoros = 0;
        await prefs.put('last_reset_date', today);
        await prefs.flush();
      }
    } catch (e) {
      console.error('[Pomodoro] 每日重置检查失败', e);
    }
  }

  async loadTodayProgress(): Promise<void> {
    try {
      const token = await this.getToken();
      if (!token) return;
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(
        BASE_URL + '/api/statistics?period=' + encodeURIComponent('日'),
        {
          method: http.RequestMethod.GET,
          header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token }
        }
      );
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      httpRequest.destroy();
      if (result.code === 200 && result.data) {
        const d = result.data as Record<string, Object>;
        this.completedPomodoros = (d.totalPomodoros as number) ?? 0;
      }
    } catch (e) {
      console.error('[Pomodoro] 加载今日进度失败', e);
    }
  }

  formatTime(seconds: number): string {
    const m: number = Math.floor(seconds / 60);
    const s: number = seconds % 60;
    return m.toString().padStart(2, '0') + ':' + s.toString().padStart(2, '0');
  }

  clearTimer(): void {
    if (this.intervalId !== -1) {
      clearInterval(this.intervalId);
      this.intervalId = -1;
    }
  }

  startTimer(): void {
    if (this.intervalId !== -1) return;
    this.initialSeconds = this.currentSeconds;
    this.startTime = Date.now();
    this.intervalId = setInterval(() => {
      if (this.isRunning) {
        const elapsed: number = Math.floor((Date.now() - this.startTime) / 1000);
        const remaining: number = this.initialSeconds - elapsed;
        if (remaining <= 0) {
          this.currentSeconds = 0;
          this.drawRing();
          this.handlePhaseComplete();
        } else {
          this.currentSeconds = remaining;
          this.drawRing();
        }
      }
    }, 200);
  }

  async handlePhaseComplete(): Promise<void> {
    this.clearTimer();
    this.isRunning = false;

    const currentMode: number = this.mode;
    console.info('[Pomodoro] handlePhaseComplete currentMode:', currentMode, 'autoPomodoro:', this.autoPomodoro);

    if (currentMode === 0) {
      this.completedPomodoros++;
      await this.recordPomodoro(this.workDuration);

      if (this.completedPomodoros % 4 === 0 && this.completedPomodoros !== 0) {
        this.setMode(2);
      } else {
        this.setMode(1);
      }
      promptAction.showToast({ message: '专注完成！休息一下吧 ☕️', duration: 1500 });
    } else {
      promptAction.showToast({ message: '休息结束，点击开始进入专注 🎯', duration: 1500 });
      this.setMode(0);

      if (this.autoPomodoro) {
        console.info('[Pomodoro] 休息结束，准备自动开始专注');
        setTimeout(() => {
          if (!this.isRunning) {
            console.info('[Pomodoro] 自动开始专注触发');
            this.onStartPause();
            promptAction.showToast({ message: '自动开始专注 🍅', duration: 1000 });
          }
        }, 500);
      }
    }
  }

  async getToken(): Promise<string> {
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('token', '') as string;
    } catch (err) {
      return '';
    }
  }

  async recordPomodoro(durationSeconds: number): Promise<void> {
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(BASE_URL + '/api/pomodoro/complete', {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
        extraData: JSON.stringify({ duration_seconds: durationSeconds })
      });
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      httpRequest.destroy();
      if (result.code === 200) {
        const lootName: string = result.loot_name as string || '';
        this.rewardText = lootName;
        this.rewardImage = getItemImage(lootName);
        this.rewardRarity = getItemRarityText(result.rarity as string || 'common');
        this.rewardGlow = getGlowImage(result.rarity as string || 'common');
        this.rewardEffect = getItemEffect(lootName);
        this.moodText = '+' + (result.coins_earned ?? 0);
        this.showRewardModal = true;
        soundManager.playPomodoroComplete();
      } else {
        promptAction.showToast({ message: '记录失败', duration: 1000 });
      }
    } catch (e) {
      console.error('记录番茄钟失败', e);
      promptAction.showToast({ message: '网络异常，记录未保存', duration: 1000 });
    }
  }

  onStartPause(): void {
    if (this.isRunning) {
      this.clearTimer();
      this.isRunning = false;
    } else {
      this.isRunning = true;
      this.initialSeconds = this.currentSeconds;
      this.startTime = Date.now();
      this.startTimer();
    }
  }

  onReset(): void {
    this.clearTimer();
    this.isRunning = false;
    this.setMode(this.mode);
    promptAction.showToast({ message: '当前阶段已重置', duration: 1000 });
  }

  onSkip(): void {
    if (this.isRunning) this.onStartPause();
    this.setMode(this.mode);
    promptAction.showToast({ message: '已放弃本次', duration: 1000 });
  }

  setMode(m: number): void {
    this.mode = m;
    switch (m) {
      case 0: this.currentSeconds = this.workDuration; break;
      case 1: this.currentSeconds = this.shortBreak; break;
      case 2: this.currentSeconds = this.longBreak; break;
    }
    this.clearTimer();
    this.isRunning = false;
    this.drawRing();
  }

  async saveTimeSettings(): Promise<void> {
    this.workMinutes = this.editWorkMinutes;
    this.shortBreakMinutes = this.editShortBreakMinutes;
    this.longBreakMinutes = this.editLongBreakMinutes;
    this.totalPomodoros = this.editTotalPomodoros;
    this.refreshDurations();

    try {
      const userId = await this.getUserId();
      const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'pomodoro_settings_' + userId);
      await prefs.put('workMinutes', this.workMinutes);
      await prefs.put('shortBreakMinutes', this.shortBreakMinutes);
      await prefs.put('longBreakMinutes', this.longBreakMinutes);
      await prefs.put('totalPomodoros', this.totalPomodoros);
      await prefs.flush();
    } catch (e) {
      console.error('[Pomodoro] 设置保存失败', e);
    }

    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      await httpRequest.request(BASE_URL + '/api/save-pomodoro-settings', {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
        extraData: JSON.stringify({
          totalPomodoros: this.totalPomodoros,
          workMinutes: this.workMinutes,
          autoPomodoro: this.autoPomodoro,
          shortBreakMinutes: this.shortBreakMinutes,
          longBreakMinutes: this.longBreakMinutes
        })
      });
      httpRequest.destroy();
    } catch (e) {
      console.error('同步番茄钟设置失败', e);
    }

    this.setMode(this.mode);
    this.showTimeSettingsModal = false;
    promptAction.showToast({ message: '设置已保存', duration: 1000 });
  }

  getModeText(): string {
    switch (this.mode) {
      case 0: return '专注中';
      case 1: return '短休息';
      case 2: return '长休息';
      default: return '';
    }
  }

  getModeColor(): string {
    switch (this.mode) {
      case 0: return '#FF6B6B';
      case 1: return '#8eb447';
      case 2: return '#79aad9';
      default: return '#FF6B6B';
    }
  }

  drawRing(): void {
    if (!this.canvasCtx) return;
    const width: number = 280;
    const height: number = 280;
    const radius: number = 128;
    const lineWidth: number = 14;
    const centerX: number = width / 2;
    const centerY: number = height / 2;

    let totalDuration: number = this.workDuration;
    if (this.mode === 1) totalDuration = this.shortBreak;
    else if (this.mode === 2) totalDuration = this.longBreak;

    const progress: number = 1 - this.currentSeconds / totalDuration;
    const startAngle: number = -Math.PI / 2;
    const endAngle: number = startAngle + 2 * Math.PI * progress;

    this.canvasCtx.clearRect(0, 0, width, height);
    this.canvasCtx.beginPath();
    this.canvasCtx.arc(centerX, centerY, radius, 0, 2 * Math.PI);
    this.canvasCtx.strokeStyle = currentTheme.bgCircle;
    this.canvasCtx.lineWidth = lineWidth;
    this.canvasCtx.stroke();

    this.canvasCtx.beginPath();
    this.canvasCtx.arc(centerX, centerY, radius, startAngle, endAngle);
    this.canvasCtx.strokeStyle = this.getModeColor();
    this.canvasCtx.lineWidth = lineWidth;
    this.canvasCtx.lineCap = 'round';
    this.canvasCtx.stroke();
  }

  build() {
    Stack() {
      Image($rawfile('5_pomodoro/playing_cat.png'))
        .width('100%').height(200).objectFit(ImageFit.Fill)
        .position({ x: '50%', y: '100%' }).translate({ x: '-50%', y: -200 })
        .hitTestBehavior(HitTestMode.Transparent).zIndex(1)
        .visibility(this.mode === 0 && this.currentPage === 0 ? Visibility.Visible : Visibility.Hidden)
        .opacity(this.mode === 0 && this.currentPage === 0 ? 1 : 0)
        .animation({ duration: 300, curve: Curve.EaseInOut })

      Image($rawfile('5_pomodoro/drinking_cat.png'))
        .width('100%').height(200).objectFit(ImageFit.Fill)
        .position({ x: '50%', y: '100%' }).translate({ x: '-50%', y: -200 })
        .hitTestBehavior(HitTestMode.Transparent).zIndex(1)
        .visibility(this.mode === 1 && this.currentPage === 0 ? Visibility.Visible : Visibility.Hidden)
        .opacity(this.mode === 1 && this.currentPage === 0 ? 1 : 0)
        .animation({ duration: 300, curve: Curve.EaseInOut })

      Image($rawfile('5_pomodoro/sleeping_cat.png'))
        .width('100%').height(200).objectFit(ImageFit.Fill)
        .position({ x: '50%', y: '100%' }).translate({ x: '-50%', y: -200 })
        .hitTestBehavior(HitTestMode.Transparent).zIndex(1)
        .visibility(this.mode === 2 && this.currentPage === 0 ? Visibility.Visible : Visibility.Hidden)
        .opacity(this.mode === 2 && this.currentPage === 0 ? 1 : 0)
        .animation({ duration: 300, curve: Curve.EaseInOut })

      Image($rawfile('5_pomodoro/tomato_cat.png'))
        .width('100%').height(200).objectFit(ImageFit.Fill)
        .position({ x: '50%', y: '100%' }).translate({ x: '-50%', y: -200 })
        .hitTestBehavior(HitTestMode.Transparent).zIndex(1)
        .visibility(this.currentPage === 1 ? Visibility.Visible : Visibility.Hidden)
        .opacity(this.currentPage === 1 ? 1 : 0)
        .animation({ duration: 300, curve: Curve.EaseInOut })

      Column() {
        Row() {
          Text('番茄钟').fontSize(18).fontWeight(FontWeight.Bold)
            .fontColor(this.currentPage === 0 ? '#FF6B6B' : '#999999')
            .onClick(() => { this.currentPage = 0; })
            .layoutWeight(1).textAlign(TextAlign.Center)
          Text('统计').fontSize(18).fontWeight(FontWeight.Bold)
            .fontColor(this.currentPage === 1 ? '#FF6B6B' : '#999999')
            .onClick(() => { this.currentPage = 1; })
            .layoutWeight(1).textAlign(TextAlign.Center)
        }
        .width('60%').padding({ top: 30 })

        Swiper() {
          Column() {
            Stack() {
              Canvas(this.canvasCtx).width(280).height(280)
                .onReady(() => { this.drawRing(); })

              Column() {
                Text(this.getModeText()).fontSize(18).fontColor(currentTheme.textInverse)
                  .padding({ left: 20, right: 20, top: 6, bottom: 6 })
                  .backgroundColor(currentTheme.primary).borderRadius(currentTheme.radiusLarge)
                  .margin({ bottom: 12 })
                Text(this.formatTime(this.currentSeconds)).fontSize(56).fontWeight(FontWeight.Bold)
                  .fontColor(this.getModeColor()).margin({ bottom: 8 })
                Text('已完成：' + this.completedPomodoros + '/' + this.totalPomodoros)
                  .fontSize(14).fontColor(currentTheme.textSecondary)
              }
              .width('100%').alignItems(HorizontalAlign.Center).justifyContent(FlexAlign.Center)
            }
            .width(280).height(280).margin({ top: 30, bottom: 30 })

            Column() {
              Row() {
                Text('模式选择').fontSize(16).fontWeight(FontWeight.Medium).fontColor(currentTheme.textPrimary)
                Blank()
                Image($rawfile('5_pomodoro/settings.svg')).fillColor(currentTheme.textPrimary)
                  .width(14).height(14).objectFit(ImageFit.Contain)
                  .onClick(async () => {
                    if (!this.isVip) {
                      const today = new Date();
                      const dateStr = today.getFullYear() + '-' +
                        (today.getMonth() + 1).toString().padStart(2, '0') + '-' +
                        today.getDate().toString().padStart(2, '0');
                      const userId = await this.getUserId();
                      const prefs = await preferences.getPreferences(getContext(), 'pro_ad_remind_' + userId);
                      const muted = await prefs.get(dateStr, false) as boolean;
                      if (!muted) {
                        this.showProAdModal = true;
                      }
                      return;
                    }
                    this.editWorkMinutes = this.workMinutes;
                    this.editShortBreakMinutes = this.shortBreakMinutes;
                    this.editLongBreakMinutes = this.longBreakMinutes;
                    this.editTotalPomodoros = this.totalPomodoros;
                    this.showTimeSettingsModal = true;
                  })
              }
              .width('100%').margin({ bottom: 16 })

              Row() {
                Column() {
                  Row() {
                    Stack() {
                      Circle().width(40).height(40).fill(currentTheme.bgTertiary)
                      Image($rawfile('5_pomodoro/tomato.png')).width(24).height(24).objectFit(ImageFit.Contain)
                    }.width(40).height(40).alignContent(Alignment.Center)
                    Column() {
                      Text('专注').fontSize(14).fontWeight(FontWeight.Medium)
                        .fontColor(this.mode === 0 ? '#FF6B6B' : '#999999')
                      Text(this.workMinutes + ' 分钟').fontSize(11).fontColor(currentTheme.textSecondary).margin({ top: 4 })
                    }.alignItems(HorizontalAlign.Start).margin({ left: 8 })
                  }.alignItems(VerticalAlign.Center)
                }.onClick(() => { this.setMode(0) }).layoutWeight(1).alignItems(HorizontalAlign.Center)

                Column() {
                  Row() {
                    Stack() {
                      Circle().width(40).height(40).fill(currentTheme.bgTertiary)
                      Image($rawfile('5_pomodoro/short_break.png')).width(24).height(24).objectFit(ImageFit.Contain)
                    }.width(40).height(40).alignContent(Alignment.Center)
                    Column() {
                      Text('短休息').fontSize(14).fontWeight(FontWeight.Medium)
                        .fontColor(this.mode === 1 ? '#8eb447' : '#999999')
                      Text(this.shortBreakMinutes + ' 分钟').fontSize(11).fontColor(currentTheme.textSecondary).margin({ top: 4 })
                    }.alignItems(HorizontalAlign.Start).margin({ left: 8 })
                  }.alignItems(VerticalAlign.Center)
                }.onClick(() => { this.setMode(1) }).layoutWeight(1).alignItems(HorizontalAlign.Center)

                Column() {
                  Row() {
                    Stack() {
                      Circle().width(40).height(40).fill(currentTheme.bgTertiary)
                      Image($rawfile('5_pomodoro/long_break.png')).width(24).height(24).objectFit(ImageFit.Contain)
                    }.width(40).height(40).alignContent(Alignment.Center)
                    Column() {
                      Text('长休息').fontSize(14).fontWeight(FontWeight.Medium)
                        .fontColor(this.mode === 2 ? '#79aad9' : '#999999')
                      Text(this.longBreakMinutes + ' 分钟').fontSize(11).fontColor(currentTheme.textSecondary).margin({ top: 4 })
                    }.alignItems(HorizontalAlign.Start).margin({ left: 8 })
                  }.alignItems(VerticalAlign.Center)
                }.onClick(() => { this.setMode(2) }).layoutWeight(1).alignItems(HorizontalAlign.Center)
              }
              .width('100%')
            }
            .width('90%').padding(16).backgroundColor(currentTheme.glassMedium)
            .borderRadius(currentTheme.radiusLarge).shadow(SHADOW.card).margin({ bottom: 32 })

            Row() {
              Button(this.isRunning ? '暂停' : '开始').height(44).borderRadius(24)
                .backgroundColor(this.getModeColor()).fontColor(Color.White)
                .fontSize(16).layoutWeight(1).margin({ right: 8 })
                .onClick(() => { this.onStartPause() })
              Button('重置').height(44).borderRadius(24)
                .backgroundColor(currentTheme.bgTertiary).fontColor(currentTheme.textPrimary)
                .fontSize(16).layoutWeight(1).margin({ left: 8 })
                .onClick(() => { this.onReset() })
            }
            .width('80%')
          }
          .width('100%').height('100%').justifyContent(FlexAlign.Start).alignItems(HorizontalAlign.Center)

          Column() {
            StatisticsContent()
          }
          .width('100%').height('100%').padding({ left: 16, right: 16 }).alignItems(HorizontalAlign.Start)
        }
        .index(this.currentPage)
        .onChange((index: number) => { this.currentPage = index; if (index === 1) { this.statsRefreshKey++; } })
        .cachedCount(2).loop(false).layoutWeight(1)
      }
      .width('100%').height('100%')
      .linearGradient({ direction: GradientDirection.Top, colors: getHomeGradient() })

      // 设置弹窗
      if (this.showTimeSettingsModal) {
        Column() {
          Column() {
            Text('个性化设置').fontSize(18).fontWeight(FontWeight.Bold).fontColor(currentTheme.textPrimary).margin({ bottom: 20 })

            Row() {
              Text('专注时长').fontSize(14).fontColor(currentTheme.textSecondary).width(80)
              Row() {
                NumberStepper({ value: $editWorkMinutes, min: 1, max: 120, unit: '' })
                Text('分钟').fontSize(14).fontColor(currentTheme.textSecondary).width(40).margin({ left: 8 })
              }.width(160)
            }.width('100%').margin({ bottom: 16 }).justifyContent(FlexAlign.SpaceBetween)

            Row() {
              Text('短休息').fontSize(14).fontColor(currentTheme.textSecondary).width(80)
              Row() {
                NumberStepper({ value: $editShortBreakMinutes, min: 1, max: 30, unit: '' })
                Text('分钟').fontSize(14).fontColor(currentTheme.textSecondary).width(40).margin({ left: 8 })
              }.width(160)
            }.width('100%').margin({ bottom: 16 }).justifyContent(FlexAlign.SpaceBetween)

            Row() {
              Text('长休息').fontSize(14).fontColor(currentTheme.textSecondary).width(80)
              Row() {
                NumberStepper({ value: $editLongBreakMinutes, min: 1, max: 60, unit: '' })
                Text('分钟').fontSize(14).fontColor(currentTheme.textSecondary).width(40).margin({ left: 8 })
              }.width(160)
            }.width('100%').margin({ bottom: 16 }).justifyContent(FlexAlign.SpaceBetween)

            Row() {
              Text('循环目标').fontSize(14).fontColor(currentTheme.textSecondary).width(80)
              Row() {
                NumberStepper({ value: $editTotalPomodoros, min: 1, max: 20, unit: '' })
                Text('个').fontSize(14).fontColor(currentTheme.textSecondary).width(40).margin({ left: 8 })
              }.width(160)
            }.width('100%').margin({ bottom: 24 }).justifyContent(FlexAlign.SpaceBetween)

            Row() {
              Text('自动模式').fontSize(14).fontColor(currentTheme.textSecondary).width(80)
              Blank()
              Toggle({ type: ToggleType.Switch, isOn: this.autoPomodoro })
                .onChange((value: boolean) => { this.autoPomodoro = value; })
            }.width('100%').margin({ bottom: 16 })

            Row() {
              Button('取消').backgroundColor(currentTheme.bgCircle).fontColor(currentTheme.textSecondary)
                .layoutWeight(1).height(46).onClick(() => { this.showTimeSettingsModal = false; })
              Button('保存').backgroundColor(currentTheme.primaryActive).fontColor('#FFFFFF')
                .layoutWeight(1).height(46).margin({ left: 12 }).onClick(() => { this.saveTimeSettings(); })
            }.width('100%').margin({ top: 8 })
          }
          .width('85%').padding(24).backgroundColor(currentTheme.surfaceFloating).borderRadius(24).shadow({ radius: 20, color: currentTheme.shadowSoft })
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center).backgroundColor(currentTheme.shadowStrong)
      }

      // 推广弹窗
      if (this.showProAdModal) {
        Column() {
          Column() {
            Image($rawfile('14_propage/pro_ad_pomodoro.png')).width('100%').objectFit(ImageFit.Contain).borderRadius(16).margin({ bottom: 16 })

            Row() {
              Toggle({ type: ToggleType.Checkbox, isOn: this.noRemindToday }).width(20).height(20)
                .onChange((value: boolean) => { this.noRemindToday = value; })
              Text('今日不再提醒').fontSize(12).fontColor(currentTheme.textSecondary).margin({ left: 6 })
            }.width('100%').margin({ bottom: 16 })

            Row({ space: 12 }) {
              Button('取消').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary).borderRadius(12)
                .onClick(async () => {
                  if (this.noRemindToday) {
                    const today = new Date();
                    const dateStr = today.getFullYear() + '-' +
                      (today.getMonth() + 1).toString().padStart(2, '0') + '-' +
                      today.getDate().toString().padStart(2, '0');
                    const userId = await this.getUserId();
                    const prefs = await preferences.getPreferences(getContext(), 'pro_ad_remind_' + userId);
                    await prefs.put(dateStr, true);
                    await prefs.flush();
                  }
                  this.showProAdModal = false;
                  this.noRemindToday = false;
                })
              Button('升级 Pro').layoutWeight(1).height(44).backgroundColor(currentTheme.primaryActive)
                .fontColor('#FFFFFF').borderRadius(12)
                .onClick(() => { this.showProAdModal = false; router.pushUrl({ url: 'pages/ProPage' }); })
            }.width('100%')
          }
          .width('86%').padding(22).backgroundColor(currentTheme.surfaceFloating).borderRadius(currentTheme.radiusLarge)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong).position({ x: 0, y: 0 }).zIndex(300)
      }

      // 奖励弹窗
      if (this.showRewardModal) {
        RewardDialog({
          rewardGlow: this.rewardGlow,
          rewardImage: this.rewardImage,
          rewardText: this.rewardText,
          rewardRarity: this.rewardRarity,
          rewardEffect: this.rewardEffect,
          moodText: this.moodText,
          buttonText: '领取奖励',
          buttonColor: currentTheme.primaryActive,
          onConfirm: () => {
            soundManager.playItemGet();
            this.showRewardModal = false;
            badgeChecker.check();

            console.info('[Pomodoro] onConfirm autoPomodoro:', this.autoPomodoro, 'mode:', this.mode);

            if (this.autoPomodoro && this.mode !== 0) {
              // 直接开始休息计时
              this.onStartPause();
              promptAction.showToast({ message: '自动开始休息 💤', duration: 1000 });
            }
          }
        })
      }
    }
    .width('100%').height('100%')
  }
}