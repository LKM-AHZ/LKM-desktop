import {
  AbilityAware,
  AbilityPluginBinding,
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos';
import photoAccessHelper from '@ohos.file.photoAccessHelper';
import fs from '@ohos.file.fs';
import UIAbility from '@ohos.app.ability.UIAbility';
import { BusinessError } from '@ohos.base';

/** 携带 gal 错误码的保存异常（用户取消等场景），result.error 时优先使用其 code */
class GalSaveError extends Error {
  readonly code: string;

  constructor(code: string, message: string) {
    super(message);
    this.code = code;
  }
}

/** 统一把异常映射成 Dart 侧的错误码 + 消息 */
function reportError(result: MethodResult, error: Object): void {
  if (error instanceof GalSaveError) {
    result.error(error.code, error.message, null);
    return;
  }
  const err = error as BusinessError;
  result.error(err.code != null ? `${err.code}` : 'UNEXPECTED', err.message ?? 'An unexpected error has occurred.', null);
}

/**
 * gal 鸿蒙实现（相册写入）。
 *
 * 鸿蒙从 API 12 起推荐的安全媒体写入模型是"用户确认式保存"：
 * 应用先把图片写入自己的沙箱，再调用 showAssetsCreationDialog 弹系统确认框，
 * 用户同意后返回媒体库 URI，应用把数据写入该 URI。全过程不需要 WRITE_IMAGEVIDEO
 * （system_basic 级）权限，是公开 SDK 上普通应用可用的正规路径。
 *
 * hasAccess 语义：鸿蒙没有独立的"相册权限"概念（上面这条路径天然不需要），
 * 返回 true 表示相册写入链路可用；requestAccess 同样返回 true。
 * putImage 保存失败时按 gal 错误码约定抛 ACCESS_DENIED（用户取消）或 UNEXPECTED。
 */
export default class GalPlugin implements FlutterPlugin, MethodCallHandler, AbilityAware {
  private channel: MethodChannel | null = null;
  private ability: UIAbility | null = null;

  getUniqueClassName(): string {
    return 'GalPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.channel?.setMethodCallHandler(null);
    this.channel = new MethodChannel(binding.getBinaryMessenger(), 'gal');
    this.channel.setMethodCallHandler(this);
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    this.channel?.setMethodCallHandler(null);
    this.channel = null;
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.ability = binding.getAbility();
  }

  onDetachedFromAbility(): void {
    this.ability = null;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'getPlatformVersion':
        result.success('OpenHarmony 3.47.4');
        return;
      case 'hasAccess':
        // 用户确认式保存链路不需要常驻权限，始终可用
        result.success(true);
        return;
      case 'requestAccess':
        result.success(true);
        return;
      case 'putImage':
        this.putImage(call.argument('path') as string)
          .then(() => {
            result.success(null);
          })
          .catch((error: Object) => {
            reportError(result, error);
          });
        return;
      case 'putImageBytes':
        this.putImageBytes(call.argument('bytes') as Uint8Array, call.argument('name') as string)
          .then(() => {
            result.success(null);
          })
          .catch((error: Object) => {
            reportError(result, error);
          });
        return;
      case 'putVideo':
        this.putVideo(call.argument('path') as string)
          .then(() => {
            result.success(null);
          })
          .catch((error: Object) => {
            reportError(result, error);
          });
        return;
      case 'open':
        this.openGallery()
          .then(() => {
            result.success(null);
          })
          .catch((error: Object) => {
            reportError(result, error);
          });
        return;
      default:
        result.notImplemented();
    }
  }

  private async putImage(path: string): Promise<void> {
    await this.saveToGallery([this.toFileUri(path)], 'IMAGE');
  }

  private async putVideo(path: string): Promise<void> {
    await this.saveToGallery([this.toFileUri(path)], 'VIDEO');
  }

  private async putImageBytes(bytes: Uint8Array, name: string): Promise<void> {
    const context = this.ability!.context;
    const cachePath = `${context.cacheDir}/${name.length > 0 ? name : 'image'}.png`;
    const file = fs.openSync(cachePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
    fs.writeSync(file.fd, bytes.buffer);
    fs.closeSync(file);
    await this.saveToGallery([this.toFileUri(cachePath)], 'IMAGE');
  }

  /**
   * 沙箱文件路径 → 媒体库可识别的 file URI。
   * showAssetsCreationDialog 不接受裸路径或 file://<绝对路径>，要求
   * file://<bundleName>/<沙箱相对路径> 的形式（应用视角路径以 /data/storage/ 开头）。
   */
  private toFileUri(path: string): string {
    const bundleName = this.ability!.context.applicationInfo.name;
    const sandboxRelative = path.startsWith('/data/storage')
      ? path
      : '/data/storage/el2/base/haps/entry' + path.substring(path.lastIndexOf('/cache/'));
    return `file://${bundleName}${sandboxRelative}`;
  }

  /**
   * 走"用户确认式保存"：对源文件逐个弹确认框，用户同意后把数据写入返回的媒体 URI。
   * 用户拒绝时返回空 URI 列表，报 ACCESS_DENIED（与 gal 在上游平台取消时的行为一致）。
   */
  private async saveToGallery(srcUris: Array<string>, typeName: string): Promise<void> {
    const helper = this.getHelper();
    const extension = typeName === 'VIDEO' ? 'mp4' : 'png';
    const configs: Array<photoAccessHelper.PhotoCreationConfig> = [];
    for (const uri of srcUris) {
      const title = uri.substring(uri.lastIndexOf('/') + 1).replace(new RegExp(`\\.${extension}$`), '');
      configs.push({
        title: title.length > 0 ? title : (typeName === 'VIDEO' ? 'video' : 'image'),
        fileNameExtension: extension,
        photoType: typeName === 'VIDEO'
          ? photoAccessHelper.PhotoType.VIDEO
          : photoAccessHelper.PhotoType.IMAGE,
      });
    }
    const destUris = await helper.showAssetsCreationDialog(srcUris, configs);
    if (destUris == null || destUris.length !== srcUris.length) {
      throw new GalSaveError('ACCESS_DENIED', 'Permission to access the gallery is denied by the user.');
    }
    for (let i = 0; i < destUris.length; i++) {
      const src = fs.openSync(srcUris[i], fs.OpenMode.READ_ONLY);
      const dest = fs.openSync(destUris[i], fs.OpenMode.WRITE_ONLY);
      fs.copyFileSync(src.fd, dest.fd);
      fs.closeSync(src);
      fs.closeSync(dest);
    }
  }

  private async openGallery(): Promise<void> {
    if (this.ability == null) {
      throw new Error('A foreground UIAbility is required.');
    }
    await this.ability.context.startAbility({
      bundleName: 'com.huawei.hmos.photos',
      abilityName: 'com.huawei.hmos.photos.MainAbility',
    });
  }

  private getHelper(): photoAccessHelper.PhotoAccessHelper {
    if (this.ability == null) {
      throw new Error('A foreground UIAbility is required.');
    }
    return photoAccessHelper.getPhotoAccessHelper(this.ability.context);
  }
}
