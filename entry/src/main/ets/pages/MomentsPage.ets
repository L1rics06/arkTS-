import { Post, Comment } from '../pages/types'
import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import { appState } from './AppState';

interface UserInfo {
  favoriteCount: number;
  groupCount: number;
  friendCount: number;
  createTime: string;
  id: string;
  email: string;
  nickname: string;
  avatar: string;
  background: string;
  gender: number;
  birthday: string;
  introduction: string;
}

@Component
export struct MomentsPage {
  @State posts: Post[] = [
    {
      id: 1,
      userName: 'M3',
      avatar: $r('app.media.avatar5'),
      text: '今天去爬山啦，风景真不错！🏔️ 推荐大家也去体验下~',
      images: [$r('app.media.photo1'), $r('app.media.photo2')],
      time: '2小时前',
      likes: 12,
      comments: [
        { user: '兜帽男', text: '太美了！求具体位置', time: '1小时前' },
        { user: '奸商', text: '周末约起', time: '30分钟前' }
      ],
      hasLiked: false
    },
    {
      id: 2,
      userName: '赛博女鬼',
      avatar: $r('app.media.avatar6'),
      text: '分享周末趣事',
      images: [$r('app.media.photo3')],
      time: '昨天',
      likes: 8,
      comments: [
        { user: '猞猁', text: '神人', time: '昨天' }
      ],
      hasLiked: true
    }
  ]

  @State currentPostIndex: number = -1;
  @State commentText: string = '';
  @State showCommentInput: boolean = false;
  @State isLiking: boolean = false;
  @State likeAnimationIndex: number = -1;
  @State avatarUrl: string|Resource = $r('app.media.Shiki');
  @State userName: string = '用户名';
  @State introduce: string = '个人简介';
  userInfo = appState.userInfo;
  BASE_URL = "http://47.109.74.84:9999";

  aboutToAppear() {
    if (this.userInfo) {
      this.userName = this.userInfo.nickname || '用户名';
      this.introduce = this.userInfo.introduction || '个人简介';
      this.avatarUrl = this.userInfo.avatar ?
        `${this.BASE_URL}${this.userInfo.avatar}` : $r('app.media.Shiki');
    }
  }

  build() {
    Column() {
      List({ space: 12 }) {
        // 个人信息区域
        ListItem() {
          Stack({ alignContent: Alignment.BottomStart }) {
            Image($r('app.media.bg_card'))
              .width('100%')
              .height(220)
              .objectFit(ImageFit.Cover)
              .margin({ top: -20 })

            Row() {
              Image(this.avatarUrl)
                .width(80)
                .height(80)
                .borderRadius(40)
                .border({ width: 2, color: Color.White })

              Column() {
                Text(this.userName)
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                  .margin(10)
                Text(this.introduce)
                  .fontSize(14)
                  .fontColor('#EEEEEE')
              }.margin({ left: 12 })
            }.margin({ left: 20, bottom: 20 })
          }
          .width('100%')
          .height(200)
        }

        // 动态列表
        ForEach(this.posts, (item: Post, index: number) => {
          ListItem() {
            Column() {
              // 用户信息行
              Row() {
                Row() {
                  Image(item.avatar)
                    .width(44)
                    .height(44)
                    .borderRadius(22)
                  Text(item.userName)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .margin({ left: 8 })
                }
                Text(item.time)
                  .fontSize(12)
                  .fontColor('#999')
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
              .margin({ bottom: 8 })

              // 正文内容
              Text(item.text)
                .fontSize(15)
                .margin({ bottom: 12 })
                .width('100%')

              // 图片展示
              if (item.images && item.images.length > 0) {
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(item.images, (img: Resource) => {
                    Image(img)
                      .width('32%')
                      .aspectRatio(1)
                      .borderRadius(6)
                      .margin({ right: '2%', bottom: '2%' })
                  })
                }
              }

              // 互动按钮
              Row() {
                Button() {
                  Row() {
                    Image(item.hasLiked ? $r('app.media.like_filled') : $r('app.media.like_outline'))
                      .width(22)
                      .height(22)
                      .scale({
                        x: this.likeAnimationIndex === index ? 1.5 : 1,
                        y: this.likeAnimationIndex === index ? 1.5 : 1
                      })
                      .animation({ duration: 300, curve: Curve.Smooth })

                    Text(item.likes.toString())
                      .fontSize(12)
                      .fontColor(item.hasLiked ? '#1296DB' : '#666')
                      .margin({ left: 4 })
                  }
                }
                .onClick(() => this.toggleLike(index))
                .stateEffect(true)
                .backgroundColor(Color.Transparent)
                .margin({ right: 16 })

                Button() {
                  Image($r('app.media.comment'))
                    .width(22)
                    .height(22)
                }
                .onClick(() => this.openCommentInput(index))
                .margin({ right: 16 })
                .backgroundColor(Color.Transparent)

                Button() {
                  Image($r('app.media.share'))
                    .width(22)
                    .height(22)
                }
                .backgroundColor(Color.Transparent)
              }
              .width('100%')
              .justifyContent(FlexAlign.End)
              .margin({ top: 8 })

              // 评论区域
              if (item.comments && item.comments.length > 0) {
                Column() {
                  ForEach(item.comments, (comment: Comment) => {
                    Row() {
                      Text(`${comment.user}：${comment.text}`)
                        .fontSize(13)
                        .fontColor('#333')
                        .layoutWeight(1)
                      Text(comment.time)
                        .fontSize(10)
                        .fontColor('#AAA')
                    }
                    .width('100%')
                    .margin({ bottom: 4 })
                  })
                }
                .width('100%')
                .padding(10)
                .backgroundColor('#F5F5F7')
                .borderRadius(6)
                .margin({ top: 8 })
              }
            }
            .padding(15)
            .backgroundColor(Color.White)
            .borderRadius(12)
          }
        }, (item: Post) => item.id.toString())
      }
      .padding(10)
      .backgroundColor('#F0F0F0')
      .layoutWeight(1)

      // 发布按钮
      Button() {
        Image($r("app.media.add_up")).width(50).height(50)
      }
      .position({ x: '80%', y: '85%' })
      .borderRadius(25)

      // 评论输入框区域
      if (this.showCommentInput) {
        Column() {
          Row() {
            TextInput({ text: this.commentText,placeholder: '输入评论...' })
              .width('75%')
              .height(40)
              .onChange((value: string) => this.commentText = value)
              .onSubmit(() => this.addComment())

            Button('发送')
              .width('20%')
              .height(40)
              .onClick(() => this.addComment())
              .backgroundColor(this.commentText ? '#4CAF50' : '#CCCCCC')
              .enabled(!!this.commentText)
          }
          .width('100%')
          .padding(10)
        }
        .width('100%')
        .backgroundColor(Color.White)
        .animation({ duration: 300, curve: Curve.EaseOut })
      }
    }
    .width('100%')
    .height('100%')
  }

  // 创建新的Post对象（不使用扩展运算符）
  private createNewPost(oldPost: Post, updates: Partial<Post>): Post {
    return {
      id: updates.id !== undefined ? updates.id : oldPost.id,
      userName: updates.userName !== undefined ? updates.userName : oldPost.userName,
      avatar: updates.avatar !== undefined ? updates.avatar : oldPost.avatar,
      text: updates.text !== undefined ? updates.text : oldPost.text,
      images: updates.images ? updates.images.slice() : oldPost.images.slice(),
      time: updates.time !== undefined ? updates.time : oldPost.time,
      likes: updates.likes !== undefined ? updates.likes : oldPost.likes,
      comments: updates.comments ? updates.comments.slice() : oldPost.comments.slice(),
      hasLiked: updates.hasLiked !== undefined ? updates.hasLiked : oldPost.hasLiked,
      video: updates.video !== undefined ? updates.video : oldPost.video
    };
  }

  // 点赞功能
  toggleLike(index: number) {
    if (this.isLiking) return;
    this.isLiking = true;
    this.likeAnimationIndex = index;

    const oldPost = this.posts[index];
    const newLikes = oldPost.hasLiked ? oldPost.likes - 1 : oldPost.likes + 1;

    const newPosts = this.posts.slice(); // 创建数组副本
    newPosts[index] = this.createNewPost(oldPost, {
      likes: newLikes,
      hasLiked: !oldPost.hasLiked
    });

    this.posts = newPosts;
    promptAction.showToast({
      message: newPosts[index].hasLiked ? '已点赞' : '已取消点赞',
      duration: 1000
    });

    setTimeout(() => {
      this.likeAnimationIndex = -1;
      this.isLiking = false;
    }, 300);
  }

  // 打开评论输入框
  openCommentInput(index: number) {
    this.currentPostIndex = index;
    this.commentText = '';
    this.showCommentInput = true;
    promptAction.showToast({
      message: '点击输入框开始评论',
      duration: 1000
    });
  }

  // 添加评论
  addComment() {
    if (!this.commentText.trim() || this.currentPostIndex === -1) {
      promptAction.showToast({ message: '评论不能为空' });
      return;
    }

    const oldPost = this.posts[this.currentPostIndex];
    const newComment: Comment = {
      user: this.userName,
      text: this.commentText.trim(),
      time: '刚刚'
    };

    const newComments = oldPost.comments.slice(); // 创建评论数组副本
    newComments.push(newComment);

    const newPosts = this.posts.slice(); // 创建posts数组副本
    newPosts[this.currentPostIndex] = this.createNewPost(oldPost, {
      comments: newComments
    });

    this.posts = newPosts;
    promptAction.showToast({ message: '评论已发布', duration: 1000 });

    this.showCommentInput = false;
    this.commentText = '';
    this.currentPostIndex = -1;
  }
}