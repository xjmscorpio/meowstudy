// services/TaskService.ets

import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { BASE_URL } from '../common/Constants';

export interface TaskItem {
  id: number;
  subject: string;
  taskName: string;
  targetMinutes: number;
  completed: boolean;
  started: boolean;
}

export interface SubjectData {
  name: string;
  count: number;
  color: string;
  iconFile: string;
}

export interface TaskResponse {
  code: number;
  data: TaskResponseData;
}

export interface TaskResponseData {
  all_subjects: SubjectData[];
  all_tasks: TaskItem[];
}

export interface TaskTemplatesResponse {
  code: number;
  data: TaskTemplatesData;
}

export interface TaskTemplatesData {
  templates: TaskItem[];
}

async function getToken(): Promise<string> {
  try {
    let prefs = await preferences.getPreferences(getContext(), 'user_info');
    return await prefs.get('token', '') as string;
  } catch (err) { return ''; }
}

export async function getTasks(): Promise<TaskResponse> {
  let token = await getToken();
  let r = http.createHttp();
  let res = await r.request(BASE_URL + '/api/tasks', {
    method: http.RequestMethod.GET, header: { 'Authorization': 'Bearer ' + token }
  });
  let result = JSON.parse(res.result as string) as TaskResponse;
  r.destroy();
  return result;
}

export async function addTask(subject: string, taskName: string, targetMinutes: number): Promise<Record<string, Object>> {
  let token = await getToken();
  let body = `subject=${encodeURIComponent(subject)}&task_name=${encodeURIComponent(taskName)}&target_minutes=${targetMinutes}&icon=📖`;
  let r = http.createHttp();
  let res = await r.request(BASE_URL + '/api/task', {
    method: http.RequestMethod.POST,
    header: { 'Content-Type': 'application/x-www-form-urlencoded', 'Authorization': 'Bearer ' + token },
    extraData: body
  });
  let result = JSON.parse(res.result as string) as Record<string, Object>;
  r.destroy();
  return result;
}

export async function updateTask(taskId: number, taskName: string, targetMinutes: number): Promise<Record<string, Object>> {
  let token = await getToken();
  let body = `task_name=${encodeURIComponent(taskName)}&target_minutes=${targetMinutes}`;
  let r = http.createHttp();
  let res = await r.request(BASE_URL + '/api/task/' + taskId + '/update', {
    method: http.RequestMethod.POST,
    header: { 'Content-Type': 'application/x-www-form-urlencoded', 'Authorization': 'Bearer ' + token },
    extraData: body
  });
  let result = JSON.parse(res.result as string) as Record<string, Object>;
  r.destroy();
  return result;
}

export async function toggleTaskToday(taskId: number): Promise<void> {
  let token = await getToken();
  let r = http.createHttp();
  await r.request(BASE_URL + '/api/task/' + taskId + '/toggle-today', {
    method: http.RequestMethod.POST, header: { 'Authorization': 'Bearer ' + token }
  });
  r.destroy();
}

export async function getTaskTemplates(): Promise<TaskTemplatesResponse> {
  let token = await getToken();
  let r = http.createHttp();
  let res = await r.request(BASE_URL + '/api/task-templates', {
    method: http.RequestMethod.GET, header: { 'Authorization': 'Bearer ' + token }
  });
  let result = JSON.parse(res.result as string) as TaskTemplatesResponse;
  r.destroy();
  return result;
}

export async function selectTasksFromTemplate(taskIds: number[]): Promise<void> {
  let token = await getToken();
  let r = http.createHttp();
  await r.request(BASE_URL + '/api/task-select-today', {
    method: http.RequestMethod.POST,
    header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
    extraData: JSON.stringify({ task_ids: taskIds })
  });
  r.destroy();
}

export async function addSubject(subject: string): Promise<void> {
  let token = await getToken();
  let r = http.createHttp();
  await r.request(BASE_URL + '/api/subject/add', {
    method: http.RequestMethod.POST,
    header: { 'Content-Type': 'application/x-www-form-urlencoded', 'Authorization': 'Bearer ' + token },
    extraData: 'subject=' + encodeURIComponent(subject)
  });
  r.destroy();
}

export async function removeSubject(subject: string): Promise<Record<string, Object>> {
  let token = await getToken();
  let r = http.createHttp();
  let res = await r.request(BASE_URL + '/api/subject/' + encodeURIComponent(subject) + '/remove', {
    method: http.RequestMethod.POST, header: { 'Authorization': 'Bearer ' + token }
  });
  let result = JSON.parse(res.result as string) as Record<string, Object>;
  r.destroy();
  return result;
}