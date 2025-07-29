// AppState.ets - 全局状态管理
import { IUserInfo, IUserDao, NetworkUtil } from './NetworkUtil';
import { ResponseDao } from './NetworkUtil';
import dataStorage from '@ohos.data.storage';
import { BusinessError } from '@ohos.base';

// 定义存储的用户数据类型
interface StoredUserData {
  userInfo: IUserInfo;
  token: string;
}

export class AppState {
  // 单例实例
  private static instance: AppState;

  // 用户数据
  private _userInfo: IUserInfo | null = null;
  private _token: string | null = null;
  private _isLoggedIn: boolean = false;

  // Storage 实例
  private storage: dataStorage.Storage | null = null;

  // 登录状态变更监听器
  private loginStateListeners: Array<(isLoggedIn: boolean) => void> = [];

  // 新增：存储初始化完成标志
  private isStorageReady: boolean = false;

  private constructor() {
    // 初始化时尝试创建存储
    this.initStorage();
  }

  // 初始化存储
  private async initStorage() {
    try {
      const context = getContext() as Context;
      // 修正：创建完整文件路径
      const filePath = `${context.filesDir}/userData.json`;

      // 使用文件路径而非目录
      this.storage = await dataStorage.getStorage(filePath);
      await this.loadFromStorage();

      // 设置存储就绪标志
      this.isStorageReady = true;
    } catch (error) {
      console.error('初始化存储失败:', JSON.stringify(error));
      this.isStorageReady = true; // 即使失败也标记为就绪
    }
  }

  // 新增：等待存储初始化完成
  public async waitForStorageReady(): Promise<void> {
    return new Promise((resolve) => {
      const check = () => {
        if (this.isStorageReady) {
          resolve();
        } else {
          setTimeout(check, 50);
        }
      };
      check();
    });
  }

  // 获取单例
  public static getInstance(): AppState {
    if (!AppState.instance) {
      AppState.instance = new AppState();
    }
    return AppState.instance;
  }

  // 加载存储数据
  private async loadFromStorage() {
    if (!this.storage) return;

    try {
      const userData = await this.storage.get('userData', '');

      if (userData && typeof userData === 'string') {
        const parsedData: StoredUserData = JSON.parse(userData) as StoredUserData;
        this._userInfo = parsedData.userInfo;
        this._token = parsedData.token;
        this._isLoggedIn = true;

        // 关键修复：同步用户ID到AppStorage
        AppStorage.setOrCreate('currentUserId', parsedData.userInfo.id);
        AppStorage.setOrCreate('isLoggedIn', true);
        NetworkUtil.setAuthToken(parsedData.token);
      }

    } catch (error) {
      console.error('加载用户数据失败:', JSON.stringify(error));
    }
  }

  // 保存到存储
  private async saveToStorage() {
    if (!this.storage || !this._userInfo || !this._token) return;

    try {
      const userData: StoredUserData = {
        userInfo: this._userInfo,
        token: this._token
      };

      await this.storage.put('userData', JSON.stringify(userData));
      await this.storage.flush();
    } catch (error) {
      console.error('保存用户数据失败:', JSON.stringify(error));
    }
  }

  // 更新用户信息
  public async setUserData(response: ResponseDao<IUserDao>) {
    if (response.code === 'S1' && response.data) {
      this._userInfo = response.data.userInfo;
      this._token = response.data.token;
      this._isLoggedIn = true;

      // 关键修复：同步用户ID到AppStorage
      AppStorage.setOrCreate('currentUserId', response.data.userInfo.id);
      AppStorage.setOrCreate('isLoggedIn', true);

      // 保存到存储
      await this.saveToStorage();

      // 通知监听者
      this.notifyLoginStateChange();

      NetworkUtil.setAuthToken(response.data.token);
    }
  }

  // 清除用户数据
  public async clearUserData() {
    this._userInfo = null;
    this._token = null;
    this._isLoggedIn = false;

    // 关键修复：清除AppStorage中的用户状态
    AppStorage.setOrCreate('currentUserId', '');
    AppStorage.setOrCreate('isLoggedIn', false);

    try {
      if (this.storage) {
        await this.storage.delete('userData');
        await this.storage.flush();
      }
    } catch (error) {
      console.error('清除用户数据失败:', JSON.stringify(error));
    }

    // 通知监听者
    this.notifyLoginStateChange();
  }

  // 获取用户信息
  public get userInfo(): IUserInfo | null {
    return this._userInfo;
  }

  // 获取token
  public get token(): string | null {
    return this._token;
  }

  // 检查是否登录
  public get isLoggedIn(): boolean {
    return this._isLoggedIn;
  }

  // 添加登录状态监听
  public addLoginStateListener(listener: (isLoggedIn: boolean) => void) {
    this.loginStateListeners.push(listener);
  }

  // 移除登录状态监听
  public removeLoginStateListener(listener: (isLoggedIn: boolean) => void) {
    const index = this.loginStateListeners.indexOf(listener);
    if (index !== -1) {
      this.loginStateListeners.splice(index, 1);
    }
  }

  // 通知登录状态变更
  private notifyLoginStateChange() {
    this.loginStateListeners.forEach(listener => listener(this._isLoggedIn));
  }
}

// 导出单例
export const appState = AppState.getInstance();