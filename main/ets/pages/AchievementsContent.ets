// AchievementsContent.ets
import { router } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { currentTheme } from '../common/AppTheme';
import { SHADOW, getHomeGradient } from '../common/AppStyles';
import { BASE_URL, formatCount } from '../common/Constants';
import { McBarChart, Options } from '@mcui/mccharts';
import { BadgeRewardDialog } from '../components/BadgeRewardDialog';


interface SubjectStat {
  name: string;
  icon: string;
  hours: number;
  completion_rate: number;
}

interface TaskDetail {
  task_name: string;
  qualified_count: number;
  total: number;
  rate: number;
  avg_time: string;
  min_time: string;
}

interface DayData {
  date_label: string;
  tasks: number;
}

interface BadgeItem {
  id: string;
  name: string;
  icon: string;
  desc: string;
  achieved: boolean;
  earned_date?: string;
}

@Component
export struct AchievementsContent {
  @State totalHours: number = 0;
  @State totalTasks: number = 0;
  @State totalCheckinDays: number = 0;
  @State totalItems: number = 0;
  @State showAllSubjectsModal: boolean = false;
  @State showAllTasksModal: boolean = false;
  @State subjectStats: SubjectStat[] = [];
  @State dailyData: DayData[] = [];
  @State dailyMaxTasks: number = 7;
  @State yTicks: number[] = [7, 5, 3, 1, 0];
  @State top3Tasks: TaskDetail[] = [];
  @State allTaskStats: TaskDetail[] = [];
  @State featuredBadges: BadgeItem[] = [];
  @State isLoading: boolean = true;
  @Consume @Watch('onAchievementsRefresh') achievementsRefreshKey: number;
  @State showBadgeDetail: boolean = false;
  @State selectedBadge: BadgeItem = { id: '', name: '', icon: '', desc: '', achieved: false };
  @Consume navigateToPage: string;

  onAchievementsRefresh(): void {
    this.loadAchievementData();
  }

  async getUserId(): Promise<string> {
    try {
      let prefs = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('user_id', '') as string;
    } catch (e) {
      return '';
    }
  }

  async getToken(): Promise<string> {
    try {
      let prefs = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('token', '') as string;
    } catch (e) {
      return '';
    }
  }

  async getCurrentDayType(): Promise<string> {
    try {
      const userId = await this.getUserId();
      const prefs = await preferences.getPreferences(getContext(), 'study_mode_' + userId);
      return await prefs.get('mode', '') as string;
    } catch (e) {
      return '';
    }
  }

  async loadAchievementData() {
    this.isLoading = true;
    try {
      let token = await this.getToken();
      if (!token) {
        this.isLoading = false;
        return;
      }

      const dayType = await this.getCurrentDayType();

      // 请求成就数据
      let httpRequest = http.createHttp();
      let response = await httpRequest.request(
        BASE_URL + '/api/achievements',
        {
          method: http.RequestMethod.GET,
          header: { 'Authorization': 'Bearer ' + token }
        }
      );
      let result: Record<string, Object> = JSON.parse(response.result as string) as Record<string, Object>;
      httpRequest.destroy();

      if (result.code === 200) {
        let data = result.data as Record<string, Object>;
        this.totalHours = data.total_hours as number;
        this.totalTasks = data.total_tasks as number;
        this.totalCheckinDays = data.total_checkin_days as number;
        this.totalItems = data.total_items as number;
        this.subjectStats = data.subject_stats as SubjectStat[];
        this.dailyData = data.daily_data as DayData[];
        this.yTicks = data.y_ticks as number[];
        this.dailyMaxTasks = data.y_max as number || 7;
        this.top3Tasks = data.top3_tasks as TaskDetail[];
        this.allTaskStats = data.all_task_stats as TaskDetail[];
      }

      // 改用 /api/badges 获取勋章数据
      let badgeRequest = http.createHttp();
      let badgeResponse = await badgeRequest.request(
        BASE_URL + '/api/badges',
        {
          method: http.RequestMethod.GET,
          header: { 'Authorization': 'Bearer ' + token }
        }
      );
      let badgeResult: Record<string, Object> = JSON.parse(badgeResponse.result as string) as Record<string, Object>;
      badgeRequest.destroy();

      if (badgeResult.code === 200) {
        let badgeData = badgeResult.data as Record<string, Object>;
        this.featuredBadges = badgeData.badges as BadgeItem[];
        console.info('[Achieve] badges 总数:', this.featuredBadges.length);
        console.info('[Achieve] 已获得:', this.featuredBadges.filter((b: BadgeItem) => b.achieved).length);
      }
    } catch (e) {
      console.error('成就数据加载失败', e);
    } finally {
      this.isLoading = false;
    }
  }

  aboutToAppear(): void {
    this.loadAchievementData();
  }

  getRateColor(rate: number): string {
    if (rate >= 90) return currentTheme.success;
    if (rate >= 80) return currentTheme.warning;
    return currentTheme.primary;
  }

  formatCount(count: number): string {
    if (count < 1000) return count.toString();
    if (count < 10000) return (count / 1000).toFixed(1) + 'K';
    return Math.round(count / 1000).toString() + 'K';
  }

  build() {
    Stack() {
      Column() {
        if (this.isLoading) {
          Column() {
            LoadingProgress().width(48).height(48).color(currentTheme.primary)
          }.width('100%').height('100%').justifyContent(FlexAlign.Center)
        } else {
          Scroll() {
            Column() {
              // 学习数据纵览
              Column() {
                Text('学习数据纵览').fontSize(17).fontWeight(600).fontColor(currentTheme.textPrimary)
                  .margin({ bottom: 12 }).alignSelf(ItemAlign.Start)
                Row() {
                  Column() {
                    Image($rawfile('11_achievement/time.png')).width(32).height(32).objectFit(ImageFit.Contain)
                    Text('学习时长').fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 4 }).textAlign(TextAlign.Center)
                    Row() {
                      Text(this.formatCount(this.totalHours)).fontSize(16).fontWeight(700).fontColor(currentTheme.textPrimary).flexShrink(1).textAlign(TextAlign.Center)
                      Text('h').fontSize(11).fontColor(currentTheme.textSecondary).flexGrow(0)
                    }.justifyContent(FlexAlign.Center)
                  }.layoutWeight(1).alignItems(HorizontalAlign.Center)
                  Column() {
                    Image($rawfile('11_achievement/tasks.png')).width(32).height(32).objectFit(ImageFit.Contain)
                    Text('完成任务').fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 4 }).textAlign(TextAlign.Center)
                    Row() {
                      Text(this.formatCount(this.totalTasks)).fontSize(16).fontWeight(700).fontColor(currentTheme.textPrimary).flexShrink(1).textAlign(TextAlign.Center)
                      Text('次').fontSize(11).fontColor(currentTheme.textSecondary).flexGrow(0)
                    }.justifyContent(FlexAlign.Center)
                  }.layoutWeight(1).alignItems(HorizontalAlign.Center)
                  Column() {
                    Image($rawfile('11_achievement/streak.png')).width(32).height(32).objectFit(ImageFit.Contain)
                    Text('打卡天数').fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 4 }).textAlign(TextAlign.Center)
                    Row() {
                      Text(this.formatCount(this.totalCheckinDays)).fontSize(16).fontWeight(700).fontColor(currentTheme.textPrimary).flexShrink(1).textAlign(TextAlign.Center)
                      Text('天').fontSize(11).fontColor(currentTheme.textSecondary).flexGrow(0)
                    }.justifyContent(FlexAlign.Center)
                  }.layoutWeight(1).alignItems(HorizontalAlign.Center)
                  Column() {
                    Image($rawfile('11_achievement/items.png')).width(32).height(32).objectFit(ImageFit.Contain)
                    Text('获得道具').fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 4 }).textAlign(TextAlign.Center)
                    Row() {
                      Text(this.formatCount(this.totalItems)).fontSize(16).fontWeight(700).fontColor(currentTheme.textPrimary).flexShrink(1).textAlign(TextAlign.Center)
                      Text('个').fontSize(11).fontColor(currentTheme.textSecondary).flexGrow(0)
                    }.justifyContent(FlexAlign.Center)
                  }.layoutWeight(1).alignItems(HorizontalAlign.Center)
                }.width('100%')
              }.width('92%').padding(20).backgroundColor(currentTheme.glassMedium)
              .borderRadius(currentTheme.radiusLarge).shadow(SHADOW.card).margin({ top: 16 }).alignSelf(ItemAlign.Center)

              // 科目统计
              Column() {
                Row() {
                  Text('科目统计数据').fontSize(17).fontWeight(600).fontColor(currentTheme.textPrimary)
                  Blank()
                  Text('查看全部 ›').fontSize(13).fontColor(currentTheme.textSecondary).fontWeight(500)
                    .onClick(() => { this.showAllSubjectsModal = true; })
                }.width('100%').margin({ bottom: 12 })
                if (this.subjectStats.length > 0) {
                  Row() {
                    ForEach(this.subjectStats.slice(0, 3), (subj: SubjectStat) => {
                      Column() {
                        Image($rawfile('3_tasks/subjects/' + subj.icon)).width(28).height(28).objectFit(ImageFit.Contain)
                        Text(subj.name).fontSize(13).fontWeight(600).fontColor(currentTheme.textPrimary).margin({ top: 4 })
                        Row() {
                          Text(subj.hours.toString()).fontSize(18).fontWeight(700).fontColor(currentTheme.textSecondary)
                          Text('h').fontSize(11).fontColor(currentTheme.textSecondary)
                        }
                        Text('完成率').fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 2 })
                        Text(subj.completion_rate + '%').fontSize(13).fontWeight(600).fontColor(currentTheme.textSecondary).margin({ top: 2 })
                        Stack({ alignContent: Alignment.Start }) {
                          Row().width('100%').height(5).backgroundColor(currentTheme.glassMedium).borderRadius(3)
                          Row().width(subj.completion_rate + '%').height(5).backgroundColor(this.getRateColor(subj.completion_rate)).borderRadius(3)
                        }.width('100%').height(5).margin({ top: 4 })
                      }.layoutWeight(1).padding(12).backgroundColor(currentTheme.glassMedium).borderRadius(14).margin({ left: 4, right: 4 })
                    })
                  }.width('100%')
                } else {
                  Text('还没有学习记录，去完成一些任务吧～').fontSize(13).fontColor(currentTheme.textSecondary).padding(24)
                }
              }.width('92%').padding(20).backgroundColor(currentTheme.glassMedium)
              .borderRadius(currentTheme.radiusLarge).shadow(SHADOW.card).margin({ top: 16 }).alignSelf(ItemAlign.Center)

              // 趋势图
              Column() {
                Text('近期任务完成趋势图(近7天)').fontSize(17).fontWeight(600).fontColor(currentTheme.textPrimary)
                  .margin({ bottom: 12 }).alignSelf(ItemAlign.Start)
                McBarChart({
                  options: new Options({
                    color: [currentTheme.success],
                    xAxis: { data: this.dailyData.map(d => d.date_label) },
                    yAxis: { name: '个' },
                    legend: { show: false },
                    series: [{ data: this.dailyData.map(d => d.tasks), type: 'bar', barStyle: { borderRadius: [4, 4, 0, 0] } }],
                    tooltip: { show: true }
                  })
                }).width('100%').height(180)
              }.width('92%').padding(20).backgroundColor(currentTheme.glassMedium)
              .borderRadius(currentTheme.radiusLarge).shadow(SHADOW.card).margin({ top: 16 }).alignSelf(ItemAlign.Center)

              // 任务排行
              Column() {
                Row() {
                  Text('任务完成排行').fontSize(17).fontWeight(600).fontColor(currentTheme.textPrimary)
                  Blank()
                  Text('查看全部 ›').fontSize(13).fontColor(currentTheme.textSecondary).fontWeight(500)
                    .onClick(() => { this.showAllTasksModal = true; })
                }.width('100%').margin({ bottom: 12 })
                if (this.top3Tasks.length > 0) {
                  Row() {
                    ForEach(this.top3Tasks, (task: TaskDetail) => {
                      Column() {
                        Text(task.task_name).fontSize(13).fontWeight(600).fontColor(currentTheme.textPrimary).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                        Text('达标 ' + task.qualified_count + ' 次').fontSize(11).fontColor(currentTheme.textSecondary).margin({ top: 2 })
                        Text(task.rate + '%').fontSize(18).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ top: 4 })
                        Text('平均 ' + task.avg_time).fontSize(10).fontColor(currentTheme.textSecondary).margin({ top: 4 })
                        Text('最快 ' + task.min_time).fontSize(10).fontColor(currentTheme.textSecondary)
                      }.layoutWeight(1).padding(12).backgroundColor(currentTheme.glassMedium).borderRadius(14).margin({ left: 4, right: 4 })
                    })
                  }.width('100%')
                } else {
                  Text('还没有任务记录，去完成一些任务吧～').fontSize(13).fontColor(currentTheme.textSecondary).padding(24)
                }
              }.width('92%').padding(20).backgroundColor(currentTheme.glassMedium)
              .borderRadius(currentTheme.radiusLarge).shadow(SHADOW.card).margin({ top: 16 }).alignSelf(ItemAlign.Center)

              // 成就勋章
              Column() {
                Row() {
                  Text('成就勋章').fontSize(17).fontWeight(600).fontColor(currentTheme.textPrimary)
                  Blank()
                  Text('查看全部 ›').fontSize(13).fontColor(currentTheme.textSecondary).fontWeight(500)
                    .onClick(() => { router.pushUrl({ url: 'pages/BadgesPage' }); })
                }.width('100%').margin({ bottom: 12 })
                Scroll() {
                  Row() {
                    ForEach(
                      this.featuredBadges.filter(b => b.achieved).sort((a, b) => (a.earned_date && b.earned_date) ? b.earned_date.localeCompare(a.earned_date) : 0),
                      (badge: BadgeItem) => {
                        Column() {
                          Image($rawfile('8_badges/' + badge.icon)).height(65).objectFit(ImageFit.Contain).opacity(1.0).saturate(1.0)
                          Text(badge.name).fontSize(13).fontWeight(600).fontColor(currentTheme.textPrimary).margin({ top: 4 })
                          Text(badge.desc).fontSize(11).fontColor(currentTheme.textSecondary).margin({ top: 2 }).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                        }.width(120).alignItems(HorizontalAlign.Center).padding(10).margin({ right: 12 })
                        .onClick(() => { if (badge.achieved) { this.selectedBadge = badge; this.showBadgeDetail = true; } })
                      }
                    )
                  }.padding({ left: 4, right: 4 })
                }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%')
              }.width('92%').padding(20).backgroundColor(currentTheme.glassMedium)
              .borderRadius(currentTheme.radiusLarge).shadow(SHADOW.card).margin({ top: 16 }).alignSelf(ItemAlign.Center)

              Row().width('100%').height(20)
            }.width('100%').alignItems(HorizontalAlign.Center).justifyContent(FlexAlign.Start)
          }.width('100%').layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top).padding({ bottom: 20 })
        }
      }.width('100%').height('100%').linearGradient({ direction: GradientDirection.Top, colors: getHomeGradient() })

      if (this.showBadgeDetail) {
        BadgeRewardDialog({
          titleText: '已获得徽章',
          badgeName: this.selectedBadge.name,
          badgeIcon: this.selectedBadge.icon,
          badgeDesc: this.selectedBadge.desc,
          isNewBadge: false,
          onClose: () => { this.showBadgeDetail = false; },
          onViewBadges: () => { this.showBadgeDetail = false; router.pushUrl({ url: 'pages/BadgesPage' }); },
          onContinue: () => { this.showBadgeDetail = false; }
        })
      }

      if (this.showAllSubjectsModal) {
        Column() {
          Column() {
            Scroll() {
              Column() {
                ForEach(this.subjectStats, (subj: SubjectStat) => {
                  Row() {
                    Image($rawfile('3_tasks/subjects/' + subj.icon)).width(32).height(32).objectFit(ImageFit.Contain)
                    Text(subj.name).fontSize(14).fontWeight(500).fontColor(currentTheme.textPrimary).layoutWeight(1).margin({ left: 12 })
                    Text(subj.completion_rate + '%').fontSize(16).fontWeight(700).fontColor(currentTheme.textPrimary)
                  }.width('100%').padding(12).backgroundColor(currentTheme.bgCircle).borderRadius(12).margin({ bottom: 8 })
                })
              }.width('100%')
            }.width('100%').constraintSize({ maxHeight: '60%' }).scrollBar(BarState.Off)
            Row().width('100%').height(24)
          }.width('90%').padding({ top: 20, bottom: 20, left: 20, right: 20 })
          .backgroundColor(currentTheme.surfaceFloating).borderRadius(24).shadow({ radius: 20, color: currentTheme.shadowSoft })
          Image($rawfile('13_common/close.png')).width(48).height(48).objectFit(ImageFit.Contain).margin({ top: -24 })
            .onClick(() => { this.showAllSubjectsModal = false; })
        }.width('100%').height('100%').justifyContent(FlexAlign.Center).backgroundColor(currentTheme.shadowStrong)
      }

      if (this.showAllTasksModal) {
        Column() {
          Column() {
            Scroll() {
              Column() {
                ForEach(this.allTaskStats, (task: TaskDetail) => {
                  Row() {
                    Column() {
                      Text(task.task_name).fontSize(14).fontWeight(600).fontColor(currentTheme.textPrimary)
                      Text(task.qualified_count + '/' + task.total + '次 · ' + task.rate + '% · 均' + task.avg_time + ' · 快' + task.min_time)
                        .fontSize(12).fontColor(currentTheme.textSecondary).margin({ top: 2 })
                    }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                  }.width('100%').padding(12).backgroundColor(currentTheme.bgCircle).borderRadius(12).margin({ bottom: 8 })
                })
              }.width('100%')
            }.width('100%').constraintSize({ maxHeight: '60%' }).scrollBar(BarState.Off)
            Row().width('100%').height(24)
          }.width('90%').padding({ top: 20, bottom: 20, left: 20, right: 20 })
          .backgroundColor(currentTheme.surfaceFloating).borderRadius(24).shadow({ radius: 20, color: currentTheme.shadowSoft })
          Image($rawfile('13_common/close.png')).width(48).height(48).objectFit(ImageFit.Contain).margin({ top: -24 })
            .onClick(() => { this.showAllTasksModal = false; })
        }.width('100%').height('100%').justifyContent(FlexAlign.Center).backgroundColor(currentTheme.shadowStrong)
      }
    }.width('100%').height('100%')
  }
}