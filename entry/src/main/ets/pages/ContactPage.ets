import axios from "@ohos/axios";
import { NetworkUtil, FriendItem } from './NetworkUtil'; // 导入网络工具
import router from '@ohos.router'; // 导入路由
import { appState } from "./AppState";

// 联系人项接口
interface ContactItem {
  id: string;
  name: string;
  avatar?: string;
  sessionId: string;
  unread: number;
  lastMessage?: string; // 新增可选字段
  lastTime?: string;
}
// 联系人分组接口
interface ContactGroup {
  group: string;
  items: ContactItem[];
}

interface GroupMapEntry {
  group: string;
  items: ContactItem[];
}


@Component
export struct ContactPage {
  @State contactGroups: ContactGroup[] = []; // 分组后的联系人
  @State allContacts: FriendItem[] = [];     // 原始好友列表
  @State alphabet: string[] = [
    'A','B','C','D','E','F','G','H','I','J','K','L','M','N','O','P','Q','R','S','T','U','V','W','X','Y','Z','#'
  ];
  @State searchText: string = '';
  @State isLoading: boolean = true;
  @State errorMessage: string = '';

  // 监听当前用户ID变化
  @StorageLink('currentUserId') currentUserId: string = '';

  // 页面显示时刷新
  onPageShow() {
    console.log('页面显示，刷新数据');
    this.loadFriendList();
  }

  // 组件首次出现时加载
  aboutToAppear() {
    console.log('组件首次出现，加载数据');
    this.loadFriendList();
  }

  // 当账号变化时刷新列表
  onCurrentUserIdChange() {
    console.log('账号变化，刷新数据:', this.currentUserId);
    this.loadFriendList();
  }

  // 在 loadFriendList 方法中添加 finally 块确保重置加载状态
  async loadFriendList() {
    console.log('开始加载好友列表');

    this.isLoading = true;
    this.errorMessage = '';
    this.allContacts = [];
    this.contactGroups = [];

    try {
      // 确保存储已初始化
      await appState.waitForStorageReady();

      // 检查登录状态
      if (!AppStorage.get('isLoggedIn')) {
        this.errorMessage = '用户未登录，请先登录';
        return;
      }

      // 确保有有效的用户ID
      if (!this.currentUserId) {
        this.currentUserId = AppStorage.get<string>('currentUserId') || '';
        console.log('从AppStorage获取用户ID:', this.currentUserId);

        if (!this.currentUserId) {
          this.errorMessage = '用户未登录，请先登录';
          return;
        }
      }

      // 设置网络工具token (关键!)
      const token = appState.token;
      if (token) {
        NetworkUtil.setAuthToken(token);
      }

      const response = await NetworkUtil.getFriendList(this.currentUserId);
      console.log('好友列表响应:', response);

      if (response && response.success && response.data) {
        console.log('获取到好友列表:', response.data.length);
        this.allContacts = response.data;
        this.updateContactGroups(this.allContacts);
      } else {
        const msg = response?.message || '获取好友列表失败，请重试';
        console.error('获取好友列表失败:', msg);
        this.errorMessage = msg;
      }
    } catch (error) {
      let errorMsg: string;
      if (error instanceof Error) {
        errorMsg = error.message;
      } else if (typeof error === 'string') {
        errorMsg = error;
      } else {
        errorMsg = '未知错误';
      }
      console.error("加载好友列表失败:", errorMsg);
      this.errorMessage = errorMsg;
    } finally {
      // 确保无论成功或失败都重置加载状态
      this.isLoading = false;
    }
  }

  // 将原始数据转换为分组格式
  updateContactGroups(friendList: FriendItem[]) {
    console.log('更新联系人分组，数量:', friendList.length);

    // 如果没有好友，显示空状态
    if (friendList.length === 0) {
      this.contactGroups = [];
      return;
    }

    const groupsMap: Map<string, ContactItem[]> = new Map();

    friendList.forEach(friend => {
      const name = friend.notation || `用户${friend.friend_id}`;
      const firstChar = name.charAt(0).toUpperCase();

      // 确保分组键是有效的字母
      const groupKey = /[A-Z]/.test(firstChar) ? firstChar : '#';

      const contactItem: ContactItem = {
        id: friend.friend_id,
        name,
        avatar: friend.avatar,
        sessionId: friend.session_id,
        unread: friend.unread || 0 // 确保有默认值
      };

      if (!groupsMap.has(groupKey)) {
        groupsMap.set(groupKey, []);
      }
      groupsMap.get(groupKey)?.push(contactItem);
    });

    // 使用已定义的 GroupMapEntry 接口
    this.contactGroups = Array.from(groupsMap.entries())
      .sort((a, b) => {
        if (a[0] === '#') return 1;
        if (b[0] === '#') return -1;
        return a[0].localeCompare(b[0]);
      })
      .map((entry: [string, ContactItem[]]): GroupMapEntry => {
        return {
          group: entry[0],
          items: entry[1].sort((x, y) => x.name.localeCompare(y.name))
        };
      });

    console.log('分组完成，组数:', this.contactGroups.length);

    this.isLoading = false;
  }

  // 搜索联系人
  filterContacts() {
    if (!this.searchText.trim()) {
      this.updateContactGroups(this.allContacts);
      return;
    }

    const keyword = this.searchText.toLowerCase();
    const filtered = this.allContacts.filter(friend => {
      const notation = friend.notation?.toLowerCase() || '';
      const friendId = friend.friend_id.toLowerCase();
      return notation.includes(keyword) || friendId.includes(keyword);
    });

    this.updateContactGroups(filtered);
  }

  // 添加好友
  addFriend() {
    router.pushUrl({
      url: 'pages/AddFriendPage'
    });
  }

  build() {
    Column() {
      // 顶部栏
      Row() {
        Text('联系人')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16 })
        Row() {
          Image($r("app.media.search_for"))
            .width(20).height(20)
            .margin({ right: 12 })
          Image($r("app.media.add_up"))
            .width(20).height(20)
            .onClick(() => this.addFriend())
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.End)
        .margin({ right: 16 })
      }
      .height(44)
      .alignItems(VerticalAlign.Center)
      .backgroundColor('#fff')
      .border({ color: '#F0F0F0', width: { bottom: 0.5 } })

      // 搜索栏
      Row() {
        Image($r("app.media.search_for"))
          .width(16).height(16)
          .margin({ left: 10, right: 6 })
        TextInput({ placeholder: '搜索联系人', text: this.searchText })
          .layoutWeight(1)
          .height(36)
          .fontSize(14)
          .backgroundColor(Color.Transparent)
          .onChange((value: string) => {
            this.searchText = value;
            this.filterContacts();
          })
      }
      .width('92%')
      .height(36)
      .backgroundColor('#F5F6FA')
      .borderRadius(18)
      .margin({
        top: 10,
        bottom: 6,
        left: '4%',
        right: '4%'
      })

      // 加载状态
      if (this.isLoading) {
        Column() {
          Progress({ value: 0.5 })
            .width(40)
            .height(40)
            .color('#7B61FF')
          Text('加载中...')
            .fontSize(14)
            .margin({ top: 10 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }

      // 错误信息
      else if(this.errorMessage) {
        Column() {
          Image($r("app.media.error"))
            .width(60)
            .height(60)
            .margin({ bottom: 10 })
          Text(this.errorMessage)
            .fontSize(16)
            .margin({ bottom: 20 })
          Button('重新加载')
            .width(120)
            .height(36)
            .fontSize(14)
            .fontColor('#fff')
            .backgroundColor('#7B61FF')
            .borderRadius(18)
            .onClick(() => {
              this.loadFriendList();
            })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }

      // 空状态
      else if(this.contactGroups.length === 0) {
        Column() {
          Image($r("app.media.empty"))
            .width(100)
            .height(100)
            .margin({ bottom: 16 })
          Text('暂无联系人')
            .fontSize(16)
            .fontColor('#666')
            .margin({ bottom: 8 })
          Text('点击右上角添加好友')
            .fontSize(14)
            .fontColor('#999')
          Button('添加好友')
            .width(120)
            .height(36)
            .margin({ top: 16 })
            .onClick(() => this.addFriend())
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }

      else {
        Stack() {
          // 联系人列表（可滚动）
          List() {
            ForEach(this.contactGroups, (group: ContactGroup) => {
              // 分组字母
              ListItem() {
                Text(group.group)
                  .fontSize(11)
                  .fontColor('#B0B0B0')
                  .margin({ left: 16, top: 8, bottom: 4 })
              }

              // 分组联系人
              ForEach(group.items, (item: ContactItem) => {
                ListItem() {
                  // 联系人卡片容器 - 新增区块设计
                  Column() {
                    Row() {
                      // 头像显示
                      if (item.avatar) {
                        Image(item.avatar)
                          .width(40)
                          .height(40)
                          .borderRadius(20)
                          .margin({ left: 12, right: 12 })
                      } else {
                        // 无头像时显示首字母
                        Stack() {
                          Text(item.name[0])
                            .fontSize(18)
                            .fontWeight(FontWeight.Bold)
                            .fontColor('#7B61FF')
                            .align(Alignment.Center)
                        }
                        .width(40)
                        .height(40)
                        .backgroundColor('#E6E6FA')
                        .borderRadius(20)
                        .margin({ left: 12, right: 12 })
                      }

                      // 联系人信息区域
                      Column() {
                        Text(item.name)
                          .fontSize(16)
                          .fontColor('#222')
                          .margin({ bottom: 2 })

                      }
                      .layoutWeight(1)
                      .alignItems(HorizontalAlign.Start)

                      // 右侧区域
                      Column() {
                        // 时间显示
                        Text(item.lastTime || '')
                          .fontSize(10)
                          .fontColor('#999')
                          .margin({ bottom: 4 })

                        // 显示未读消息数
                        if(item.unread > 0) {
                          Text(item.unread > 99 ? '99+' : item.unread.toString())
                            .fontSize(12)
                            .fontColor(Color.White)
                            .padding({
                              left: 8,
                              right: 8,
                              top: 4,
                              bottom: 4
                            })
                            .backgroundColor('#FF3B30')
                            .borderRadius(10)
                        }
                      }
                      .alignItems(HorizontalAlign.End)
                      .margin({ right: 12 })
                    }
                    .height(56)
                    .alignItems(VerticalAlign.Center)
                  }
                  // 卡片样式
                  .padding({ top: 8, bottom: 8 })
                  .borderRadius(12)
                  .backgroundColor('#FFFFFF')
                  .shadow({ radius: 4, color: '#20000000', offsetX: 0, offsetY: 2 })
                  .margin({
                    left: 12,
                    right: 12,
                    bottom: 8
                  })
                  .onClick(() => {
                    // 跳转到聊天页面
                    router.pushUrl({
                      url: 'pages/ChatPage',
                      params: {
                        sessionId: item.sessionId,
                        contactName: item.name
                      }
                    });
                  })
                }
              }, (item: ContactItem) => item.id)
            }, (group: ContactGroup) => group.group)
          }
          .width('100%')
          .height('100%')
          // 右侧字母索引
          Column() {
            ForEach(this.alphabet, (letter: string) => {
              Text(letter)
                .fontSize(11)
                .fontColor('#7B61FF')
                .margin({ top: 1, bottom: 1 })
                .onClick(() => {
                  // 点击字母滚动到对应分组
                  const index = this.contactGroups.findIndex(g => g.group === letter);
                  if (index !== -1) {
                    // 这里需要实现滚动到指定位置
                    // 实际实现可能需要使用ScrollController
                  }
                })
            }, (letter: string) => letter)
          }
          .width(18)
          .height('100%')
          .alignItems(HorizontalAlign.End)
          .position({ right: 0, top: 0 })
        }
        .layoutWeight(1)
        .backgroundColor('#F7F8FA')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }
}