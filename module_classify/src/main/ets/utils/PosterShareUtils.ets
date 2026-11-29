import { image } from '@kit.ImageKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import { systemShare } from '@kit.ShareKit';
import { uniformTypeDescriptor } from '@kit.ArkData';
import { componentSnapshot } from '@kit.ArkUI';

/**
 * @author weioule
 * @date 2026-11-21
 * 分享海报：组件截图、保存到本地相册、调起系统分享面板
 */
export class PosterShareUtils {
  /** 把已渲染的海报组件截成 PixelMap */
  static async snapshot(componentId: string): Promise<image.PixelMap> {
    return await componentSnapshot.get(componentId);
  }

  /** 截图并编码为 JPEG 二进制 */
  static async encodeJpeg(componentId: string): Promise<ArrayBuffer> {
    const pixelMap: image.PixelMap = await PosterShareUtils.snapshot(componentId);
    const packer: image.ImagePacker = image.createImagePacker();
    const data: ArrayBuffer = await packer.packToData(pixelMap, { format: 'image/jpeg', quality: 96 });
    await packer.release();
    await pixelMap.release();
    return data;
  }

  /** 截图编码后写入应用缓存目录，返回沙箱文件路径 */
  static async cacheJpegFile(context: common.UIAbilityContext, componentId: string): Promise<string> {
    const data: ArrayBuffer = await PosterShareUtils.encodeJpeg(componentId);
    const path: string = `${context.cacheDir}/share_poster.jpg`;
    const file: fs.File = fs.openSync(path, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
    fs.writeSync(file.fd, data);
    fs.closeSync(file);
    return path;
  }

  /**
   * 保存海报到本地相册。
   * 走 showAssetsCreationDialog 弹窗授权，无需申请媒体库权限，用户确认后写入目标 uri。
   */
  static async saveToAlbum(context: common.UIAbilityContext, componentId: string): Promise<boolean> {
    const srcPath: string = await PosterShareUtils.cacheJpegFile(context, componentId);
    const phAccessHelper: photoAccessHelper.PhotoAccessHelper = photoAccessHelper.getPhotoAccessHelper(context);
    const configs: photoAccessHelper.PhotoCreationConfig[] = [{
      title: '咚咚买菜海报',
      fileNameExtension: 'jpg',
      photoType: photoAccessHelper.PhotoType.IMAGE,
      subtype: photoAccessHelper.PhotoSubtype.DEFAULT
    }];
    const desFileUris: string[] = await phAccessHelper.showAssetsCreationDialog([srcPath], configs);
    if (desFileUris.length == 0) {
      return false;
    }
    const srcFile: fs.File = fs.openSync(srcPath, fs.OpenMode.READ_ONLY);
    const desFile: fs.File = fs.openSync(desFileUris[0], fs.OpenMode.WRITE_ONLY);
    await fs.copyFile(srcFile.fd, desFile.fd);
    fs.closeSync(srcFile);
    fs.closeSync(desFile);
    return true;
  }

  /**
   * 调起系统分享面板，面板中选择微信即可发送给好友或朋友圈。
   * 分享文件写入应用缓存目录，由系统分享框架临时授权给目标应用。
   */
  static async shareImage(context: common.UIAbilityContext, componentId: string, title: string,
    description: string): Promise<void> {
    const path: string = await PosterShareUtils.cacheJpegFile(context, componentId);
    const shareData: systemShare.SharedData = new systemShare.SharedData({
      utd: uniformTypeDescriptor.UniformDataType.IMAGE,
      uri: fileUri.getUriFromPath(path),
      title: title,
      description: description
    });
    const controller: systemShare.ShareController = new systemShare.ShareController(shareData);
    await controller.show(context, {
      previewMode: systemShare.SharePreviewMode.DETAIL,
      selectionMode: systemShare.SelectionMode.SINGLE
    });
  }
}
