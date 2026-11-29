import { speechRecognizer } from '@kit.CoreSpeechKit';
import { abilityAccessCtrl, common } from '@kit.AbilityKit';
import { MyApp } from '../common/Application';
import { ToastUtil } from './ToastUtil';

/**
 * @author weioule
 * @date 2026-11-29
 * 语音搜索工具类：基于 CoreSpeechKit 系统语音识别
 *
 * 与 ScanUtil 结构对齐：申请权限 → 拉起系统识别 → 拿到文本回调
 * 用户取消 / 拒绝权限 / 识别失败均不回调，仅 Toast 提示。
 */
export namespace VoiceSearchUtil {

  /**
   * 拉起系统语音识别
   * @param onResult 识别成功回调，返回识别到的文本；用户取消或失败时不回调
   */
  export async function startVoiceSearch(onResult: (result: string) => void): Promise<void> {
    const context: common.UIAbilityContext = MyApp.AppUtil.context;
    if (context == null) {
      ToastUtil.show("环境异常，请稍后再试");
      return;
    }

    // 校验并申请麦克风权限
    const granted: boolean = await ensureMicrophonePermission(context);
    if (!granted) {
      ToastUtil.show("需要麦克风权限才能使用语音搜索");
      return;
    }

    // 创建语音识别引擎
    let engine: speechRecognizer.SpeechRecognitionEngine;
    try {
      engine = await speechRecognizer.createEngine({
        language: 'zh-CN',
        online: 0
      } as speechRecognizer.CreateEngineParams);
    } catch (e) {
      ToastUtil.show("当前设备不支持语音识别");
      return;
    }

    // 注册回调，接收识别结果
    let finalText: string = '';
    let sessionId: string = `voice_${Date.now()}`;

    engine.setListener({
      /** 识别开始 */
      onStart(id: string, eventMessage: string) {
        ToastUtil.show("正在聆听，请说话…");
      },
      /** 识别事件 */
      onEvent(id: string, eventCode: number, eventMessage: string) {
      },
      /** 识别结果（可能多次回调） */
      onResult(id: string, result: speechRecognizer.SpeechRecognitionResult) {
        if (result?.result?.length > 0) {
          finalText = result.result;
        }
      },
      /** 识别完成 */
      onComplete(id: string, eventMessage: string) {
        if (finalText.length > 0) {
          // 清洗：去除常见口语前缀
          const cleaned: string = cleanKeyword(finalText);
          if (cleaned.length > 0) {
            onResult(cleaned);
          } else {
            ToastUtil.show("没有听清，请再说一次");
          }
        }
        engine.shutdown();
      },
      /** 识别失败 */
      onError(id: string, errorCode: number, errorMessage: string) {
        engine.shutdown();
        // 用户主动停止（1002200005 cancel）时静默处理
        if (errorCode !== 1002200005) {
          ToastUtil.show("语音识别失败，请重试");
        }
      }
    });

    // 启动识别
    try {
      engine.startListening({
        sessionId: sessionId,
        audioInfo: {
          /** audioType: 'mic' 由系统麦克风采集 */
          audioType: 'mic',
          sampleRate: 16000,
          soundChannel: 1,
          sampleBit: 16
        } as speechRecognizer.AudioInfo
      } as speechRecognizer.StartParams);
    } catch (e) {
      engine.shutdown();
      ToastUtil.show("语音识别启动失败，请重试");
    }
  }

  /**
   * 清洗识别文本：去除"搜一下/买点/我要"等口语前缀
   */
  function cleanKeyword(raw: string): string {
    let text: string = raw.trim();
    // 去除首尾标点
    text = text.replace(/^[，。！？、\s]+|[，。！？、\s]+$/g, '');
    // 去除常见口语前缀
    const prefixes: string[] = [
      '帮我搜一下', '帮我搜', '搜索一下', '搜一下', '搜',
      '我想买', '我要买', '我要', '想买', '买点', '买',
      '请给我', '给我', '请', '一下'
    ];
    for (const prefix of prefixes) {
      if (text.startsWith(prefix)) {
        text = text.substring(prefix.length);
        break;
      }
    }
    return text.trim();
  }

  /**
   * 申请并校验麦克风权限（user_grant 类）
   */
  async function ensureMicrophonePermission(context: common.UIAbilityContext): Promise<boolean> {
    const atManager = abilityAccessCtrl.createAtManager();
    const tokenId = context.applicationInfo.accessTokenId;
    try {
      const status = await atManager.checkAccessToken(tokenId, 'ohos.permission.MICROPHONE');
      if (status === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        return true;
      }
      // 未授权：弹窗向用户申请
      const result = await atManager.requestPermissionsFromUser(context, ['ohos.permission.MICROPHONE']);
      const authResults = result.authResults;
      return authResults.length > 0 && authResults[0] === 0;
    } catch (e) {
      return false;
    }
  }
}
