// ====== 基础实体 ======
export interface UserInfo {
  id: number;
  username: string;
  nickname: string;
  avatar: string;
  gender: string;
  grade: string;
  points: number;
  is_vip?: boolean;
  vip_expire_at?: string | null;
  parent_id?: number;
}

export interface CatInfo {
  name: string;
  mood: number;      // 心情值，替代原来的 health
  hunger: number;    // 饱腹值
  affection: number; // 亲密度
  level: number;
  exp: number;
}

export interface RecommendTask {
  id: number;
  subject: string;
  task_name: string;
  target_minutes: number;
  icon: string;
  icon_file: string;
}

export interface ItemInfo {
  item_name: string;
  icon: string;
  quantity: number;
  item_type: string;
}

export interface TodayInfo {
  hours: number;
  done_count: number;
  streak_days: number;
  already_checked: boolean;
}

export interface YesterdayInfo {
  hours: number;
  done_count: number;
  streak_days: number;
}

interface TodayData {
  hours: number;
  done_count: number;
  streak_days: number;
  already_checked: boolean;
}

// ====== 嵌套对象提取 ======
export interface HomeDataPayload {
  user: UserInfo;
  cat: CatInfo;
  today: TodayInfo;
  yesterday?: YesterdayInfo;    // ← 新增这一行
  recommended_tasks: RecommendTask[];
  items: ItemInfo[];
  achieved_badge_ids: number[];  // 建议统一为 number[]
}

export interface LoginDataPayload {
  token: string;
  user: UserInfo;
}

export interface SubjectStat {
  name: string;
  icon: string;
  hours: number;
  completion_rate: number;
  done_count: number;
  total_count: number;
}

export interface DailyData {
  date_label: string;
  tasks: number;
}

export interface TaskStat {
  task_name: string;
  qualified_count: number;
  total: number;
  rate: number;
  avg_time: string;
  min_time: string;
}

export interface FeaturedBadge {
  id: string;
  name: string;
  icon: string;
  desc: string;
  achieved: boolean;
}

export interface AchievementPayload {
  total_hours: number;
  total_tasks: number;
  total_checkin_days: number;
  total_items: number;
  subject_stats: SubjectStat[];
  daily_data: DailyData[];
  y_ticks: number[];
  y_max: number;
  top3_tasks: TaskStat[];
  all_task_stats: TaskStat[];
  featured_badges: FeaturedBadge[];
}

export interface BadgeInfo {
  id: string;
  name: string;
  icon: string;
  desc: string;
  category: string;
  achieved: boolean;
  earned_date: string;
}

export interface BadgesPayload {
  badges: BadgeInfo[];
  earned_count: number;
  total_count: number;
}

export interface TaskItem {
  id: number;
  subject: string;
  taskName: string;
  targetMinutes: number;
  completed: boolean;
}

export interface SubjectEntry {
  name: string;
  count: number;
  color: string;
  iconFile: string;
}

export interface TasksPayload {
  all_subjects: SubjectEntry[];
  all_tasks: TaskItem[];
  subject_colors: Record<string, string>;
  icon_filename: Record<string, string>;
}

// ====== 顶层 API 响应 ======
export interface HomeResponse {
  code: number;
  data: HomeDataPayload;
}

export interface LoginResponse {
  code: number;
  message: string;
  data: LoginDataPayload;
}

// 新增 NewBadge 接口
export interface NewBadge {
  id: string;
  name: string;
  icon: string;
  desc: string;
}

// 修改 CheckinResponse 接口
export interface CheckinResponse {
  success: boolean;
  loot_name: string;
  is_rare: boolean;
  mood_gain: number;
  achieved_badge_ids: number[];
  new_badge?: NewBadge | null;   // 使用接口替代对象字面量
}

export interface CompleteStudyResponse {
  success: boolean;
  points_earned: number;
  loot_name: string;
  is_rare: boolean;
  mood_earned: number;
  cat_level: number;
  cat_exp: number;
  cat_health: number;
  cat_hunger: number;
  cat_affection: number;
  leveled_up: boolean;
  achieved_badge_ids: number[];  // 建议统一为 number[]
  message: string;
}

export interface TasksResponse {
  code: number;
  data: TasksPayload;
}

export interface AchievementResponse {
  code: number;
  data: AchievementPayload;
}

export interface BadgesResponse {
  code: number;
  data: BadgesPayload;
}

export interface GeneralSuccessResponse {
  success: boolean;
  error?: string;
}


export interface UseItemResponse {
  success: boolean;
  effect_image: string;
  mood_text: string;
  cat_health: number;
  cat_hunger: number;
  cat_affection: number;
  items: ItemInfo[];
  error?: string;
}