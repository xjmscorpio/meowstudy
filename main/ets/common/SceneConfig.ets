// SceneConfig.ets
export interface SceneItem {
  id: string;
  image: string;
  propName: string;
}

export const SCENE_LIST: SceneItem[] = [
  // 默认场景
  { id: 'welcome', image: '2_home/scene/welcome.png', propName: '' },

  // ==================== 食品类 ====================
  { id: 'dried_fish',   image: '2_home/scene/dried_fish.png',   propName: '小鱼干' },
  { id: 'cat_food',     image: '2_home/scene/cat_food.png',     propName: '猫粮' },
  { id: 'cat_food_can', image: '2_home/scene/cat_food_can.png', propName: '猫罐头' },
  { id: 'milk',         image: '2_home/scene/milk.png',         propName: '牛奶' },
  { id: 'chicken',      image: '2_home/scene/chicken.png',      propName: '烧鸡' },
  { id: 'salmon',       image: '2_home/scene/salmon.png',       propName: '三文鱼' },

  // ==================== 玩具类 ====================
  { id: 'yarn_ball',      image: '2_home/scene/yarn_ball.png',      propName: '毛线球' },
  { id: 'cardboard_box',  image: '2_home/scene/cardboard_box.png',  propName: '纸箱' },
  { id: 'cat_teaser',     image: '2_home/scene/cat_teaser.png',     propName: '逗猫棒' },
  { id: 'laser_pointer',  image: '2_home/scene/laser_pointer.png',  propName: '激光笔' },
  { id: 'cat_tree',       image: '2_home/scene/cat_tree.png',       propName: '猫爬架' },
  { id: 'mouse_toy',      image: '2_home/scene/mouse_toy.png',      propName: '老鼠玩具' },

  // ==================== 关爱类 ====================
  { id: 'brush',       image: '2_home/scene/brush.png',       propName: '梳毛刷' },
  { id: 'cycling',     image: '2_home/scene/cycling.png',     propName: '骑行兜风' },
  { id: 'hiking',      image: '2_home/scene/hiking.png',      propName: '徒步' },
  { id: 'checkup',     image: '2_home/scene/checkup.png',     propName: '体检' },
  { id: 'travel',      image: '2_home/scene/travel.png',      propName: '旅行' },
  { id: 'catnip',      image: '2_home/scene/catnip.png',      propName: '猫薄荷' },

  // ==================== 特殊类 ====================
  { id: 'invitation',  image: '2_home/scene/invitation.png',  propName: '小猫派对' },
  { id: 'auto_feeder', image: '2_home/scene/auto_feeder.png', propName: '自动喂食器' },
  { id: 'tuna',        image: '2_home/scene/tuna.png',        propName: '金枪鱼' },
  { id: 'luxury_bed',  image: '2_home/scene/luxury_bed.png',  propName: '豪华猫窝' },
];