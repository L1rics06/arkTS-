import { ContactPage } from './ContactPage';
import { mainBuilder } from './main';
import { MomentsPage } from './MomentsPage';
import ProfilePage from './ProfilePage';
import { common } from '@kit.AbilityKit';

@Builder
export function tabsBuilder() {
  Index();
}

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State private iconScales: number[] = [1.2, 1, 1, 1]; // 默认第一个选中
  pageInfos: NavPathStack = new NavPathStack();


  onBackPress() {
    let context = getContext(this) as common.UIAbilityContext;
    context.terminateSelf();
  }

  // Tab切换逻辑
  private handleTabChange(index: number) {
    animateTo({
      duration: 150,
      curve: Curve.EaseOut
    }, () => {
      this.currentIndex = index;
      this.iconScales = [1, 1, 1, 1];
      this.iconScales[index] = 1.2;
    });
  }

  @Builder
  buildTabar(index: number, title: string) {
    Column() {
      // 图标
      Image(this.getTabIcon(index))
        .width(30)
        .height(30)
        .scale({ x: this.iconScales[index], y: this.iconScales[index] })
        .animation({ duration: 200, curve: Curve.EaseOut });

      // 文字
      Text(title)
        .fontColor(index === this.currentIndex ? "#1296DB" : "#555")
        .fontSize(12)
        .margin({ top: 2 }) // 减小间距
        .textOverflow({ overflow: TextOverflow.None }) // 禁止省略
        .textAlign(TextAlign.Center)
        .width('100%'); // 占满列宽
    }
    .flexGrow(1) // 每个Tab自动平分
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => this.handleTabChange(index));
  }

  private getTabIcon(index: number): Resource {
    const icons = [
      ["app.media.message", "app.media.message_s"],
      ["app.media.contacts", "app.media.contacts_s"],
      ["app.media.explore", "app.media.explore_s"],
      ["app.media.mine", "app.media.mine_s"]
    ];
    return $r(icons[index][this.currentIndex === index ? 1 : 0]);
  }

  build() {
    NavDestination() {
      Column() {
        Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
          TabContent() { mainBuilder() }.tabBar(this.buildTabar(0, "聊天"));
          TabContent() { ContactPage() }.tabBar(this.buildTabar(1, "通讯录"));
          TabContent() { MomentsPage() }.tabBar(this.buildTabar(2, "发现"));
          TabContent() { ProfilePage() }.tabBar(this.buildTabar(3, "我的"));
        }
        .barHeight(60)
        .onChange((index: number) => this.handleTabChange(index))
      }
    }
    .hideTitleBar(true)
    .hideBackButton(true)
    .hideToolBar(true)
    .onReady((context: NavDestinationContext) => {
      this.pageInfos = context.pathStack;
    });
  }
}
