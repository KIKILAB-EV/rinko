#import "./style.typ": *

#show: thesis.with()

#set page(margin: (top: 28mm, bottom: 31mm, x: 30mm))

#title(date: datetime(year: 2026, month: 12, day: 9), id: "電23-153", name: "細川 智")

#let data-table(columns, headers, rows, numeric: (), divide: (), size: 9.5pt, row-inset: 3pt, header-rows: 1) = {
  set text(size: size)
  let rule = 0.45pt + luma(90)
  table(
    columns: columns,
    stroke: none,
    align: (x, y) => if y >= header-rows and x in numeric { right + horizon } else { center + horizon },
    inset: (x: 2.6pt, y: row-inset),
    table.hline(stroke: rule),
    table.header(..headers),
    table.hline(y: header-rows, stroke: rule),
    ..divide.map(x => table.vline(x: x, start: header-rows, stroke: 0.35pt + luma(185))),
    ..rows.flatten(),
    table.hline(stroke: rule),
  )
}

#let paired-tracking-table(rows, zero-errors, row-inset:3pt) = {
  let metrics = ([ジャーク\ RMSE], [最大減速\ RMSE], [$d$変動\ RMS], [振動\ RMS])
  let pairs = range(0, rows.len(), step: 2).map(i => {
    let first = rows.at(i)
    first.slice(0, 2) + (zero-errors.at(calc.quo(i, 2)),) + first.slice(3) + rows.at(i + 1).slice(3)
  })
  data-table(
    (13mm, 15mm, 14mm) + (1fr,) * 8,
    (
      table.cell(rowspan: 2, [形状]),
      table.cell(rowspan: 2, [$K_"D"$]),
      table.cell(rowspan: 2, [$e_0$\ ($"m/s"^2$)]),
      table.cell(colspan: 4, [$k_"duty" = 0$]),
      table.cell(colspan: 4, [$k_"duty" = 5$]),
    ) + (metrics + metrics).map(text.with(size: 8pt)),
    pairs, numeric: range(1, 11), divide: (3, 7), size: 9pt, row-inset: 0.5em, header-rows: 2,
  )
}

#let shapes = (
  ("ガウス", "10", "0", "0.0220", "0.29", "0.0042"),
  ("ガウス", "10", "5", "0.0147", "0.18", "0.0044"),
  ("絶対値", "2.4690", "0", "0.0084", "1.40", "0.0058"),
  ("絶対値", "2.4690", "5", "0.0131", "0.84", "0.0053"),
  ("Huber", "49.3802", "0", "0.0129", "0.40", "0.0044"),
  ("Huber", "49.3802", "5", "0.0142", "0.93", "0.0061"),
  ("二乗", "49.3802", "0", "0.0284", "1.95", "0.0061"),
  ("二乗", "49.3802", "5", "0.0218", "1.35", "0.0066"),
)

// 形状、K_D、k_duty、ジャーク区間RMSE、最大減速度区間RMSE、デューティ比変動RMS、振動RMS
#let tracking-at-tolerance = (
  ("ガウス", "42.1442", "0", "0.0225", "0.0192", "0.26", "0.0043"),
  ("ガウス", "42.1442", "5", "0.0202", "0.0195", "0.19", "0.0043"),
  ("絶対値", "10", "0", "0.0189", "0.0167", "0.29", "0.0044"),
  ("絶対値", "10", "5", "0.0131", "0.0261", "0.22", "0.0042"),
  ("Huber", "200", "0", "0.0131", "0.0175", "0.36", "0.0044"),
  ("Huber", "200", "5", "0.0186", "0.0258", "0.19", "0.0046"),
  ("二乗", "200", "0", "2.8295", "1.2517", "76.85", "0.0127"),
  ("二乗", "200", "5", "0.0130", "0.0764", "0.86", "0.0097"),
)

#let tracking-sweep = (
  ("ガウス", "13.7614", "0", "0.0129", "0.0202", "0.34", "0.0044"),
  ("ガウス", "13.7614", "5", "0.0228", "0.0210", "0.22", "0.0042"),
  ("ガウス", "18.7308", "0", "0.0133", "0.0154", "0.27", "0.0040"),
  ("ガウス", "18.7308", "5", "0.0244", "0.0230", "0.20", "0.0045"),
  ("ガウス", "26.9723", "0", "0.0183", "0.0150", "0.46", "0.0047"),
  ("ガウス", "26.9723", "5", "0.0169", "0.0189", "0.14", "0.0044"),
  ("絶対値", "3.75", "0", "0.0119", "0.0140", "0.65", "0.0054"),
  ("絶対値", "3.75", "5", "0.0190", "0.0180", "0.30", "0.0043"),
  ("絶対値", "5", "0", "0.0194", "0.0151", "0.69", "0.0053"),
  ("絶対値", "5", "5", "0.0188", "0.0151", "0.73", "0.0051"),
  ("絶対値", "7.5", "0", "0.0781", "0.0275", "0.60", "0.0052"),
  ("絶対値", "7.5", "5", "0.0190", "0.0190", "0.23", "0.0045"),
  ("Huber", "66.6665", "0", "0.0148", "0.0548", "0.32", "0.0051"),
  ("Huber", "66.6665", "5", "0.0203", "0.0169", "0.15", "0.0046"),
  ("Huber", "100", "0", "0.0178", "0.0183", "0.29", "0.0048"),
  ("Huber", "100", "5", "0.0178", "0.0180", "0.21", "0.0044"),
  ("Huber", "133.3335", "0", "0.0135", "0.0084", "0.40", "0.0047"),
  ("Huber", "133.3335", "5", "0.0150", "0.0152", "0.34", "0.0043"),
)

#let duty-variation = (
  ("Huber", "133.3335", "0", "0.0135", "0.0084", "0.40", "0.0047"),
  ("Huber", "133.3335", "1.25", "0.0352", "0.0151", "0.28", "0.0043"),
  ("Huber", "133.3335", "2.5", "0.0224", "0.0235", "0.18", "0.0047"),
  ("Huber", "133.3335", "5", "0.0150", "0.0152", "0.34", "0.0043"),
  ("Huber", "133.3335", "7.5", "0.0241", "0.0221", "0.22", "0.0044"),
  ("Huber", "133.3335", "10", "0.0177", "0.0201", "0.24", "0.0045"),
  ("ガウス", "18.7308", "0", "0.0133", "0.0154", "0.27", "0.0040"),
  ("ガウス", "18.7308", "1.25", "0.0150", "0.0161", "0.61", "0.0049"),
  ("ガウス", "18.7308", "2.5", "0.0185", "0.0256", "0.27", "0.0046"),
  ("ガウス", "18.7308", "5", "0.0244", "0.0230", "0.20", "0.0045"),
  ("ガウス", "18.7308", "7.5", "0.0171", "0.0169", "0.17", "0.0043"),
  ("ガウス", "18.7308", "10", "0.0161", "0.0270", "0.40", "0.0047"),
)

#let gaussian-10 = (
  ("0", "0.0232", "0.0220", "0.29", "0.0042"),
  ("1.25", "0.0190", "0.0210", "0.17", "0.0046"),
  ("2.5", "0.0189", "0.0240", "0.21", "0.0045"),
  ("5", "0.0184", "0.0147", "0.18", "0.0044"),
  ("7.5", "0.0230", "0.0210", "0.17", "0.0043"),
  ("10", "0.0265", "0.0212", "0.20", "0.0043"),
)

#let candidates = (
  ("Huber", "133.3335", "0", "0.0135", "0.0084", "0.40", "0.0047", "39"),
  ("ガウス", "18.7308", "0", "0.0133", "0.0154", "0.27", "0.0040", "34"),
  ("ガウス", "10", "5", "0.0184", "0.0147", "0.18", "0.0044", "38"),
  ("ガウス", "18.7308", "7.5", "0.0171", "0.0169", "0.17", "0.0043", "35"),
)

#let shape-headers = ([形状], [$K_"D"$], [$k_"duty"$])
#let jerk-rmse = [ジャーク区間\ RMSE ($"m/s"^2$)]
#let steady-rmse = [最大減速度区間\ RMSE ($"m/s"^2$)]
#let duty-rms = [デューティ比\ 変動RMS (pp)]
#let vibration-rms = [振動RMS\ ($"m/s"^2$)]

= はじめに

回生制動の減速度が目標に追従するよう、強化学習でPIDゲインを調整した。
報酬関数に用いる追従誤差罰則の形状と、デューティ比の変動に対する重みを変え、実機で減速度の追従性と振動を比較した。

= 実験方法

== 報酬関数

学習ステップ $k$ の報酬 $r_k$ は、基準値0.5から減速度の追従誤差とデューティ比の変動に対する罰則を差し引いて求めた。

$ r_k = 0.5 - P_"D" (e_("D",k)) - k_"duty" J_("d",k) $ <eq:reward>

$D$ は減速度、$d$ はデューティ比（0–0.9）、$e_("D",k)$ は推定減速度と目標減速度の差である。
$K_"D"$ と $k_"duty"$ は、それぞれ減速度誤差とデューティ比変動の重みである。

PIDゲインを更新する10 msの間に、デューティ比 $d_(k,i)$ を1 msごとに更新する。
$J_("d",k)$ は、その10回分のデューティ比変動の二乗平均である。

$ J_("d",k) = 1/10 sum_(i=1)^10 (d_(k,i) - d_(k,i-1))^2 $ <eq:duty>

== 追従誤差罰則の形状

追従誤差 $e$ に対する罰則 $P_"D"(e)$ は次の4形状とし、対応する報酬を図@fig:reward-shapes に示す。

#grid(
  columns: (10em, 1fr),
  rows:1.5em,
  column-gutter: 3mm,
  row-gutter: 3mm,
  [ガウス型:],[ $P_"D" (e) = 5(1 - exp(-K_"D" e^2))$],
  [絶対値型:],[$P_"D" (e) = K_"D" abs(e)$],
  [二乗型:],[$P_"D" (e) = K_"D" e^2$],
  [Huber型:],[$P_"D" (e) = cases(
  K_"D" e^2 & abs(e) <= delta,
  K_"D" (2 delta abs(e) - delta^2) & abs(e) > delta,
)#h(1em), delta=0.05" m/s"^2$],
)

#img(
  "img/1209-reward-shapes.svg",
  cap: [減速度追従誤差に対する報酬の形状],
  lab: <fig:reward-shapes>, w: 147mm,
)

== 実機学習と評価指標

各学習100エピソード実施し、10エピソードごとにモデルを3回評価した。
各表の値は学習終了時の3回の平均である。
目標減速度が上限に達するまでをジャーク区間、その後回生失効までを最大減速度区間とした。
各学習においてジャーク区間と最大減速度区間において減速度の目標値に対する二乗平均平方根誤差#h(0.5em) (RMSE) とデューティ比の変動および減速度の振動の二乗平均平方根 (RMS) を求めた。

$hat(D)_i$ と $D_("ref",i)$ は推定トルクから計算した減速度および目標減速度、$N$ は区間内の点数である。
振動RMSは、最大減速度区間の推定減速度を周波数解析し、2–40 Hzの帯域内に含まれる振動成分の二乗平均平方根を求め、デューティ比変動RMSでは1 msごとの $d$ の変動を用いた。

#grid(
  columns: (1.13fr, 1fr),
  column-gutter: 5mm,
  [$ "RMSE" = sqrt(1/N sum_(i=1)^N (hat(D)_i - D_("ref",i))^2) $ <eq:rmse>],
  [$ "RMS"(x) = sqrt(1/N sum_(i=1)^N x_i^2) $ <eq:rms>],
)

= 実験結果

== 罰則形状による違い

表@tab:shape および図@fig:shape-comparison に、追従誤差罰則の形状による制御性能の違いを示す。
従来の学習で用いていたガウス型（$K_"D" = 10$）を基準とし、他の関数形状においても$P_"D"(e)$が許容誤差$e=0.05$ $"m/s"^2$において従来と報酬が同じになるよう$K_"D"$を設定した。
デューティ比の変動に対する係数は、罰則を与えない$k_"duty"=0$と、係数探索で良好な制御性能が得られた$k_"duty"=5$の2条件を比較した。



絶対値型（$k_"duty" = 0$）は追従RMSEが最小で、デューティ比変動RMSは1.40 ppであった。
二乗型は両指標が大きかった。

#tab(
  data-table(
    (19mm, 19mm, 13mm, 1fr, 1fr, 1fr),
    shape-headers + (steady-rmse, duty-rms, vibration-rms),
    shapes, numeric: (1, 2, 3, 4, 5), row-inset: 0.5em,
  ),
  cap: [追従誤差罰則の形状による違い], lab: <tab:shape>,
)

#block(breakable: false)[
#align(center, text(size: 9pt)[
        #box(rect(width: 3mm, height: 1.8mm, fill: rgb("#1f77b4"), stroke: none))
        $k_"duty" = 0$
        #h(3mm)
        #box(rect(width: 3mm, height: 1.8mm, fill: rgb("#ff7f0e"), stroke: none))
        $k_"duty" = 5$
      ]
)
#imgN(("img/1209-shape-rmse.svg", "img/1209-shape-duty.svg", "img/1209-shape-vibration.svg"),
  ("(a) 減速度誤差RMSE", "(b) デューティ比変動RMS", "(c) 振動RMS"),
  cap: [形状による最大減速度区間の制御性能の違い], cols: 3, w: 39mm, lab: <fig:shape-comparison>
)
]

== 追従誤差罰則項係数の探索

加速度の識別閾値を参考に許容誤差を0.05 $"m/s"^2$、5 Hzの前後方向振動の識別閾値を参考に振動RMSの設計目安を0.013 $"m/s"^2$とした。
デューティ比一定時に報酬がゼロとなる減速度誤差を $e_0$ とし、表@tab:tracking-at-tolerance では $e_0 = 0.05$ $"m/s"^2$となる $K_"D"$ を求めた。
表@tab:tracking-at-tolerance と表@tab:tracking-sweep では、$d$ 変動RMSの単位をpp、他の評価指標の単位を$"m/s"^2$とする。

#tab(
  paired-tracking-table(tracking-at-tolerance, ("0.0500",) * 4),
  cap: [許容誤差で報酬をゼロにする追従係数での制御性能], lab: <tab:tracking-at-tolerance>,
)

二乗型の $k_"duty" = 0$ では回生失効が検出されず、最大減速度区間の評価範囲が他の条件と異なる。
二乗型は $k_"duty" = 5$ でも同区間の追従RMSEが0.0764 $"m/s"^2$と大きく、以降の探索から除外した。

罰則を緩和するため、ガウス型とHuber型は $e_0$ を0.05 $"m/s"^2$より大きくし、$P_"D"(e_0) = 0.5$ を満たす $K_"D"$ を求めた。
絶対値型では $K_"D"$ を3水準設定し、対応する $e_0$ を算出した。
各形状を $k_"duty" = 0$ と5で比較した。
表@tab:tracking-sweep と図@fig:tracking-sweep に結果を示す。

#imgN(
  ("img/1209-tracking-rmse.svg", "img/1209-tracking-vibration.svg"),
  ("(a) 最大減速度区間の追従RMSE", "(b) 振動RMS"),
  cap: [追従係数と制御性能（実線 $k_"duty" = 0$，破線 $k_"duty" = 5$）],
  lab: <fig:tracking-sweep>, w: 58mm,
)

#tab(
  paired-tracking-table(
    tracking-sweep,
    ("0.0875", "0.0750", "0.0625", "0.1333", "0.1000", "0.0667", "0.1000", "0.0750", "0.0625"),
  ),
  cap: [追従誤差罰則項係数を変えたときの制御性能], lab: <tab:tracking-sweep>,
)



== デューティ比変動罰則項係数の探索

$k_"duty" = 0$ の条件から、振動RMSが0.0040 $"m/s"^2$であったガウス型（$K_"D" = 18.7308$）と、最大減速度区間の追従RMSEが0.0084 $"m/s"^2$であったHuber型（$K_"D" = 133.3335$）を選んだ。
この2系列とガウス型（$K_"D" = 10$）の3系列で、デューティ比変動罰則項係数を調べた。
表@tab:duty、図@fig:duty にHuber型とガウス型（$K_"D" = 18.7308$）の結果を示す。

Huber型では、$k_"duty" > 0$ の全条件で最大減速度区間の追従RMSEが増加した。
例えば $k_"duty" = 2.5$ ではデューティ比変動RMSが0.40 ppから0.18 ppに下がった一方、振動RMSは約0.0047 $"m/s"^2$でほぼ同じであった。

#block(breakable: false)[#tab(
  data-table(
    (16mm, 17mm, 13mm, 1fr, 1.15fr, 0.92fr, 0.8fr),
    shape-headers + (jerk-rmse, steady-rmse, duty-rms, vibration-rms),
    duty-variation, numeric: (1, 2, 3, 4, 5, 6), divide: (3,), size: 9pt, row-inset: 0.5em,
  ),
  cap: [デューティ比変動の重みを変えたときの制御性能], lab: <tab:duty>,
)]

#imgN(("img/1209-sweep-jerk-rmse.svg", "img/1209-sweep-rmse.svg", "img/1209-sweep-duty.svg", "img/1209-sweep-vibration-rms.svg"),
  ("(a) ジャーク区間の追従RMSE", "(b) 最大減速度区間の追従RMSE", "(c) デューティ比変動RMS", "(d) 振動RMS"),
  cap: [デューティ比変動の重みと制御性能], cols: 2, w: 58mm, lab: <fig:duty>
)

変動罰則でデューティ比変動RMSは低下する傾向があったが、振動RMSの低下は小さく、追従RMSEが増える条件もあった。

#pb

== ガウス型（$K_"D" = 10$）の比較

表@tab:gaussian-10 に、ガウス型（$K_"D" = 10$）でデューティ比変動罰則項係数を変えたときの制御性能を示す。

#tab(
  data-table(
    (17mm, 1fr, 1.15fr, 1fr, 0.8fr),
    ([$k_"duty"$], jerk-rmse, steady-rmse, duty-rms, vibration-rms),
    gaussian-10, numeric: (0, 1, 2, 3, 4), divide: (1,), size: 9pt, row-inset: 0.5em,
  ),
  cap: [ガウス型（$K_"D" = 10$）の制御性能], lab: <tab:gaussian-10>,
)

この系列では、デューティ比変動RMSが0.18 ppで、最大減速度区間の追従RMSEが最小の0.0147 $"m/s"^2$であった $k_"duty" = 5$ を選んだ。
ガウス型では追従係数によって適した $k_"duty"$ が異なり、$k_"duty"$ と振動RMSの間に単調な関係は見られなかった。

== 候補の選定

よい学習結果であった4種類を報酬関数の候補として選んだ。
図@fig:candidate-waveforms に評価3試行のトルクとデューティ比の波形を示す。

#tab(
  data-table(
    (15mm, 17mm, 11mm, 1fr, 1.07fr, 0.99fr, 0.72fr, 0.67fr),
    shape-headers + (jerk-rmse, steady-rmse, duty-rms, vibration-rms, [回生失効\ (rpm)]),
    candidates, numeric: (1, 2, 3, 4, 5, 6, 7), divide: (3,), size: 9pt, row-inset: 0.5em,
  ),
  cap: [候補関数の制御性能], lab: <tab:candidates>,
)

ガウス型（$K_"D" = 18.7308$）では、$k_"duty" = 0$ で4候補中の振動RMSが最小であった。
同じ追従係数で $k_"duty" = 7.5$ とすると、デューティ比変動RMSは約4割低下した。
4候補の振動RMSの最大差は約0.0007 $"m/s"^2$であった。
Huber型（$K_"D" = 133.3335$，$k_"duty" = 0$）の最大減速度区間の追従RMSEは0.0084 $"m/s"^2$で、他の3候補の約半分であった。最大減速度区間の追従性を重視すると、Huber型（$K_"D" = 133.3335$，$k_"duty" = 0$）が最も良好な結果であった。

今後は4候補で数回学習を行い、ばらつきや学習の安定性を比較する。
またランダム性や外乱に対する特性を確認する。

#pb

= 参考資料

#let traces = (
  ("waves/H34/20261207_173138_184430_H34", [Huber型（$K_"D" = 133.3335$，$k_"duty" = 0$）]),
  ("waves/G32/20261206_202442_763559_G32", [ガウス型（$K_"D" = 18.7308$，$k_"duty" = 0$）]),
  ("waves/G11/20261204_175635_192719_D10", [ガウス型（$K_"D" = 10$，$k_"duty" = 5$）]),
  ("waves/G42/20261207_204822_479376_G42", [ガウス型（$K_"D" = 18.7308$，$k_"duty" = 7.5$）]),
)

#imgN(
  traces.map(((prefix, _)) => ("torque", "duty_cycle").map(
    quantity => "img/" + prefix + "_EvalEp100_Run1-2-3_" + quantity + "_ja.pdf",
  )).flatten(),
  traces.map(((_, condition)) => (condition, condition)).flatten().enumerate().map(
    ((i, condition)) => text(size: 9pt)[#numbering("(a)", i + 1)#h(0.3em)#condition],
  ),
  cap: [4候補の波形],
  lab: <fig:candidate-waveforms>, w: 61mm,
)
