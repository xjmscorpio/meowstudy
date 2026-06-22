// pages/ShopPage.ets
// 喵喵集市页面

import { router } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { currentTheme } from '../common/AppTheme';
import { BASE_URL, formatCount } from '../common/Constants';
import { getItemImage, getItemRarityText } from '../common/ItemConfig';
import { soundManager } from '../common/SoundManager';

interface ShopItemData {
  name: string;
  type: string;
  icon: string;
  rarity: string;
  effect: number;
  price: number;
}

interface ShopResponse {
  code: number;
  data: ShopData;
}

interface ShopData {
  coins: number;
  items: ShopItemData[];
}

interface BuyResponse {
  code: number;
  message: string;
  coins_after: number;
  price: number;
}

@Entry
@Component
struct ShopPage {
  @State coins: number = 0;
  @State shopItems: ShopItemData[] = [];
  @State isLoading: boolean = true;
  @State selectedItem: ShopItemData | null = null;
  @State showBuyConfirm: boolean = false;
  @State closeIconRotate: number = 0;


  async aboutToAppear(): Promise<void> {
    await this.loadShop();
    this.startCloseIconAnimation();  // 加这行
  }

  startCloseIconAnimation(): void {
    let direction: number = 1;
    setInterval(() => {
      animateTo({ duration: 1500, curve: Curve.EaseInOut }, () => {
        this.closeIconRotate = direction * 12;
        direction *= -1;
      });
    }, 1800);
  }


  async getToken(): Promise<string> {
    try {
      const prefs: preferences.Preferences = await preferences.getPreferences(getContext(), 'user_info');
      const token: string = await prefs.get('token', '') as string;
      return token;
    } catch (err) {
      return '';
    }
  }

  async loadShop(): Promise<void> {
    this.isLoading = true;
    try {
      const token: string = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(BASE_URL + '/api/shop', {
        method: http.RequestMethod.GET,
        header: { 'Authorization': 'Bearer ' + token }
      });
      const result: ShopResponse = JSON.parse(res.result as string) as ShopResponse;
      httpRequest.destroy();

      if (result.code === 200 && result.data) {
        const data: ShopData = result.data;
        this.coins = data.coins;
        console.info('[Shop] coins:', data.coins);
        this.shopItems = data.items;
      }
    } catch (err) {
      const error: Error = err as Error;
      console.error('[Shop] 加载商店失败:', error.message);
    } finally {
      this.isLoading = false;
    }
  }

  async buyItem(item: ShopItemData): Promise<void> {
    try {
      const token: string = await this.getToken();
      const httpRequest = http.createHttp();
      const body: string = JSON.stringify({ item_name: item.name });
      const res = await httpRequest.request(BASE_URL + '/api/shop/buy', {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + token
        },
        extraData: body
      });
      const result: BuyResponse = JSON.parse(res.result as string) as BuyResponse;
      httpRequest.destroy();

      if (result.code === 200) {
        this.coins = result.coins_after;
        soundManager.playTaskComplete();
        AlertDialog.show({
          message: '成功购买【' + item.name + '】',
          alignment: DialogAlignment.Center,
          buttons: [{
            value: '好的',
            fontColor: currentTheme.primaryActive,
            action: () => {}
          }]
        });
      } else {
        AlertDialog.show({
          message: result.message,
          alignment: DialogAlignment.Center,
          buttons: [{
            value: '确定',
            fontColor: currentTheme.primaryActive,
            action: () => {}
          }]
        });
      }
    } catch (err) {
      const error: Error = err as Error;
      console.error('[Shop] 购买失败:', error.message);
      AlertDialog.show({ message: '网络错误，请重试' });
    }
  }

  getTypeLabel(type: string): string {
    const labelMap: Record<string, string> = {
      'food': '食物',
      'toy': '玩具',
      'care': '关怀',
      'special': '特殊'
    };
    return labelMap[type] || type;
  }

  getRarityTagColor(rarity: string): string {
    const colorMap: Record<string, string> = {
      'epic': '#7C3AED',
      'rare': '#2563EB',
      'common': '#6B7280'
    };
    return colorMap[rarity] || '#6B7280';
  }

  getItemEffectText(item: ShopItemData): string {
    const typeEffects: Record<string, string> = {
      'food': '增加饱腹值',
      'toy': '增加心情值',
      'care': '增加亲密度',
      'special': '强力效果'
    };
    const base: string = typeEffects[item.type] || '使用效果';
    if (item.effect && item.effect > 0) {
      return base + ' +' + item.effect;
    }
    return base;
  }

  build() {
    Stack() {
      Column() {
        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(48).height(48)
              .color(currentTheme.primary)
          }
          .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
        } else {
          Scroll() {
            Column() {
              // shop_1 — 关闭按钮叠在右上角，喵币叠在中间靠下
              Stack() {
                Image($rawfile('15_shop/shop_1.png'))
                  .width('100%').objectFit(ImageFit.Contain)

                Text(formatCount(this.coins))
                  .fontSize(20).fontWeight(FontWeight.Bold)
                  .fontColor('#4A3728')
                  .position({ x: '50%', y: '23%' })
                  .translate({ x: '-50%', y: 0 })
                Image($rawfile('15_shop/closed.png'))
                  .width(44).objectFit(ImageFit.Contain)
                  .position({ x: '100%', y: 12 })
                  .translate({ x: -56, y: 12 })
                  .rotate({
                    angle: this.closeIconRotate,
                    centerX: '64%',
                    centerY: '0%'
                  })
                  .onClick(() => { router.back(); })
              }

              // 货架1（shop_2）
              Stack({ alignContent: Alignment.Bottom }) {
                Image($rawfile('15_shop/shop_2.png'))
                  .width('100%').objectFit(ImageFit.Contain)
                Row({ space: 50 }) {
                  ForEach(this.shopItems.slice(0, 2), (item: ShopItemData) => {
                    Column({ space: 4 }) {
                      Stack({ alignContent: Alignment.Bottom }) {
                        Image($rawfile('6_items/' + getItemImage(item.name)))
                          .width(90).objectFit(ImageFit.Contain)
                          // .position({ x: '50%', y: 10 })
                          // .translate({ x: '-50%', y: 0 })
                        Row().height(30).width(60)
                      }
                      .width(60).height(90)
                      Button() {
                        Row({ space: 2 }) {
                          Image($rawfile('13_common/coin.png'))
                            .width(10).height(10).objectFit(ImageFit.Contain)
                          Text(item.price.toString())
                            .fontSize(12).fontWeight(FontWeight.Medium)
                        }
                      }
                      .height(26).width(70)
                      .backgroundColor(this.coins >= item.price ? '#FFF5E6' : '#E8E8E8')
                      .fontColor(this.coins >= item.price ? '#8B6914' : '#B0B0B0')
                      .borderRadius(13)
                      .enabled(this.coins >= item.price)
                      .onClick(() => {
                        if (this.coins >= item.price) {
                          this.selectedItem = item;
                          this.showBuyConfirm = true;
                        }
                      })
                    }
                    .alignItems(HorizontalAlign.Center)
                  })
                }
                .backgroundColor(Color.Transparent)
              }
              .width('100%').alignSelf(ItemAlign.Center)

              // 货架2（shop_3）
              Stack({ alignContent: Alignment.Bottom }) {
                Image($rawfile('15_shop/shop_3.png'))
                  .width('100%').objectFit(ImageFit.Contain)
                Row({ space: 50 }) {
                  ForEach(this.shopItems.slice(2, 4), (item: ShopItemData) => {
                    Column({ space: 4 }) {
                      Stack({ alignContent: Alignment.Bottom }) {
                        Image($rawfile('6_items/' + getItemImage(item.name)))
                          .width(90).objectFit(ImageFit.Contain)
                          // .position({ x: '50%', y: 10 })
                          // .translate({ x: '-50%', y: 0 })
                        Row().height(30).width(60)
                      }
                      .width(60).height(90)
                      Button() {
                        Row({ space: 2 }) {
                          Image($rawfile('13_common/coin.png'))
                            .width(10).height(10).objectFit(ImageFit.Contain)
                          Text(item.price.toString())
                            .fontSize(12).fontWeight(FontWeight.Medium)
                        }
                      }
                      .height(26).width(70)
                      .backgroundColor(this.coins >= item.price ? '#FFF5E6' : '#E8E8E8')
                      .fontColor(this.coins >= item.price ? '#8B6914' : '#B0B0B0')
                      .borderRadius(13)
                      .enabled(this.coins >= item.price)
                      .onClick(() => {
                        if (this.coins >= item.price) {
                          this.selectedItem = item;
                          this.showBuyConfirm = true;
                        }
                      })
                    }
                    .alignItems(HorizontalAlign.Center)
                  })
                }
                .backgroundColor(Color.Transparent)
              }
              .width('100%').alignSelf(ItemAlign.Center)

              // 货架3（shop_4）
              Stack({ alignContent: Alignment.Bottom }) {
                Image($rawfile('15_shop/shop_4.png'))
                  .width('100%').objectFit(ImageFit.Contain)
                Row({ space: 50 }) {
                  ForEach(this.shopItems.slice(4, 6), (item: ShopItemData) => {
                    Column({ space: 4 }) {
                      Stack({ alignContent: Alignment.Bottom }) {
                        Image($rawfile('6_items/' + getItemImage(item.name)))
                          .width(90).objectFit(ImageFit.Contain)
                          // .position({ x: '50%', y: 10 })
                          // .translate({ x: '-50%', y: 0 })
                        Row().height(30).width(60)
                      }
                      .width(60).height(90)
                      Button() {
                        Row({ space: 2 }) {
                          Image($rawfile('13_common/coin.png'))
                            .width(10).height(10).objectFit(ImageFit.Contain)
                          Text(item.price.toString())
                            .fontSize(12).fontWeight(FontWeight.Medium)
                        }
                      }
                      .height(26).width(70)
                      .backgroundColor(this.coins >= item.price ? '#FFF5E6' : '#E8E8E8')
                      .fontColor(this.coins >= item.price ? '#8B6914' : '#B0B0B0')
                      .borderRadius(13)
                      .enabled(this.coins >= item.price)
                      .onClick(() => {
                        if (this.coins >= item.price) {
                          this.selectedItem = item;
                          this.showBuyConfirm = true;
                        }
                      })
                    }
                    .alignItems(HorizontalAlign.Center)
                  })
                }
                .backgroundColor(Color.Transparent)
              }
              .width('100%').alignSelf(ItemAlign.Center)

              // 底部图
              Image($rawfile('15_shop/shop_5.png'))
                .width('100%').objectFit(ImageFit.Contain)
                .margin({ top: -1 })
            }
            .width('100%').alignItems(HorizontalAlign.Center)
          }
          .layoutWeight(1).scrollBar(BarState.Off)
        }
      }
      .width('100%').height('100%')

      // 购买确认弹窗
      if (this.showBuyConfirm && this.selectedItem !== null) {
        Column() {
          Column() {
            Text('确认购买')
              .fontSize(18).fontWeight(FontWeight.Bold)
              .fontColor(currentTheme.textPrimary)
              .margin({ bottom: 20 })

            Image($rawfile('6_items/' + getItemImage(this.selectedItem!.name)))
              .width(80).height(80).objectFit(ImageFit.Contain)
              .margin({ bottom: 14 })

            Text('功效：' + this.getItemEffectText(this.selectedItem!))
              .fontSize(13).fontColor(currentTheme.textSecondary)
              .margin({ top: 4, bottom: 12 })

            Text(this.selectedItem!.name)
              .fontSize(18).fontWeight(FontWeight.Medium)
              .fontColor(currentTheme.textPrimary)
              .margin({ bottom: 6 })

            Row({ space: 8 }) {
              Text(getItemRarityText(this.selectedItem!.rarity))
                .fontSize(11).fontColor('#FFFFFF')
                .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                .backgroundColor(this.getRarityTagColor(this.selectedItem!.rarity))
                .borderRadius(6)
              Text(this.getTypeLabel(this.selectedItem!.type))
                .fontSize(12).fontColor(currentTheme.textSecondary)
            }.margin({ bottom: 18 })

            Row({ space: 8 }) {
              Text('价格：').fontSize(15).fontColor(currentTheme.textSecondary)
              Image($rawfile('13_common/coin.png'))
                .width(20).height(20).objectFit(ImageFit.Contain)
              Text(this.selectedItem!.price.toString())
                .fontSize(20).fontWeight(FontWeight.Bold)
                .fontColor(currentTheme.primaryActive)
            }.margin({ bottom: 20 })

            Divider()
              .strokeWidth(0.5).color(currentTheme.divider)
              .margin({ bottom: 16 })

            Row({ space: 12 }) {
              Button('取消')
                .layoutWeight(1).height(44)
                .backgroundColor(currentTheme.bgCircle)
                .fontColor(currentTheme.textSecondary)
                .borderRadius(12)
                .onClick(() => {
                  this.showBuyConfirm = false;
                  this.selectedItem = null;
                })
              Button('确认购买')
                .layoutWeight(1).height(44)
                .backgroundColor(currentTheme.primaryActive)
                .fontColor('#FFFFFF')
                .borderRadius(12)
                .onClick(() => {
                  const buyTarget: ShopItemData = this.selectedItem!;
                  this.showBuyConfirm = false;
                  this.selectedItem = null;
                  this.buyItem(buyTarget);
                })
            }.width('100%')
          }
          .width('82%').padding(24)
          .backgroundColor(currentTheme.surfaceFloating)
          .borderRadius(currentTheme.radiusLarge)
          .shadow({ radius: currentTheme.shadowRadiusLarge, color: currentTheme.shadowStrong })
        }
        .width('100%').height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .position({ x: 0, y: 0 }).zIndex(300)
      }
    }
    .width('100%').height('100%')
    .backgroundColor('#FFF8F0')
  }
}