// components/tasks/PickExistingDialog.ets

import { TaskItem } from '../../services/TaskService';
import { currentTheme } from '../../common/AppTheme';

@Component
export struct PickExistingDialog {
  @Prop subject: string = '';
  @Prop subjectIcon: string = '';
  @Prop templates: TaskItem[] = [];
  onConfirm?: (taskIds: number[]) => void;
  onCancel?: () => void;
  onDelete?: (task: TaskItem) => void;

  @State pickedIds: Set<number> = new Set();

  aboutToAppear(): void {
    this.pickedIds = new Set();
  }

  togglePick(id: number): void {
    if (this.pickedIds.has(id)) {
      this.pickedIds.delete(id);
    } else {
      this.pickedIds.add(id);
    }
    this.pickedIds = new Set(this.pickedIds);
  }

  build() {
    Column() {
      Column() {
        // 标题
        Row({ space: 8 }) {
          Image($rawfile('3_tasks/subjects/' + this.subjectIcon))
            .width(28).height(28)
            .objectFit(ImageFit.Contain)
          Text(this.subject)
            .fontSize(22).fontWeight(700)
            .fontColor(currentTheme.textPrimary)
        }.width('100%').justifyContent(FlexAlign.Center).margin({ bottom: 20 })

        // 全选
        Row() {
          Toggle({ type: ToggleType.Checkbox, isOn: this.pickedIds.size === this.templates.length && this.templates.length > 0 })
            .width(18).height(18)
            .onChange((v: boolean) => {
              if (v) {
                for (let i = 0; i < this.templates.length; i++) this.pickedIds.add(this.templates[i].id);
              } else {
                this.pickedIds.clear();
              }
              this.pickedIds = new Set(this.pickedIds);
            })
          Text('全选').fontSize(13).fontColor(currentTheme.textSecondary).margin({ left: 4 })
          Blank()
          Text(`已选 ${this.pickedIds.size}`).fontSize(12).fontColor(currentTheme.textSecondary)
        }.width('100%').margin({ bottom: 12 })

        // 任务列表
        if (this.templates.length === 0) {
          Text('暂无任务模板')
            .fontSize(14).fontColor(currentTheme.textTertiary)
            .margin({ top: 30, bottom: 30 })
        } else {
          List({ space: 6 }) {
            ForEach(this.templates, (task: TaskItem) => {
              ListItem() {
                Row() {
                  Image($rawfile('3_tasks/subjects/' + this.subjectIcon))
                    .width(32).height(32).objectFit(ImageFit.Contain).margin({ right: 10 })

                  Column() {
                    Text(task.taskName)
                      .fontSize(14).fontWeight(500)
                      .fontColor(this.pickedIds.has(task.id) ? '#FFFFFF' : currentTheme.textPrimary)
                    Text(`${task.targetMinutes} 分钟`)
                      .fontSize(11)
                      .fontColor(this.pickedIds.has(task.id) ? '#FFFFFFCC' : currentTheme.textSecondary)
                  }.layoutWeight(1).alignItems(HorizontalAlign.Start)

                  Image($rawfile('13_common/icon_del.png'))
                    .width(22).height(22)
                    .objectFit(ImageFit.Contain)
                    .onClick(() => { this.onDelete?.(task); })
                }
                .width('100%').padding(12)
                .backgroundColor(this.pickedIds.has(task.id) ? currentTheme.primary : currentTheme.bgCircle)
                .borderRadius(10)
              }.onClick(() => { this.togglePick(task.id); })
            })
          }
          .height(260)
          .width('100%').scrollBar(BarState.Off)
          .margin({ bottom: 12 })
        }

        // 按钮
        Row() {
          Button('取消')
            .fontColor(currentTheme.textSecondary)
            .backgroundColor(currentTheme.bgCircle)
            .layoutWeight(1).height(46)
            .onClick(() => { this.onCancel?.(); })

          Button('添加')
            .fontColor('#FFFFFF')
            .backgroundColor(currentTheme.primaryActive)
            .layoutWeight(1).height(46)
            .margin({ left: 12 })
            .enabled(this.pickedIds.size > 0)
            .opacity(this.pickedIds.size > 0 ? 1.0 : 0.5)
            .onClick(() => {
              if (this.pickedIds.size > 0) {
                const ids: number[] = [];
                this.pickedIds.forEach(id => ids.push(id));
                this.onConfirm?.(ids);
              }
            })
        }.width('100%')
      }
      .width('85%')
      .padding(24)
      .backgroundColor(currentTheme.surfaceFloating)
      .borderRadius(currentTheme.radiusLarge)
    }
    .width('100%').height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('rgba(0,0,0,0.3)')
    .onClick(() => { this.onCancel?.(); })
  }
}