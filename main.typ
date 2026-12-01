#import "./style.typ":*
#import "./unit.typ"

#show: thesis.with()

#let fftpath(rpm, gain) = {
	return "img/FFT/"+rpm+"rpm/"+gain+"/deceleration_fft.pdf"
}

#let result-path(type, rpm, gain) = {
	return "img/#pb"+type+"/"+rpm+"rpm/"+gain
}

#title(date:datetime(year:2026,month:12,day:2), id : "電23-109", name : "鶴田 寛大")

= はじめに
前回は回転数と電流によるトルク推定式の係数の再調整を行った。
今回は回生開始回転数と最大減速度を変化させた場合の挙動を確認した。
= 学習方法
図@fig:circuit に回生回路図を示す。
モータを1300 rpmまで加速させ、回生開始回転数を1200 - 800 rpmから、最大減速度の倍率を0.8 - 1.0の間からランダムに選択し、停止するまでを1エピソードとし、強化学習を行った。
学習は100エピソード行い、10エピソードごとに評価実行を800, 1000, 1200 rpm、また減速度の倍率を0.8, 1.0, 1.2の組み合わせの9条件を1回ずつ行った。
#img("img/regeneration_circuit.pdf", cap:"回生回路図", lab: <fig:circuit>, w:9.7cm,)
#tab(table(
	align:left,
	columns: (16em,6em),
	stroke:none,
	table.hline(),
	[Parameter], [Value],
	table.hline(),
	[Optimizer],[Adam],
	[Discount factor], [0.99],
	[Actor/Critic learning rate], [$3.0 times 10^(-4)$],
	[Alpha learning rate], [$3.0 times 10^(-4)$],
	[Batch size], [64],
	[Nonlinearity $(alpha)$], [ReLU],
	[Initial temperture cofficient $(tau)$], [0.001],
	[Number of hidden units per layer], [64],
	[Number of hidden layers], [3],
	table.hline()
),lab: <tbl:parameter>, cap:"強化学習のパラメータ")

== 結果
表@tbl:rmse および図@fig:rmse にジャーク区間および上限到達後から失効までの各区間における学習方法毎の二乗平均平方根誤差を示す。
なおいずれの減速度も推定トルクから算出した減速度である。
ジャーク区間においては、固定値学習のほうがランダム学習よりも誤差が小さく、上限到達後から失効までの区間においては、学習方法毎であまり差は見られなかった。

また図@fig:fft に各条件における減速時のFFT解析結果を示す。
こちらにおいても固定値学習とランダム学習の間で大きな差は見られなかった。


#let rand_test_result(type, rpm, gain, lab) = {
	let crt = "img/"+type+"/"+rpm+"rpm/"+gain
	imgN((crt+"/deceleration.pdf", crt+"/torque.pdf", crt+"/errors.pdf", crt+"/current_0_to_2_A.pdf", crt+"/duty_cycle.pdf", crt+"/pid_gains.pdf", crt+"/rotation_speed.pdf"), ("(a) 減速度", "(b) 推定トルク", "(c) 誤差", "(d) 回生電流値", "(e) デューティ比", "(f) PIDゲイン", "(g) 回転数"), cap:type+"学習時 "+rpm+"rpm "+gain+"倍", lab:lab, w:6.1cm)
}
#tab(
  table(
    columns: 6,
    align: (center, center, right, right, right, right),
    stroke: none,

    table.vline(x: 2, stroke: 0.4pt + luma(64)),
    table.vline(x: 4, stroke: 0.4pt + luma(64)),

    table.header(
      table.hline(),
      table.cell(colspan: 2, align: center)[条件],
      table.cell(colspan: 2, align: center)[ジャーク区間],
      table.cell(colspan: 2, align: center)[上限到達後〜失効],
      [初期回転数], [倍率],
      [ランダム], [固定値], [ランダム], [固定値],
      table.hline(),
    ),

    table.cell(rowspan: 3, align: center + horizon)[800],
    [0.8], [0.02345], [0.01760], [0.01773], [0.01517],
    [1.0], [0.03097], [0.01644], [0.02107], [0.01990],
    [1.2], [0.02524], [0.01566], [0.02034], [0.02206],

    table.hline(stroke: 0.4pt + luma(64)),

    table.cell(rowspan: 3, align: center + horizon)[1000],
    [0.8], [0.00956], [0.00961], [0.01733], [0.01429],
    [1.0], [0.03415], [0.01978], [0.02037], [0.01670],
    [1.2], [0.02506], [0.01771], [0.02117], [0.01886],

    table.hline(stroke: 0.4pt + luma(64)),

    table.cell(rowspan: 3, align: center + horizon)[1200],
    [0.8], [0.01126], [0.00913], [0.01550], [0.01515],
    [1.0], [0.03704], [0.01791], [0.01955], [0.01783],
    [1.2], [0.02965], [0.02242], [0.01965], [0.01744],

    table.hline(),
    table.cell(colspan: 2, align: center)[平均],
    [0.02515], [0.01625], [0.01919], [0.01749],
    table.hline(),
  ),
  cap:"各区間における学習方法毎の二乗平均平方根誤差", lab:<tbl:rmse>
)

#imgN(("img/rmse_jerk_interval.pdf", "img/rmse_plateau_to_loss.pdf"), ("(a) ジャーク区間", "(b) 上限到達後〜失効"), cap:"各区間における学習方法毎の二乗平均平方根誤差", lab:<fig:rmse>)

#imgN((fftpath("800", "0.8"), fftpath("800", "1.0"), fftpath("800", "1.2"), fftpath("1000", "0.8"), fftpath("1000", "1.0"), fftpath("1000", "1.2"), fftpath("1200", "0.8"), fftpath("1200", "1.0"), fftpath("1200", "1.2")), ("(a) 800 rpm / 0.8倍", "(b) 800 rpm / 1.0倍", "(c) 800 rpm / 1.2倍", "(d) 1000 rpm / 0.8倍", "(e) 1000 rpm / 1.0倍", "(f) 1000 rpm / 1.2倍", "(g) 1200 rpm / 0.8倍", "(h) 1200 rpm / 1.0倍", "(i) 1200 rpm / 1.2倍"), cols:3, cap:"減速時のFFT解析結果", lab:<fig:fft>)

= 今後の予定
次週は報酬関数を変えて学習させた場合の学習の挙動について確認する予定である。
#pb
#rand_test_result("ランダム", "1200", "1.2", <fig:rand_test>)
#rand_test_result("固定値", "1200", "1.2", <fig:fixed_test>)