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

// 轻量假引擎：WebF 仅把 FlutterEngine 当作静态注册表 Map 的键使用，
// 不触达引擎真实能力，因此用带自增标识的空对象经
// as Object as FlutterEngine 转换即可满足测试需要。

import { FlutterEngine } from '@ohos/flutter_ohos';

export class MockFlutterEngine {
  private static nextId: number = 1;
  /** 引擎唯一标识，用于区分不同实例。 */
  public readonly engineId: number;

  constructor() {
    this.engineId = MockFlutterEngine.nextId;
    MockFlutterEngine.nextId++;
  }
}

/** 以鸭子类型把 MockFlutterEngine 当作 FlutterEngine 使用。 */
export function asEngine(mock: MockFlutterEngine): FlutterEngine {
  return mock as Object as FlutterEngine;
}
