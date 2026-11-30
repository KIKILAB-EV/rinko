#import "./style.typ":*
#import "./unit.typ"

#show: thesis.with()


#let image_result(run:"Run3", ep:10, width:auto, height:auto, lab) = {
	let name = "img/C無し学習/" + run + "/EvalEp" + str(ep)
	imgN((name+"/deceleration.pdf", name+"/torque.pdf", name+"/errors.pdf", name+"/current_0_to_2_A.pdf", name+"/duty_cycle.pdf", name+"/pid_gains.pdf", name+"/rotation_speed.pdf"), ("(a) 減速度","(b) トルク","(c) 誤差","(d) 回生電流","(e) デューティー比","(f) PIDゲイン", "(g) 回転速度"), cap:"学習結果", lab:lab, w:width, h:height)
}

#let image_result_per(run:"Run3", width:auto, height:auto, lab, cap) = {
	let name = "img/" + run
	imgN((name+"/deceleration.pdf", name+"/torque.pdf", name+"/errors.pdf", name+"/current_0_to_2_A.pdf", name+"/duty_cycle.pdf", name+"/pid_gains.pdf", name+"/rotation_speed.pdf"), ("(a) 減速度","(b) トルク","(c) 誤差","(d) 回生電流","(e) デューティー比","(f) PIDゲイン", "(g) 回転速度"), cap:cap, lab:lab, w:width, h:height)
}

#title(date:datetime(year:2026,month:11,day:25), id:"電23-153", name:"細川 智")

= はじめに
前回は昇降圧コンバータを用いて実機による学習を行った。今回も実機による学習を行った。また、推定トルクと減速度で差が見られたため、負荷を接続しない状態での無負荷特性とEDLCを接続して充電特性を測定し、回転数と電流によるトルク推定式の係数の再調整を行った。


= 学習方法
図@fig:circuit に回生回路図を示す。
モータを1300 rpmまで加速させ、1000 rpmから回生制御を開始し停止するまでを1エピソードとし、強化学習を行った。
学習は100エピソード行い、10エピソードごとに評価実行を3回行った。
強化学習のパラメータを表@tbl:parameter に示す。
また、スイッチング周波数は50 kHzとした。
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

#pb
エージェントが観測する状態は減速度、目標減速度、減速度誤差、推定トルク、目標トルク、トルク誤差、回生電流、デューティ比、回転数、PIDゲインの12次元であり、すべて0–1に正規化して観測する。
エージェントの出力する行動はPIDゲインの3次元であり、0–1で出力する。その後各ゲインの最小値と最大値の間に変換して使用する。最小値と最大値は[0, 0, 0], [0.1, 0.1, 0.1]とした。

前回は電流を測定するADコンバータの入力部分に平滑用のコンデンサを入れていたが、今回はソフトウェアによる電流の平滑化を行う。

= 学習結果
図@fig:wo_c に平滑コンデンサを抜いた場合の学習結果を示す。前回の学習時に見られた、ジャーク区間における減速度の急激な変動が見られなくなった。
しかし学習の進行は遅く、コンデンサを入れた場合は30エピソード目で安定したが、今回は40エピソード目で安定した。またこのタイミングで減速度が目標値より下回っていたため、トルク推定式の係数の再調整を行った。
#img("img/C無し学習/episode_rewards.pdf", cap:"平滑コンデンサを抜いた場合の学習結果", lab:<fig:wo_c_rwd>, w:8cm)
#imgN(("img/episode_rewards.pdf", "img/deceleration.pdf"), ("(a) エピソード報酬", "(b) 減速度"), cap:"平滑コンデンサを入れた場合の結果", lab:<fig:w_c>, w:6cm)
#image_result(run:"Run3", ep:100, <fig:wo_c>, width:6cm)



= 無負荷特性および充電特性の測定
図@fig:unload_charging_circuit に無負荷特性および充電特性の測定回路図を示す。無負荷特性では1000 rpmになってから停止するまでの回転数を、充電特性では1000 rpmになったらMOSFETをオンにしてEDLCを充電し、その時の回転数、電流、充電電圧を測定した。これらの測定結果から、回転数と電流によるトルク推定式の係数を再調整した。
#imgN(("img/unload_circuit.pdf", "img/charging_circuit.pdf"), ("(a) 無負荷特性測定回路図", "(b) 充電特性測定回路図"), cap: "無負荷特性および充電特性の測定回路", lab:<fig:unload_charging_circuit>, w:75%)

= 測定結果
図@fig:unload_result に無負荷特性の測定結果を、図@fig:charging_result に充電特性の測定結果を示す。この結果から、回転数と電流によるトルク推定式の係数を再調整した。調整後の係数を表@tbl:coefficient に示す。

回転数と電流が安定している900 rpmから400 rpmを100 rpm刻みの5区間に分けた。区間ごとの平均角減速度$alpha$を求め、慣性モーメント$J$をかけトルクに換算する。また無負荷ではトルクは式@exp:unload_torque とし、充電時では同じ回転数帯で無負荷分のトルクを差し引いた。
損失定数$T_"C"$は速度比例損失$K_1$を固定し、無負荷状態でのトルク$J alpha - K_1 omega$を各区間で平均した。速度比例損失$K_1$は無負荷において$J alpha$を角速度に対して直線回帰し、傾きと定数項を求めた。電流係数$K_"c"$は充電時と無負荷時の角減速度の差を用いて$J(alpha_"充電" - alpha_"無負荷")$を充電時の区間ごとの平均電流に対して最小二乗回帰し求めた。
#v(1em)
$
  J alpha = T_"C"+K_1 omega
$<exp:unload_torque>
$
  T = T_"C" + K_1 omega + K_"c" I
$

#tab(table(
	columns: (10em, 12em),
	stroke:none,
	table.hline(),
	[Index], [Value],
	table.hline(),
	$T_"C"$, [0.624 Nm],
	$K_1$, [0.0025 Nm/(rad/s)],
	$K_"c"$, [0.623 Nm / A],
	table.hline(),
), cap:"回転数と電流によるトルク推定式の係数", lab:<tbl:coefficient>)



図@fig:0 に調整後の波形を示す。モデルはコンデンサを抜いた場合の学習結果を使用し、トルク推定式の係数を再調整した状態で制御を行った。
調整前に比べて、減速度が目標値に近くなり誤差も小さくなった。

しかしこの状態においても、デューティ比の上昇に対して電流の上昇が遅い。これは50 kHzのスイッチングに対してデューティ比が数%の段階ではゲートソース電圧が十分に上昇せず、MOSFETが十分にオンにならないためである。
そのため、制御開始時の初期のデューティ比を20%に設定し、制御開始時の電流の立ち上がりを早めた。図@fig:20 に初期デューティ比を20%に設定した場合の波形を示す。初期デューティ比を20%に設定することで、制御開始時の電流の立ち上がりが早くなり、トルクの目標値に対する追従性が向上した。

= 今後の予定
現在使用しているインダクタでは、定格電流を瞬時的に超える電流が流れることが判明したため、別のインダクタに取り換えて進める予定である。また、初期速度や最大減速度をランダムに変化させた場合の追従性についても確認する。

#imgN(("img/無負荷特性/N.pdf", "img/無負荷特性/N_pico.pdf", "img/無負荷特性/decel_pico.pdf", "img/無負荷特性/vg.pdf"), (("(a) 回転数（ロガー測定）", "(b) 回転数（マイコン測定）", "(c) 減速度", "(d) 発電電圧")), cap: "無負荷特性の測定結果", lab:<fig:unload_result>, w:6cm)

#imgN(("img/充電特性/N.pdf", "img/充電特性/N_pico.pdf", "img/充電特性/decel_pico.pdf", "img/充電特性/vg.pdf", "img/充電特性/current.pdf", "img/充電特性/current_pico.pdf", "img/充電特性/vc.pdf"), (("(a) 回転数（ロガー測定）", "(b) 回転数（マイコン測定）", "(c) 減速度", "(d) 発電電圧", "(e) 発電電流（ロガー測定）", "(f) 発電電流（マイコン測定）", "(g) 充電電圧")), cap: "充電特性の測定結果", lab:<fig:charging_result>, w:6cm)

#image_result_per(run:"0%", <fig:0>, width:6cm, "調整後の学習結果")
#image_result_per(run:"20%_1", <fig:20>, width:6cm, "初期デューティ比20%")