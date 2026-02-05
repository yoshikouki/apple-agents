# Foundation Models Overview

このリファレンスは Apple Foundation Models の公式ドキュメントを前提に、
Agent Skills を作る際の要点だけを簡潔に整理する。

## Scope
- Agents / Tools / Prompts の設計
- 権限と安全性の前提
- 実装に必要な構成要素の整理

## Key Elements
- Agent: 目的と役割、入力/出力、ガードレールを定義する。
- Tool: アプリ内能力や外部サービスを安全に露出する。
- Prompt: 役割、制約、失敗時の挙動を明示する。

## Integration Notes
- UI/UX と整合する体験設計を行う。
- Privacy/Safety の要件を最初に固定する。
- 失敗を想定したフォールバックを設計する。
