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

// 测试对 BinaryMessenger 的可观测 Mock 实现。
// 记录 setMessageHandler 的注册/注销与 send 的调用次数，便于断言通道注册行为。

import {
  BinaryMessenger,
  BinaryReply,
  BinaryMessageHandler,
  TaskQueue,
  TaskQueueOptions
} from '@ohos/flutter_ohos/src/main/ets/plugin/common/BinaryMessenger';
import SendableBinaryMessageHandler from '@ohos/flutter_ohos/src/main/ets/plugin/common/SendableBinaryMessageHandler';

class MockTaskQueue implements TaskQueue {
}

export class MockBinaryMessenger implements BinaryMessenger {
  /** setMessageHandler() 注册过的通道名（按调用顺序）。 */
  public handlerChannelNames: Array<string> = [];
  /** 通道名 -> 已注册的消息处理器。 */
  public handlers: Map<string, ESObject> = new Map<string, ESObject>();
  /** 已注销（handler 为 null）的通道名列表。 */
  public clearedChannelNames: Array<string> = [];
  /** send() 被调用的总次数。 */
  public sendCount: number = 0;

  makeBackgroundTaskQueue(options?: TaskQueueOptions): TaskQueue {
    return new MockTaskQueue();
  }

  send(channel: String, message: ArrayBuffer | null, callback?: BinaryReply | null): void {
    this.sendCount++;
    if (callback) {
      // 立即回以 null 应答，模拟 Dart 侧无返回，让上层 Reply 回调同步执行。
      callback.reply(null);
    }
  }

  setMessageHandler(
    channel: String,
    handler: BinaryMessageHandler | SendableBinaryMessageHandler | null,
    taskQueue?: TaskQueue,
    ...args: Object[]
  ): void {
    const channelName: string = `${channel}`;
    this.handlerChannelNames.push(channelName);
    if (handler != null) {
      this.handlers.set(channelName, handler as ESObject);
    } else {
      this.handlers.delete(channelName);
      this.clearedChannelNames.push(channelName);
    }
  }

  /** 获取指定通道当前注册的处理器，未注册返回 null。 */
  getHandler(channel: string): ESObject | null {
    return this.handlers.has(channel) ? this.handlers.get(channel) : null;
  }

  /** 指定通道是否注册过处理器。 */
  hasRegistered(channel: string): boolean {
    return this.handlerChannelNames.indexOf(channel) !== -1;
  }
}
