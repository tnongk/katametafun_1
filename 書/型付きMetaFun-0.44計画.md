# 型付き MetaFun 0.44 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.43.0
- 状態: 0.44 完成
- 主題: 配列の要素型を全登録型へ広げる
- 実装経路: Lua 前処理。型消去後は配布版 MPLIB で実行する

## 1. 目標

0.44 では、0.43 計画の引き継ぎ項目のうち、三次元配列と suffix 構文を除く最小スライスを型付き表層へ足す。配列は選んだ型の欠けた組み合わせなので、登録済みの型はすべて `[]` / `[][]` の要素になれる。

```metapost
path routes[];
pen strokes[];
closedpath shapes[];
length widths[];
routes[1] := origin -- point(10, 0);
strokes[1] := pencircle scaled 1pt;
shapes[1] := fullcircle;
widths[1] := 1cm;
draw routes[1] withpen strokes[1];
fill shapes[1];
```

0.43 までの添字規則（Scalar 添字、一次元は一つ、二次元はちょうど二つ）は変えない。

## 2. 採用する構文案

```text
array_suffix = "[]" | "[][]" ;
```

要素型は宣言に使えるすべての型とする。`path`、`closedpath`、`pen`、`vector`、`length`、`angle`、`transform`、`picture`、`string`、`boolean` を 0.40〜0.43 の Scalar / Point / Color / CmykColor に加える。

ClosedPath の部分型規則は要素でも同じである。`path routes[]; routes[1] := fullcircle;` は受理し、`closedpath shapes[]; shapes[1] := origin -- point(1, 0);` は拒否する。`fill routes[1]` は開路として拒否する。

型消去は各型の通常の消去名のままとする。`path routes[]` は `path routes[]`、`length widths[]` は `numeric widths[]` である。

## 3. 対象外

0.44 では次を扱わない。

- 三次元以上の配列
- 部分添字
- `def foo(suffix x)` など suffix 引数付きマクロ
- suffix 付きラベルと `image` の位置合わせ

## 4. 作業項目

- [x] 配列要素型の白リストを外す
- [x] Path / ClosedPath / Pen 配列の成功と拒否を試験する
- [x] Length など残りの登録型も同じ規則で受理する
- [x] 試験、仕様、README、CHANGELOG、valid フィクスチャを更新

## 5. 完成条件

1. `path routes[]; draw routes[1] withpen strokes[1];` が検査できる。
2. `fill` は `closedpath shapes[]` の要素だけを受理する。
3. `path routes[]` への開路代入は受理し、`closedpath` 配列への開路代入は拒否する。
4. 三次元宣言の拒否と 0.43 までの試験を維持する。

## 6. 0.45 以降への引き継ぎ

1. 三次元以上の配列
2. `def foo(suffix x)` など suffix 引数付きマクロ
3. suffix 付きラベルと `image` の位置合わせ

## 7. 関連文書

- [型付きMetaFun-0.43計画.md](./型付きMetaFun-0.43計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
