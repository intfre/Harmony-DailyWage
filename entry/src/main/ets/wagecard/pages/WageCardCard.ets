let storage = new LocalStorage();

@Entry(storage)
@Component
struct WageCardCard {
  @LocalStorageProp('monthlySalary') monthlySalary: string = '10000';
  @LocalStorageProp('currentMoney') currentMoney: string = '0.00';
  @LocalStorageProp('progress') progress: number = 0;
  @LocalStorageProp('timeTips') timeTips: string = '计算中...';
  // 新增：接收更新时间，默认显示占位符
  @LocalStorageProp('updateTime') updateTime: string = '--:--:--';

  build() {
    Column() {
      // 1. 顶部栏 (标题 + 刷新按钮)
      Row() {
        // Image($r('app.media.icon')).width(20).height(20).margin({right: 5})
        // Image($r('app.media.money')).width(20).height(20).margin({right: 5})
        Text("今日搬砖进度").fontSize(12).fontWeight(FontWeight.Bold)

        Blank()

        // 刷新按钮
        Text("↻")
          .fontSize(14)
          .fontColor('#1890FF')
          .backgroundColor('#E6F7FF')
          .padding({left: 8, right: 8, top: 2, bottom: 2})
          .borderRadius(8)
          .onClick(() => {
            postCardAction(this, {
              "action": "message",
              "params": { "msg": "refresh" }
            });
          })
      }
      .width('100%')
      .margin({bottom: 10})

      // 2. 中间核心数据区
      Row() {
        Column() {
          // 金额大字
          Text("¥ " + this.currentMoney)
            .fontSize(30)
            .fontWeight(FontWeight.Bold)
            .fontColor('#D9480F')
            .margin({bottom: 4})

          // 辅助信息栏：月薪 | 倒计时
          Row() {
            Text("月薪:" + this.monthlySalary)
              .fontSize(10)
              .fontColor(Color.Gray)

            // 分割线
            Text("|")
              .fontSize(10)
              .fontColor('#E0E0E0')
              .margin({left: 5, right: 5})

            // 倒计时显示
            Text(this.timeTips)
              .fontSize(10)
              .fontColor('#1890FF') // 用蓝色突出时间
              .fontWeight(FontWeight.Medium)
          }
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        // 右侧进度环
        Stack() {
          Progress({ value: this.progress, total: 100, type: ProgressType.Ring })
            .width(50)
            .color('#1890FF')
            .style({ strokeWidth: 5 })

          Text(Math.floor(this.progress) + "%")
            .fontSize(10)
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Blank()

      // 3. 底部区域 (修改点：增加了左侧的时间显示)
      Row() {
        // 显示最近更新时间
        Text("更新于 " + this.updateTime)
          .fontSize(10)
          .fontColor('#CCCCCC')

        Blank()

        // 点击提示
        Text("点击调整设置 >")
          .fontSize(10)
          .fontColor('#AAAAAA')
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(15)
    .backgroundColor('#FFFFFF')
    .onClick(() => {
      postCardAction(this, {
        "action": "router",
        "abilityName": "EntryAbility",
        "params": { "message": "open" }
      });
    })
  }
}