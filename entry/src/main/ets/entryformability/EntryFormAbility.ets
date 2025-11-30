import formInfo from '@ohos.app.form.formInfo';
import formBindingData from '@ohos.app.form.formBindingData';
import FormExtensionAbility from '@ohos.app.form.FormExtensionAbility';
import formProvider from '@ohos.app.form.formProvider';
import dataPreferences from '@ohos.data.preferences';
import Want from '@ohos.app.ability.Want';

export default class EntryFormAbility extends FormExtensionAbility {

  onAddForm(want: Want) {
    let formData: Record<string, Object> = {
      "monthlySalary": "10000",
      "currentMoney": "0.00",
      "progress": 0,
      "timeTips": "等待开工",
      "updateTime": "--:--"
    };
    // 这里的逻辑保持不变：如果有ID，就去读取首选项更新
    if (want.parameters && want.parameters["ohos.extra.param.key.form_identity"]) {
      let formId = want.parameters["ohos.extra.param.key.form_identity"] as string;
      this.updateFormWithPreferences(formId);
    }
    return formBindingData.createFormBindingData(formData);
  }

  // 响应刷新按钮点击
  onFormEvent(formId: string, message: string) {
    console.info(`FormAbility update, formId: ${formId}, message: ${message}`);
    this.updateFormWithPreferences(formId);
  }

  // 系统定时触发的更新
  onUpdateForm(formId: string) {
    this.updateFormWithPreferences(formId);
  }

  // 核心更新逻辑
  async updateFormWithPreferences(formId: string) {
    try {
      let context = this.context;
      let preferences = await dataPreferences.getPreferences(context, 'daily_wage_store');

      let salary = await preferences.get('monthlySalary', '10000') as string;
      let start = await preferences.get('startTime', '09:00') as string;
      let end = await preferences.get('endTime', '18:00') as string;

      let formData = this.calculateData(salary, start, end);
      let formBinding = formBindingData.createFormBindingData(formData);

      // 1. 更新卡片内容
      await formProvider.updateForm(formId, formBinding);

      // 2. 强制设定 5 分钟后再次刷新
      try {
        await formProvider.setFormNextRefreshTime(formId, 300);
      } catch (err) {
        console.error('预约刷新失败: ' + JSON.stringify(err));
      }

    } catch (err) {
      console.error('Failed to update form: ' + JSON.stringify(err));
    }
  }

  // 计算逻辑
  calculateData(salaryStr: string, startStr: string, endStr: string): Record<string, Object> {
    const now = new Date();
    const salary = parseFloat(salaryStr) || 0;

    const startArr = startStr.split(':');
    const startDate = new Date();
    startDate.setHours(parseInt(startArr[0]), parseInt(startArr[1]), 0);

    const endArr = endStr.split(':');
    const endDate = new Date();
    endDate.setHours(parseInt(endArr[0]), parseInt(endArr[1]), 0);

    const dailyWage = salary / 21.75;
    const totalSeconds = (endDate.getTime() - startDate.getTime()) / 1000;
    let workedSeconds = (now.getTime() - startDate.getTime()) / 1000;

    if (workedSeconds < 0) workedSeconds = 0;
    if (workedSeconds > totalSeconds) workedSeconds = totalSeconds;

    const money = dailyWage * (workedSeconds / totalSeconds);
    const progress = totalSeconds > 0 ? (workedSeconds / totalSeconds) * 100 : 0;

    const remainingSeconds = totalSeconds - workedSeconds;
    let timeTips = "";
    if (remainingSeconds <= 0) {
      timeTips = "🎉 已下班！";
    } else {
      const h = Math.floor(remainingSeconds / 3600);
      const m = Math.floor((remainingSeconds % 3600) / 60);
      timeTips = `距离下班还需 ${h}小时 ${m}分`;
    }

    const hours = String(now.getHours()).padStart(2, '0');
    const minutes = String(now.getMinutes()).padStart(2, '0');
    const seconds = String(now.getSeconds()).padStart(2, '0');
    const timeStr = `${hours}:${minutes}:${seconds}`;

    let result: Record<string, Object> = {
      "monthlySalary": salaryStr,
      "startTime": startStr,
      "endTime": endStr,
      "currentMoney": money.toFixed(4),
      "progress": progress,
      "timeTips": timeTips,
      "updateTime": timeStr
    };
    return result;
  }

  // --- 关键修改：删除了 onChangeFormVisibility 等容易报错的非必要API ---
  // 仅保留 onDestroy，它是标准生命周期，通常允许保留
  onDestroy(formId: string) {}
};