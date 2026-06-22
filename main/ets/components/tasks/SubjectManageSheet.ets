// components/tasks/SubjectManageSheet.ets

import { SubjectData } from '../../services/TaskService';
import { currentTheme } from '../../common/AppTheme';

@Component
export struct SubjectManageSheet {
  @Prop subjects: SubjectData[] = [];
  onRemove?: (subject: string) => void;
  onClose?: () => void;

  getSubjectIcon(subject: string): string {
    const m: Record<string, string> = {
      '语文':'chinese.png','数学':'math.png','英语':'english.png','物理':'physics.png','化学':'chemistry.png',
      '生物':'biology.png','地理':'geography.png','历史':'history.png','道法':'politics.png','科学':'science.png',
      '编程':'computer.png','美术':'art.png','音乐':'music.png','体育':'pe.png','考试':'exam.png','练字':'write.png',
    };
    return m[subject] || 'default.png';
  }

  build() {
    Column() {
      Text('科目管理')
        .fontSize(16).fontWeight(FontWeight.Bold)
        .fontColor(currentTheme.textPrimary)
        .margin({ bottom: 16 })

      if (this.subjects.length === 0) {
        Text('暂无科目')
          .fontSize(14).fontColor(currentTheme.textTertiary)
          .margin({ top: 40 })
      } else {
        List({ space: 6 }) {
          ForEach(this.subjects, (subj: SubjectData) => {
            ListItem() {
              Row() {
                Image($rawfile('3_tasks/subjects/' + this.getSubjectIcon(subj.name)))
                  .width(28).height(28).objectFit(ImageFit.Contain).margin({ right: 12 })

                Text(subj.name)
                  .fontSize(15).fontWeight(FontWeight.Medium)
                  .fontColor(currentTheme.textPrimary)

                Blank()

                Text(`${subj.count} 个任务`)
                  .fontSize(12).fontColor(currentTheme.textSecondary)
                  .margin({ right: 12 })

                Image($rawfile('13_common/icon_del.png'))
                  .width(24).height(24).objectFit(ImageFit.Contain)
                  .onClick(() => {
                    if (subj.count > 0) {
                      AlertDialog.show({
                        title: '无法移除',
                        message: `【${subj.name}】下还有 ${subj.count} 个任务，请先隐藏所有任务后再操作。`,
                        autoCancel: true,
                        alignment: DialogAlignment.Center,
                        buttons: [{ value: '知道了', fontColor: currentTheme.textSecondary, action: () => {} }]
                      });
                    } else {
                      AlertDialog.show({
                        title: '确认移除',
                        message: `从科目列表中移除【${subj.name}】？`,
                        autoCancel: true,
                        alignment: DialogAlignment.Center,
                        buttons: [
                          { value: '取消', fontColor: currentTheme.textSecondary, action: () => {} },
                          { value: '移除', fontColor: currentTheme.danger, action: () => { this.onRemove?.(subj.name); } }
                        ]
                      });
                    }
                  })
              }
              .width('100%').padding(14)
              .backgroundColor(currentTheme.bgCircle).borderRadius(12)
            }
          })
        }
        .layoutWeight(1).width('100%').scrollBar(BarState.Off)
      }

      Button('完成')
        .width('100%').height(40).margin({ top: 16 })
        .backgroundColor(currentTheme.primaryActive).fontColor('#FFFFFF')
        .borderRadius(12).onClick(() => { this.onClose?.(); })
    }
    .width('100%').height('100%').padding(20)
    .backgroundColor(currentTheme.surfaceFloating)
    .borderRadius({ topLeft: 24, topRight: 24 })
  }
}