#import "./style.typ": *

#show: thesis.with()

#title(date: datetime(year: 2026, month: 12, day: 16), id:"電23-109", name:"鶴田 寛大")

#let table-rule = 0.45pt + luma(85)
#let cell-align(x, y) = if x == 0 or y == 0 { center + horizon } else { right + horizon }
#let best(body) = text(fill: rgb("#1565c0"), body)
#let worst(body) = text(fill: rgb("#c62828"), body)

= はじめに

前回選定した4種類の報酬関数について、固定条件学習とランダム条件学習を比較した。
学習後の制御性能と学習間のばらつきから、固定ゲイン制御との比較に用いる最終候補を選定した。

= 実験方法

式@eq:reward に学習ステップ $k$ の報酬 $r_k$ を、式@eq:jduty にデューティ比変動 $J_("d",k)$を示す。
#v(1em)
$ r_k = 0.5 - P_"D"(e_("D",k)) - k_"duty" J_("d",k) $ <eq:reward>

$ J_("d",k) = 1 / 10 sum_(i=1)^(10) (d_(k,i) - d_(k,i-1))^2 $ <eq:jduty>
#v(1em)
ここで、$e_("D",k)$ は推定減速度と目標減速度の差、$d_(k,i)$ は 1 ms ごとに更新されるデューティ比（0 – 0.9）、$K_"D"$ と $k_"duty"$ はそれぞれ減速度追従誤差とデューティ比変動に対する重み係数である。
式@eq:penalty に追従誤差に対する罰則 $P_"D"(e)$を示す ($delta = 0.05 " m/s"^2$) 。
#v(1em)
$ P_"D"(e) = cases(
  5(1 - exp(-K_"D" e^2)) & "（ガウス型）",
  K_"D" e^2 & "（Huber型，" |e| <= delta "）",
  K_"D" (2 delta |e| - delta^2) & "（Huber型，" |e| > delta "）",
) $ <eq:penalty>
#v(1em)
表@tab:reward に今回比較する4種類の報酬関数を示す。
また表@tab:training に学習条件を示す。
各候補について、固定条件学習とランダム条件学習の2方式で独立に3回ずつ学習した。
ランダム条件学習では、エピソードごとに制動開始回転数と目標減速度倍率を一様分布からランダムに抽出した。

#tab(
  table(
    columns: (1.2fr, 1fr, 1fr),
    align: (center, right, right), stroke: none, inset: (x: 5pt, y: 5pt),
    table.hline(stroke: table-rule),
    table.header([形状], [$K_"D"$], [$k_"duty"$]),
    table.hline(y: 1, stroke: table-rule),
    [ガウス型], [10], [5],
    [ガウス型], [18.7308], [0],
    [ガウス型], [18.7308], [7.5],
    [Huber型], [133.3335], [0],
    table.hline(stroke: table-rule),
  ),
  cap: [比較した報酬関数], lab: <tab:reward>,
)

#pb
#tab(
  table(
    columns: (1.2fr, 1fr, 1.4fr),
    align: center + horizon, stroke: none, inset: (x: 5pt, y: 5pt),
    table.hline(stroke: table-rule),
    table.header([項目], [固定条件学習], [ランダム条件学習]),
    table.hline(y: 1, stroke: table-rule),
    [制動開始回転数], [1000 rpm], [800 – 1200 rpm],
    [目標減速度倍率], [1.0], [0.8 – 1.2],
    table.hline(stroke: table-rule),
  ),
  cap: [学習方式ごとの条件設定], lab: <tab:training>,
)

両学習方式に共通の学習・評価条件および評価区間を以下に示す。

- 共通条件：学習エピソード数は100、独立学習回数は3回とし、10エピソードごとに1000 rpm・1.0倍で3回評価実行
- 評価条件：制動開始回転数を800，1000，1200 rpm、目標減速度倍率を0.8，1.0，1.2倍の全9組合せのうち、基準条件（1000 rpm・1.0倍）を除く8条件（各3試行）で比較
- 評価区間：目標減速度が上限に達するまでをジャーク区間（区間A）、上限到達から回生失効までを最大減速度区間（区間B）
- 最悪RMSE：評価した8条件のうち、条件別平均RMSEが最大となった値

= 実験結果

== 学習方式の比較（固定条件とランダム条件）

区間Bにおける追従RMSEの比較を表@tab:tracking と図@fig:tracking に示す。
ランダム条件学習では全4候補で平均RMSEが悪化し、特にガウス型（$K_"D" = 18.7308$，$k_"duty" = 7.5$）では約48%増加した。
ガウス型（$K_"D" = 18.7308$，$k_"duty" = 0$）は最悪RMSEが約45%低下したものの、平均・最悪RMSEともに最小となったのは固定条件学習のガウス型（$K_"D" = 10$，$k_"duty" = 5$）であった。

#tab(
  table(
    columns: (0.85fr, 0.9fr, 0.65fr, 0.8fr, 0.9fr, 0.85fr, 0.8fr, 0.9fr),
    align: cell-align, stroke: none, inset: (x: 3pt, y: 5pt),
    table.hline(stroke: table-rule),
    table.header([形状], [$K_"D"$], [$k_"duty"$], [固定\ 平均], [ランダム\ 平均], [平均の\ 変化率], [固定\ 最悪], [ランダム\ 最悪]),
    table.hline(y: 1, stroke: table-rule),
    [ガウス], [10], [5], best[0.0191], [0.0237], [+23.9%], best[0.0236], best[0.0280],
    [ガウス], [18.7308], [0], worst[0.0261], [0.0267], best[+2.4%], worst[0.0663], [0.0363],
    [ガウス], [18.7308], [7.5], [0.0204], worst[0.0301], worst[+47.5%], [0.0296], worst[0.0420],
    [Huber], [133.3335], [0], [0.0200], best[0.0220], [+9.9%], [0.0255], [0.0296],
    table.hline(stroke: table-rule),
  ),
  cap: [区間Bの追従RMSE (m/s²)], lab: <tab:tracking>,
)

#imgN(
  ("img/1216-tracking-mean.pdf", "img/1216-tracking-worst.pdf"),
  ("(a) 8条件の平均", "(b) 条件別平均の最大値"),
  cap: [固定条件学習とランダム条件学習の区間B追従RMSE], lab: <fig:tracking>, w: 65mm,
)

次に、8条件平均のデューティ比差分RMSを表@tab:duty と図@fig:duty に示す。
ランダム条件学習によりガウス型（$K_"D" = 10$，$k_"duty" = 5$）およびガウス型（$K_"D" = 18.7308$，$k_"duty" = 0$）では大幅に減少した一方、Huber型（$K_"D" = 133.3335$，$k_"duty" = 0$）では約7.2倍に悪化し、ガウス型（$K_"D" = 18.7308$，$k_"duty" = 7.5$）では学習方式によらず約0.20 ppでほぼ変わらなかった。
このようにデューティ比変動への効果は候補ごとに異なり、区間Bの平均追従性能でも改善が得られなかったため、以降の選定には固定条件学習を採用した。

#tab(
  table(
    columns: (0.8fr, 0.9fr, 0.65fr, 1.15fr, 1.25fr, 0.85fr),
    align: cell-align, stroke: none, inset: (x: 4pt, y: 5pt),
    table.hline(stroke: table-rule),
    table.header([形状], [$K_"D"$], [$k_"duty"$], [固定条件学習], [ランダム条件\ 学習], [変化率]),
    table.hline(y: 1, stroke: table-rule),
    [ガウス], [10], [5], [0.663], [0.199], [−70.0%],
    [ガウス], [18.7308], [0], worst[1.561], [0.307], best[−80.4%],
    [ガウス], [18.7308], [7.5], best[0.202], best[0.195], [−3.6%],
    [Huber], [133.3335], [0], [0.305], worst[2.215], worst[+626.2%],
    table.hline(stroke: table-rule),
  ),
  cap: [デューティ比差分RMS (pp)], lab: <tab:duty>,
)

#img(
  "img/1216-duty.pdf",
  cap: [固定条件学習とランダム条件学習のデューティ比差分RMS], lab: <fig:duty>, w: 65mm,
)

#pb

== 固定条件学習における候補間の比較

表@tab:fixed と図@fig:fixed に固定条件学習における各候補の制御性能を、図@fig:reproducibility に3回の独立学習間の標準偏差を示す。
各指標における候補ごとの特徴は以下の通りである。

- ガウス型（$K_"D" = 10$，$k_"duty" = 5$）：区間Bの平均RMSEおよび最悪RMSEが最小であり、追従性能が最も高い。
- ガウス型（$K_"D" = 18.7308$，$k_"duty" = 7.5$）：デューティ比差分RMSと学習間標準偏差がいずれも最小であり、操作量の滑らかさと学習の再現性に優れる。振動RMSもガウス型（$K_"D" = 10$，$k_"duty" = 5$）と同程度に小さい。
- ガウス型（$K_"D" = 18.7308$，$k_"duty" = 0$）：区間Aの平均RMSEは最小だが、区間Bの追従性能と学習間標準偏差が4候補中で最も悪い。
- Huber型（$K_"D" = 133.3335$，$k_"duty" = 0$）：区間Bの追従性能はガウス型（$K_"D" = 10$，$k_"duty" = 5$）に近いものの、学習間標準偏差が上記のガウス型2候補より大きい。

#tab(
  table(
    columns: (0.75fr, 0.85fr, 0.6fr, 0.85fr, 0.85fr, 0.85fr, 1.4fr, 1.05fr),
    align: cell-align, stroke: none, inset: (x: 3pt, y: 5pt),
    table.hline(stroke: table-rule),
    table.header([形状], [$K_"D"$], [$k_"duty"$], [区間A\ RMSE\ (m/s²)], [区間B\ RMSE\ (m/s²)], [振動\ RMS\ (m/s²)], [デューティ比\ 差分RMS\ (pp)], [学習間\ 標準偏差\ (m/s²)]),
    table.hline(y: 1, stroke: table-rule),
    [ガウス], [10], [5], worst[0.0178], best[0.0191], best[0.0044], [0.663], [0.0058],
    [ガウス], [18.7308], [0], best[0.0144], worst[0.0261], worst[0.0049], worst[1.561], worst[0.0214],
    [ガウス], [18.7308], [7.5], [0.0145], [0.0204], best[0.0044], best[0.202], best[0.0038],
    [Huber], [133.3335], [0], [0.0163], [0.0200], [0.0046], [0.305], [0.0098],
    table.hline(stroke: table-rule),
  ),
  cap: [固定条件学習における基準条件を除く8条件の平均性能], lab: <tab:fixed>,
)

#imgN(
  ("img/1216-fixed-tracking.pdf", "img/1216-fixed-vibration.pdf"),
  ("(a) 区間別追従RMSE", "(b) 振動RMS"),
  cap: [固定条件学習の制御性能], lab: <fig:fixed>, w: 62mm,
)

#img(
  "img/1216-fixed-reproducibility.pdf",
  cap: [固定条件学習における区間B追従RMSEの学習間標準偏差], lab: <fig:reproducibility>, w: 68mm,
)

図@fig:waveforms に1200 rpm・1.2倍における4候補のトルク波形、トルク誤差波形、デューティ比波形、および推定減速度誤差のFFT結果を示す。
全候補とも目標トルク（最大値1.555 N·m）に概ね追従しているが、1.5 s以降の回生失効付近ではHuber型（$K_"D" = 133.3335$，$k_"duty" = 0$）などでデューティ比変動がやや大きい。
FFT振幅はいずれの候補も全帯域で0.0035 m/s²未満に収まっている。

#imgN(
  (
    "img/1216-wave-torque.pdf",
    "img/1216-wave-torque-error.pdf",
    "img/1216-wave-duty.pdf",
    "img/1216-wave-fft.pdf",
  ),
  (
    "(a) トルク波形",
    "(b) トルク誤差波形",
    "(c) デューティ比波形",
    "(d) 推定減速度誤差のFFT",
  ),
  cap: [1200 rpm・1.2倍における4候補の制御波形とFFT結果], lab: <fig:waveforms>, w: 60mm,
)

最終候補として固定条件学習のガウス型（$K_"D" = 10$，$k_"duty" = 5$）とガウス型（$K_"D" = 18.7308$，$k_"duty" = 7.5$）を選定した。
前者は最大減速度区間の追従精度、後者はデューティ比変動の抑制と再現性に優れており、特性の異なる2候補を残すことで固定ゲイン制御との比較を多角的に行える。

= 今後の予定

- 目標減速度変更
- 外乱の付与

#pb

= 参考資料

学習途中（1000 rpm・1.0倍）における追従RMSEの推移を図@fig:learning に示す。
実線は3回の独立学習の平均、帯はその最小値から最大値の範囲を表す（縦軸は対数表示）。

#img(
  "img/1216-learning-curves.pdf",
  cap: [定期評価における区間Aおよび区間Bの追従RMSE], lab: <fig:learning>, w: 145mm,
)

学習後の全9条件における区間B追従RMSE（3回の独立学習の平均）を図@fig:conditions に示す。

#img(
  "img/1216-condition-heatmaps.pdf",
  cap: [制動条件ごとの区間B追従RMSE], lab: <fig:conditions>, w: 145mm,
)
