// components/CalendarModal.ets
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { currentTheme } from '../common/AppTheme';
import { BASE_URL, formatCount } from '../common/Constants';

interface TaskItem {
  id: number;
  subject: string;
  taskName: string;
  targetMinutes: number;
  completed: boolean;
}

interface CalendarGridItem {
  day: number;
  isCurrentMonth: boolean;
  isToday: boolean;
  dateString: string;
}

@Component
export struct CalendarModal {
  @Link show: boolean;
  @Prop allTasks: TaskItem[] = [];
  @State calendarYear: number = new Date().getFullYear();
  @State calendarMonth: number = new Date().getMonth() + 1;
  @State completionMap: Record<string, boolean> = {};
  @State registeredDate: string = '';

  aboutToAppear() {
    this.fetchCalendarStatus();
  }

  async fetchCalendarStatus() {
    try {
      let token = await this.getToken();
      let httpRequest = http.createHttp();
      let response = await httpRequest.request(
        BASE_URL + '/api/calendar-status',
        {
          method: http.RequestMethod.GET,
          header: { 'Authorization': 'Bearer ' + token }
        }
      );
      let result: Record<string, Object> = JSON.parse(response.result as string) as Record<string, Object>;
      if (result.code === 200) {
        let data = result.data as Record<string, Object>;
        this.completionMap = data.completion_map as Record<string, boolean>;
        this.registeredDate = data.registered_date as string;
      }
      httpRequest.destroy();
    } catch (e) {
      // 静默失败，不影响日历显示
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

  // 获取本月已完成天数
  private getCompletedDaysThisMonth(): number {
    const prefix = `${this.calendarYear}-${String(this.calendarMonth).padStart(2, '0')}`;
    let count = 0;
    const keys = Object.keys(this.completionMap).filter(key => key.startsWith(prefix));
    for (let key of keys) {
      if (this.completionMap[key] === true) count++;
    }
    return count;
  }

  // 获取某年某月的天数
  private getDaysInMonth(year: number, month: number): number {
    return new Date(year, month, 0).getDate();
  }

  // 获取某年某月第一天是星期几 (0=周日, 1=周一...)
  private getFirstDayOfWeek(year: number, month: number): number {
    return new Date(year, month - 1, 1).getDay();
  }

  // 生成日历网格数据 (42个格子)，从周一开始排列
  private buildCalendarGrid(): CalendarGridItem[] {
    const today = new Date();
    const todayStr = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;
    const daysInMonth = this.getDaysInMonth(this.calendarYear, this.calendarMonth);
    const firstDayOfWeek = this.getFirstDayOfWeek(this.calendarYear, this.calendarMonth);
    // 转换为以周一为起点的偏移量：周一=0, 周日=6
    const startOffset = (firstDayOfWeek + 6) % 7;
    const daysInPrevMonth = this.getDaysInMonth(this.calendarYear, this.calendarMonth - 1 || 12);
    const prevYear = this.calendarMonth === 1 ? this.calendarYear - 1 : this.calendarYear;
    const prevMonth = this.calendarMonth === 1 ? 12 : this.calendarMonth - 1;

    let grid: CalendarGridItem[] = [];

    // 填充上月日期
    for (let i = startOffset - 1; i >= 0; i--) {
      const day = daysInPrevMonth - i;
      const dateStr = `${prevYear}-${String(prevMonth).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
      grid.push({
        day: day,
        isCurrentMonth: false,
        isToday: dateStr === todayStr,
        dateString: dateStr
      });
    }

    // 填充当月日期
    for (let day = 1; day <= daysInMonth; day++) {
      const dateStr = `${this.calendarYear}-${String(this.calendarMonth).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
      grid.push({
        day: day,
        isCurrentMonth: true,
        isToday: dateStr === todayStr,
        dateString: dateStr
      });
    }

    // 填充下月日期
    const remainingSlots = 42 - grid.length;
    const nextYear = this.calendarMonth === 12 ? this.calendarYear + 1 : this.calendarYear;
    const nextMonth = this.calendarMonth === 12 ? 1 : this.calendarMonth + 1;
    for (let i = 1; i <= remainingSlots; i++) {
      const dateStr = `${nextYear}-${String(nextMonth).padStart(2, '0')}-${String(i).padStart(2, '0')}`;
      grid.push({
        day: i,
        isCurrentMonth: false,
        isToday: dateStr === todayStr,
        dateString: dateStr
      });
    }

    return grid;
  }

  build() {
    Column() {
      Column() {
        Scroll() {
          Column({ space: 0 }) {
            // ========== 卡片1：标题区 + hello.png 右侧悬浮 ==========
            Stack() {
              Column() {
                Text('学习轨迹')
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(currentTheme.textPrimary)
                Text('咪咪陪你一起成长的每一天')
                  .fontSize(13)
                  .fontColor(currentTheme.textSecondary)
                  .margin({ top: 4 })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding({ left: 16 })

              Image($rawfile('3_tasks/hello.png'))
                // .width(160)
                .height(90)
                .objectFit(ImageFit.Contain)
                .position({ x: '75%', y: 0 })
                .translate({ x: -40, y: 5 })
            }
            .width('100%')
            .height(80)    // 🔥 固定高度，图片不会撑开

            // ========== 卡片2：日历区 ==========
            Column() {
              // 头部年月切换
              // 头部年月切换
              Row() {
                Image($rawfile('3_tasks/arrow_left.svg'))
                  .width(12)
                  .fillColor(currentTheme.textPrimary)
                  .objectFit(ImageFit.Contain)
                  .margin({ right: 12 })   // 箭头与日期文字的间距
                  .onClick(() => {
                    if (this.calendarMonth === 1) {
                      this.calendarMonth = 12;
                      this.calendarYear -= 1;
                    } else {
                      this.calendarMonth -= 1;
                    }
                  })

                Text(`${this.calendarYear}年${this.calendarMonth}月`)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(currentTheme.textPrimary)
                // 移除 .layoutWeight(1) 和 .textAlign(TextAlign.Center)

                Image($rawfile('3_tasks/arrow_right.svg'))
                  .width(12)
                  .fillColor(currentTheme.textPrimary)
                  .objectFit(ImageFit.Contain)
                  .margin({ left: 12 })    // 箭头与日期文字的间距
                  .onClick(() => {
                    if (this.calendarMonth === 12) {
                      this.calendarMonth = 1;
                      this.calendarYear += 1;
                    } else {
                      this.calendarMonth += 1;
                    }
                  })
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)   // 整体居中，箭头紧贴文字两侧
              .alignItems(VerticalAlign.Center)
              .margin({ bottom: 12 })

              // 星期标题（周一开始）
              Row() {
                ForEach(['一', '二', '三', '四', '五', '六', '日'], (day: string) => {
                  Text(day)
                    .fontSize(12)
                    .fontColor(currentTheme.textSecondary)
                    .layoutWeight(1)
                    .textAlign(TextAlign.Center)
                })
              }
              .width('100%')
              .margin({ bottom: 6 })

              // 日期网格
              Grid() {
                ForEach(this.buildCalendarGrid(), (item: CalendarGridItem) => {
                  GridItem() {
                    Stack() {
                      // 完成衬底
                      if (this.completionMap[item.dateString] === true) {
                        Image($rawfile('3_tasks/completed.png'))
                          .width(32)
                          .objectFit(ImageFit.Contain)
                          .opacity(0.6)
                          .align(Alignment.Center)
                      }

                      // 日期数字
                      Column() {
                        Text(item.day.toString())
                          .fontSize(12)
                          .fontColor(item.isCurrentMonth ? currentTheme.textPrimary : currentTheme.textSecondary)
                          .fontWeight(item.isToday ? FontWeight.Bold : FontWeight.Normal)
                          .opacity(item.isCurrentMonth ? 1 : 0.4)
                      }
                      .width('100%')
                      .height('100%')
                      .justifyContent(FlexAlign.Center)
                      .alignItems(HorizontalAlign.Center)
                    }
                    .width('100%')
                    .height('100%')
                  }
                  .height(36)
                })
              }
              .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
              .rowsGap(2)
              .columnsGap(0)
              .width('100%')
            }
            .width('100%')
            .padding({ top: 16, bottom: 16 })
            .backgroundColor(currentTheme.glassMedium)
            .borderRadius(16)
            // .margin({ top: 12 })


            // ========== 卡片3：鼓励文字 ==========
            Stack() {
              // 左侧悬浮图片
              Image($rawfile('3_tasks/encourage.png'))
                .width(80)
                .height(80)
                .objectFit(ImageFit.Contain)
                .position({ x: 0, y: 0 })
                .translate({ x: 20, y: 1 })

              // 文字层（整体居中，左内边距避开图片）
              Column() {
                // 第一行：拆分文字 + 醒目数字 + 文字
                Row() {
                  Text('本月已陪伴你学习 ')
                    .fontSize(14)
                    .fontColor(currentTheme.textPrimary)
                  Text(this.getCompletedDaysThisMonth().toString())   // ✅ 数字转字符串
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(currentTheme.primaryActive)
                  Text(' 天')
                    .fontSize(14)
                    .fontColor(currentTheme.textPrimary)
                }
                .justifyContent(FlexAlign.Start)
                .width('100%')

                // 第二行
                Text('继续加油，咪咪会一直都在呢')
                  .fontSize(12)
                  .fontColor(currentTheme.textSecondary)
                  .margin({ top: 4 })
                  .textAlign(TextAlign.Start)
                  .width('100%')
              }
              .width('100%')
              .padding({ left: 105 })               // 为左侧图片留出空间，避免文字被遮挡
            }
            .width('100%')
            .height(80)
          }
          .width('100%')
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .backgroundColor(currentTheme.bgPrimary)
      .borderRadius({ topLeft: 24, topRight: 24, bottomLeft: 0, bottomRight: 0 })
      .padding(20)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(currentTheme.shadowStrong)
    .onClick(() => { this.show = false; })
  }
}