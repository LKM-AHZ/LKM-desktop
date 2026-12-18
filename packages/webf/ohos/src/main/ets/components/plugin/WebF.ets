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
  FlutterEngine,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
} from '@ohos/flutter_ohos';

/**
 * WebF 类 - HarmonyOS ETS 实现
 * 用于管理 WebF 实例和 Flutter 引擎的集成
 */
export class WebF {
  private dynamicLibraryPath: string = '';
  private flutterEngine: FlutterEngine | null = null;
  private handler: MethodCallHandler | null = null;
  // 线程安全说明：ArkTS 宿主侧对 sdkMap 的全部读写均发生在 Flutter 主线程
  // （onAttachedToEngine / onDetachedFromEngine / onMethodCall 均在主线程回调），
  // 不存在 Worker 线程并发访问场景，因此无需额外加锁；
  // 若未来引入 Worker 线程访问该静态 Map，需要补充锁机制保证并发安全。
  private static sdkMap: Map<FlutterEngine, WebF> = new Map();

  /**
   * 构造函数
   * @param flutterEngine Flutter 引擎实例
   */
  constructor(flutterEngine: FlutterEngine) {
    if (flutterEngine != null) {
      this.flutterEngine = flutterEngine;
      WebF.sdkMap.set(flutterEngine, this);
    } else {
      throw new Error('flutter engine must not be null.');
    }
  }

  /**
   * 获取指定 Flutter 引擎对应的 WebF 实例
   * @param engine Flutter 引擎
   * @returns WebF 实例或 undefined
   */
  public static get(engine: FlutterEngine): WebF | undefined {
    return WebF.sdkMap.get(engine);
  }

  /**
   * 注册方法调用处理器
   * @param handler 方法调用处理器
   */
  public registerMethodCallHandler(handler: MethodCallHandler): void {
    this.handler = handler;
  }

  /**
   * 设置动态库路径
   * @param value 动态库路径
   */
  public setDynamicLibraryPath(value: string): void {
    this.dynamicLibraryPath = value;
  }

  /**
   * 获取动态库路径
   * @returns 动态库路径，如果未设置则返回空字符串
   */
  public getDynamicLibraryPath(): string {
    return this.dynamicLibraryPath != null ? this.dynamicLibraryPath : '';
  }

  /**
   * 获取方法调用处理器
   * @returns 方法调用处理器
   */
  public getMethodCallHandler(): MethodCallHandler | null {
    return this.handler;
  }

  /**
   * 获取 Flutter 引擎实例
   * @returns Flutter 引擎实例
   */
  public getFlutterEngine(): FlutterEngine | null {
    return this.flutterEngine;
  }

  /**
   * 销毁 WebF 实例
   * 清理资源并从静态映射中移除
   */
  public destroy(): void {
    if (this.flutterEngine != null) {
      WebF.sdkMap.delete(this.flutterEngine);
      this.flutterEngine = null;
    }
    this.handler = null;
    this.dynamicLibraryPath = '';
  }

  /**
   * 获取所有已注册的 WebF 实例数量
   * @returns 实例数量
   */
  public static getInstanceCount(): number {
    return WebF.sdkMap.size;
  }

  /**
   * 清理所有 WebF 实例
   * 先收集所有键再逐个销毁，避免迭代期间修改 Map；
   * 每个实例的销毁均带异常保护，单个实例销毁失败不影响其余实例清理，
   * 最终 clear 兜底确保注册表不残留半销毁实例
   */
  public static clearAllInstances(): void {
    const engines: FlutterEngine[] = [];
    WebF.sdkMap.forEach((webf: WebF, engine: FlutterEngine) => {
      engines.push(engine);
    });
    for (const engine of engines) {
      const webf: WebF | undefined = WebF.sdkMap.get(engine);
      if (webf != null) {
        try {
          webf.destroy();
        } catch (error) {
          console.error('webf', 'clearAllInstances: destroy failed:', error);
          WebF.sdkMap.delete(engine);
        }
      }
    }
    WebF.sdkMap.clear();
  }
}