// components/tasks/SubjectSheet.ets

import { SubjectData } from '../../services/TaskService';
import { currentTheme } from '../../common/AppTheme';

export interface SubjectPreset {
  name: string;
  icon: string;
}

const PRESET_SUBJECTS: SubjectPreset[] = [
  { name: '语文', icon: 'chinese.png' },
  { name: '数学', icon: 'math.png' },
  { name: '英语', icon: 'english.png' },
  { name: '物理', icon: 'physics.png' },
  { name: '化学', icon: 'chemistry.png' },
  { name: '生物', icon: 'biology.png' },
  { name: '地理', icon: 'geography.png' },
  { name: '历史', icon: 'history.png' },
  { name: '道法', icon: 'politics.png' },
  { name: '科学', icon: 'science.png' },
  { name: '编程', icon: 'computer.png' },
  { name: '美术', icon: 'art.png' },
  { name: '音乐', icon: 'music.png' },
  { name: '体育', icon: 'pe.png' },
  { name: '考试', icon: 'exam.png' },
  { name: '练字', icon: 'write.png' },
];

@Component
export struct SubjectSheet {
  @Prop allSubjects: SubjectData[] = [];
  onSelectPreset?: (name: string) => void;
  onSelectCustom?: (name: string) => void;
  onDeleteCustom?: (name: string) => void;
  onOpenCustomInput?: () => void;

  getCustomSubjects(): SubjectData[] {
    const presetNames: string[] = PRESET_SUBJECTS.map(p => p.name);
    return this.allSubjects.filter(s => !presetNames.includes(s.name));
  }

  build() {
    Column() {
      Text('请添加一个新科目')
        .fontSize(18).fontWeight(700)
        .fontColor(currentTheme.textPrimary)
        .margin({ bottom: 20 })

      Grid() {
        ForEach(PRESET_SUBJECTS, (item: SubjectPreset) => {
          GridItem() {
            Column({ space: 4 }) {
              Image($rawfile('3_tasks/subjects/' + item.icon))
                .width(40).height(40).objectFit(ImageFit.Contain)
              Text(item.name)
                .fontSize(12).fontWeight(500)
                .fontColor(currentTheme.textSecondary)
            }
            .padding({ top: 8, bottom: 8 })
            .width('100%')
            .alignItems(HorizontalAlign.Center)
          }
          .onClick(() => { this.onSelectPreset?.(item.name); })
        })

        ForEach(this.getCustomSubjects(), (subj: SubjectData) => {
          GridItem() {
            Column({ space: 4 }) {
              Image($rawfile('3_tasks/subjects/default.png'))
                .width(40).height(40).objectFit(ImageFit.Contain)
              Text(subj.name)
                .fontSize(12).fontWeight(500)
                .fontColor(currentTheme.textSecondary)
            }
            .padding({ top: 8, bottom: 8 })
            .width('100%')
            .alignItems(HorizontalAlign.Center)
          }
          .onClick(() => { this.onSelectCustom?.(subj.name); })
          .gesture(
            LongPressGesture({ repeat: false }).onAction(() => {
              this.onDeleteCustom?.(subj.name);
            })
          )
        })

        GridItem() {
          Column({ space: 4 }) {
            Image($rawfile('3_tasks/subjects/default.png'))
              .width(40).height(40).objectFit(ImageFit.Contain)
            Text('自定义')
              .fontSize(12).fontWeight(500)
              .fontColor(currentTheme.textSecondary)
          }
          .padding({ top: 8, bottom: 8 })
          .width('100%')
          .alignItems(HorizontalAlign.Center)
        }
        .onClick(() => { this.onOpenCustomInput?.(); })
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .columnsGap(8).rowsGap(8).width('100%')
    }
    .width('100%').padding(20)
    .backgroundColor(currentTheme.surfaceFloating)
    .borderRadius({ topLeft: 24, topRight: 24 })
  }
}