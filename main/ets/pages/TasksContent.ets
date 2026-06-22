// pages/TasksContent.ets
// 任务页 - 精简版

import { CardHelper } from '../common/CardHelper';
import { router, promptAction } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';
import { TaskTitleBar } from '../components/tasks/TaskTitleBar';
import { TaskOverviewCard } from '../components/tasks/TaskOverviewCard';
import { SubjectNavBar } from '../components/tasks/SubjectNavBar';
import { TaskListView } from '../components/tasks/TaskListView';
import { AddTaskDialog } from '../components/tasks/AddTaskDialog';
import { EditTaskDialog } from '../components/tasks/EditTaskDialog';
import { PickExistingDialog } from '../components/tasks/PickExistingDialog';
import { SubjectManageSheet } from '../components/tasks/SubjectManageSheet';
import { CalendarModal } from '../components/CalendarModal';
import { SubjectSheet } from '../components/tasks/SubjectSheet';
import { ConfettiOverlay } from '../components/ConfettiOverlay';
import { currentTheme } from '../common/AppTheme';
import { badgeChecker } from '../common/BadgeChecker';
import { BASE_URL } from '../common/Constants';
import { systemShare } from '@kit.ShareKit';
import { uniformTypeDescriptor as utd, preferences } from '@kit.ArkData';
import { fileUri, fileIo } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import {
  getTasks, toggleTaskToday, addTask, updateTask,
  getTaskTemplates, selectTasksFromTemplate,
  addSubject, removeSubject, TaskItem, SubjectData
} from '../services/TaskService';

export interface TaskViewData {
  id: number;
  name: string;
  time: number;
  subject: string;
  type: 'uncompleted' | 'completed' | 'failed';
}

export interface SubjectTaskGroup {
  uncompleted: TaskViewData[];
  completed: TaskViewData[];
  failed: TaskViewData[];
}

@Component
export struct TasksContent {
  @State isLoading: boolean = true;
  @State allSubjects: SubjectData[] = [];
  @State allTasks: TaskItem[] = [];
  @State currentSubject: string = '全部';
  private subjectTaskCache: Record<string, SubjectTaskGroup> = {};
  @State subjectList: string[] = ['全部'];
  @State totalTaskCount: number = 0;
  @State totalMinutes: number = 0;
  @State totalCompletedCount: number = 0;
  @State cachedUncompleted: TaskViewData[] = [];
  @State cachedCompleted: TaskViewData[] = [];
  @State cachedFailed: TaskViewData[] = [];

  @State showAddTaskDialog: boolean = false;
  @State addTaskSubject: string = '';
  @State showEditTaskDialog: boolean = false;
  @State editTaskId: number = 0;
  @State editTaskName: string = '';
  @State editTaskMinutes: number = 0;
  @State showPickExistingDialog: boolean = false;
  @State pickExistingSubject: string = '';
  @State pickExistingTemplates: TaskItem[] = [];
  @State showCustomSubjectDialog: boolean = false;
  @State customSubjectName: string = '';
  @State showProAdDialog: boolean = false;
  @State showReportShareDialog: boolean = false;
  @State reportImagePath: string = '';
  @State showConfetti: boolean = false;
  @State showCalendarSheet: boolean = false;
  @State showSubjectSheet: boolean = false;
  @State showSubjectManageSheet: boolean = false;

  private reportFilePath: string = '';
  private reportShownToday: boolean = false;

  async aboutToAppear(): Promise<void> {
    const token = await this.getToken();
    console.info('[Tasks] token:', token);
    await this.loadData();
  }

  // ==================== 工具 ====================

  async getToken(): Promise<string> {
    try {
      const prefs = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('token', '') as string;
    } catch (err) {
      return '';
    }
  }

  getSubjectIcon(subject: string): string {
    const m: Record<string, string> = {
      '语文': 'chinese.png', '数学': 'math.png', '英语': 'english.png',
      '物理': 'physics.png', '化学': 'chemistry.png', '生物': 'biology.png',
      '地理': 'geography.png', '历史': 'history.png', '道法': 'politics.png',
      '科学': 'science.png', '编程': 'computer.png', '美术': 'art.png',
      '音乐': 'music.png', '体育': 'pe.png', '考试': 'exam.png', '练字': 'write.png',
    };
    return m[subject] || 'default.png';
  }

  private copyArray<T>(source: T[]): T[] {
    const r: T[] = [];
    for (let i = 0; i < source.length; i++) r.push(source[i]);
    return r;
  }

  // ==================== 数据加载 ====================

  async loadData(): Promise<void> {
    this.isLoading = true;
    this.reportShownToday = false;
    try {
      const result = await getTasks();
      if (result.code === 200) {
        this.allSubjects = result.data.all_subjects;
        this.allTasks = result.data.all_tasks;
        this.buildCache();
      }
    } catch (err) {
      console.error('[Tasks] loadData:', JSON.stringify(err));
    }
    this.isLoading = false;
  }

  // ==================== 缓存 ====================

  private buildCache(): void {
    const cache: Record<string, SubjectTaskGroup> = {};
    const allU: TaskViewData[] = [], allC: TaskViewData[] = [], allF: TaskViewData[] = [];
    let totalMin = 0, doneCount = 0;

    for (let i = 0; i < this.allTasks.length; i++) {
      const t = this.allTasks[i];
      totalMin += t.targetMinutes;
      let type: 'uncompleted' | 'completed' | 'failed';
      if (t.completed) { type = 'completed'; doneCount++; }
      else if (t.started) { type = 'failed'; }
      else { type = 'uncompleted'; }

      const td: TaskViewData = { id: t.id, name: t.taskName, time: t.targetMinutes, subject: t.subject, type };
      if (!cache[t.subject]) cache[t.subject] = { uncompleted: [], completed: [], failed: [] };
      if (type === 'uncompleted') { cache[t.subject].uncompleted.push(td); allU.push(td); }
      else if (type === 'completed') { cache[t.subject].completed.push(td); allC.push(td); }
      else { cache[t.subject].failed.push(td); allF.push(td); }
    }

    cache['全部'] = { uncompleted: allU, completed: allC, failed: allF };
    this.subjectTaskCache = cache;
    this.totalTaskCount = this.allTasks.length;
    this.totalMinutes = totalMin;
    this.totalCompletedCount = doneCount;

    // 科目列表
    const list: string[] = ['全部'];
    for (let i = 0; i < this.allSubjects.length; i++) {
      if (!list.includes(this.allSubjects[i].name)) list.push(this.allSubjects[i].name);
    }
    this.subjectList = list;
    this.updateView();

    if (doneCount > 0 && doneCount === this.allTasks.length && !this.reportShownToday) {
      this.reportShownToday = true;
      this.showConfetti = true;
      setTimeout(() => { this.showReportShareDialog = true; this.generateReport(); }, 800);
    }
  }

  private updateView(): void {
    const g = this.subjectTaskCache[this.currentSubject];
    if (g) {
      this.cachedUncompleted = this.copyArray(g.uncompleted);
      this.cachedCompleted = this.copyArray(g.completed);
      this.cachedFailed = this.copyArray(g.failed);
    } else {
      this.cachedUncompleted = [];
      this.cachedCompleted = [];
      this.cachedFailed = [];
    }
  }

  // ==================== 科目导航 ====================

  onSubjectChange = (s: string): void => {
    if (this.currentSubject === s) return;
    this.currentSubject = s;
    this.updateView();
  };

  // ==================== 任务操作 ====================

  onStartTask = (task: TaskViewData): void => {
    router.pushUrl({
      url: 'pages/StudyPage',
      params: { task_id: task.id, subject: task.subject, task_name: task.name, target_minutes: task.time }
    });
  };

  onEditTask = (task: TaskViewData): void => {
    this.editTaskId = task.id; this.editTaskName = task.name; this.editTaskMinutes = task.time;
    this.showEditTaskDialog = true;
  };

  onDeleteTask = async (task: TaskViewData): Promise<void> => {
    AlertDialog.show({
      title: '移除任务',
      message: `确认将【${task.name}】从今日学习列表中移除？\n可在已有任务中重新添加。`,
      autoCancel: true,
      alignment: DialogAlignment.Center,
      buttons: [
        { value: '取消', fontColor: currentTheme.textSecondary, action: () => {} },
        {
          value: '移除', fontColor: currentTheme.warning,
          action: async () => {
            this.allTasks = this.allTasks.filter(t => t.id !== task.id);
            this.buildCache();
            try { await toggleTaskToday(task.id); } catch (e) {}
          }
        }
      ]
    });
  };

  // 刷新卡片
  async refreshCards(): Promise<void> {
    try {
      const token = await this.getToken();
      if (token) {
        await CardHelper.refreshAllCards(getContext(this), token);
        console.info('[Tasks] 卡片刷新成功');
      }
    } catch (err) {
      console.error('[Tasks] 卡片刷新失败:', JSON.stringify(err));
    }
  }

  onConfirmAddTask = async (name: string, minutes: number): Promise<void> => {
    this.showAddTaskDialog = false;
    try {
      const r = await addTask(this.addTaskSubject, name, minutes);
      if (r.success) {
        const result = await getTasks();
        if (result.code === 200) {
          this.allSubjects = result.data.all_subjects;
          this.allTasks = result.data.all_tasks;
          this.buildCache();
          // ⭐ 刷新卡片
          await this.refreshCards();
        }
      } else if (r.error) {
        if ((r.error as string).includes('升级 Pro')) {
          this.showProAdDialog = true;
        } else {
          AlertDialog.show({ message: r.error as string });
        }
      }
    } catch (e) {
      console.error('[Tasks] addTask error:', JSON.stringify(e));
    }
  };

  onPermanentDeleteTask = async (task: TaskItem): Promise<void> => {
    AlertDialog.show({
      title: '隐藏任务',
      message: `隐藏【${task.taskName}】后该任务将不在列表中显示，学习记录和统计保留。`,
      autoCancel: true,
      alignment: DialogAlignment.Center,
      buttons: [
        { value: '取消', fontColor: currentTheme.textSecondary, action: () => {} },
        {
          value: '隐藏', fontColor: '#FF9500',
          action: async () => {
            this.pickExistingTemplates = this.pickExistingTemplates.filter(t => t.id !== task.id);
            this.allTasks = this.allTasks.filter(t => t.id !== task.id);
            this.buildCache();

            try {
              const token = await this.getToken();
              const r = http.createHttp();
              await r.request(BASE_URL + '/api/task/' + task.id + '/archive', {
                method: http.RequestMethod.POST,
                header: { 'Authorization': 'Bearer ' + token }
              });
              r.destroy();
            } catch (e) {
              this.pickExistingTemplates.push(task);
            }
          }
        }
      ]
    });
  };

  onConfirmEditTask = async (name: string, minutes: number): Promise<void> => {
    this.showEditTaskDialog = false;

    // 1. 先本地更新
    const newTasks: TaskItem[] = [];
    for (let i = 0; i < this.allTasks.length; i++) {
      const t = this.allTasks[i];
      if (t.id === this.editTaskId) {
        newTasks.push({
          id: t.id,
          subject: t.subject,
          taskName: name,
          targetMinutes: minutes,
          completed: t.completed,
          started: t.started
        });
      } else {
        newTasks.push(t);
      }
    }
    this.allTasks = newTasks;
    this.buildCache();

    // 2. 异步发请求
    try {
      await updateTask(this.editTaskId, name, minutes);
      await this.refreshCards();
    } catch (e) {
      // 失败就重新拉数据恢复
      const result = await getTasks();
      if (result.code === 200) {
        this.allTasks = result.data.all_tasks;
        this.buildCache();
      }
    }
  };

  onAddExistingTask = async (): Promise<void> => {
    this.pickExistingSubject = this.currentSubject;
    try {
      const r = await getTaskTemplates();
      if (r.code === 200) {
        this.pickExistingTemplates = r.data.templates.filter((t: TaskItem) => t.subject === this.currentSubject);
      }
    } catch (e) {}
    this.showPickExistingDialog = true;
  };

  onConfirmPickExisting = async (ids: number[]): Promise<void> => {
    const existingIds: number[] = [];
    for (let i = 0; i < this.allTasks.length; i++) {
      existingIds.push(this.allTasks[i].id);
    }
    for (let i = 0; i < ids.length; i++) {
      if (existingIds.includes(ids[i])) {
        AlertDialog.show({
          title: '无法添加',
          message: '选中的任务已在当前列表中，不可重复添加',
          autoCancel: true,
          alignment: DialogAlignment.Center,
          buttons: [{ value: '知道了', fontColor: currentTheme.primary, action: () => {} }]
        });
        return;
      }
    }

    this.showPickExistingDialog = false;

    // 1. 本地先加
    const pickedTasks: TaskItem[] = [];
    for (let i = 0; i < ids.length; i++) {
      const t = this.pickExistingTemplates.find(t => t.id === ids[i]);
      if (t) pickedTasks.push(t);
    }
    this.allTasks = [...this.allTasks, ...pickedTasks];
    this.buildCache();

    // 2. 异步同步
    try {
      await selectTasksFromTemplate(ids);
      const result = await getTasks();
      if (result.code === 200) {
        this.allSubjects = result.data.all_subjects;
        this.allTasks = result.data.all_tasks;
        this.buildCache();
        await this.refreshCards();
      }
    } catch (e) {}
  };

  // ==================== 科目操作 ====================

  onRemoveSubject = async (subject: string): Promise<void> => {
    try {
      const r = await removeSubject(subject);
      if (r.success) { await this.loadData(); }
      else if (r.error) {
        AlertDialog.show({ message: r.error as string });
      }
    } catch (e) {}
  };

  onSelectPreset = async (name: string): Promise<void> => {
    this.showSubjectSheet = false;
    this.currentSubject = name;
    try { await addSubject(name); await this.loadData(); } catch (e) {}
  };

  onSelectCustom = (name: string): void => {
    this.showSubjectSheet = false;
    this.currentSubject = name;
  };

  onConfirmCustomSubject = async (): Promise<void> => {
    const name = this.customSubjectName.trim();
    if (!name) { AlertDialog.show({ message: '请输入科目名称' }); return; }
    this.showCustomSubjectDialog = false;
    this.currentSubject = name;
    try { await addSubject(name); await this.loadData(); } catch (e) {}
  };

  buildSubjectManageList(): SubjectData[] {
    const list: SubjectData[] = [];
    for (let i = 0; i < this.subjectList.length; i++) {
      const name = this.subjectList[i];
      if (name === '全部') continue;
      const found = this.allSubjects.find(s => s.name === name);
      // count = API 返回的总任务数
      const totalCount = found ? found.count : 0;
      list.push({
        name: name,
        count: totalCount,
        color: found ? found.color : '#7C8A9A',
        iconFile: found ? found.iconFile : 'default'
      });
    }
    return list;
  }

  // ==================== 报告分享 ====================

  async generateReport(): Promise<void> {
    try {
      const t = await this.getToken();
      const r = http.createHttp();
      const res = await r.request(BASE_URL + '/api/generate-report', {
        method: http.RequestMethod.GET, header: { 'Authorization': 'Bearer ' + t }
      });
      const j = JSON.parse(res.result as string) as Record<string, Object>;
      r.destroy();
      if (j.code === 200) {
        const url = ((j.data as Record<string, Object>).url as string) || '';
        this.reportFilePath = await this.downloadReport(url);
        this.reportImagePath = 'file://' + this.reportFilePath;
      }
    } catch (e) {}
  }

  async downloadReport(url: string): Promise<string> {
    const fp = getContext().cacheDir + '/report_' + Date.now() + '.png';
    const t = await this.getToken();
    const r = http.createHttp();
    const res = await r.request(BASE_URL + url, {
      method: http.RequestMethod.GET, header: { 'Authorization': 'Bearer ' + t },
      expectDataType: http.HttpDataType.ARRAY_BUFFER
    });
    const fd = res.result as ArrayBuffer;
    r.destroy();
    let file = fileIo.openSync(fp, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY);
    fileIo.writeSync(file.fd, fd);
    fileIo.closeSync(file.fd);
    return fp;
  }

  async shareReport(): Promise<void> {
    const u = fileUri.getUriFromPath(this.reportFilePath);
    const tid = utd.getUniformDataTypeByFilenameExtension('.png', utd.UniformDataType.IMAGE);
    const sd = new systemShare.SharedData({ utd: tid, uri: u, title: '喵喵伴学', description: '今日任务全部完成！' });
    const c = new systemShare.ShareController(sd);
    c.on('dismiss', () => { this.logShare(); });
    await c.show(getContext(this) as common.UIAbilityContext, { selectionMode: systemShare.SelectionMode.SINGLE });
  }

  async logShare(): Promise<void> {
    const t = await this.getToken();
    const r = http.createHttp();
    const res = await r.request(BASE_URL + '/api/log-share', {
      method: http.RequestMethod.POST,
      header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + t },
      extraData: JSON.stringify({ share_type: 'report' })
    });
    const j = JSON.parse(res.result as string) as Record<string, Object>;
    r.destroy();
    if (j.code === 200) {
      const data = j.data as Record<string, Object>;
      if ((data.is_new as boolean)) {
        promptAction.showToast({ message: '分享成功！今天第一次分享已记录', duration: 2000 });
        badgeChecker.check();
      } else {
        promptAction.showToast({ message: '今日已分享，请明天再来吧', duration: 2000 });
      }
    }
  }

  // ==================== Builder ====================

  @Builder CalendarSheet() { CalendarModal({ show: $showCalendarSheet, allTasks: this.allTasks }) }
  @Builder SubjectSheetBuilder() {
    SubjectSheet({ allSubjects: this.allSubjects, onSelectPreset: this.onSelectPreset, onSelectCustom: this.onSelectCustom, onDeleteCustom: (n: string) => {}, onOpenCustomInput: () => { this.showSubjectSheet = false; setTimeout(() => { this.customSubjectName = ''; this.showCustomSubjectDialog = true; }, 300); } })
  }
  @Builder SubjectManageBuilder() {
    SubjectManageSheet({
      subjects: this.buildSubjectManageList(),
      onRemove: this.onRemoveSubject,
      onClose: () => { this.showSubjectManageSheet = false; }
    })
  }

  build() {
    Stack() {
      Column() {
        if (this.isLoading) {
          Column() { LoadingProgress().width(48).height(48).color(currentTheme.primary) }.width('100%').height('100%').justifyContent(FlexAlign.Center)
        } else {
          TaskTitleBar({ onAddClick: () => { this.showSubjectSheet = true; }, onCalendarClick: () => { this.showCalendarSheet = true; } })
          TaskOverviewCard({ totalTaskCount: this.totalTaskCount, totalMinutes: this.totalMinutes, totalCompletedCount: this.totalCompletedCount })
          SubjectNavBar({ subjectList: this.subjectList, currentSubject: this.currentSubject, onSubjectChange: this.onSubjectChange, onEditSubject: () => { this.showSubjectManageSheet = true; } })

          Scroll() {
            Column({ space: 12 }) {
              Column() {
                if (this.cachedUncompleted.length === 0) {
                  Text('暂无未开始的任务').fontSize(14).fontColor(currentTheme.textSecondary).width('100%').textAlign(TextAlign.Center).padding(20)
                } else {
                  TaskListView({ tasks: this.cachedUncompleted, showStartButton: true, onStartTask: this.onStartTask, onEditTask: this.onEditTask, onDeleteTask: this.onDeleteTask })
                }
                if (this.currentSubject !== '全部') {
                  Row({ space: 8 }) {
                    Text('＋ 已有任务').fontSize(14).fontWeight(500).fontColor(currentTheme.primaryActive).textAlign(TextAlign.Center).layoutWeight(1).padding(12).backgroundColor(currentTheme.glassLight).borderRadius(10).onClick(() => { this.onAddExistingTask() })
                    Text('＋ 新建任务').fontSize(14).fontWeight(500).fontColor(currentTheme.primaryActive).textAlign(TextAlign.Center).layoutWeight(1).padding(12).backgroundColor(currentTheme.glassLight).borderRadius(10).onClick(() => { this.addTaskSubject = this.currentSubject; this.showAddTaskDialog = true; })
                  }.width('100%').margin({ top: 8 })
                }
              }.width('92%').padding(14).backgroundColor(currentTheme.glassMedium).borderRadius(currentTheme.radiusLarge).alignSelf(ItemAlign.Center)

              // 已完成
              Row() {
                Text('已完成').fontSize(14).fontColor(currentTheme.textPrimary)
                Text(this.cachedCompleted.length.toString()).fontSize(22).fontWeight(FontWeight.Bold).fontColor(currentTheme.success).margin({ left: 6, right: 6 })
                Text('个').fontSize(14).fontColor(currentTheme.textPrimary)
              }.width('92%').padding({ left: 16, top: 8, bottom: 8 }).justifyContent(FlexAlign.Center)
              Column() {
                if (this.cachedCompleted.length === 0) Text('暂无已完成任务').fontSize(14).fontColor(currentTheme.textSecondary).width('100%').textAlign(TextAlign.Center).padding(20)
                else TaskListView({ tasks: this.cachedCompleted, showStartButton: false, showSwipeActions: false, onEditTask: this.onEditTask, onDeleteTask: this.onDeleteTask })
              }.width('92%').padding(14).backgroundColor(currentTheme.glassMedium).borderRadius(currentTheme.radiusLarge).alignSelf(ItemAlign.Center)

              // 失败
              Row() {
                Text('失败').fontSize(14).fontColor(currentTheme.textPrimary)
                Text(this.cachedFailed.length.toString()).fontSize(22).fontWeight(FontWeight.Bold).fontColor(currentTheme.danger).margin({ left: 6, right: 6 })
                Text('个').fontSize(14).fontColor(currentTheme.textPrimary)
              }.width('92%').padding({ left: 16, top: 8, bottom: 8 }).justifyContent(FlexAlign.Center)
              Column() {
                if (this.cachedFailed.length === 0) Text('暂无失败任务').fontSize(14).fontColor(currentTheme.textSecondary).width('100%').textAlign(TextAlign.Center).padding(20)
                else TaskListView({ tasks: this.cachedFailed, showStartButton: false, showSwipeActions: false, onEditTask: this.onEditTask, onDeleteTask: this.onDeleteTask })
              }.width('92%').padding(14).backgroundColor(currentTheme.glassMedium).borderRadius(currentTheme.radiusLarge).alignSelf(ItemAlign.Center)

              Row().width('100%').height(20)
            }.width('100%')
          }.width('100%').layoutWeight(1).scrollBar(BarState.Off)
        }
      }
      .width('100%').height('100%')
      .linearGradient({ direction: GradientDirection.Top, colors: [[currentTheme.bgPrimary, 0], [currentTheme.bgSecondary, 0.5], [currentTheme.bgTertiary, 1]] })
      .padding({ top: 20 })

      ConfettiOverlay({ show: this.showConfetti })

      if (this.showAddTaskDialog) AddTaskDialog({ subject: this.addTaskSubject, subjectIcon: this.getSubjectIcon(this.addTaskSubject), onConfirm: this.onConfirmAddTask, onCancel: () => { this.showAddTaskDialog = false } })
      if (this.showEditTaskDialog) EditTaskDialog({ taskName: this.editTaskName, taskMinutes: this.editTaskMinutes, onConfirm: this.onConfirmEditTask, onCancel: () => { this.showEditTaskDialog = false } })
      if (this.showPickExistingDialog) PickExistingDialog({
        subject: this.pickExistingSubject,
        subjectIcon: this.getSubjectIcon(this.pickExistingSubject),
        templates: this.pickExistingTemplates,
        onConfirm: this.onConfirmPickExisting,
        onCancel: () => { this.showPickExistingDialog = false },
        onDelete: this.onPermanentDeleteTask
      })
      if (this.showCustomSubjectDialog) {
        Column() {
          Column() {
            Text('自定义科目').fontSize(18).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 16 })
            TextInput({ placeholder: '请输入科目名称', text: this.customSubjectName }).fontColor(currentTheme.textPrimary).placeholderColor(currentTheme.textTertiary).onChange((v: string) => { this.customSubjectName = v }).width('100%').height(40).margin({ bottom: 20 }).backgroundColor(currentTheme.bgCircle).borderRadius(8)
            Row() {
              Button('取消').fontColor(currentTheme.textSecondary).backgroundColor(currentTheme.bgCircle).layoutWeight(1).height(46).onClick(() => { this.showCustomSubjectDialog = false })
              Button('确定').fontColor('#FFFFFF').backgroundColor(currentTheme.primaryActive).layoutWeight(1).height(46).margin({ left: 12 }).onClick(() => { this.onConfirmCustomSubject() })
            }.width('100%')
          }.width('80%').padding(24).backgroundColor(currentTheme.surfaceFloating).borderRadius(currentTheme.radiusLarge)
        }.width('100%').height('100%').justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center).backgroundColor('rgba(0,0,0,0.3)').onClick(() => { this.showCustomSubjectDialog = false })
      }
      if (this.showProAdDialog) {
        Column() {
          Column() {
            Image($rawfile('14_propage/pro_ad_tasks.png')).width('100%').objectFit(ImageFit.Contain).borderRadius(16).margin({ bottom: 16 })
            Row({ space: 12 }) {
              Button('取消').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle).fontColor(currentTheme.textSecondary).borderRadius(12).onClick(() => { this.showProAdDialog = false })
              Button('升级 Pro').layoutWeight(1).height(44).backgroundColor(currentTheme.primaryActive).fontColor('#FFFFFF').borderRadius(12).onClick(() => { this.showProAdDialog = false; router.pushUrl({ url: 'pages/ProPage' }) })
            }.width('100%')
          }.width('86%').padding(22).backgroundColor(currentTheme.surfaceFloating).borderRadius(currentTheme.radiusLarge)
        }.width('100%').height('100%').justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center).backgroundColor('rgba(0,0,0,0.3)').onClick(() => { this.showProAdDialog = false })
      }
      if (this.showReportShareDialog) {
        Column() {
          Column() {
            if (this.reportImagePath !== '') {
              Image(this.reportImagePath).width('100%').objectFit(ImageFit.Contain).borderRadius(12).margin({ bottom: 16 })
            } else {
              LoadingProgress().width(40).height(40).color(currentTheme.primary)
            }
            Row({ space: 12 }) {
              Button('返回任务').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary).borderRadius(12)
                .onClick(() => { this.showReportShareDialog = false; })
              Button('📤 分享报告').layoutWeight(1).height(44).backgroundColor(currentTheme.primaryActive)
                .fontColor('#FFFFFF').borderRadius(12).enabled(this.reportImagePath !== '')
                .onClick(() => { this.shareReport(); })
            }.width('100%')
          }.width('86%').padding(22)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor('rgba(0,0,0,0.3)').backdropBlur(12)
      }
      if (this.showReportShareDialog) {
        Column() {
          Column() {
            if (this.reportImagePath) Image(this.reportImagePath).width('100%').objectFit(ImageFit.Contain).borderRadius(12).margin({ bottom: 16 })
            else Column() { LoadingProgress().width(40).height(40).color(currentTheme.primary); Text('生成中...').fontSize(13).fontColor(currentTheme.textSecondary).margin({ top: 8 }) }.width('100%').padding(30)
            Row({ space: 12 }) {
              Button('返回').layoutWeight(1).height(44).backgroundColor(currentTheme.bgCircle).fontColor(currentTheme.textSecondary).borderRadius(12).onClick(() => { this.showReportShareDialog = false })
              Button('📤 分享').layoutWeight(1).height(44).backgroundColor(currentTheme.primaryActive).fontColor('#FFFFFF').borderRadius(12).enabled(!!this.reportImagePath).onClick(() => { this.shareReport() })
            }.width('100%')
          }.width('86%').padding(22).backgroundColor(currentTheme.surfaceFloating).borderRadius(currentTheme.radiusLarge)
        }.width('100%').height('100%').justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center).backgroundColor('rgba(0,0,0,0.3)').onClick(() => { this.showReportShareDialog = false })
      }

      Row().width(0).height(0).bindSheet($$this.showCalendarSheet, this.CalendarSheet, { height: 510, showClose: false, onDisappear: () => { this.showCalendarSheet = false } })
      Row().width(0).height(0).bindSheet($$this.showSubjectSheet, this.SubjectSheetBuilder, { height: 500, showClose: false, onDisappear: () => { this.showSubjectSheet = false } })
      Row().width(0).height(0).bindSheet($$this.showSubjectManageSheet, this.SubjectManageBuilder, { height: 460, showClose: false, onDisappear: () => { this.showSubjectManageSheet = false } })
    }.width('100%').height('100%')
  }
}