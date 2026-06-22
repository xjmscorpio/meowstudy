// StudyPage.ets
// 专注学习页 - 路由参数传递任务信息，统一返回任务页
import { router,  promptAction } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { BASE_URL, formatCount } from '../common/Constants';
import { getHomeGradient } from '../common/AppStyles';
import { currentTheme } from '../common/AppTheme';
import { getItemImage, getItemRarityText, getGlowImage, getItemEffect } from '../common/ItemConfig';
import { RewardDialog } from '../components/RewardDialog';
import { badgeChecker } from '../common/BadgeChecker';
import { soundManager } from '../common/SoundManager';
import { window } from '@kit.ArkUI';
import { CardHelper } from '../common/CardHelper';


interface StudyParams {
  task_id: number;
  subject: string;
  task_name: string;
  target_minutes: number;
}

interface StudyResult {
  success: boolean;
  points_earned: number;
  coins_earned: number;
  too_short: boolean;
  loot_name: string;
  rarity: string;
  message: string;
}

@Entry
@Component
struct StudyPage {
  private taskId: number = 0;
  @State taskInfo: string = '';
  @State targetSeconds: number = 20 * 60;
  @State remainingSeconds: number = 0;
  @State isRunning: boolean = false;
  @State progress: number = 0;
  private timer: number = -1;
  @State rewardImage: string = '';
  @State rewardRarity: string = '';
  @State rewardEffect: string = '';
  @State rewardGlow: string = 'glow_common.png';
  @State showResult: boolean = false;
  @State resultSuccess: boolean = false;
  @State rewardText: string = '';
  @State moodText: string = '';


  aboutToAppear(): void {
    window.getLastWindow(getContext()).then((win) => {
      win.setWindowKeepScreenOn(true);
    });
    const params: StudyParams = router.getParams() as StudyParams;
    if (params && params.task_id) {
      this.taskId = params.task_id;
      this.taskInfo = params.subject + ' · ' + params.task_name + ' ｜ 预计 ' + params.target_minutes + ' 分钟';
      this.targetSeconds = params.target_minutes * 60;
      this.remainingSeconds = this.targetSeconds;
      this.progress = 0;
    } else {
      router.back();
    }
  }

  aboutToDisappear(): void {
    window.getLastWindow(getContext()).then((win) => {
      win.setWindowKeepScreenOn(false);
    });
  }

  async getToken(): Promise<string> {
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('token', '') as string;
    } catch (err) {
      return '';
    }
  }

  updateProgress(): void {
    if (this.targetSeconds > 0) {
      this.progress = ((this.targetSeconds - this.remainingSeconds) / this.targetSeconds) * 100;
    }
  }

  toggleTimer(): void {
    if (!this.isRunning) {
      this.isRunning = true;
      this.timer = setInterval(() => {
        this.remainingSeconds--;
        this.updateProgress();
        if (this.remainingSeconds <= 0) {
          this.stopTimer(true);
        }
      }, 1000);
    } else {
      this.stopTimer(false);
    }
  }

  stopTimer(failed: boolean): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
      this.timer = -1;
    }
    this.isRunning = false;
    const elapsedSeconds: number = this.targetSeconds - this.remainingSeconds;
    this.submitStudy(elapsedSeconds, failed);
  }

  async submitStudy(durationSeconds: number, failed: boolean): Promise<void> {
    try {
      const token: string = await this.getToken();
      const httpRequest = http.createHttp();
      const response = await httpRequest.request(
        BASE_URL + '/api/complete-study',
        {
          method: http.RequestMethod.POST,
          header: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ' + token
          },
          extraData: JSON.stringify({
            task_id: this.taskId,
            duration: durationSeconds,
            failed: failed
          })
        }
      );
      const result: StudyResult = JSON.parse(response.result as string) as StudyResult;
      httpRequest.destroy();

      // ⭐ 任务完成后刷新卡片（无论成功还是失败）
      try {
        if (token) {
          await CardHelper.refreshAllCards(getContext(this), token);
          console.info('[StudyPage] 卡片刷新成功');
        }
      } catch (refreshErr) {
        console.error('[StudyPage] 卡片刷新失败:', JSON.stringify(refreshErr));
      }

      this.resultSuccess = result.success;
      if (this.resultSuccess) {
        const lootName: string = result.loot_name || '';
        this.rewardText = lootName;
        this.rewardImage = getItemImage(lootName);
        this.rewardRarity = getItemRarityText(result.rarity || 'common');
        this.rewardGlow = getGlowImage(result.rarity || 'common');
        this.rewardEffect = getItemEffect(lootName);
        this.moodText = '+' + result.coins_earned;

        if (result.too_short) {
          promptAction.showToast({
            message: '您完成本任务的效率很高，建议调整预计时间',
            duration: 2500
          });
        }
      } else {
        this.rewardText = '无';
        const coinsVal: number = result.coins_earned;
        this.moodText = coinsVal < 0 ? '' + coinsVal : '+0';
      }
      this.showResult = true;
      if (this.resultSuccess) {
        soundManager.playTaskComplete();
      }
    } catch (err) {
      const error: Error = err as Error;
      console.error('[Study] submitStudy error:', error.message);
      AlertDialog.show({ message: '网络异常，学习记录可能未保存' });
    }
  }

  formatTime(seconds: number): string {
    const m: number = Math.floor(seconds / 60);
    const s: number = seconds % 60;
    return String(m).padStart(2, '0') + ':' + String(s).padStart(2, '0');
  }

  build() {
    Stack() {
      Column() {
        Image($rawfile('4_study/study_cat.png'))
          .width("100%")
          .objectFit(ImageFit.Contain)
          .position({ x: 0, y: '100%' })
          .translate({ x: 0, y: '-100%' })
          .hitTestBehavior(HitTestMode.Transparent)

        Column() {
          Text('专注学习')
            .fontSize(36).fontWeight(700).fontColor(currentTheme.textPrimary)
            .letterSpacing(2)
            .margin({ top: -60 })
          Text(this.taskInfo)
            .fontSize(14).fontColor(currentTheme.textSecondary)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 8 })
            .padding({ left: 16, right: 16 })

          Stack() {
            Progress({ value: this.progress, type: ProgressType.Ring })
              .width(280).height(280)
              .backgroundColor(currentTheme.bgCircle)
              .color(currentTheme.primaryActive)
              .style({ strokeWidth: 12 })
            Column() {
              Text('学习计时')
                .fontSize(18).fontColor(currentTheme.textSecondary)
              Text(this.formatTime(this.remainingSeconds))
                .fontSize(60).fontWeight(700).fontColor(currentTheme.textPrimary)
            }
          }
          .margin({ top: 40 })

          Button(this.isRunning ? '停止计时' : '开始学习')
            .fontSize(16).fontWeight(600).fontColor('#FFFFFF')
            .width(200).height(48).borderRadius(24)
            .backgroundColor(this.isRunning ? '#FF3B30' : currentTheme.primaryActive)
            .margin({ top: 45 })
            .onClick(() => { this.toggleTimer(); })

          Text('专注学习，时间会给你最好的回报')
            .fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 16 })
        }
        .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
        .margin({ top: -50 })
      }
      .width('100%').height('100%')
      .linearGradient({
        direction: GradientDirection.Top,
        colors: getHomeGradient()
      })

      // 完成任务弹窗
      if (this.showResult) {
        RewardDialog({
          rewardGlow: this.rewardGlow,
          rewardImage: this.rewardImage,
          rewardText: this.rewardText,
          rewardRarity: this.rewardRarity,
          rewardEffect: this.rewardEffect,
          moodText: this.moodText,
          buttonText: this.resultSuccess ? '领取奖励' : '返回任务',
          buttonColor: this.resultSuccess ? currentTheme.primaryActive : currentTheme.success,
          onConfirm: () => {
            soundManager.playItemGet();
            this.showResult = false;
            setTimeout(() => {
              badgeChecker.check();
              router.replaceUrl({ url: 'pages/MainPage', params: { selectedTab: 'tasks' } }).catch(() => {});
            }, 500);
          }
        })
      }

      // 关闭按钮
      if (!this.isRunning && !this.showResult) {
        Image($rawfile('13_common/close.png'))
          .width(36).height(36)
          .objectFit(ImageFit.Contain)
          .position({ x: '100%', y: 20 })
          .translate({ x: -56, y: 0 })
          .zIndex(20)
          .onClick(() => { router.back(); })
      }
    }
    .width('100%').height('100%')
  }
}
