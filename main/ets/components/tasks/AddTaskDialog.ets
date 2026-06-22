// components/tasks/AddTaskDialog.ets
// 添加任务弹窗 - 主题适配版

import { NumberStepper } from '../../components/NumberStepper';
import { currentTheme } from '../../common/AppTheme';

@Component
export struct AddTaskDialog {
  @Prop subject: string = '';
  @Prop subjectIcon: string = '';
  onConfirm?: (name: string, minutes: number) => void;
  onCancel?: () => void;

  @State taskName: string = '';
  @State minutes: number = 20;

  build() {
    Column() {
      Column() {
        Row({ space: 8 }) {
          Image($rawfile('3_tasks/subjects/' + this.subjectIcon))
            .width(28).height(28)
            .objectFit(ImageFit.Contain)
          Text(this.subject)
            .fontSize(22).fontWeight(700)
            .fontColor(currentTheme.textPrimary)
        }.width('100%').justifyContent(FlexAlign.Center).margin({ bottom: 20 })

        TextInput({ placeholder: '任务名称', text: this.taskName })
          .fontColor(currentTheme.textPrimary)
          .placeholderColor(currentTheme.textTertiary)
          .onChange((v: string) => { this.taskName = v; })
          .height(40).width('100%')
          .margin({ bottom: 16 })
          .backgroundColor(currentTheme.bgCircle)
          .borderRadius(8)

        Row() {
          Text('预计时长').fontSize(14).fontColor(currentTheme.textSecondary)
          Blank()
          NumberStepper({ value: $minutes, min: 1, max: 120, unit: '分钟' })
        }.width('100%').justifyContent(FlexAlign.SpaceBetween).margin({ bottom: 20 })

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
            .enabled(this.taskName.trim().length > 0)
            .opacity(this.taskName.trim().length > 0 ? 1.0 : 0.5)
            .onClick(() => {
              if (this.taskName.trim()) {
                this.onConfirm?.(this.taskName.trim(), this.minutes);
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