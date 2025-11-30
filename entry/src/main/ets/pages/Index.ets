import router from '@ohos.router';
import formProvider from '@ohos.app.form.formProvider';
import formBindingData from '@ohos.app.form.formBindingData';
import dataPreferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction'; // 1. 引入弹窗工具

@Entry
@Component
struct Index {
  @State monthlySalary: string = '10000';
  @State startTime: string = '09:00';
  @State endTime: string = '18:00';

  @State currentMoney: string = '0.00';
  @State progress: number = 0;
  @State timeTips: string = '等待开工';

  timerId: number = -1;
  context = getContext(this) as common.UIAbilityContext;

  onPageShow() {
    this.loadConfig();
    this.startTimer();
  }

  onPageHide() {
    clearInterval(this.timerId);
  }

  async loadConfig() {
    try {
      let promise = dataPreferences.getPreferences(this.context, 'daily_wage_store');
      let preferences = await promise;
      this.monthlySalary = await preferences.get('monthlySalary', '10000') as string;
      this.startTime = await preferences.get('startTime', '09:00') as string;
      this.endTime = await preferences.get('endTime', '18:00') as string;
      this.calculate();
    } catch (err) {
      console.error("加载配置失败", JSON.stringify(err));
    }
  }

  async saveConfig() {
    try {
      let promise = dataPreferences.getPreferences(this.context, 'daily_wage_store');
      let preferences = await promise;
      await preferences.put('monthlySalary', this.monthlySalary);
      await preferences.put('startTime', this.startTime);
      await preferences.put('endTime', this.endTime);
      await preferences.flush();
      console.info("保存配置成功");
    } catch (err) {
      console.error("保存配置失败", JSON.stringify(err));
    }
  }

  startTimer() {
    if (this.timerId !== -1) clearInterval(this.timerId);
    this.timerId = setInterval(() => {
      this.calculate();
    }, 100);
  }

  calculate() {
    const now = new Date();
    const salaryNum = parseFloat(this.monthlySalary) || 0;

    const startArr = this.startTime.split(':');
    const startDate = new Date();
    startDate.setHours(parseInt(startArr[0]), parseInt(startArr[1]), 0);

    const endArr = this.endTime.split(':');
    const endDate = new Date();
    endDate.setHours(parseInt(endArr[0]), parseInt(endArr[1]), 0);

    const dailyWage = salaryNum / 21.75;
    const totalSeconds = (endDate.getTime() - startDate.getTime()) / 1000;
    let workedSeconds = (now.getTime() - startDate.getTime()) / 1000;

    if (workedSeconds < 0) workedSeconds = 0;
    if (workedSeconds > totalSeconds) workedSeconds = totalSeconds;

    const money = dailyWage * (workedSeconds / totalSeconds);
    this.currentMoney = money.toFixed(4);
    this.progress = (workedSeconds / totalSeconds) * 100;

    const remainingSeconds = totalSeconds - workedSeconds;
    if (remainingSeconds <= 0) {
      this.timeTips = "🎉 已下班！";
    } else {
      const h = Math.floor(remainingSeconds / 3600);
      const m = Math.floor((remainingSeconds % 3600) / 60);
      // 修改点：更新了文案
      this.timeTips = `距离下班还需 ${h}小时 ${m}分`;
    }
  }

  updateWidgetData() {}

  build() {
    Column() {
      Column() {
        Text("💰 日薪提醒设置").fontSize(20).fontWeight(FontWeight.Bold).margin({bottom: 15})

        Row() {
          Text("月薪(元):").width(80)
          TextInput({ text: this.monthlySalary, placeholder: '请输入月薪' })
            .width('60%')
            .onChange((value: string) => {
              this.monthlySalary = value;
            })
        }.margin({bottom: 10})

        Row() {
          Text("上班:").width(40)
          TextInput({ text: this.startTime }).width('30%').margin({right: 10})
            .onChange((value) => this.startTime = value)

          Text("下班:").width(40)
          TextInput({ text: this.endTime }).width('30%')
            .onChange((value) => this.endTime = value)
        }.margin({bottom: 20})

        Button("保存配置")
          .width('100%')
          .onClick(() => {
            this.saveConfig().then(() => {
              this.startTimer();
              // 2. 使用 promptAction 显示倒计时 Toast
              promptAction.showToast({
                message: "保存成功！请点击桌面卡片上的刷新按钮查看变化。",
                duration: 5000 // 5000ms = 5秒
              });
            });
          })
      }
      .padding(20)
      .backgroundColor('#F1F3F5')
      .borderRadius(16)
      .margin(15)

      Column() {
        Row() {
          Text("今日搬砖进度").fontSize(14).fontWeight(FontWeight.Bold)
          Blank()
          Text("预览").fontSize(10).fontColor(Color.Gray).backgroundColor('#EEE').padding(4).borderRadius(4)
        }.width('100%').margin({bottom: 10})

        Text("¥ " + this.currentMoney)
          .fontSize(36)
          .fontColor('#D9480F')
          .fontWeight(FontWeight.Bold)
          .margin({bottom: 15})

        Progress({ value: this.progress, total: 100, type: ProgressType.Linear })
          .color('#1890FF')
          .height(10)
          .width('100%')
      }
      .width('90%')
      .backgroundColor(Color.White)
      .borderRadius(24)
      .shadow({ radius: 20, color: 'rgba(0,0,0,0.1)' })
      .padding(20)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }
}