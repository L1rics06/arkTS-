import axios, { AxiosResponse, FormData } from "@ohos/axios";
import { appState } from "./AppState";
import {NetworkUtil,ResponseDao } from './NetworkUtil';

@Builder
export function profileBuilder(){
  ProfilePage()
}


interface UserInfo {
  favoriteCount: number;
  groupCount: number;
  friendCount: number;
  createTime: string;
  id: string;
  email: string;
  nickname: string;
  avatar: string;      // URL from API
  background: string;  // URL from API
  gender: number;
  birthday: string;
  introduction: string;
}

interface ProfileMenuItem {
  icon: Resource;
  label: string;
  color?: string;
}

@Component
export default struct  ProfilePage {

  @Prop userId: string = '';

  @State userName: string = '加载中...';
  @State userPhone: string = '';  // 如需显示
  @State avatarUrl: string = '';  // 存储 API 返回 URL
  @State backgroundUrl: string = '';

  @State friendCount: number = 0;
  @State groupCount: number = 0;
  @State favoriteCount: number = 0;
  BASE_URL = "http://47.109.74.84:9999";

  menu: ProfileMenuItem[] = [
    { icon: $r('app.media.collection'), label: '我的收藏', color: '#FFD700' },
    { icon: $r('app.media.album'), label: '相册', color: '#4A90E2' },
    { icon: $r('app.media.wallet'), label: '钱包', color: '#34C759' },
    { icon: $r('app.media.AccountSecurity'), label: '账号与安全', color: '#8E44AD' },
    { icon: $r('app.media.notice'), label: '新消息通知', color: '#FF9500' },
    { icon: $r('app.media.setting'), label: '设置', color: '#888888' }
  ];

  onMenuClick: (item: ProfileMenuItem) => void = (item) => {};
  onAvatarClick: () => void = () => {};

  async onInit() {
    const userInfo = appState.userInfo;

    try {

      if (!userInfo) {
        console.error('用户信息为空');
        return;
      }
      this.userId = userInfo.id;
      console.log("profile的用户id为" + this.userId);
      // 调用重构后的 requestUserInfo 方法
      const res = await NetworkUtil.requestUserInfo(this.userId);
      if (res.code === 'S1' && res.data) {
        console.log('获取用户信息成功：'+res.data);
        const info = res.data;
        this.userName = info.nickname;
        this.avatarUrl = `${this.BASE_URL}${info.avatar}`;
        this.backgroundUrl = `${this.BASE_URL}${info.background}`;
        this.friendCount = info.friendCount;
        this.groupCount = info.groupCount;
        this.favoriteCount = info.favoriteCount;
      } else {
        console.error('获取用户信息失败：', res.message);
      }
    } catch (err) {
      if (!userInfo) {
        console.error('用户信息为空');
        return;
      }
      console.error('获取用户信息异常：', err);
      this.userName = userInfo.nickname;
      this.avatarUrl = `${this.BASE_URL}${userInfo.avatar}`;
      this.backgroundUrl = `${this.BASE_URL}${userInfo.background}`;
      this.userPhone = userInfo.introduction ?? '';
    }
  }

  aboutToAppear() {
    this.onInit();
  }

  @Builder
  build() {

    Column() {
      Row() {
        Image( this.avatarUrl )  // 使用网络图片 URI
          .width(64)
          .height(64)
          .borderRadius(32)
          .margin({ left: 20, right: 16 })
          .objectFit(ImageFit.Cover)
          .onClick(() => this.onAvatarClick());

        Column() {
          Text(this.userName)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#000')
            .margin({ bottom: 4 });
          Text( this.userPhone)
            .fontSize(14)
            .fontColor('#7B61FF');
        }
        .justifyContent(FlexAlign.Center)
        .layoutWeight(1);
      }
      .height(96)
      .backgroundImage(this.backgroundUrl) // 网络背景图
      .borderRadius(16)
      .margin({ top: 24, left: 16, right: 16 })
      .shadow({ radius: 8, color: '#7B61FF', offsetX: 0, offsetY: 4 });

      Row() {
        Column() {
          Text(`${this.friendCount}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#7B61FF')
            .margin({ bottom: 4 });
          Text('好友')
            .fontSize(13)
            .fontColor('#999');
        }
        .layoutWeight(1);

        Divider().width(1).height(32).color('#F0F0F0');

        Column() {
          Text(`${this.groupCount}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#7B61FF')
            .margin({ bottom: 4 });
          Text('群聊')
            .fontSize(13)
            .fontColor('#999');
        }
        .layoutWeight(1);

        Divider().width(1).height(32).color('#F0F0F0');

        Column() {
          Text(`${this.favoriteCount}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#7B61FF')
            .margin({ bottom: 4 });
          Text('收藏')
            .fontSize(13)
            .fontColor('#999');
        }
        .layoutWeight(1);
      }
      .height(80)
      .backgroundColor('#fff')
      .borderRadius(12)
      .margin({ top: 20, left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)
      .shadow({ radius: 4, color: '#00000010', offsetX: 0, offsetY: 2 });

      Column() {
        ForEach(this.menu, (item: ProfileMenuItem) => {
          Row() {
            Image(item.icon)
              .width(24)
              .height(24)
              .margin({ left: 20, right: 16 })
              .colorFilter(item.color ?? '#666');

            Text(item.label)
              .fontSize(16)
              .fontColor('#333')
              .fontWeight(FontWeight.Medium);

            Row() {}.layoutWeight(1);

            Image($r('app.media.next'))
              .width(16)
              .height(16)
              .margin({ right: 16 })
              .colorFilter('#C0C0C0');
          }
          .height(56)
          .alignItems(VerticalAlign.Center)
          .onClick(() => this.onMenuClick(item));

          if (this.menu.indexOf(item) < this.menu.length - 1) {
            Divider()
              .strokeWidth(0.5)
              .color('#F0F0F0')
              .margin({ left: 60, right: 16 });
          }
        }, (item: ProfileMenuItem) => item.label)
      }
      .backgroundColor('#fff')
      .borderRadius(16)
      .margin({ top: 16, left: 16, right: 16 })
      .shadow({ radius: 4, color: '#00000010', offsetX: 0, offsetY: 2 });
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA');
  }
}
