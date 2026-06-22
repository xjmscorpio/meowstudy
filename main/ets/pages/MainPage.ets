// MainPage.ets
import { display, router } from '@kit.ArkUI';
import { preferences } from '@kit.ArkData';
import { BottomNav } from '../components/BottomNav';
import { HomeContent } from '../pages/HomeContent';
import { TasksContent } from '../pages/TasksContent';
import { PomodoroContent } from './PomodoroContent';
import { AchievementsContent } from '../pages/AchievementsContent';
import { ProfileContent } from '../pages/ProfileContent';
import { BadgeRewardDialog } from '../components/BadgeRewardDialog';
import { badgeChecker } from '../common/BadgeChecker';
import { switchTheme, THEME_MAP, DEFAULT_THEME_KEY } from '../common/AppTheme';
import { soundManager } from '../common/SoundManager';

interface BadgeInfo {
  name: string;
  icon: string;
  desc: string;
}

@Entry
@Component
struct MainPage {
  @State activePage: string = 'home';
  @Provide refreshFlag: number = 0;
  @Provide achievementsRefreshKey: number = 0;
  @Provide activePageGlobal: string = 'home';
  @Provide @Watch('onNavigate') navigateToPage: string = '';
  @Provide checkBadgeFlag: number = 0;
  @Provide showGlobalBadge: boolean = false;
  @Provide globalBadgeName: string = '';
  @Provide globalBadgeIcon: string = '';
  @Provide globalBadgeDesc: string = '';
  @State themeReady: boolean = false;
  @Provide taskCheckFlag: number = 0;

  private badgeShown: boolean = false;
  private firstLoad: boolean = true;
  private screenWidth: number = 360;
  private pageOrder: string[] = ['home', 'tasks', 'pomodoro', 'achievements', 'profile'];

  @State translateX: Record<string, number> = {
    'home': 0,
    'tasks': 360,
    'pomodoro': 360,
    'achievements': 360,
    'profile': 360
  };

  async loadTheme(): Promise<void> {
    let userId = '';
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'user_info');
      userId = await prefs.get('user_id', '') as string;
    } catch (e) {}
    const themePrefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'theme_settings_' + userId);
    const defaultTheme: string = DEFAULT_THEME_KEY;
    const saved: string = await themePrefs.get('theme', defaultTheme) as string;
    switchTheme(saved);
    this.themeReady = true;
  }

  aboutToAppear(): void {
    this.loadTheme();
    this.initSound();
    badgeChecker.clearListeners();
    badgeChecker.onBadge((badge: BadgeInfo) => {
      console.info('[Badge] onBadge 触发, badgeShown:', this.badgeShown);
      if (this.badgeShown) {
        console.info('[Badge] 跳过重复弹窗');
        return;
      }
      this.badgeShown = true;
      setTimeout(() => {
        this.globalBadgeName = badge.name;
        this.globalBadgeIcon = badge.icon;
        this.globalBadgeDesc = badge.desc;
        soundManager.playBadgeUnlock();
        this.showGlobalBadge = true;
      }, 400);
    });

    this.screenWidth = px2vp(display.getDefaultDisplaySync().width);
    const initTrans: Record<string, number> = {};
    for (const page of this.pageOrder) {
      initTrans[page] = page === this.activePage ? 0 : this.screenWidth;
    }
    this.translateX = initTrans;

    const params: Record<string, Object> = router.getParams() as Record<string, Object>;
    if (params && params['selectedTab']) {
      const tab: string = params['selectedTab'] as string;
      if (this.pageOrder.includes(tab)) {
        this.switchPage(tab);
      }
    }
  }

  async initSound(): Promise<void> {
    try {
      console.info('[Sound] MainPage 开始预加载音效');
      await soundManager.init();
      console.info('[Sound] MainPage 预加载完成');
      // if (this.firstLoad) {
      //   this.firstLoad = false;
      //   soundManager.playLoginSuccess();
      // }
    } catch (e) {
      console.error('[Sound] MainPage 预加载失败:', JSON.stringify(e));
    }
  }

  onNavigate(): void {
    if (this.navigateToPage !== '') {
      this.switchPage(this.navigateToPage);
      this.navigateToPage = '';
    }
  }

  switchPage(target: string): void {
    if (target === this.activePage) return;

    const fromIndex: number = this.pageOrder.indexOf(this.activePage);
    const toIndex: number = this.pageOrder.indexOf(target);
    const direction: number = toIndex > fromIndex ? 1 : -1;

    this.translateX[target] = this.screenWidth * direction;

    animateTo({
      duration: 350,
      curve: Curve.EaseInOut,
      iterations: 1
    }, () => {
      this.translateX[this.activePage] = -1 * this.screenWidth * direction;
      this.translateX[target] = 0;
    });

    this.activePage = target;
    if (target === 'achievements') {
      this.achievementsRefreshKey++;
    }
    this.activePageGlobal = target;
    this.refreshFlag++;
    if (target === 'tasks') {
      this.taskCheckFlag = 1;
    }
    if (target === 'home') {
      this.checkBadgeFlag++;
    }
  }

  build() {
    Column() {
      if (this.themeReady) {
        Stack() {
          ForEach(this.pageOrder, (page: string) => {
            Column() {
              if (page === 'home') {
                HomeContent()
              } else if (page === 'tasks') {
                TasksContent()
              } else if (page === 'pomodoro') {
                PomodoroContent()
              } else if (page === 'achievements') {
                AchievementsContent()
              } else if (page === 'profile') {
                ProfileContent()
              }
            }
            .width('100%')
            .height('100%')
            .translate({ x: this.translateX[page] })
            .animation({ duration: 350, curve: Curve.EaseInOut })
          })
        }
        .width('100%')
        .layoutWeight(1)

        BottomNav({
          activePage: this.activePage,
          onPageChange: (page: string) => {
            this.switchPage(page);
          }
        })
      }

      // 全局授勋弹窗 — 修改回调
      if (this.showGlobalBadge) {
        BadgeRewardDialog({
          badgeName: this.globalBadgeName,
          badgeIcon: this.globalBadgeIcon,
          badgeDesc: this.globalBadgeDesc,
          titleText: '获得新徽章',
          onClose: () => {
            this.showGlobalBadge = false;
            this.badgeShown = false;
            badgeChecker.check();
          },
          onViewBadges: () => {
            this.showGlobalBadge = false;
            this.badgeShown = false;
            badgeChecker.check();
          },
          onContinue: () => {
            this.showGlobalBadge = false;
            this.badgeShown = false;
            badgeChecker.check();
          }
        })
          .position({ x: 0, y: 0 })
          .zIndex(999)
      }
    }
    .width('100%')
    .height('100%')
  }
}