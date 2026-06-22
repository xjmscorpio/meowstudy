// HomeContent.ets
// 首页内容组件，供 MainPage 调用（支持自动刷新）

import { router, promptAction } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { SHADOW, getHomeGradient } from '../common/AppStyles';
import { currentTheme, getTextOnBg } from '../common/AppTheme';
import { API, BASE_URL, formatCount } from '../common/Constants';
import { HomeResponse, CheckinResponse, RecommendTask, NewBadge } from '../common/ApiTypes';
import { SCENE_LIST, SceneItem } from '../common/SceneConfig';
import { badgeChecker } from '../common/BadgeChecker';
import { BadgeRewardDialog } from '../components/BadgeRewardDialog';
import { soundManager } from '../common/SoundManager';
import { CardHelper } from '../common/CardHelper';


interface UserItem {
  item_name: string;
  icon: string;
  quantity: number;
  item_type: string;
}

interface UseItemResponse {
  success: boolean;
  effect_image?: string;
  mood_text?: string;
  cat_mood: number;
  cat_hunger: number;
  cat_affection: number;
  items: UserItem[];
  message?: string;
  new_badge?: NewBadge | null;
}

interface CatSnapshot {
  mood: number;
  hunger: number;
  affection: number;
}

interface GeneratedTypeLiteralInterface_1 {
  name: string;
  icon: string;
  desc: string;
}

@Component
export struct HomeContent {
  @State userSignature: string = '';
  @State userNickname: string = '';
  @State userGrade: string = '';
  @State catName: string = '伴伴';
  @State catMood: number = 100;
  @State catHunger: number = 100;
  @State catAffection: number = 100;
  @State todayHours: number = 0;
  @State todayDone: number = 0;
  @State streakDays: number = 0;
  @State alreadyChecked: boolean = false;
  @State recommendTasks: RecommendTask[] = [];
  @State checkingIn: boolean = false;
  @State checkinIconIndex: number = 0;
  @State userAvatar: string = 'default';
  @State currentScene: string = 'welcome';
  @State showBackpackModal: boolean = false;
  @State userItems: UserItem[] = [];
  @State yesterdayHours: number = 0;
  @State yesterdayDone: number = 0;
  @State yesterdayStreak: number = 0;
  @State showBadgeDialog: boolean = false;
  @State badgeData: GeneratedTypeLiteralInterface_1 = {
    name: '',
    icon: '',
    desc: ''
  };
  @State isVip: boolean = false;
  @State vipExpireAt: string | null = null;
  @State parentId: number = 0;
  @Consume navigateToPage: string;
  @Consume @Watch('onRefreshFlagChange') refreshFlag: number;
  @Consume activePageGlobal: string;
  @Consume @Watch('onCheckBadge') checkBadgeFlag: number;

  private autoReturnTimer: number = -1;
  private shownBadges: Set<string> = new Set();
  private refreshTimer: number = -1;

  private homeDefaultAvatars: string[] = ((): string[] => {
    const list: string[] = [];
    for (let i = 1; i <= 39; i++) {
      list.push(`avatar_${i}.png`);
    }
    return list;
  })();

  aboutToAppear() {
    this.loadHomeData();
    this.startAutoRefresh();
  }

  aboutToDisappear() {
    if (this.autoReturnTimer !== -1) {
      clearTimeout(this.autoReturnTimer);
      this.autoReturnTimer = -1;
    }
    if (this.refreshTimer !== -1) {
      clearInterval(this.refreshTimer);
      this.refreshTimer = -1;
    }
  }

  private getPropMessage(itemName: string, before: CatSnapshot, after: CatSnapshot): string {
    let changes: string[] = [];
    if (after.mood > before.mood) {
      changes.push(`心情+${after.mood - before.mood}`);
    }
    if (after.hunger > before.hunger) {
      changes.push(`饱腹+${after.hunger - before.hunger}`);
    }
    if (after.affection > before.affection) {
      changes.push(`亲密度+${after.affection - before.affection}`);
    }
    if (changes.length === 0) {
      return `使用${itemName}，没有任何变化`;
    }
    return `使用${itemName}，${changes.join('，')}`;
  }

  getHourCompareText(): string {
    const diff = this.todayHours - this.yesterdayHours;
    if (diff > 0) {
      return `较昨日 +${diff.toFixed(1)} h`;
    }
    if (diff < 0) {
      return `较昨日 ${diff.toFixed(1)} h`;
    }
    return '与昨日持平';
  }

  getHourCompareColor(): string {
    const diff = this.todayHours - this.yesterdayHours;
    if (diff > 0) {
      return '#4CD964';
    }
    if (diff < 0) {
      return '#FF3B30';
    }
    return '#8E8E93';
  }

  getDoneCompareText(): string {
    const diff = this.todayDone - this.yesterdayDone;
    if (diff > 0) {
      return `较昨日 +${diff} 个`;
    }
    if (diff < 0) {
      return `较昨日 ${diff} 个`;
    }
    return '与昨日持平';
  }

  getDoneCompareColor(): string {
    const diff = this.todayDone - this.yesterdayDone;
    if (diff > 0) {
      return '#4CD964';
    }
    if (diff < 0) {
      return '#FF3B30';
    }
    return '#8E8E93';
  }

  getStreakCompareText(): string {
    const diff = this.streakDays - this.yesterdayStreak;
    if (diff > 0) {
      return `较昨日 +${diff} 天`;
    }
    if (diff < 0) {
      return `较昨日 ${diff} 天`;
    }
    return '连续保持';
  }

  getStreakCompareColor(): string {
    const diff = this.streakDays - this.yesterdayStreak;
    if (diff > 0) {
      return '#4CD964';
    }
    if (diff < 0) {
      return '#FF3B30';
    }
    return '#8E8E93';
  }

  onRefreshFlagChange() {
    if (this.activePageGlobal === 'home') {
      this.loadHomeData();
    }
  }

  onCheckBadge() {
    badgeChecker.check();
  }

  async getToken(): Promise<string> {
    try {
      let prefs = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('token', '') as string;
    } catch (err) {
      return '';
    }
  }

  async getUserId(): Promise<string> {
    try {
      const prefs = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('user_id', '') as string;
    } catch (e) {
      return '';
    }
  }

  async loadHomeData() {
    try {
      const token = await this.getToken();
      const userId = await this.getUserId();

      // 获取当前学习模式
      let dayType = '';
      try {
        const modePrefs = await preferences.getPreferences(getContext(), 'study_mode_' + userId);
        dayType = await modePrefs.get('mode', '') as string;
      } catch (e) {}

      const httpRequest = http.createHttp();
      const url: string = dayType ? `${BASE_URL}${API.home}?day_type=${dayType}` : `${BASE_URL}${API.home}`;
      const res = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + token
        },
        expectDataType: http.HttpDataType.STRING,
      });
      if (res.responseCode === 200) {
        const data: HomeResponse = JSON.parse(res.result as string) as HomeResponse;
        if (data.code === 200) {
          const d = data.data;
          this.userNickname = d.user.nickname || '学';
          this.userGrade = d.user.grade || '加油向上';
          this.catName = d.cat.name;
          this.catMood = d.cat.mood;
          this.catHunger = d.cat.hunger;
          this.catAffection = d.cat.affection;
          this.todayHours = d.today.hours;
          this.todayDone = d.today.done_count;
          this.streakDays = d.today.streak_days;
          this.alreadyChecked = d.today.already_checked;
          this.recommendTasks = d.recommended_tasks || [];
          this.userAvatar = d.user.avatar || 'default';
          console.info('[Home] userAvatar:', this.userAvatar);
          this.isVip = d.user.is_vip || false;
          this.parentId = (d.user.parent_id as number) || 0;
          console.info('[Home] is_vip from server:', JSON.stringify(d.user.is_vip));
          this.vipExpireAt = d.user.vip_expire_at || null;
          console.info('[Home] avatar value:', JSON.stringify(this.userAvatar));
          this.checkinIconIndex = this.alreadyChecked ? 2 : 0;
          this.userItems = d.items || [];

          this.yesterdayHours = d.yesterday?.hours ?? 0;
          this.yesterdayDone = d.yesterday?.done_count ?? 0;
          this.yesterdayStreak = d.yesterday?.streak_days ?? 0;
        }
      }
      httpRequest.destroy();
      // 读取本地签名（按账号隔离）
      let userIdFromPrefs = '';
      try {
        let p = await preferences.getPreferences(getContext(), 'user_info');
        userIdFromPrefs = await p.get('user_id', '') as string;
      } catch (e) {
        console.error('[Home] loadHomeData error:', JSON.stringify(e));
      }
      let sigPrefs = await preferences.getPreferences(getContext(), 'settings_' + userIdFromPrefs);
      this.userSignature = await sigPrefs.get('signature', '') as string;

      // this.checkPendingBadges();
    } catch (e) {
    }
  }

  startAutoRefresh() {
    if (this.refreshTimer !== -1) return;
    this.refreshTimer = setInterval(() => {
      this.refreshCatStatus();
    }, 60000);
  }

  async refreshCatStatus() {
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(`${BASE_URL}${API.home}`, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + token
        },
        expectDataType: http.HttpDataType.STRING,
      });
      if (res.responseCode === 200) {
        const data = JSON.parse(res.result as string) as Record<string, Object>;
        if (data.code === 200 && data.data) {
          const d = (data.data as Record<string, Object>);
          const cat = d.cat as Record<string, Object>;
          this.catMood = cat.mood as number;
          this.catHunger = cat.hunger as number;
          this.catAffection = cat.affection as number;
        }
      }
      httpRequest.destroy();
    } catch (e) {
    }
  }

  async checkPendingBadges() {
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(`${BASE_URL}/api/pending-badges`, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + token
        }
      });
      if (res.responseCode === 200) {
        const result = JSON.parse(res.result as string) as Record<string, Object>;
        if (result.code === 200 && result.data) {
          const data = result.data as Record<string, Object>;
          const badges = data.pending_badges as Array<Record<string, string>>;
          if (badges && badges.length > 0) {
            const newBadges = badges.filter(b => !this.shownBadges.has(b.id as string));
            if (newBadges.length > 0) {
              const b = newBadges[0];
              soundManager.playBadgeUnlock();
              this.badgeData = {
                name: b.name as string,
                icon: b.icon as string,
                desc: b.desc as string
              };
              this.showBadgeDialog = true;
            }
          }
        }
      }
      httpRequest.destroy();
    } catch (e) {}
  }

  async doCheckin() {
    if (this.checkingIn || this.alreadyChecked) {
      return;
    }
    this.checkingIn = true;
    this.checkinIconIndex = 1;
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(`${BASE_URL}/api/checkin`, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + token
        },
        expectDataType: http.HttpDataType.STRING,
      });
      if (res.responseCode === 200) {
        const data: CheckinResponse = JSON.parse(res.result as string) as CheckinResponse;
        if (data.success) {
          soundManager.playCheckin();
          this.alreadyChecked = true;
          this.checkinIconIndex = 2;
          let msg = `签到成功，获得道具：${data.loot_name}，心情 +${data.mood_gain}`;
          if (data.loot_name === '无') {
            msg = `签到成功，心情 +${data.mood_gain}`;
          }
          promptAction.showToast({ message: msg, duration: 2000 });
          await this.loadHomeData();
          // ⭐ 新增：刷新卡片
          if (token) {
            await CardHelper.refreshAllCards(getContext(this), token);
            console.info('[Home] 签到后卡片刷新成功');
          }
          badgeChecker.check();
        } else {
          promptAction.showToast({ message: '签到失败，请重试', duration: 2000 });
          this.checkinIconIndex = 0;
        }
      }
      httpRequest.destroy();
    } catch (e) {
      promptAction.showToast({ message: '网络开小差了～', duration: 2000 });
      this.checkinIconIndex = 0;
    } finally {
      this.checkingIn = false;
    }
  }

  async onPropClick(item: UserItem) {
    console.info('[Home] 使用道具:', item.item_name);
    this.showBackpackModal = false;

    const before: CatSnapshot = {
      mood: this.catMood,
      hunger: this.catHunger,
      affection: this.catAffection
    };

    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(`${BASE_URL}/api/use-item`, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + token
        },
        extraData: JSON.stringify({ item_name: item.item_name })
      });
      const result: UseItemResponse = JSON.parse(res.result as string) as UseItemResponse;
      httpRequest.destroy();

      if (result.success) {
        soundManager.playPropUse();
        this.catMood = result.cat_mood;
        this.catHunger = result.cat_hunger;
        this.catAffection = result.cat_affection;
        this.userItems = result.items;

        const after: CatSnapshot = {
          mood: this.catMood,
          hunger: this.catHunger,
          affection: this.catAffection
        };
        const msg = this.getPropMessage(item.item_name, before, after);
        promptAction.showToast({ message: msg, duration: 2000 });

        this.checkPendingBadges();

        const targetScene = SCENE_LIST.find(scene => scene.propName === item.item_name)?.id;
        if (targetScene && targetScene !== this.currentScene) {
          if (this.autoReturnTimer !== -1) {
            clearTimeout(this.autoReturnTimer);
          }
          animateTo({ duration: 600, curve: Curve.EaseInOut }, () => {
            this.currentScene = targetScene;
          });
          this.autoReturnTimer = setTimeout(() => {
            animateTo({ duration: 600, curve: Curve.EaseInOut }, () => {
              this.currentScene = 'welcome';
            });
            this.autoReturnTimer = -1;
          }, 2000);
        }
      } else {
        promptAction.showToast({ message: result.message || '使用失败', duration: 2000 });
      }
    } catch (e) {
      promptAction.showToast({ message: '网络异常，请重试', duration: 2000 });
    }
  }

  build() {
    Stack() {
      Column() {
        Scroll() {
          Column({ space: 12 }) {
            // ====== ① 个人信息 + 签到卡片 ======
            Row() {
              Row() {
                Stack() {
                  if (this.userAvatar && this.userAvatar !== 'default' && this.userAvatar !== 'default.png' && !this.homeDefaultAvatars.includes(this.userAvatar)) {
                    Image(BASE_URL + '/static/avatars/' + this.userAvatar)
                      .width(50).height(50).borderRadius(25)
                      .border({ width: 3, color: this.isVip ? '#FFB347' : currentTheme.primary })
                      .shadow({ radius: 8, color: currentTheme.shadowSoft, offsetY: 2 })
                  } else if (this.userAvatar && this.homeDefaultAvatars.includes(this.userAvatar)) {
                    Image($rawfile(`10_avatars/${this.userAvatar}`))
                      .width(50).height(50).borderRadius(25)
                      .border({ width: 3, color: this.isVip ? '#FFB347' : currentTheme.primary })
                      .shadow({ radius: 8, color: currentTheme.shadowSoft, offsetY: 2 })
                  } else {
                    Image(BASE_URL + '/static/avatars/default.png?v=' + Date.now())
                      .width(50).height(50).borderRadius(25)
                      .border({ width: 3, color: this.isVip ? '#FFB347' : currentTheme.primary })
                      .shadow({ radius: 8, color: currentTheme.shadowSoft, offsetY: 2 })
                  }

                }


                Column() {
                  Row({ space: 6 }) {
                    Text(`${this.userNickname || '学'}同学`)
                      .fontSize(16).fontWeight(600)
                      .fontColor(currentTheme.textPrimary)
                    Text(this.isVip ? 'PRO' : '未激活')
                      .fontSize(8).fontWeight(600)
                      .fontColor(this.isVip ? '#FFFFFF' : currentTheme.textTertiary)
                      .backgroundColor(this.isVip ? '#FFB347' : currentTheme.bgCircle)
                      .padding({ left: 5, right: 5, top: 1, bottom: 1 }).borderRadius(3)
                  }
                  if (this.userSignature) {
                    Text(this.userSignature)
                      .fontSize(12).fontColor(currentTheme.textSecondary)
                      .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ top: 2 })
                  }
                }
                .margin({ left: 12 })
                .alignItems(HorizontalAlign.Start)
              }
              .padding({ right: 16 })
              .borderRadius(currentTheme.radiusLarge)
              .onClick(() => {
                this.navigateToPage = 'profile';
              })

              Blank()

              Row() {
                Image(this.checkinIconIndex === 2
                  ? $rawfile('2_home/check_in_after.png')
                  : $rawfile('2_home/check_in_before.svg'))
                  .width(30).height(30).objectFit(ImageFit.Cover).fillColor(currentTheme.textPrimary)
                Text(this.checkinIconIndex === 2 ? '已签到' : '签到')
                  .fontSize(14).fontColor(currentTheme.textSecondary)
                  .margin({ left: 4 })
              }
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .height(20)
              .onClick(() => this.doCheckin())
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 12, bottom: 12 })
            .borderRadius(currentTheme.radiusLarge)
            .alignSelf(ItemAlign.Center)
            .margin({ top: 15, bottom: -5 })

            // ====== ② 场景图片卡片 ======
            Stack() {
              if (this.catMood < 50 && this.catHunger < 50 && this.catAffection < 50) {
                Image($rawfile('2_home/scene/Sick.png'))
                  .width('100%')
                  .objectFit(ImageFit.Contain)
                  .borderRadius(currentTheme.radiusLarge)
                  .onClick(() => {
                    this.showBackpackModal = true
                  })
                  .alignSelf(ItemAlign.Center)
              } else {
                ForEach(SCENE_LIST, (scene: SceneItem) => {
                  Image($rawfile(scene.image))
                    .width('100%')
                    .objectFit(ImageFit.Contain)
                    .borderRadius(currentTheme.radiusLarge)
                    .opacity(this.currentScene === scene.id ? 1 : 0)
                    .onClick(() => {
                      this.showBackpackModal = true
                    })
                    .alignSelf(ItemAlign.Center)
                })
              }

              Column() {
                Column() {
                  Image($rawfile('2_home/icon_mood.png'))
                    .width(20).height(20).objectFit(ImageFit.Contain)
                    .margin({ bottom: 4 })
                  Text(`${this.catMood}`)
                    .fontSize(9).fontWeight(FontWeight.Bold)
                    .fontColor(currentTheme.textPrimary)
                }
                .width(56).padding({ top: 8, bottom: 8 })
                .alignItems(HorizontalAlign.Center)
                .borderRadius(28)

                Column() {
                  Image($rawfile('2_home/icon_cat_food.png'))
                    .width(24).height(24).objectFit(ImageFit.Contain)
                    .margin({ bottom: 4 })
                  Text(`${this.catHunger}`)
                    .fontSize(9).fontWeight(FontWeight.Bold)
                    .fontColor(currentTheme.textPrimary)
                }
                .width(56).padding({ top: 8, bottom: 8 })
                .alignItems(HorizontalAlign.Center)
                .borderRadius(28)

                Column() {
                  Image($rawfile('2_home/icon_love.png'))
                    .width(20).height(20).objectFit(ImageFit.Contain)
                    .margin({ bottom: 4 })
                  Text(`${this.catAffection}`)
                    .fontSize(9).fontWeight(FontWeight.Bold)
                    .fontColor(currentTheme.textPrimary)
                }
                .width(56).padding({ top: 8, bottom: 8 })
                .alignItems(HorizontalAlign.Center)
                .borderRadius(28)
              }
              .position({ x: '90%', y: '40%' })
              .translate({ x: '-20%', y: '-50%' })
            }
            .width('100%')
            .borderRadius(currentTheme.radiusLarge)
            .shadow(SHADOW.card)

            // ====== ③ 学习数据卡片 ======
            Column({space:16}) {
              Row() {
                Text('今日速览') .fontSize(18).fontWeight(600).fontColor(currentTheme.textPrimary)
                Blank()
              }
              .width('100%')
              .padding({ left: 4, right: 4, top: 12, bottom: 8 })

              Row() {
                Column() {
                  Image($rawfile('2_home/icon_time.png')).width(32).height(32).objectFit(ImageFit.Contain)
                  Text('学习时长').fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 4 }).textAlign(TextAlign.Center)
                  Row() {
                    Text(formatCount(this.todayHours)).fontSize(16).fontWeight(700).fontColor(currentTheme.textPrimary)
                    Text('h').fontSize(11).fontColor(currentTheme.textSecondary)
                  }.justifyContent(FlexAlign.Center)
                  Text(this.getHourCompareText()).fontSize(10).fontColor(this.getHourCompareColor()).margin({ top: 1 }).textAlign(TextAlign.Center)
                }.layoutWeight(1).alignItems(HorizontalAlign.Center)

                Divider().vertical(true).height(60).color(currentTheme.divider).margin({ left: 4, right: 4 })

                Column() {
                  Image($rawfile('2_home/icon_done.png')).width(32).height(32).objectFit(ImageFit.Contain)
                  Text('完成任务').fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 4 }).textAlign(TextAlign.Center)
                  Row() {
                    Text(formatCount(this.todayDone)).fontSize(16).fontWeight(700).fontColor(currentTheme.textPrimary)
                    Text('次').fontSize(11).fontColor(currentTheme.textSecondary)
                  }.justifyContent(FlexAlign.Center)
                  Text(this.getDoneCompareText()).fontSize(10).fontColor(this.getDoneCompareColor()).margin({ top: 1 }).textAlign(TextAlign.Center)
                }.layoutWeight(1).alignItems(HorizontalAlign.Center)

                Divider().vertical(true).height(60).color(currentTheme.divider).margin({ left: 4, right: 4 })

                Column() {
                  Image($rawfile('2_home/icon_streak.png')).width(32).height(32).objectFit(ImageFit.Contain)
                  Text('打卡天数').fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 4 }).textAlign(TextAlign.Center)
                  Row() {
                    Text(formatCount(this.streakDays)).fontSize(16).fontWeight(700).fontColor(currentTheme.textPrimary)
                    Text('天').fontSize(11).fontColor(currentTheme.textSecondary)
                  }.justifyContent(FlexAlign.Center)
                  Text(this.getStreakCompareText()).fontSize(10).fontColor(this.getStreakCompareColor()).margin({ top: 1 }).textAlign(TextAlign.Center)
                }.layoutWeight(1).alignItems(HorizontalAlign.Center)
              }.width('100%')
            }
            .width('100%').padding(16)
            .backgroundColor(currentTheme.glassMedium).borderRadius(currentTheme.radiusLarge).shadow(SHADOW.card)
            .alignSelf(ItemAlign.Center).margin({ top: 8, bottom: 8 })

            // ====== ④ 快速开始卡片 ======
            Column() {
              Row() {
                Text('快速开始').fontSize(18).fontWeight(600).fontColor(currentTheme.textPrimary)
                Blank()
                Text('全部任务').fontSize(13).fontColor(currentTheme.textSecondary)
                  .onClick(() => {
                    this.navigateToPage = 'tasks';
                  })
              }
              .width('100%')
              .padding({
                left: 4,
                right: 4,
                top: 12,
                bottom: 8
              })

              if (this.recommendTasks.length > 0) {
                ForEach(this.recommendTasks, (task: RecommendTask) => {
                  Row() {
                    Image($rawfile(`3_tasks/subjects/${task.icon_file}.png`))
                      .width(36).height(36).objectFit(ImageFit.Contain).margin({ right: 10 })
                    Column() {
                      Text(`${task.subject} · ${task.task_name}`)
                        .fontSize(14)
                        .fontWeight(500)
                        .fontColor(currentTheme.textPrimary)
                      Text(`${task.target_minutes}分钟`).fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 2 })
                    }.alignItems(HorizontalAlign.Start).layoutWeight(1)

                    Button('开始')
                      .fontSize(12)
                      .fontColor(getTextOnBg(currentTheme.isDark, currentTheme.textPrimary))
                      .backgroundColor(currentTheme.primary)
                      .borderRadius(12)
                      .padding({left: 16,right: 16,top: 4,bottom: 4})
                      .onClick(() => {
                        router.pushUrl({
                          url: 'pages/StudyPage',
                          params: {
                            task_id: task.id,
                            subject: task.subject,
                            task_name: task.task_name,
                            target_minutes: task.target_minutes
                          }
                        })
                      })
                  }
                  .width('100%')
                  .height(70)
                  .padding({left: 12,right: 12,top: 8,bottom: 8})
                  .margin({ top: 15 })
                }, (task: RecommendTask) => task.id.toString())
              } else {
                Text('还没有学习任务，去任务页面添加吧～')
                  .fontSize(12).fontColor(currentTheme.textSecondary).padding(16)
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(currentTheme.glassMedium)
            .borderRadius(currentTheme.radiusLarge)
            .shadow(SHADOW.card)
            .alignSelf(ItemAlign.Center)
          }
          .width('92%').justifyContent(FlexAlign.Start).alignItems(HorizontalAlign.Center)
          .padding({ bottom: 20 })
        }
        .layoutWeight(1).align(Alignment.Top)
        .scrollBar(BarState.Off)
      }
      .width('100%').height('100%')
      .linearGradient({ direction: GradientDirection.Top, colors: getHomeGradient() })

      // 背包弹窗
      if (this.showBackpackModal) {
        Column() {
          Stack() {
            Column() {
              Row() {
                Image($rawfile('2_home/backpack.png')).width(30).height(30).margin({ right: 6 })
                Text('我的背包')
                  .fontSize(18)
                  .fontWeight(700)
                  .fontColor(getTextOnBg(currentTheme.isDark, currentTheme.textPrimary))
              }
              .padding({
                top: 10,
                bottom: 10,
                left: 16,
                right: 16
              })
              .alignItems(VerticalAlign.Center)
              .backgroundColor(currentTheme.primary)
              .borderRadius(currentTheme.radiusLarge)
              .width('60%')
              .justifyContent(FlexAlign.Center)
              .alignSelf(ItemAlign.Center)
              .margin({ top: -30, bottom: 12 })

              Grid() {
                ForEach(this.userItems, (item: UserItem) => {
                  GridItem() {
                    Column({ space: 4 }) {
                      Image($rawfile(`6_items/${item.icon}`))
                        .width(56).height(56).objectFit(ImageFit.Contain)
                      Text(item.item_name)
                        .fontSize(12)
                        .fontWeight(500)
                        .fontColor(currentTheme.textPrimary)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(`×${item.quantity}`).fontSize(10).fontColor(currentTheme.textSecondary)
                    }
                    .width('100%')
                    .height('100%')
                    .padding({
                      top: 8,
                      bottom: 8,
                      left: 4,
                      right: 4
                    })
                    .backgroundColor(currentTheme.surfaceFloating)
                    .borderRadius(12)
                    .border({ width: 1, color: currentTheme.borderLight })
                    .justifyContent(FlexAlign.Center)
                    .alignItems(HorizontalAlign.Center)
                    .onClick(() => {
                      this.onPropClick(item);
                    })
                  }
                  .height(120)
                })
              }
              .columnsTemplate('1fr 1fr 1fr')
              .columnsGap(10)
              .rowsGap(10)
              .width('100%')
              .height(405)
              .padding(12)
              .backgroundColor(currentTheme.surfaceFloating)
              .borderRadius(16)
              .scrollBar(BarState.Off)

              Text('点击道具即可使用').fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 12 })
            }
            .width('95%')
            .height(500)
            .padding(20)
            .backgroundColor(currentTheme.surfaceFloating)
            .borderRadius(24)
            .shadow({ radius: 20, color: currentTheme.shadowSoft })

            Button() {
              Image($rawfile('13_common/close.png')).width(48).height(48)
            }
            .width(32)
            .height(32)
            .backgroundColor(Color.Transparent)
            .position({ x: '100%', y: 0 })
            .translate({ x: -36, y: -8 })
            .onClick(() => {
              this.showBackpackModal = false;
            })
          }
          .width('95%')
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
      }

      // 勋章弹窗
      if (this.showBadgeDialog) {
        Column()
          .width('100%').height('100%')
          .backgroundColor('rgba(0,0,0,0.4)')
          .justifyContent(FlexAlign.Center)
          .zIndex(100)
          .hitTestBehavior(HitTestMode.Block)
          .onClick(() => { this.showBadgeDialog = false; })

        BadgeRewardDialog({
          badgeName: this.badgeData.name,
          badgeIcon: this.badgeData.icon,
          badgeDesc: this.badgeData.desc,
          onClose: (): void => {
            this.showBadgeDialog = false;
          },
          onViewBadges: (): void => {
            this.showBadgeDialog = false;
            router.replaceUrl({ url: 'pages/BadgesPage' });
          },
          onContinue: (): void => {
            this.showBadgeDialog = false;
            this.navigateToPage = 'tasks';
          }
        })
          .zIndex(101)
      }
    }
    .width('100%').height('100%')
  }
}