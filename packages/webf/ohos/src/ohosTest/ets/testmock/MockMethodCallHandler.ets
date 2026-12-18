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

// 记录型 MethodCallHandler Mock：统计 onMethodCall 被回调的次数，
// 供 WebF.registerMethodCallHandler / destroy 用例断言处理器存取行为。

import { MethodCall, MethodCallHandler, MethodResult } from '@ohos/flutter_ohos';

export class MockMethodCallHandler implements MethodCallHandler {
  /** onMethodCall 被回调的次数。 */
  public callCount: number = 0;
  /** 最近一次回调的方法名。 */
  public lastMethod: string | null = null;

  onMethodCall(call: MethodCall, result: MethodResult): void {
    this.callCount++;
    this.lastMethod = call.method;
    result.notImplemented();
  }
}
