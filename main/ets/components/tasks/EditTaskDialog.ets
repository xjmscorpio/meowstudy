// components/tasks/EditTaskDialog.ets
// 编辑任务弹窗 - 主题适配版

import { NumberStepper } from '../../components/NumberStepper';
import { currentTheme } from '../../common/AppTheme';

@Component
export struct EditTaskDialog {
  @Prop taskName: string = '';
  @Prop taskMinutes: number = 0;
  onConfirm?: (name: string, minutes: number) => void;
  onCancel?: () => void;

  @State editName: string = '';
  @State editMinutes: number = 0;

  aboutToAppear(): void {
    this.editName = this.taskName;
    this.editMinutes = this.taskMinutes;
  }

  build() {
    Column() {
      Column() {
        Text('修改任务')
          .fontSize(18).fontWeight(700)
          .fontColor(currentTheme.textPrimary)
          .margin({ bottom: 16 })

        TextInput({ placeholder: '任务名称', text: this.editName })
          .fontColor(currentTheme.textPrimary)
          .placeholderColor(currentTheme.textTertiary)
          .onChange((v: string) => { this.editName = v; })
          .height(40).width('100%')
          .margin({ bottom: 12 })
          .backgroundColor(currentTheme.bgCircle)
          .borderRadius(8)

        Row() {
          Text('预计时长').fontSize(14).fontColor(currentTheme.textSecondary)
          Blank()
          NumberStepper({ value: $editMinutes, min: 1, max: 120, unit: '分钟' })
        }.width('100%').justifyContent(FlexAlign.SpaceBetween).margin({ bottom: 20 })

        Row() {
          Button('取消')
            .fontColor(currentTheme.textSecondary)
            .backgroundColor(currentTheme.bgCircle)
            .layoutWeight(1).height(46)
            .onClick(() => { this.onCancel?.(); })

          Button('保存')
            .fontColor('#FFFFFF')
            .backgroundColor(currentTheme.primaryActive)
            .layoutWeight(1).height(46)
            .margin({ left: 12 })
            .enabled(this.editName.trim().length > 0)
            .opacity(this.editName.trim().length > 0 ? 1.0 : 0.5)
            .onClick(() => {
              if (this.editName.trim()) {
                this.onConfirm?.(this.editName.trim(), this.editMinutes);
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