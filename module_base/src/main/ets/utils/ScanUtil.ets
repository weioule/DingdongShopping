import { scanBarcode } from '@kit.ScanKit';
import { abilityAccessCtrl, common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { MyApp } from '../common/Application';
import { ToastUtil } from './ToastUtil';

/**
 * @author weioule
 * @date 2026-11-28
 * 扫一扫工具类：基于 ScanKit 默认界面扫码
 */
export namespace ScanUtil {

  /**
   * 拉起系统默认扫码界面
   * @param onResult 扫码成功回调，返回码值文本；用户取消或拒绝权限时不回调
   */
  export async function startScan(onResult: (result: string) => void): Promise<void> {
    const context: common.UIAbilityContext = MyApp.AppUtil.context;
    if (context == null) {
      ToastUtil.show("环境异常，请稍后再试");
      return;
    }

    // 校验并申请相机权限
    const granted: boolean = await ensureCameraPermission(context);
    if (!granted) {
      ToastUtil.show("需要相机权限才能使用扫一扫");
      return;
    }

    // 拉起系统默认扫码界面（无需自定义 UI，相机流由系统托管）
    try {
      scanBarcode.startScanForResult(context, (err: BusinessError, result: scanBarcode.ScanResult) => {
        if (err) {
          // 用户取消扫码时 err 一般为 1000500004（USER_CANCELLED），静默处理
          if (err.code !== 1000500004) {
            ToastUtil.show("扫码失败，请重试");
          }
          return;
        }
        const content: string = result?.originalValue ?? '';
        if (content.length > 0) {
          onResult(content);
        }
      });
    } catch (e) {
      ToastUtil.show("扫码异常，请重试");
    }
  }

  /**
   * 申请并校验相机权限（user_grant 类）
   */
  async function ensureCameraPermission(context: common.UIAbilityContext): Promise<boolean> {
    const atManager = abilityAccessCtrl.createAtManager();
    const tokenId = context.applicationInfo.accessTokenId;
    try {
      const status = await atManager.checkAccessToken(tokenId, 'ohos.permission.CAMERA');
      if (status === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        return true;
      }
      // 未授权：弹窗向用户申请
      const result = await atManager.requestPermissionsFromUser(context, ['ohos.permission.CAMERA']);
      const authResults = result.authResults;
      return authResults.length > 0 && authResults[0] === 0;
    } catch (e) {
      return false;
    }
  }
}
