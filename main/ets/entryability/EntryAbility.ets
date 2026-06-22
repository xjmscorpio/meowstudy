import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window, router } from '@kit.ArkUI';

const DOMAIN = 0x0000;
const TAG = 'EntryAbility';

export default class EntryAbility extends UIAbility {
  private pendingWant: Want | null = null;
  private isWindowStageReady: boolean = false;

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, TAG, 'Ability onCreate');
    hilog.info(DOMAIN, TAG, 'onCreate want params: %{public}s', JSON.stringify(want?.parameters));

    this.pendingWant = want;
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'Ability onDestroy');
    this.pendingWant = null;
    this.isWindowStageReady = false;
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/LoginPage', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, TAG, 'Succeeded in loading the content.');

      this.isWindowStageReady = true;

      if (this.pendingWant) {
        hilog.info(DOMAIN, TAG, 'Processing pending want from onCreate');
        this.handleCardNavigation(this.pendingWant);
        this.pendingWant = null;
      }
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'Ability onWindowStageDestroy');
    this.isWindowStageReady = false;
    this.pendingWant = null;
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, 'Ability onBackground');
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'onNewWant received');
    hilog.info(DOMAIN, TAG, 'onNewWant params: %{public}s', JSON.stringify(want?.parameters));

    if (this.isWindowStageReady) {
      this.handleCardNavigation(want);
    } else {
      hilog.info(DOMAIN, TAG, 'Window not ready, saving want');
      this.pendingWant = want;
    }
  }

  private handleCardNavigation(want: Want): void {
    const params = want?.parameters;
    if (!params) {
      this.navigateToDefault();
      return;
    }

    const taskId = params['task_id'] as number;
    const selectedTab = params['selectedTab'] as string;

    if (taskId && taskId > 0) {
      setTimeout(() => {
        router.pushUrl({
          url: 'pages/StudyPage',
          params: {
            task_id: taskId,
            subject: (params['subject'] as string) || '',
            task_name: (params['task_name'] as string) || '',
            target_minutes: (params['target_minutes'] as number) || 0
          }
        }).then(() => {
          hilog.info(DOMAIN, TAG, 'router pushUrl to StudyPage success');
        }).catch((err: Error) => {
          hilog.error(DOMAIN, TAG, 'router pushUrl failed: %{public}s', JSON.stringify(err));
        });
      }, 200);
    } else if (selectedTab === 'tasks') {
      setTimeout(() => {
        router.pushUrl({
          url: 'pages/MainPage',
          params: { selectedTab: 'tasks' }
        }).catch((err: Error) => {
          hilog.error(DOMAIN, TAG, 'router to MainPage with tasks failed: %{public}s', JSON.stringify(err));
        });
      }, 200);
    } else {
      this.navigateToDefault();
    }
  }

  private navigateToDefault(): void {
    // setTimeout(() => {
    //   router.pushUrl({
    //     url: 'pages/MainPage'
    //   }).catch((err: Error) => {
    //     hilog.error(DOMAIN, TAG, 'router to MainPage failed: %{public}s', JSON.stringify(err));
    //   });
    // }, 200);
  }
}