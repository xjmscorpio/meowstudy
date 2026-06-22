// components/tasks/TaskOverviewCard.ets
// 卡片2：任务概览 - 统一主题

import { currentTheme } from '../../common/AppTheme';

@Component
export struct TaskOverviewCard {
  @Prop totalTaskCount: number = 0;
  @Prop totalMinutes: number = 0;
  @Prop totalCompletedCount: number = 0;

  private formatMinutes(totalMinutes: number): string {
    const hours: number = Math.floor(totalMinutes / 60);
    const mins: number = totalMinutes % 60;
    if (hours > 0) return `${hours}h ${mins}m`;
    return `${mins}m`;
  }

  build() {
    Stack() {
      Image($rawfile('3_tasks/tasks_bg.png'))
        .width('100%')
        .objectFit(ImageFit.Cover)
        .borderRadius(currentTheme.radiusLarge)

      Column() {
        Text('今天准备学什么呢？')
          .fontSize(20)
          .fontColor('#2C3E50')
          .margin({ left: 24, top: 36 })

        Row() {
          Text('小猫已经帮你整理好啦~')
            .fontSize(13)
            .fontColor('#7F8C8D')
            .opacity(0.85)

          Image($rawfile('3_tasks/paw.png'))
            .width(16).height(16)
            .objectFit(ImageFit.Contain)
            .margin({ left: 6 })
        }
        .margin({ left: 24, top: 8 })
        .alignItems(VerticalAlign.Center)

        Blank().height(16)

        Row() {
          Column() {
            Row() {
              Image($rawfile('3_tasks/task.png'))
                .width(16).height(16)
                .objectFit(ImageFit.Contain)
                .margin({ right: 4 })
              Text(this.totalTaskCount.toString())
                .fontSize(11)
                .fontColor(currentTheme.textPrimary)
            }.alignItems(VerticalAlign.Center)

            Text('个任务')
              .fontSize(11)
              .fontColor(currentTheme.textSecondary)
              .margin({ top: 6 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Center)

          Column() {
            Row() {
              Image($rawfile('3_tasks/clock.png'))
                .width(16).height(16)
                .objectFit(ImageFit.Contain)
                .margin({ right: 4 })
              Text(this.formatMinutes(this.totalMinutes))
                .fontSize(11)
                .fontColor(currentTheme.textPrimary)
            }.alignItems(VerticalAlign.Center)

            Text('预计时长')
              .fontSize(11)
              .fontColor(currentTheme.textSecondary)
              .margin({ top: 6 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Center)

          Column() {
            Row() {
              Image($rawfile('3_tasks/finish.png'))
                .width(16).height(16)
                .objectFit(ImageFit.Contain)
                .margin({ right: 4 })
              Text(this.totalCompletedCount.toString())
                .fontSize(11)
                .fontColor(currentTheme.textPrimary)
            }.alignItems(VerticalAlign.Center)

            Text('个已完成')
              .fontSize(11)
              .fontColor(currentTheme.textSecondary)
              .margin({ top: 6 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Center)
        }
        .width(200)
        .height(60)
        .padding(4)
        .backgroundColor(currentTheme.glassMedium)
        .borderRadius(12)
        .margin({ left: 16, right: 16 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Start)
      .alignItems(HorizontalAlign.Start)
    }
    .width('92%')
    .height(180)
    .borderRadius(currentTheme.radiusLarge)
  }
}