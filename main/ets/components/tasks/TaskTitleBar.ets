// components/tasks/TaskTitleBar.ets
// 卡片1：标题栏 - 统一主题

import { currentTheme } from '../../common/AppTheme';

@Component
export struct TaskTitleBar {
  onAddClick?: () => void;
  onCalendarClick?: () => void;

  build() {
    Row() {
      Text('任务')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor(currentTheme.textPrimary)

      Blank()

      Image($rawfile('3_tasks/add.svg'))
        .width(20).height(20)
        .objectFit(ImageFit.Contain)
        .fillColor(currentTheme.textPrimary)
        .margin({ right: 24 })
        .onClick(() => { this.onAddClick?.(); })

      Image($rawfile('3_tasks/calendar.svg'))
        .width(20).height(20)
        .objectFit(ImageFit.Contain)
        .fillColor(currentTheme.textPrimary)
        .onClick(() => { this.onCalendarClick?.(); })
    }
    .width('92%')
    .height('auto')
    .padding(16)
    .backgroundColor(Color.Transparent)
  }
}