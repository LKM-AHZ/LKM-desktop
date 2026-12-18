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

// WebfPlugin.getTemporaryDirectory 依赖 this.context.cacheDir，
// 这里提供两个鸭子类型 Context：
// - FakeContext：cacheDir 返回固定路径，覆盖正常拼接分支；
// - ThrowingContext：cacheDir 读取必抛异常，覆盖 catch 兜底分支。
// 使用时经 as Object as common.Context 转换后传入 FakePluginBinding。

import common from '@ohos.app.ability.common';

export class FakeContext {
  private readonly dir: string;

  constructor(dir: string) {
    this.dir = dir;
  }

  get cacheDir(): string {
    return this.dir;
  }
}

export class ThrowingContext {
  get cacheDir(): string {
    throw new Error('cacheDir access failed on purpose');
  }
}

/** 把鸭子类型 Context 转成 common.Context 供插件消费。 */
export function asContext(fake: FakeContext | ThrowingContext): common.Context {
  return fake as Object as common.Context;
}
