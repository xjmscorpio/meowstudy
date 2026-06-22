// components/tasks/SubjectNavBar.ets - 优化版
import { currentTheme } from '../../common/AppTheme';

@Component
export struct SubjectNavBar {
  @Prop subjectList: string[] = [];
  @Prop currentSubject: string = '全部';
  onSubjectChange?: (subject: string) => void;
  onEditSubject?: () => void;

  build() {
    Row() {
      Scroll() {
        Row({ space: 6 }) {
          ForEach(this.subjectList, (subject: string, index: number) => {
            Text(subject)
              .fontSize(13)
              .fontColor(this.currentSubject === subject ? currentTheme.textInverse : currentTheme.textSecondary)
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .backgroundColor(this.currentSubject === subject ? currentTheme.primary : Color.Transparent)
              .borderRadius(14)
              .onClick(() => {
                if (this.currentSubject !== subject) {  // ✅ 避免重复点击同一科目
                  this.onSubjectChange?.(subject);
                }
              })
              .id(`subject_${index}`)  // ✅ 添加唯一ID，帮助框架优化渲染
          }, (subject: string) => subject)  // ✅ 添加key生成器
        }
        .justifyContent(FlexAlign.Start)
        .padding({ left: 4, right: 4 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .height(28)
      .align(Alignment.Start)
      .alignSelf(ItemAlign.Center)
      .nestedScroll({  // ✅ 优化滚动性能
        scrollForward: NestedScrollMode.SELF_ONLY,
        scrollBackward: NestedScrollMode.SELF_ONLY
      })

      Divider()
        .vertical(true)
        .height(20)
        .strokeWidth(1)
        .color(currentTheme.divider)
        .margin({ left: 8, right: 8 })

      Row() {
        Image($rawfile('3_tasks/edit.svg'))
          .width(12)
          .objectFit(ImageFit.Contain)
          .margin({ right: 3 })
          .fillColor(currentTheme.textPrimary)
        Text('编辑')
          .fontSize(12)
          .fontColor(currentTheme.textSecondary)
      }
      .padding({ left: 8, right: 10, top: 4, bottom: 4 })
      .onClick(() => { this.onEditSubject?.(); })
    }
    .width('92%')
    .height(44)
    .padding({ left: 12, right: 12 })
    .backgroundColor(Color.Transparent)
    .alignItems(VerticalAlign.Center)
  }
}