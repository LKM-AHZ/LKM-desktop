/*
 * Copyright (C) 2026 Huawei Device Co., Ltd.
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

// 记录型 MethodResult Mock：捕获 success / error / notImplemented 回调，
// 供用例断言插件方法恰好回调一次且回调类型符合预期。

import { Any, MethodResult } from '@ohos/flutter_ohos';

export class MockMethodResult implements MethodResult {
  /** success() 回调次数。 */
  public successCount: number = 0;
  /** 最近一次 success() 携带的值。 */
  public successValue: Any = null;
  /** error() 回调次数。 */
  public errorCount: number = 0;
  /** 最近一次 error() 的错误码。 */
  public errorCode: string | null = null;
  /** 最近一次 error() 的错误信息。 */
  public errorMessage: string | null = null;
  /** notImplemented() 回调次数。 */
  public notImplementedCount: number = 0;

  success(result: Any): void {
    this.successCount++;
    this.successValue = result;
  }

  error(errorCode: string, errorMessage: string, errorDetails: Any): void {
    this.errorCount++;
    this.errorCode = errorCode;
    this.errorMessage = errorMessage;
  }

  notImplemented(): void {
    this.notImplementedCount++;
  }

  /** 回调总数（success + error + notImplemented）。 */
  totalCalls(): number {
    return this.successCount + this.errorCount + this.notImplementedCount;
  }
}

/**
 * success() 必抛异常的 MethodResult：
 * 用于触发 WebfPlugin.onMethodCall 的整体异常保护分支，
 * 验证 ArkTS 侧异常被转换为 result.error 回传而不是崩溃。
 */
export class ThrowingSuccessResult extends MockMethodResult {
  success(result: Any): void {
    throw new Error('success callback failed on purpose');
  }
}
