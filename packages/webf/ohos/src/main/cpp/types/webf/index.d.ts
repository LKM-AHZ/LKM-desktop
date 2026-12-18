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

export const initializeNapi: (context: object, loadClass: object) => void;
export const setNapiActivity: (activety: object, context: object) => void;
export const resumeWith: (port: number, result: number) => void;
export const invoke: (port: number, isolateId: number, funcCall: (port: number, method: object, args: object) => object, proxy: number, method: object, args: object, isBlocking: boolean, mayEnterIsolate: boolean) => void;
export const cleanUp: (result: number) => void;
export const clean: (port: number) => void;
export const fromReferenceAddress: (addr: number) => Array<object>;