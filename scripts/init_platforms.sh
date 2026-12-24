#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo ">>> [1/3] 为 apps/example_app 补齐多端原生壳 (ohos, android, ios, web)..."
cd "$ROOT_DIR/apps/example_app"
if flutter create --help | grep -q "ohos"; then
  flutter create --platforms=ohos,android,ios,web --org=com.zui .
else
  echo "⚠️ 当前 PATH 中的 Flutter 非鸿蒙定制版，先生成 android/ios/web；切换到鸿蒙版 SDK 后可再执行: flutter create --platforms=ohos ."
  flutter create --platforms=android,ios,web --org=com.zui .
fi

echo ">>> [2/3] 为 apps/widgetbook 补齐 Web/桌面壳..."
cd "$ROOT_DIR/apps/widgetbook"
flutter create --platforms=web,macos,android,ios --org=com.zui .

echo ">>> [3/3] 执行 melos bootstrap 关联全仓工作区..."
cd "$ROOT_DIR"
dart pub get
dart run melos bootstrap

echo "✅ ZUI Monorepo 初始化完成！"
