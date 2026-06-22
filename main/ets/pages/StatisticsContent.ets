// StatisticsContent.ets
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { currentTheme } from '../common/AppTheme';
import { RADIUS, SHADOW } from '../common/AppStyles';
import { BASE_URL, formatCount } from '../common/Constants';
import { McBarChart, Options } from '@mcui/mccharts';

// ---------- 类型定义 ----------
interface ChangeInfo {
  text: string;
  color: string;
}

@Component
export struct StatisticsContent {
  @State selectedPeriod: string = '日';
  @State currentDate: string = '';

  // 从后端获取的统计数据
  @State totalMinutes: number = 0;
  @State prevMinutes: number = 0;
  @State totalPomodoros: number = 0;
  @State prevPomodoros: number = 0;
  @State totalSessions: number = 0;
  @State prevSessions: number = 0;
  @State targetPomodoros: number = 0;
  @State prevTargetPomodoros: number = 0;
  @State completionRate: number = 0;
  @State prevCompletionRate: number = 0;
  @State chartData: number[] = [];
  @State tomatoChartData: number[] = [];

  // X 轴标签（由后端动态返回）
  @State chartLabels: string[] = [];

  // 接收父组件传递的刷新标志
  @Consume @Watch('onStatsRefreshKeyChange') statsRefreshKey: number;

  // 图表配置
  @State focusChartOptions: Options = new Options({});
  @State tomatoChartOptions: Options = new Options({});

  // 强制重建图表的标志
  @State chartRefreshFlag: boolean = true;

  // 图表标签切换 (0=专注时长, 1=番茄收获)
  @State chartTab: number = 0;

  // ---------- 生命周期 ----------
  aboutToAppear(): void {
    this.updateDateLabel();
    this.fetchStatistics();
  }

  onStatsRefreshKeyChange(): void {
    this.fetchStatistics();
  }

  // ---------- 工具方法 ----------
  updateDateLabel(): void {
    const now = new Date();
    if (this.selectedPeriod === '日') {
      this.currentDate = `${now.getFullYear()}年${now.getMonth() + 1}月${now.getDate()}日`;
    } else if (this.selectedPeriod === '周') {
      const dayOfWeek = now.getDay();
      const mondayOffset = dayOfWeek === 0 ? -6 : 1 - dayOfWeek;
      const monday = new Date(now);
      monday.setDate(now.getDate() + mondayOffset);
      const sunday = new Date(monday);
      sunday.setDate(monday.getDate() + 6);
      this.currentDate = `${monday.getMonth() + 1}/${monday.getDate()} - ${sunday.getMonth() + 1}/${sunday.getDate()}`;
    } else if (this.selectedPeriod === '月') {
      this.currentDate = `${now.getFullYear()}年${now.getMonth() + 1}月`;
    } else {
      this.currentDate = `${now.getFullYear()}年`;
    }
  }

  async getToken(): Promise<string> {
    try {
      let prefs = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('token', '') as string;
    } catch (err) {
      return '';
    }
  }

  // ---------- 数据获取 ----------
  async fetchStatistics(): Promise<void> {
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const reqUrl: string = `${BASE_URL}/api/statistics?period=${encodeURIComponent(this.selectedPeriod)}`;
      const res = await httpRequest.request(reqUrl, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + token
        }
      });
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      httpRequest.destroy();

      if (result.code === 200 && result.data) {
        const d = result.data as Record<string, Object>;
        this.totalMinutes = (d.totalMinutes as number) ?? 0;
        this.prevMinutes = (d.prevMinutes as number) ?? 0;
        this.totalPomodoros = (d.totalPomodoros as number) ?? 0;
        this.prevPomodoros = (d.prevPomodoros as number) ?? 0;
        this.totalSessions = (d.totalSessions as number) ?? 0;
        this.prevSessions = (d.prevSessions as number) ?? 0;
        this.targetPomodoros = (d.targetPomodoros as number) ?? 0;
        this.prevTargetPomodoros = (d.prevTargetPomodoros as number) ?? 0;
        this.completionRate = (d.completionRate as number) ?? 0;
        this.prevCompletionRate = (d.prevCompletionRate as number) ?? 0;
        this.chartData = (d.chartData as number[]) ?? [];
        this.tomatoChartData = (d.tomatoChartData as number[]) ?? [];
        this.chartLabels = (d.chartLabels as string[]) ?? [];

        this.updateAllCharts();
        this.chartRefreshFlag = !this.chartRefreshFlag;
      }
    } catch (e) {
      console.error('[Statistics] 数据获取失败', JSON.stringify(e));
    }
  }

  // ---------- 图表配置更新 ----------
  updateAllCharts(): void {
    this.initFocusBarChart();
    this.initTomatoBarChart();
  }

  initFocusBarChart(): void {
    this.focusChartOptions = new Options({
      color: ['#4DA6FF'],
      xAxis: { data: this.chartLabels },
      yAxis: { name: '分钟' },
      legend: { show: false },
      series: [{
        data: this.chartData,
        type: 'bar',
        barStyle: { borderRadius: [4, 4, 0, 0] }
      }],
      tooltip: { show: true }
    });
  }

  initTomatoBarChart(): void {
    this.tomatoChartOptions = new Options({
      color: ['#FF6B6B'],
      xAxis: { data: this.chartLabels },
      yAxis: { name: '个' },
      legend: { show: false },
      series: [{
        data: this.tomatoChartData,
        type: 'bar',
        barStyle: { borderRadius: [4, 4, 0, 0] }
      }],
      tooltip: { show: true }
    });
  }

  // ---------- 图表 Builder ----------
  @Builder focusChartBuilder() {
    McBarChart({ options: this.focusChartOptions })
      .width('100%')
      .height(220)
  }

  @Builder tomatoChartBuilder() {
    McBarChart({ options: this.tomatoChartOptions })
      .width('100%')
      .height(220)
  }

  // ---------- 切换周期 ----------
  onPeriodChange(period: string): void {
    this.selectedPeriod = period;
    this.updateDateLabel();
    this.fetchStatistics();
  }

  // ---------- 格式化辅助 ----------
  formatDuration(minutes: number): string {
    const hours = Math.floor(minutes / 60);
    const mins = minutes % 60;
    if (hours > 0 && mins > 0) {
      return `${hours}h ${mins}m`;
    }
    if (hours > 0) {
      return `${hours}h`;
    }
    return `${mins}m`;
  }

  getChangeText(current: number, prev: number): ChangeInfo {
    const diff = current - prev;
    const percent = prev === 0 ? 0 : (diff / prev) * 100;
    const sign = diff >= 0 ? '+' : '';
    const color: string = diff >= 0 ? currentTheme.success : currentTheme.danger;
    return {
      text: `${sign}${diff} (${sign}${Math.abs(percent).toFixed(1)}%)`,
      color: color
    };
  }

  // 完成率专用变化文字（直接显示百分比变化）
  getCompletionChangeText(current: number, prev: number): ChangeInfo {
    const diff = current - prev;
    const sign = diff >= 0 ? '+' : '';
    const color: string = diff >= 0 ? currentTheme.success : currentTheme.danger;
    return {
      text: `${sign}${diff.toFixed(1)}%`,
      color: color
    };
  }

  // ---------- UI 构建 ----------
  build() {
    Scroll() {
      Column() {
        // 周期切换标签（日/周/月/年）
        Row() {
          ForEach(['日', '周', '月', '年'], (item: string) => {
            Text(item)
              .fontSize(18)
              .fontWeight(this.selectedPeriod === item ? FontWeight.Bold : FontWeight.Medium)
              .fontColor(this.selectedPeriod === item ? '#FFFFFF' : currentTheme.textSecondary)
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .borderRadius(20)
              .backgroundColor(this.selectedPeriod === item ? currentTheme.primaryActive : Color.Transparent)
              .onClick(() => this.onPeriodChange(item))
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
          })
        }
        .width('92%')
        .padding(8)
        .backgroundColor(currentTheme.glassMedium)
        .borderRadius(currentTheme.radiusLarge)
        .shadow(SHADOW.card)
        .alignSelf(ItemAlign.Center)
        .margin({ top: 16, bottom: 8 })

        // 日期标签
        Text(this.currentDate)
          .fontSize(14)
          .fontColor(currentTheme.textSecondary)
          .margin({ top: 8, bottom: 8 })
          .alignSelf(ItemAlign.Center)

        // 数据卡片网格（3列）
        Grid() {
          GridItem() {
            Row() {
              Image($rawfile('9_statistics/icon_time.png'))
                .width(24).height(24).objectFit(ImageFit.Contain)
                .margin({ right: 8 })
              Column() {
                Text('专注时长').fontSize(11).fontColor(currentTheme.textSecondary)
                Text(this.formatDuration(this.totalMinutes))
                  .fontSize(16).fontWeight(FontWeight.Bold).fontColor(currentTheme.textPrimary)
                  .margin({ top: 1 })
                Text(this.getChangeText(this.totalMinutes, this.prevMinutes).text)
                  .fontSize(10)
                  .fontColor(this.getChangeText(this.totalMinutes, this.prevMinutes).color)
                  .margin({ top: 1 })
              }
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%').padding(10).backgroundColor(currentTheme.glassMedium).borderRadius(12)
            .alignItems(VerticalAlign.Center)
          }
          GridItem() {
            Row() {
              Image($rawfile('9_statistics/icon_count.png'))
                .width(24).height(24).objectFit(ImageFit.Contain)
                .margin({ right: 8 })
              Column() {
                Text('专注次数').fontSize(11).fontColor(currentTheme.textSecondary)
                Text(formatCount(this.totalSessions))
                  .fontSize(16).fontWeight(FontWeight.Bold).fontColor(currentTheme.textPrimary)
                  .margin({ top: 1 })
                Text(this.getChangeText(this.totalSessions, this.prevSessions).text)
                  .fontSize(10)
                  .fontColor(this.getChangeText(this.totalSessions, this.prevSessions).color)
                  .margin({ top: 1 })
              }
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%').padding(10).backgroundColor(currentTheme.glassMedium).borderRadius(12)
            .alignItems(VerticalAlign.Center)
          }
          GridItem() {
            Row() {
              Image($rawfile('9_statistics/icon_rate.png'))
                .width(24).height(24).objectFit(ImageFit.Contain)
                .margin({ right: 8 })
              Column() {
                Text('完成率').fontSize(11).fontColor(currentTheme.textSecondary)
                Text(`${this.completionRate}%`)
                  .fontSize(16).fontWeight(FontWeight.Bold)
                  .fontColor(this.completionRate >= 80 ? currentTheme.success : (this.completionRate >= 50 ? currentTheme.warning : currentTheme.danger))
                  .margin({ top: 1 })
                Text(this.getCompletionChangeText(this.completionRate, this.prevCompletionRate).text)
                  .fontSize(10)
                  .fontColor(this.getCompletionChangeText(this.completionRate, this.prevCompletionRate).color)
                  .margin({ top: 1 })
              }
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%').padding(10).backgroundColor(currentTheme.glassMedium).borderRadius(12)
            .alignItems(VerticalAlign.Center)
          }
        }
        .columnsTemplate('1fr 1fr 1fr')
        .rowsGap(10)
        .columnsGap(8)
        .width('92%')
        .alignSelf(ItemAlign.Center)
        .margin({ top: 8, bottom: 8 })

        // 图表类型切换标签（专注时长 / 猫条收获）
        Row() {
          Text('专注时长趋势')
            .fontSize(15)
            .fontWeight(this.chartTab === 0 ? FontWeight.Bold : FontWeight.Medium)
            .fontColor(this.chartTab === 0 ? '#FFFFFF' : currentTheme.textSecondary)
            .padding({ left: 20, right: 20, top: 6, bottom: 6 })
            .borderRadius(16)
            .backgroundColor(this.chartTab === 0 ? '#4DA6FF' : Color.Transparent)
            .onClick(() => { this.chartTab = 0; })

          Text('番茄收获趋势')
            .fontSize(15)
            .fontWeight(this.chartTab === 1 ? FontWeight.Bold : FontWeight.Medium)
            .fontColor(this.chartTab === 1 ? '#FFFFFF' : currentTheme.textSecondary)
            .padding({ left: 20, right: 20, top: 6, bottom: 6 })
            .borderRadius(16)
            .backgroundColor(this.chartTab === 1 ? '#FF6B6B' : Color.Transparent)
            .onClick(() => { this.chartTab = 1; })
        }
        .width('92%')
        .justifyContent(FlexAlign.Center)
        .margin({ top:12, bottom: 12 })

        // 图表区域（Swiper 切换）
        Column() {
          Swiper() {
            // 页面0：专注时长
            Column() {
              if (this.chartRefreshFlag) {
                this.focusChartBuilder()
              } else {
                this.focusChartBuilder()
              }
            }
            .width('100%')

            // 页面1：猫条收获
            Column() {
              if (this.chartRefreshFlag) {
                this.tomatoChartBuilder()
              } else {
                this.tomatoChartBuilder()
              }
            }
            .width('100%')
          }
          .index(this.chartTab)
          .onChange((index: number) => { this.chartTab = index; })
          .loop(false)
          .width('100%')
          .height(240)
        }
        .width('92%')
        .padding(16)
        .backgroundColor(currentTheme.glassMedium)
        .borderRadius(currentTheme.radiusLarge)
        .shadow(SHADOW.card)
        .margin({ top: 8, bottom: 16 })
        .alignSelf(ItemAlign.Center)
      }
      .width('100%')
    }
    .backgroundColor(Color.Transparent)
    .scrollBar(BarState.Off)
  }
}