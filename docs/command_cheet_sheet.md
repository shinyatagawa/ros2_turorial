# ROS2コマンド チートシート

このチートシートは、ROS2 (Robot Operating System 2) の日常的な開発でよく使用されるコマンドをまとめたものです。

## ワークスペースとパッケージ

| コマンド | 説明 |
| :--- | :--- |
| `ros2 pkg create --build-type ament_python <PKG_NAME>` | Pythonパッケージの雛形を作成します。C++の場合は`ament_cmake`を指定します。 |
| `colcon build` | ワークスペース内のすべてのパッケージをビルドします。 |
| `colcon build --packages-select <PKG_NAME>` | 指定したパッケージのみをビルドします。 |
| `colcon test` | パッケージのテストを実行します。 |
| `. install/setup.bash` | ビルドしたワークスペースの環境を設定します。（実行前にカレントディレクトリにいる必要があります） |

## ノードの実行と管理

| コマンド | 説明 |
| :--- | :--- |
| `ros2 run <PKG_NAME> <EXEC_NAME>` | パッケージ内の実行可能ファイル（ノード）を起動します。 |
| `ros2 node list` | 現在アクティブなノードの一覧を表示します。 |
| `ros2 node info <NODE_NAME>` | 指定したノードの詳細情報（サブスクライバ、パブリッシャ、サービスなど）を表示します。 |

## トピック (Topic)

トピックは、ノード間でメッセージをやり取りするためのバスです。

| コマンド | 説明 |
| :--- | :--- |
| `ros2 topic list` | 現在アクティブなトピックの一覧を表示します。 |
| `ros2 topic list -t` | トピック名とその型を一覧で表示します。 |
| `ros2 topic info <TOPIC_NAME>` | 指定したトピックの型、パブリッシャ数、サブスクライバ数を表示します。 |
| `ros2 topic echo <TOPIC_NAME>` | 指定したトピックで配信されているメッセージの内容をリアルタイムで表示します。 |
| `ros2 topic pub <TOPIC_NAME> <MSG_TYPE> '<ARGS>'` | 指定したトピックに一度だけメッセージを送信（パブリッシュ）します。YAML形式で引数を指定します。 |
| `ros2 topic hz <TOPIC_NAME>` | 指定したトピックのメッセージ発行周期（Hz）を表示します。 |
| `ros2 interface show <MSG_TYPE>` | メッセージ型の構造を表示します。 |

**`ros2 topic pub` の使用例:**
```bash
# std_msgs/msg/String 型のトピックに 'hello' という文字列を送信
ros2 topic pub /chatter std_msgs/msg/String "data: 'hello'"

# geometry_msgs/msg/Twist 型のトピックに値を送信
ros2 topic pub --rate 1 /turtle1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 2.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 1.8}}"
```

## サービス (Service)

サービスは、リクエスト/レスポンス形式の同期的な通信です。

| コマンド | 説明 |
| :--- | :--- |
| `ros2 service list` | 現在アクティブなサービスの一覧を表示します。 |
| `ros2 service list -t` | サービス名とその型を一覧で表示します。 |
| `ros2 service type <SRV_NAME>` | 指定したサービスの型を表示します。 |
| `ros2 service find <SRV_TYPE>` | 指定した型のサービスを検索します。 |
| `ros2 service call <SRV_NAME> <SRV_TYPE> '<ARGS>'` | サービスを呼び出し（コールし）、レスポンスを待ちます。YAML形式で引数を指定します。 |
| `ros2 interface show <SRV_TYPE>` | サービス型の構造を表示します。 |

**`ros2 service call` の使用例:**
```bash
# turtlesimのspawnサービスを呼び出して新しいカメを生成
ros2 service call /spawn turtlesim/srv/Spawn "{x: 2, y: 2, theta: 0.2, name: 't2'}"
```

## アクション (Action)

アクションは、実行に時間がかかるタスクのための非同期通信です。フィードバックと結果を提供します。

| コマンド | 説明 |
| :--- | :--- |
| `ros2 action list` | 現在アクティブなアクションの一覧を表示します。 |
| `ros2 action list -t` | アクション名とその型を一覧で表示します。 |
| `ros2 action info <ACTION_NAME>` | 指定したアクションの詳細情報を表示します。 |
| `ros2 action send_goal <ACTION_NAME> <ACTION_TYPE> '<GOAL>'` | アクションサーバーにゴールを送信します。 `--feedback` オプションでフィードバックを受け取れます。 |
| `ros2 interface show <ACTION_TYPE>` | アクション型の構造を表示します。 |

**`ros2 action send_goal` の使用例:**
```bash
# turtlesimでカメを回転させるアクションのゴールを送信
ros2 action send_goal /turtle1/rotate_absolute turtlesim/action/RotateAbsolute "{theta: 1.57}" --feedback
```

## パラメータ (Parameter)

ノードの設定値を外部から動的に変更するための仕組みです。

| コマンド | 説明 |
| :--- | :--- |
| `ros2 param list` | パラメータを提供しているノードとそのパラメータを一覧表示します。 |
| `ros2 param get <NODE_NAME> <PARAM_NAME>` | 指定したノードのパラメータ値を取得します。 |
| `ros2 param set <NODE_NAME> <PARAM_NAME> <VALUE>` | 指定したノードのパラメータ値を設定します。 |
| `ros2 param dump <NODE_NAME>` | 指定したノードの全パラメータをYAMLファイルに保存します。 |
| `ros2 param load <NODE_NAME> <YAML_FILE>` | YAMLファイルからパラメータを読み込み、指定したノードに設定します。 |

## ros2bag (データの記録と再生)

トピックのメッセージをファイルに記録・再生するためのツールです。

| コマンド | 説明 |
| :--- | :--- |
| `ros2 bag record -a` | 全てのトピックを記録します。 |
| `ros2 bag record <TOPIC_1> <TOPIC_2> ...` | 指定したトピックのみを記録します。 |
| `ros2 bag play <BAG_FILE_OR_DIR>` | 指定したbagファイル（またはディレクトリ）を再生します。 |
| `ros2 bag info <BAG_FILE_OR_DIR>` | bagファイルの内容（トピック、メッセージ数、時間など）を表示します。 |

## 起動 (Launch)

複数のノードや設定をまとめて起動するための仕組みです。

| コマンド | 説明 |
| :--- | :--- |
| `ros2 launch <PKG_NAME> <LAUNCH_FILE>` | パッケージ内のlaunchファイルを実行します。 |
| `ros2 launch <LAUNCH_FILE>` | フルパスで指定したlaunchファイルを実行します。 |
| `ros2 launch <PKG_NAME> <LAUNCH_FILE> --show-args` | launchファイルで受け付け可能な引数を表示します。 |

## システム診断

| コマンド | 説明 |
| :--- | :--- |
| `ros2 doctor` | ROS2システムの潜在的な問題をチェックし、レポートします。 |
| `ros2 daemon status/start/stop` | ROS2デーモンの状態確認、起動、停止を行います。 |

---