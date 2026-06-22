// BadgesPage.ets
// 勋章陈列室 - 毛玻璃主题版（合并标题卡片 + 统计卡片 + 浮动装饰 + 内容顶部对齐）

import { router, promptAction } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { currentTheme } from '../common/AppTheme';
import { RADIUS, SHADOW, getHomeGradient } from '../common/AppStyles';
import { BASE_URL, formatCount } from '../common/Constants';
import { BadgeRewardDialog } from '../components/BadgeRewardDialog';

interface BadgeData {
  id: string;
  name: string;
  icon: string;
  desc: string;
  category: string;
  achieved: boolean;
  earned_date?: string | null;
}

@Entry
@Component
struct BadgesPage {
  @State earnedCount: number = 0;
  @State totalCount: number = 0;
  @State activeCategory: string = '全部';
  @State badges: BadgeData[] = [];
  @State filteredList: BadgeData[] = [];
  @State isLoading: boolean = true;

  @State showBadgeDetail: boolean = false;
  @State selectedBadge: BadgeData = { id: '', name: '', icon: '', desc: '', category: '', achieved: false };

  private categories: string[] = ['全部', '学习成长', '习惯养成', '能力表现', '趣味成就'];

  get progressPercent(): string {
    if (this.totalCount === 0) return '0%';
    return ((this.earnedCount / this.totalCount) * 100).toFixed(0) + '%';
  }

  aboutToAppear(): void {
    this.loadBadges();
  }

  updateFilteredList(): void {
    const list = this.badges || [];
    if (this.activeCategory === '全部') {
      this.filteredList = list;
    } else {
      this.filteredList = list.filter(b => b.category === this.activeCategory);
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

  async loadBadges() {
    this.isLoading = true;
    try {
      let token = await this.getToken();
      let httpRequest = http.createHttp();
      let res = await httpRequest.request(BASE_URL + '/api/badges', {
        method: http.RequestMethod.GET,
        header: { 'Authorization': 'Bearer ' + token }
      });
      let result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      httpRequest.destroy();

      if (result.code === 200) {
        let data = result.data as Record<string, Object>;
        this.badges = (data.badges as BadgeData[]) || [];
        this.earnedCount = (data.earned_count as number) || 0;
        this.totalCount = (data.total_count as number) || 0;
        this.updateFilteredList();
        console.info('[BadgesPage] 加载勋章完成，数量：' + this.badges.length);
      } else {
        promptAction.showToast({ message: '勋章数据加载失败', duration: 2000 });
      }
    } catch (e) {
      console.error('勋章加载失败', JSON.stringify(e));
      promptAction.showToast({ message: '网络异常，请重试', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }

  switchCategory(category: string) {
    this.activeCategory = category;
    this.updateFilteredList();
  }

  build() {
    Stack() {
      // 原有内容区域（包含标题、统计、分类、勋章网格等）
      Stack({ alignContent: Alignment.TopStart }) {
        Column() {
          if (this.isLoading) {
            Column() {
              LoadingProgress().width(48).height(48).color(currentTheme.primary)
            }
            .width('100%')
          } else {
            Scroll() {
              Column() {
                // 合并后的标题+统计卡片（文字靠左，图片靠右）
                Row() {
                  Column() {
                    Text('勋章陈列室')
                      .fontSize(22).fontWeight(700).fontColor(currentTheme.textPrimary)
                      .margin({ bottom: 12 })
                    Text('已获得勋章')
                      .fontSize(16).fontWeight(500).fontColor(currentTheme.textSecondary)
                    Row() {
                      Text(this.earnedCount.toString())
                        .fontSize(36).fontWeight(800).fontColor(currentTheme.primaryActive)
                      Text(' / ' + this.totalCount)
                        .fontSize(16).fontColor(currentTheme.textSecondary)
                        .margin({ left: 4 })
                    }
                    .margin({ top: 8 })
                    Text('继续加油，解锁更多成就吧！')
                      .fontSize(13).fontColor(currentTheme.textSecondary)
                      .margin({ top: 12 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)

                  Image($rawfile('8_badges/win_cat.png'))
                    .width(180)
                    .height(180)
                    .objectFit(ImageFit.Contain)
                    .margin({ left: 12 })
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)
                .padding({ top: 20, bottom: 12, left: 32, right: 16 })
                .margin({ top: 26, bottom: 16 })

                // 分类按钮
                Scroll() {
                  Row() {
                    ForEach(this.categories, (cat: string) => {
                      Text(cat)
                        .fontSize(13).fontWeight(500)
                        .fontColor(this.activeCategory === cat ? '#FFFFFF' : currentTheme.textSecondary)
                        .backgroundColor(this.activeCategory === cat ? currentTheme.primaryActive : currentTheme.glassMedium)
                        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                        .borderRadius(20)
                        .margin({ right: 10 })
                        .onClick(() => { this.switchCategory(cat); })
                    })
                  }
                  .padding({ left: 16, right: 16 })
                }
                .width('100%')
                .scrollable(ScrollDirection.Horizontal)
                .scrollBar(BarState.Off)
                .margin({ bottom: 16 })

                // 勋章网格
                Grid() {
                  ForEach(this.filteredList, (badge: BadgeData) => {
                    GridItem() {
                      Column() {
                        Stack() {
                          Circle().width(80).height(80).fill(currentTheme.glassMedium)
                          Image($rawfile('8_badges/' + badge.icon))
                            .width(80).height(100)
                            .objectFit(ImageFit.Contain)
                            .opacity(badge.achieved ? 1.0 : 0.4)
                            .saturate(badge.achieved ? 1.0 : 0.0)
                        }
                        .width(80).height(100)

                        Text(badge.name)
                          .fontSize(13).fontWeight(600).fontColor(currentTheme.textPrimary)
                          .margin({ top: 10 }).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })

                        Text(badge.desc)
                          .fontSize(11).fontColor(currentTheme.textSecondary)
                          .margin({ top: 4 }).maxLines(2)
                          .textAlign(TextAlign.Center)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })

                        Text(badge.achieved ? (badge.earned_date || '已获得') : '未获得')
                          .fontSize(10)
                          .fontColor(badge.achieved ? currentTheme.primaryActive : currentTheme.textSecondary)
                          .fontWeight(badge.achieved ? 500 : 400)
                          .margin({ top: 6 })
                      }
                      .width('100%').padding(12)
                      .backgroundColor(currentTheme.glassMedium)
                      .borderRadius(12)
                      .shadow({ radius: 4, color: currentTheme.shadowSoft })
                      .opacity(badge.achieved ? 1.0 : 0.7)
                      .height(220)
                      .onClick(() => {
                        if (badge.achieved) {
                          this.selectedBadge = badge;
                          this.showBadgeDetail = true;
                        }
                      })
                    }
                  }, (badge: BadgeData) => badge.id)
                }
                .columnsTemplate('1fr 1fr 1fr')
                .columnsGap(12).rowsGap(12)
                .width('100%').padding({ left: 16, right: 16 })

                // 底部留白，避免被悬浮按钮遮挡
                Row().width('100%').height(80)
              }
              .width('100%')
            }
            .width('100%').layoutWeight(1)
            .scrollBar(BarState.Off)
            .align(Alignment.TopStart)
            .linearGradient({ direction: GradientDirection.Top, colors: getHomeGradient() })
          }
        }
        .width('100%').height('100%')
        .linearGradient({ direction: GradientDirection.Top, colors: getHomeGradient() })
      }
      .width('100%').height('100%')

      if (this.showBadgeDetail) {
        BadgeRewardDialog({
          titleText: '已获得徽章',
          badgeName: this.selectedBadge.name,
          badgeIcon: this.selectedBadge.icon,
          badgeDesc: this.selectedBadge.desc,
          isNewBadge: false,
          onClose: () => { this.showBadgeDetail = false; },
          onViewBadges: () => { this.showBadgeDetail = false; },
          onContinue: () => { this.showBadgeDetail = false; router.back(); }
        })
      }

      // 悬浮按钮（固定在底部中央）
      Button('返回成就页')
        .fontSize(16).fontWeight(600).fontColor('#FFFFFF')
        .width('65%').height(40)
        .backgroundColor(currentTheme.primaryActive)
        .borderRadius(currentTheme.radiusLarge)
        .shadow({ radius: 8, color: currentTheme.shadowSoft, offsetY: 4 })
        .position({ x: '50%', y: '95%' })        // 靠近底部
        .translate({ x: '-50%', y: '-50%' })      // 自身居中
        .onClick(() => router.back())
    }
    .width('100%').height('100%')
  }
}
