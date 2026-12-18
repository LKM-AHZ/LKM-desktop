/*
 * Copyright (C) 2025 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import {
  FlutterPlugin,
  FlutterPluginBinding,
  FlutterEngine,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos';
import common from '@ohos.app.ability.common';
import { WebF } from './WebF';


/**
 * WebF Plugin for HarmonyOS
 * 提供 WebF 引擎在 HarmonyOS 平台的插件实现
 */
export default class WebfPlugin implements FlutterPlugin, MethodCallHandler {
  private channel: MethodChannel | null = null;
  private flutterEngine: FlutterEngine | null = null;
  private context: common.Context | null = null;
  private webF: WebF | undefined = undefined;

  constructor() {
  }

  /**
   * 获取插件的唯一类名
   * @returns 插件类名
   */
  getUniqueClassName(): string {
    return 'WebfPlugin';
  }


  /**
   * 当插件附加到 Flutter 引擎时调用
   * @param binding Flutter 插件绑定
   */
  onAttachedToEngine(binding: FlutterPluginBinding): void {
    try {
      this.context = binding.getApplicationContext();
      this.channel = new MethodChannel(binding.getBinaryMessenger(), 'webf');
      this.flutterEngine = binding.getFlutterEngine();
      this.channel.setMethodCallHandler(this);
    } catch (error) {
      console.error('webf', 'onAttachedToEngine failed:', error);
    }
  }

  /**
   * 当插件从 Flutter 引擎分离时调用
   * 资源释放关键路径：整段清理逻辑包裹异常保护，
   * 确保任一步骤失败时后续引用清理仍然执行，避免引擎引用残留导致资源泄漏
   * @param binding Flutter 插件绑定
   */
  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    try {
      if (this.channel != null) {
        this.channel.setMethodCallHandler(null);
        this.channel = null;
      }

      if (this.flutterEngine != null) {
        const webf = WebF.get(this.flutterEngine);
        if (webf != null) {
          try {
            webf.destroy();
          } catch (error) {
            console.error('webf', 'WebF.destroy failed:', error);
          }
        }
        this.flutterEngine = null;
      }

      this.webF = undefined;
      this.context = null;
    } catch (error) {
      console.error('webf', 'onDetachedFromEngine failed:', error);
    }
  }

  /**
   * 获取 WebF 实例
   * @returns WebF 实例
   */
  private getWebF(): WebF | undefined {
    if (this.webF == null && this.flutterEngine != null) {
      // 先尝试获取已存在的实例
      this.webF = WebF.get(this.flutterEngine);

      // 如果不存在，则创建新实例
      if (this.webF == null) {
        this.webF = new WebF(this.flutterEngine);
      }
    }
    return this.webF;
  }

  /**
   * 处理来自 Flutter 侧的 MethodChannel 调用（关键路径）
   * 整体包裹异常保护：任何 ArkTS 侧异常都会被转换为 PlatformException
   * （result.error）回传 Flutter 侧，避免异常作为未处理异常中断调用链
   * @param call 方法调用信息
   * @param result 方法调用结果回调
   */
  onMethodCall(call: MethodCall, result: MethodResult): void {
    try {
      switch (call.method) {
        case 'getDynamicLibraryPath': {
          const webf = this.getWebF();
          result.success(webf == null ? '' : webf.getDynamicLibraryPath());
          break;
        }
        case 'getTemporaryDirectory': {
          result.success(this.getTemporaryDirectory());
          break;
        }
        default: {
          result.notImplemented();
          break;
        }
      }
    } catch (error) {
      let errorMessage: string = 'unknown error';
      if (error instanceof Error && error.message != null) {
        errorMessage = error.message;
      }
      console.error('webf', 'onMethodCall failed for method ' + call.method + ':', error);
      result.error('webf_error', 'Method ' + call.method + ' failed: ' + errorMessage, null);
    }
  }

  /**
   * 获取临时目录路径
   * @returns 临时目录路径
   */
  private getTemporaryDirectory(): string {
    if (this.context == null) {
      return '/tmp/WebF';
    }

    try {
      return this.context.cacheDir + '/WebF';
    } catch (error) {
      console.error('Failed to get cache directory:', error);
      return '/tmp/WebF';
    }
  }

  /**
   * 获取当前上下文
   * @returns 应用上下文
   */
  public getContext(): common.Context | null {
    return this.context;
  }

  /**
   * 获取 Flutter 引擎
   * @returns Flutter 引擎实例
   */
  public getFlutterEngine(): FlutterEngine | null {
    return this.flutterEngine;
  }
}