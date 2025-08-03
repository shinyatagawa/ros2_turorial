# 7. システムの調査 (Examining the System)

これまでの章で、ノードを作成し、トピックやサービスを使ってそれらを連携させました。アプリケーションが複雑になるにつれて、「今、どのノードが動いているのか？」「どんなトピックが流れているのか？」「データの中身はどうなっているのか？」といったシステム全体の状態を把握することが重要になります。

ROS2には、このようなシステムの内部を調査（Introspection）するための強力なコマンドラインツールが多数用意されています。この章では、特によく使うものを紹介します。

**準備:**
これらのコマンドを試すために、これまでに作成したPublisherとServerを起動しておきましょう。

*   ターミナル1:
    ```bash
    # 環境をsourceするのを忘れずに
    cd ~/ros2_ws
    source install/setup.bash
    ros2 run my_first_package publisher_node
    ```
*   ターミナル2:
    ```bash
    # こちらもsourceする
    cd ~/ros2_ws
    source install/setup.bash
    ros2 run my_first_package service_server_node
    ```

---

## `ros2 node` コマンド

ノードに関する情報を扱うためのコマンドです。

### `ros2 node list`
現在起動しているすべてのノードのリストを表示します。

```bash
ros2 node list
```
**実行結果:**
```
/minimal_publisher
/minimal_service_server
```
私たちが起動した2つのノードが表示されていますね。

### `ros2 node info <ノード名>`
指定したノードに関する詳細情報（購読しているトピック、公開しているトピック、提供しているサービスなど）を表示します。

```bash
ros2 node info /minimal_publisher
```
**実行結果:**
```
/minimal_publisher
  Subscribers:
    /parameter_events: rcl_interfaces/msg/ParameterEvent
  Publishers:
    /parameter_events: rcl_interfaces/msg/ParameterEvent
    /rosout: rcl_interfaces/msg/Log
    /topic: std_msgs/msg/String  <-- これ！
  Service Servers:
    ...
  Service Clients:
    ...
  Action Servers:
    ...
  Action Clients:
    ...
```
`/minimal_publisher` ノードが、`/topic` という名前で `std_msgs/msg/String` 型のトピックを公開（Publish）していることが分かります。

---

## `ros2 topic` コマンド

トピックに関する情報を扱うためのコマンドです。

### `ros2 topic list`
現在アクティブなすべてのトピックのリストを表示します。

```bash
ros2 topic list
```
**実行結果:**
```
/parameter_events
/rosout
/topic
```
Publisherが公開している `/topic` が表示されています。

### `ros2 topic info <トピック名>`
指定したトピックの詳細情報（メッセージ型、Publisherの数、Subscriberの数）を表示します。

```bash
ros2 topic info /topic
```
**実行結果:**
```
Type: std_msgs/msg/String
Publisher count: 1
Subscription count: 0
```
Publisherが1つで、Subscriberが0であることが分かります。では、Subscriberノードを起動してみましょう。

*   ターミナル3:
    ```bash
    cd ~/ros2_ws
    source install/setup.bash
    ros2 run my_first_package subscriber_node
    ```

この状態で、もう一度 `ros2 topic info /topic` を実行すると、`Subscription count: 1` に変わります。

### `ros2 topic echo <トピック名>`
指定したトピックを流れている実際のデータを、ターミナル上に表示します。デバッグに非常に便利です。

```bash
ros2 topic echo /topic
```
**実行結果:**
```
data: 'Hello World: 10'
---
data: 'Hello World: 11'
---
...
```
Publisherが送信しているメッセージの中身を、リアルタイムで確認できます。

---

## `ros2 service` コマンド

サービスに関する情報を扱うためのコマンドです。

### `ros2 service list`
現在利用可能なすべてのサービスのリストを表示します。

```bash
ros2 service list
```
**実行結果:**
```
/add_two_ints
/minimal_publisher/describe_parameters
...
```
Serverが提供している `/add_two_ints` が表示されています。

### `ros2 service type <サービス名>`
指定したサービスの型を表示します。

```bash
ros2 service type /add_two_ints
```
**実行結果:**
```
example_interfaces/srv/AddTwoInts
```

### `ros2 service call <サービス名> <サービス型> '<リクエスト内容>'`
コマンドラインから直接サービスを呼び出すことができます。Clientノードがなくても、Serverの動作確認ができます。

リクエスト内容はYAML形式で記述します。

```bash
ros2 service call /add_two_ints example_interfaces/srv/AddTwoInts '{a: 5, b: 10}'
```
**実行結果:**
```
requester: making request: example_interfaces.srv.AddTwoInts_Request(a=5, b=10)

response:
example_interfaces.srv.AddTwoInts_Response(sum=15)
```
Serverから `sum=15` という応答が正しく返ってきました。

---

これらの調査ツールは、ROS2開発における「目」や「耳」の役割を果たします。何か問題が発生したとき、まずはこれらのツールを使ってシステムの内部状態を観察することが、問題解決への第一歩となります。

[⬅️ 前へ: 7. サービス通信：Server と Client](./06_services_client_server.md) | [➡️ 次へ: 9. 次のステップへ](./08_next_steps.md)
