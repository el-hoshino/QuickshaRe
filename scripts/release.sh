#!/bin/bash
set -euo pipefail

usage() {
  echo "Usage: ./scripts/release.sh [-v X.Y.Z | --help]"
  echo "  -v X.Y.Z   リリース PR の作成、マージ監視、審査用の下書き作成の手順を表示"
  echo "  -h, --help このヘルプを表示（引数なしでも表示）"
  echo "AI はビルドや掲載情報のアップロードと「審査用に追加」まで担当できます。"
  echo "Apple に審査を依頼する最後の「審査へ提出」は人間が行います。"
}

if [[ $# == 0 || ( $# == 1 && ( $1 == -h || $1 == --help ) ) ]]; then
  usage
elif [[ $# == 2 && $1 == -v && $2 =~ ^(0|[1-9][0-9]*)(\.(0|[1-9][0-9]*)){2}$ ]]; then
  echo "RELEASING.md に従い、$2 のドラフト PR を feature/bump-version-$2 から main に作成してください。"
  echo "PR の URL を報告し、同じセッションで次のコマンドを実行して担当者のマージを待ってください。"
  echo "python3 scripts/check-release.py watch $2 \"\$pr_sha\" \"\$pr_number\""
  echo "検査後、Xcode Cloud のビルドを選択してください。未アップロードの場合、AI がビルドをアップロードできます。"
  echo "AI は画面や API で掲載情報・審査情報・スクリーンショットを保存し、承認後の自動リリースを設定できます。"
  echo "「審査用に追加」で「審査準備完了」になったら、担当者に下書きのリンクを渡して停止してください。"
  echo "「審査へ提出」で Apple に審査を依頼するのは、再提出も含め人間だけです。AI は API や自動化でもこの最終操作を実行しないでください。"
else
  usage >&2
  exit 2
fi
