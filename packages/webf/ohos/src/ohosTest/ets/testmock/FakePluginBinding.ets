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

// FlutterPluginBinding 的最小 Fake：提供 onAttachedToEngine /
// onDetachedFromEngine 所需的 getApplicationContext / getBinaryMessenger /
// getFlutterEngine 三个 getter。传入插件前通过 as Object as
// FlutterPluginBinding 做结构化转换（鸭子类型）。

import { BinaryMessenger, FlutterEngine } from '@ohos/flutter_ohos';
import common from '@ohos.app.ability.common';

export class FakePluginBinding {
  private readonly messenger: BinaryMessenger;
  private readonly appContext: common.Context | null;
  private readonly engine: FlutterEngine | null;

  constructor(messenger: BinaryMessenger, appContext: common.Context | null, engine: FlutterEngine | null) {
    this.messenger = messenger;
    this.appContext = appContext;
    this.engine = engine;
  }

  getApplicationContext(): common.Context | null {
    return this.appContext;
  }

  getBinaryMessenger(): BinaryMessenger {
    return this.messenger;
  }

  getFlutterEngine(): FlutterEngine | null {
    return this.engine;
  }
}

/**
 * getApplicationContext() 必抛异常的 Binding：
 * 覆盖 WebfPlugin.onAttachedToEngine 的 catch 保护分支。
 */
export class ThrowingPluginBinding extends FakePluginBinding {
  constructor(messenger: BinaryMessenger) {
    super(messenger, null, null);
  }

  getApplicationContext(): common.Context | null {
    throw new Error('getApplicationContext failed on purpose');
  }
}
