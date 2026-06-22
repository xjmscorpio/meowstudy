// components/tasks/TaskListView.ets
// 通用任务列表

import { TaskViewData } from '../../pages/TasksContent';
import { currentTheme } from '../../common/AppTheme';

@Component
export struct TaskListView {
  @Prop tasks: TaskViewData[] = [];
  @Prop showStartButton: boolean = false;
  @Prop showSwipeActions: boolean = true;
  onStartTask?: (task: TaskViewData) => void;
  onEditTask?: (task: TaskViewData) => void;
  onDeleteTask?: (task: TaskViewData) => void;

  confirmDelete(task: TaskViewData): void {
    this.onDeleteTask?.(task);
  }

  @Builder SwipeBuilder(task: TaskViewData) {
    Row() {
      Button('编辑').fontSize(11).fontColor("#FFFFFF").backgroundColor(currentTheme.success)
        .borderRadius(10).padding({ left: 14, right: 14, top: 3, bottom: 3 })
        .onClick(() => { this.onEditTask?.(task); }).margin({ right: 5 })
      Button('移除').fontSize(11).fontColor("#FFFFFF").backgroundColor(currentTheme.danger)
        .borderRadius(10).padding({ left: 14, right: 14, top: 3, bottom: 3 })
        .onClick(() => { this.confirmDelete(task); })
    }.height('100%')
  }

  @Builder TaskRow(task: TaskViewData) {
    Row() {
      Image($rawfile('3_tasks/subjects/' + this.getSubjectIcon(task.subject)))
        .width(30).objectFit(ImageFit.Contain).margin({ right: 10 })
      Column() {
        Text(task.name).fontSize(14).fontWeight(500)
          .fontColor(task.type === 'failed' ? currentTheme.danger : currentTheme.textPrimary)
        Text(task.type === 'completed' ? `已完成 · ${task.time} 分钟` :
          task.type === 'failed' ? `未完成 · ${task.time} 分钟` : `预计 ${task.time} 分钟`)
          .fontSize(11).fontColor(currentTheme.textSecondary).margin({ top: 2 })
      }.layoutWeight(1).alignItems(HorizontalAlign.Start).padding({ left: 4 })
      if (this.showStartButton) {
        Button('开始').fontSize(11).fontColor(currentTheme.textInverse)
          .backgroundColor(currentTheme.primary).borderRadius(10)
          .padding({ left: 14, right: 14, top: 3, bottom: 3 })
          .onClick(() => { this.onStartTask?.(task); })
      }
    }
    .width('100%').padding({ left: 10, right: 10, top: 10, bottom: 10 })
    .backgroundColor(currentTheme.glassMedium).borderRadius(12).alignItems(VerticalAlign.Center)
  }

  getSubjectIcon(subject: string): string {
    const m: Record<string, string> = {
      '语文':'chinese.png','数学':'math.png','英语':'english.png','物理':'physics.png','化学':'chemistry.png',
      '生物':'biology.png','地理':'geography.png','历史':'history.png','道法':'politics.png','科学':'science.png',
      '编程':'computer.png','美术':'art.png','音乐':'music.png','体育':'pe.png','考试':'exam.png','练字':'write.png',
    };
    return m[subject] || 'default.png';
  }

  build() {
    List() {
      ForEach(this.tasks, (task: TaskViewData) => {
        if (this.showSwipeActions) {
          ListItem() { this.TaskRow(task) }
          .swipeAction({ end: this.SwipeBuilder(task) }).margin({ bottom: 8 })
        } else {
          ListItem() { this.TaskRow(task) }.margin({ bottom: 8 })
        }
      })
    }
    .width('100%').height('auto').scrollBar(BarState.Off)
    .padding(14)
  }
}