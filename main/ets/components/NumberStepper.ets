// NumberStepper.ets
// 数字步进器：左加号、中数字、右减号，单位在右侧（同根节点）

import { currentTheme } from '../common/AppTheme';

@Component
export struct NumberStepper {
  @Link @Watch('onValueChange') value: number;
  @Prop min: number = 1;
  @Prop max: number = 120;
  @Prop unit: string = '';
  @State private inputText: string = '';

  aboutToAppear(): void {
    this.inputText = this.value.toString();
  }

  onValueChange(): void {
    this.inputText = this.value.toString();
  }

  onAdd(): void {
    if (this.value < this.max) {
      this.value += 1;
      this.inputText = this.value.toString();
    }
  }

  onSubtract(): void {
    if (this.value > this.min) {
      this.value -= 1;
      this.inputText = this.value.toString();
    }
  }

  applyInput(text: string): void {
    const num = parseInt(text);
    if (!isNaN(num) && num >= this.min && num <= this.max) {
      this.value = num;
      this.inputText = this.value.toString();
    } else {
      this.inputText = this.value.toString();
    }
  }

  build() {
    Row() {
      // 左侧加号按钮
      Button('+')
        .width(32)
        .height(36)
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor(currentTheme.textPrimary)
        .backgroundColor(Color.Transparent)
        .border({ width: 0 })
        .padding(0)
        .onClick(() => this.onAdd())

      // 中间数字输入框
      TextInput({ text: this.inputText, placeholder: '' })
        .layoutWeight(1)
        .height(36)
        .fontSize(14)
        .fontColor(currentTheme.textPrimary)
        .textAlign(TextAlign.Center)
        .backgroundColor(currentTheme.bgCircle)
        .borderRadius(8)
        .border({ width: 1, color: currentTheme.borderLight })
        .type(InputType.Number)
        .padding({ left: 4, right: 4 })
        .onChange((value: string) => {
          this.inputText = value;
        })
        .onSubmit((enterKey: EnterKeyType) => {
          this.applyInput(this.inputText);
        })
        .onBlur(() => {
          this.applyInput(this.inputText);
        })

      // 右侧减号按钮
      Button('−')
        .width(32)
        .height(36)
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor(currentTheme.textPrimary)
        .backgroundColor(Color.Transparent)
        .border({ width: 0 })
        .padding(0)
        .onClick(() => this.onSubtract())

      // 单位文字（与按钮/输入框同行）
      if (this.unit !== '') {
        Text(this.unit)
          .fontSize(14)
          .fontColor(currentTheme.textSecondary)
          .margin({ left: 8 })
      }
    }
    .width(140)
    .height(36)
    .alignItems(VerticalAlign.Center)
  }
}