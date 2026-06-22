// ItemConfig.ets
// 道具配置中心 —— 新增道具只需改这个文件

export function getItemRarityText(rarity: string): string {
  const map: Record<string, string> = {
    'common': '普通',
    'rare': '稀有',
    'epic': '史诗',
    'legendary': '传说',
  };
  return map[rarity] || '普通';
}

export function getGlowImage(rarity: string): string {
  const map: Record<string, string> = {
    'common': 'glow_common.png',
    'rare': 'glow_rare.png',
    'epic': 'glow_epic.png',
    'legendary': 'glow_legendary.png',
  };
  return map[rarity] || 'glow_common.png';
}

export function getItemImage(itemName: string): string {
  const map: Record<string, string> = {
    '小鱼干': 'dried_fish.png',
    '猫粮': 'cat_food.png',
    '猫罐头': 'cat_food_can.png',
    '牛奶': 'milk.png',
    '烧鸡': 'chicken.png',
    '三文鱼': 'salmon.png',
    '毛线球': 'yarn_ball.png',
    '纸箱': 'cardboard_box.png',
    '逗猫棒': 'cat_teaser.png',
    '激光笔': 'laser_pointer.png',
    '猫爬架': 'cat_tree.png',
    '老鼠玩具': 'mouse_toy.png',
    '梳毛刷': 'brush.png',
    '骑行兜风': 'cycling.png',
    '徒步': 'hiking.png',
    '体检': 'checkup.png',
    '旅行': 'travel.png',
    '猫薄荷': 'catnip.png',
    '小猫派对': 'invitation.png',
    '自动喂食器': 'auto_feeder.png',
    '金枪鱼': 'tuna.png',
    '豪华猫窝': 'luxury_bed.png',
  };
  return map[itemName] || 'default.png';
}

export function getItemEffect(itemName: string): string {
  const map: Record<string, string> = {
    '小鱼干': '饱腹值 +2',
    '猫粮': '饱腹值 +2',
    '猫罐头': '饱腹值 +3',
    '牛奶': '饱腹值 +2',
    '烧鸡': '饱腹值 +4',
    '三文鱼': '饱腹值 +6',
    '毛线球': '心情值 +1',
    '纸箱': '心情值 +2',
    '逗猫棒': '心情值 +2',
    '激光笔': '心情值 +4',
    '猫爬架': '心情值 +3',
    '老鼠玩具': '心情值 +5',
    '梳毛刷': '亲密度 +2',
    '骑行兜风': '亲密度 +2',
    '徒步': '亲密度 +4',
    '体检': '亲密度 +3',
    '旅行': '亲密度 +6',
    '猫薄荷': '亲密度 +6',
    '小猫派对': '心情值 +20',
    '自动喂食器': '亲密度 +20',
    '金枪鱼': '饱腹值 +20',
    '豪华猫窝': '全属性 +10',
  };
  return map[itemName] || '未知效果';
}