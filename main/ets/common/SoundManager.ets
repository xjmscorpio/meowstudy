// common/SoundManager.ets

import { media } from '@kit.MediaKit';
import { audio } from '@kit.AudioKit';
import { common } from '@kit.AbilityKit';

const audioRenderInfo: audio.AudioRendererInfo = {
  usage: audio.StreamUsage.STREAM_USAGE_MUSIC,
  rendererFlags: 1
};

class SoundManager {
  private soundPool: media.SoundPool | null = null;
  private soundIds: Map<string, number> = new Map();
  private loaded: boolean = false;
  private soundEnabled: boolean = false;
  private initPromise: Promise<void> | null = null;
  private playQueue: Array<() => Promise<void>> = [];
  private isPlaying: boolean = false;

  setEnabled(enabled: boolean): void {
    this.soundEnabled = enabled;
    console.info('[Sound] 音效开关:', enabled);
  }

  isEnabled(): boolean {
    return this.soundEnabled;
  }

  async init(): Promise<void> {
    if (this.loaded) {
      console.info('[Sound] 已初始化，跳过');
      return;
    }
    if (this.initPromise) {
      console.info('[Sound] 正在初始化，等待完成...');
      await this.initPromise;
      return;
    }
    this.initPromise = this._doInit();
    await this.initPromise;
    this.initPromise = null;
  }

  private async _doInit(): Promise<void> {
    console.info('[Sound] 开始初始化 SoundPool');
    const context: common.UIAbilityContext = getContext() as common.UIAbilityContext;

    try {
      this.soundPool = await new Promise<media.SoundPool>((resolve, reject) => {
        media.createSoundPool(5, audioRenderInfo, (error, pool) => {
          if (error) {
            console.error('[Sound] createSoundPool失败:', JSON.stringify(error));
            reject(error);
          } else {
            console.info('[Sound] createSoundPool成功');
            resolve(pool);
          }
        });
      });
    } catch (err) {
      const error: Error = err as Error;
      console.error('[Sound] createSoundPool异常:', error.message);
      return;
    }

    const files: string[] = [
      'task_complete.mp3',
      'item_get.mp3',
      'pomodoro_complete.mp3',
      'checkin.mp3',
      'badge_unlock.mp3',
      'prop_use.mp3',
      'login_success.mp3'
    ];

    for (const fileName of files) {
      try {
        console.info('[Sound] 开始加载:', fileName);
        const fileDescriptor = await context.resourceManager.getRawFd('sounds/' + fileName);
        console.info('[Sound] getRawFd成功, fd:', fileDescriptor.fd,
          ' offset:', fileDescriptor.offset, ' length:', fileDescriptor.length);

        const soundId: number = await new Promise<number>((resolve, reject) => {
          this.soundPool!.load(
            fileDescriptor.fd,
            fileDescriptor.offset,
            fileDescriptor.length,
            (error, soundId_) => {
              if (error) {
                console.error('[Sound] load失败:', fileName, JSON.stringify(error));
                reject(error);
              } else {
                console.info('[Sound] load成功:', fileName, 'soundId:', soundId_);
                resolve(soundId_);
              }
            }
          );
        });
        this.soundIds.set(fileName, soundId);
      } catch (err) {
        const error: Error = err as Error;
        console.error('[Sound] 加载异常:', fileName, error.message);
      }
    }

    this.loaded = true;
    console.info('[Sound] SoundPool 初始化完成，已加载', this.soundIds.size, '个音效');
  }

  private async enqueue(fn: () => Promise<void>): Promise<void> {
    this.playQueue.push(fn);
    if (!this.isPlaying) {
      this.processQueue();
    }
  }

  private async processQueue(): Promise<void> {
    console.info('[Sound] processQueue 队列长度:', this.playQueue.length);
    if (this.playQueue.length === 0) {
      this.isPlaying = false;
      return;
    }
    this.isPlaying = true;
    const fn = this.playQueue.shift()!;
    try {
      await fn();
    } catch (err) {
      // 忽略播放错误
    }
    await new Promise<void>(r => setTimeout(r, 500));
    this.processQueue();
  }

  private async play(fileName: string): Promise<void> {
    if (!this.soundEnabled) {
      console.info('[Sound] 音效已关闭，跳过');
      return;
    }

    if (!this.loaded) {
      console.info('[Sound] 尚未初始化，等待中...');
      await this.init();
    }

    if (!this.soundPool || !this.loaded) {
      console.info('[Sound] 初始化失败，无法播放');
      return;
    }

    const soundId: number | undefined = this.soundIds.get(fileName);
    if (soundId !== undefined) {
      this.soundPool.play(soundId, { loop: 0, rate: 1 });
      await new Promise<void>(r => setTimeout(r, 80));
      console.info('[Sound] 播放成功:', fileName, 'soundId:', soundId);
    } else {
      console.info('[Sound] 未找到音效:', fileName);
    }
  }

  async playTaskComplete(): Promise<void> {
    await new Promise<void>(resolve => {
      this.enqueue(async () => {
        await this.play('task_complete.mp3');
        resolve();
      });
    });
  }

  async playItemGet(): Promise<void> {
    await new Promise<void>(resolve => {
      this.enqueue(async () => {
        await this.play('item_get.mp3');
        resolve();
      });
    });
  }

  async playPomodoroComplete(): Promise<void> {
    await new Promise<void>(resolve => {
      this.enqueue(async () => {
        await this.play('pomodoro_complete.mp3');
        resolve();
      });
    });
  }

  async playCheckin(): Promise<void> {
    await new Promise<void>(resolve => {
      this.enqueue(async () => {
        await this.play('checkin.mp3');
        resolve();
      });
    });
  }

  async playBadgeUnlock(): Promise<void> {
    await new Promise<void>(resolve => {
      this.enqueue(async () => {
        await this.play('badge_unlock.mp3');
        resolve();
      });
    });
  }

  async playPropUse(): Promise<void> {
    await new Promise<void>(resolve => {
      this.enqueue(async () => {
        await this.play('prop_use.mp3');
        resolve();
      });
    });
  }

  // 在 playPropUse 方法后面、release 方法前面加
  async playLoginSuccess(): Promise<void> {
    await new Promise<void>(resolve => {
      this.enqueue(async () => {
        await this.play('login_success.mp3');
        resolve();
      });
    });
  }

  release(): void {
    console.info('[Sound] 释放 SoundPool');
    if (this.soundPool) {
      this.soundPool.release();
      this.soundPool = null;
    }
    this.soundIds.clear();
    this.loaded = false;
    this.initPromise = null;
    this.playQueue = [];
    this.isPlaying = false;
  }
}

export const soundManager: SoundManager = new SoundManager();