import {
  AbilityAware,
  AbilityPluginBinding,
  Any,
  BinaryMessageHandler,
  BinaryReply,
  FlutterPlugin,
  FlutterPluginBinding,
  StandardMessageCodec,
} from '@ohos/flutter_ohos';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import http from '@ohos.net.http';
import photoAccessHelper from '@ohos.file.photoAccessHelper';
import util from '@ohos.util';
import UIAbility from '@ohos.app.ability.UIAbility';

/**
 * file_saver 鸿蒙实现（Pigeon 通道 dev.flutter.pigeon.file_saver.FileSaverHostApi.*）。
 *
 * saveFile / saveAs 走鸿蒙的 DocumentViewPicker.save：系统文件保存对话框里由用户
 * 选择位置与文件名，返回 URI 后把字节或源文件内容写入。saveFile 在 Android 上
 * 是无对话框写入，这里与 saveAs 共用保存对话框（鸿蒙对外应用没有完全无声写公共
 * 目录的公开接口）；saveToDownloads 同样用对话框落到用户选择的下载目录。
 * downloadLink 属于宿主网络能力，鸿蒙端不代理网络请求，返回错误提示调用方自行下载。
 *
 * Pigeon 回复格式：成功 reply [result]；失败 reply [code, message, details]。
 */

/**
 * 极简 Pigeon 请求解码器。
 *
 * Dart 侧 Pigeon 用自定义 codec：SaveRequest / DownloadRequest 等类编码为
 * 类型字节 129 后跟其字段 LIST；OHOS 的 StandardMessageCodec 不认 129，直接
 * 解码会报 "Message corrupted, type=129"。这里按 Flutter 标准编码规则手工解析
 * 请求（回复仍走 StandardMessageCodec，因为回复只含标准类型）。
 */
class PigeonRequestDecoder {
  private view: DataView;
  private offset = 0;

  constructor(message: ArrayBuffer) {
    this.view = new DataView(message);
  }

  decode(): Object | null {
    return this.readValue();
  }

  private readValue(): Object | null {
    const type = this.readUint8();
    switch (type) {
      case 0:
        return null;
      case 1:
        return true;
      case 2:
        return false;
      case 3:
        const int32 = this.view.getInt32(this.offset, true);
        this.offset += 4;
        return int32;
      case 4:
        this.align(8);
        const big = this.view.getBigInt64(this.offset, true);
        this.offset += 8;
        const num = Number(big);
        return Number.isSafeInteger(num) ? num : big;
      case 6:
        this.align(8);
        const dbl = this.view.getFloat64(this.offset, true);
        this.offset += 8;
        return dbl;
      case 7:
        return this.readString();
      case 8:
        return this.readBytes();
      case 12:
        return this.readList();
      case 13:
        return this.readMap();
      case 129:
        // Pigeon 自定义类型：字段即紧随其后的 LIST（可能嵌套，如 LinkDetails）
        return this.readValue();
      default:
        throw new Error(`Unsupported Pigeon type ${type} at ${this.offset - 1}.`);
    }
  }

  private readUint8(): number {
    const v = this.view.getUint8(this.offset);
    this.offset += 1;
    return v;
  }

  private readSize(): number {
    const first = this.readUint8();
    if (first < 254) {
      return first;
    }
    if (first === 254) {
      const v = this.view.getUint16(this.offset, true);
      this.offset += 2;
      return v;
    }
    const v = this.view.getUint32(this.offset, true);
    this.offset += 4;
    return v;
  }

  private align(bytes: number): void {
    const mod = this.offset % bytes;
    if (mod !== 0) {
      this.offset += bytes - mod;
    }
  }

  private readString(): string {
    const size = this.readSize();
    const bytes = new Uint8Array(this.view.buffer, this.view.byteOffset + this.offset, size);
    this.offset += size;
    const decoder = util.TextDecoder.create('utf-8');
    return decoder.decodeWithStream(bytes, { stream: false });
  }

  private readBytes(): Uint8Array {
    const size = this.readSize();
    const bytes = new Uint8Array(this.view.buffer, this.view.byteOffset + this.offset, size);
    this.offset += size;
    return bytes;
  }

  private readList(): Array<Object | null> {
    const size = this.readSize();
    const list: Array<Object | null> = [];
    for (let i = 0; i < size; i++) {
      list.push(this.readValue());
    }
    return list;
  }

  private readMap(): Record<string, Object | null> {
    const size = this.readSize();
    const map: Record<string, Object | null> = {};
    for (let i = 0; i < size; i++) {
      const key = this.readValue() as string;
      map[key] = this.readValue();
    }
    return map;
  }
}

class UserCancelError extends Error {
  constructor() {
    super('User canceled the save dialog.');
  }
}

class PigeonHandler implements BinaryMessageHandler {
  private codec: StandardMessageCodec;
  private host: FileSaverPlugin;
  private route: string;

  constructor(codec: StandardMessageCodec, host: FileSaverPlugin, route: string) {
    this.codec = codec;
    this.host = host;
    this.route = route;
  }

  onMessage(message: ArrayBuffer, reply: BinaryReply): void {
    let decoded: Object | null = null;
    try {
      decoded = new PigeonRequestDecoder(message).decode();
    } catch (error) {
      reply.reply(this.codec.encodeMessage(['decode_error', `${error}`, null]));
      return;
    }
    if (decoded == null || !Array.isArray(decoded)) {
      reply.reply(this.codec.encodeMessage(['bad_args', 'Expected one request argument.', null]));
      return;
    }
    const args = decoded as Array<Object | null>;
    if (args.length < 1 || args[0] == null || !Array.isArray(args[0])) {
      reply.reply(this.codec.encodeMessage(['bad_args', 'Expected one request argument.', null]));
      return;
    }
    const request = args[0] as Array<Object | null>;
    const task = this.route === 'downloadLink'
      ? this.host.handleDownloadLink(request as Array<Object>)
      : this.route === 'gallery'
        ? this.host.handleSaveToGallery(request as Array<Object>)
        : this.host.handleSave(request as Array<Object>);
    task
      .then((savedUri) => {
        reply.reply(this.codec.encodeMessage([savedUri]));
      })
      .catch((error: Error) => {
        if (error instanceof UserCancelError) {
          reply.reply(this.codec.encodeMessage([null]));
          return;
        }
        reply.reply(this.codec.encodeMessage(['save_failed', error.message, null]));
      });
  }
}

export default class FileSaverPlugin implements FlutterPlugin, AbilityAware {
  private channelNames: string[] = [];
  private readonly codec: StandardMessageCodec = new StandardMessageCodec();
  private ability: UIAbility | null = null;

  getUniqueClassName(): string {
    return 'FileSaverPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    const saveHandler = new PigeonHandler(this.codec, this, 'save');
    const linkHandler = new PigeonHandler(this.codec, this, 'downloadLink');
    const galleryHandler = new PigeonHandler(this.codec, this, 'gallery');
    const routes: Map<string, PigeonHandler> = new Map();
    routes.set('dev.flutter.pigeon.file_saver.FileSaverHostApi.saveFile', saveHandler);
    routes.set('dev.flutter.pigeon.file_saver.FileSaverHostApi.saveAs', saveHandler);
    routes.set('dev.flutter.pigeon.file_saver.FileSaverHostApi.saveToDownloads', saveHandler);
    routes.set('dev.flutter.pigeon.file_saver.FileSaverHostApi.downloadLink', linkHandler);
    routes.set('dev.flutter.pigeon.file_saver.FileSaverHostApi.saveToGallery', galleryHandler);
    routes.forEach((handler, name) => {
      this.channelNames.push(name);
      binding.getBinaryMessenger().setMessageHandler(name, handler);
    });
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    for (const channelName of this.channelNames) {
      binding.getBinaryMessenger().setMessageHandler(channelName, null);
    }
    this.channelNames = [];
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.ability = binding.getAbility();
  }

  onDetachedFromAbility(): void {
    this.ability = null;
  }

  /** Dart 侧扩展名可能已带点（如 ".txt"），拼接时避免出现双点 */
  private composeFileName(name: string, fileExtension: string, includeExtension: boolean): string {
    if (!includeExtension || fileExtension.length === 0) {
      return name;
    }
    const ext = fileExtension.startsWith('.') ? fileExtension.substring(1) : fileExtension;
    return ext.length > 0 ? `${name}.${ext}` : name;
  }

  /**
   * downloadLink：鸿蒙端用 @ohos.net.http 拉取远端资源，写入应用缓存，再走
   * DocumentViewPicker 让用户选择保存位置。返回保存后的 URI。
   */
  async handleDownloadLink(request: Array<Object>): Promise<string> {
    if (this.ability == null) {
      throw new Error('A foreground UIAbility is required.');
    }
    const url = request[0] as string;
    const name = request[1] as string | null;
    const headers = request[2] as Record<string, string> | null;

    const httpRequest = http.createHttp();
    let data: ArrayBuffer;
    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: headers ?? undefined,
        expectDataType: http.HttpDataType.ARRAY_BUFFER,
        connectTimeout: 30000,
        readTimeout: 300000,
      });
      if (response.responseCode !== 200 || !(response.result instanceof ArrayBuffer)) {
        throw new Error(`Download failed with status ${response.responseCode}.`);
      }
      data = response.result;
    } finally {
      httpRequest.destroy();
    }

    const fallbackName = url.substring(url.lastIndexOf('/') + 1);
    const fileName = (name != null && name.length > 0 ? name : fallbackName);
    const context = this.ability.context;
    const cachePath = `${context.cacheDir}/${fileName}`;
    const file = fs.openSync(cachePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
    fs.writeSync(file.fd, data);
    fs.closeSync(file);

    const viewPicker = new picker.DocumentViewPicker(this.ability.context);
    const uris = await viewPicker.save({ newFileNames: [fileName] });
    if (uris == null || uris.length === 0) {
      throw new UserCancelError();
    }
    const dest = await fs.open(uris[0], fs.OpenMode.READ_WRITE | fs.OpenMode.TRUNC);
    try {
      fs.writeSync(dest.fd, data);
    } finally {
      fs.closeSync(dest);
    }
    return uris[0];
  }

  /**
   * saveToGallery：图片/视频用 photoAccessHelper 的用户确认式保存（与 gal 一致），
   * 其他类型落回文件保存对话框。
   */
  async handleSaveToGallery(request: Array<Object>): Promise<string> {
    if (this.ability == null) {
      throw new Error('A foreground UIAbility is required.');
    }
    const name = request[0] as string;
    const bytes = request[1] as Uint8Array | null;
    const sourcePath = request[2] as string | null;
    const fileExtension = request[3] as string;
    const includeExtension = request[4] as boolean;
    const isImage = ['png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp', 'heic'].includes(fileExtension.toLowerCase());
    const isVideo = ['mp4', 'mov', 'm4v', '3gp'].includes(fileExtension.toLowerCase());
    if (!isImage && !isVideo) {
      // 非图片视频走文档保存
      return this.handleSave(request);
    }
    const fileName = this.composeFileName(name, fileExtension, includeExtension);
    const context = this.ability.context;
    const cachePath = `${context.cacheDir}/${fileName}`;
    if (bytes != null) {
      const file = fs.openSync(cachePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
      fs.writeSync(file.fd, bytes.buffer);
      fs.closeSync(file);
    } else if (sourcePath != null && sourcePath.length > 0) {
      fs.copyFileSync(sourcePath, cachePath);
    } else {
      throw new Error('bytes or sourcePath is required to save to gallery.');
    }

    const helper = photoAccessHelper.getPhotoAccessHelper(context);
    const bundleName = context.applicationInfo.name;
    const srcUri = `file://${bundleName}/data/storage/el2/base/haps/entry/cache/${fileName}`;
    const destUris = await helper.showAssetsCreationDialog([srcUri], [{
      title: name,
      fileNameExtension: fileExtension.toLowerCase(),
      photoType: isVideo ? photoAccessHelper.PhotoType.VIDEO : photoAccessHelper.PhotoType.IMAGE,
    }]);
    if (destUris == null || destUris.length === 0) {
      throw new UserCancelError();
    }
    const src = fs.openSync(srcUri, fs.OpenMode.READ_ONLY);
    const dest = fs.openSync(destUris[0], fs.OpenMode.WRITE_ONLY);
    fs.copyFileSync(src.fd, dest.fd);
    fs.closeSync(src);
    fs.closeSync(dest);
    return destUris[0];
  }

  async handleSave(request: Array<Object>): Promise<string> {
    if (this.ability == null) {
      throw new Error('A foreground UIAbility is required.');
    }
    const name = request[0] as string;
    const bytes = request[1] as Uint8Array | null;
    const sourcePath = request[2] as string | null;
    const fileExtension = request[3] as string;
    const includeExtension = request[4] as boolean;
    const fileName = this.composeFileName(name, fileExtension, includeExtension);

    const viewPicker = new picker.DocumentViewPicker(this.ability.context);
    const uris = await viewPicker.save({ newFileNames: [fileName] });
    if (uris == null || uris.length === 0) {
      // 用户取消：与上游一致的 null 语义（Dart 侧 isNullValid: true 接受 null）
      throw new UserCancelError();
    }
    const destUri = uris[0];
    if (bytes != null) {
      await this.writeBytes(destUri, bytes);
    } else if (sourcePath != null && sourcePath.length > 0) {
      await this.copyFromSource(sourcePath, destUri);
    } else {
      // 无内容时建一个空文件
      await this.writeBytes(destUri, new Uint8Array(0));
    }
    console.info(`file_saver: saved to ${destUri}`);
    return destUri;
  }

  private async writeBytes(uri: string, bytes: Uint8Array): Promise<void> {
    const file = await fs.open(uri, fs.OpenMode.READ_WRITE | fs.OpenMode.TRUNC);
    try {
      if (bytes.byteLength > 0) {
        fs.writeSync(file.fd, bytes.buffer);
      }
    } finally {
      fs.closeSync(file);
    }
  }

  private async copyFromSource(sourcePath: string, destUri: string): Promise<void> {
    const src = fs.openSync(sourcePath, fs.OpenMode.READ_ONLY);
    let dest = -1;
    try {
      const destFile = await fs.open(destUri, fs.OpenMode.READ_WRITE | fs.OpenMode.TRUNC);
      dest = destFile.fd;
      fs.copyFileSync(src.fd, dest);
      fs.closeSync(destFile);
      dest = -1;
    } finally {
      fs.closeSync(src);
      if (dest >= 0) {
        fs.closeSync(dest);
      }
    }
  }
}
