# 5. トピック通信：Publisher と Subscriber

前の章では、単一のノードを作成し、タイマーで周期的な処理を行う方法を学びました。しかし、ROS2の真価は、複数のノードが互いに通信し、協調して動作するところにあります。

この章では、ROS2で最も基本的で広く使われている通信方法である「トピック」について学びます。

## トピックとは？

トピックは、ノード間でデータを一方向でやり取りするための「掲示板」や「チャンネル」のようなものです。

*   あるノードが**Publisher（出版者）**として、特定の名前を持つトピックにデータを**Publish（出版）**します。
*   そのデータに興味がある他のノードは、**Subscriber（購読者）**として、同じ名前のトピックを**Subscribe（購読）**することでデータを受け取ります。

この仕組みの重要な点は、Publisherは誰がデータを受け取るかを知る必要がなく、Subscriberも誰がデータを送っているかを知る必要がない、ということです。ただ同じ「トピック名」を共有しているだけで、疎結合なシステムを構築できます。

![Publisher Subscriber](https://raw.githubusercontent.com/ros2/ros2_documentation/humble/source/Tutorials/Beginner-Client-Libraries/Understanding-ROS2-Topics/Images/topics.gif)
*(画像: ROS2公式ドキュメントより)*

## PublisherとSubscriberを実装する

それでは、実際にトピック通信を行う2つのノードを作成してみましょう。
前の章で作成した `my_node.py` を改造して、Publisher（出版者）の機能を持たせます。そして、新しくSubscriber（購読者）のノードを作成します。

### メッセージ型について

トピックを通じてやり取りされるデータには、「型」があります。これを**メッセージ型**と呼びます。
ROS2には、`std_msgs` や `sensor_msgs` など、よく使われるメッセージ型が標準で用意されています。

今回は、最もシンプルな `std_msgs/msg/String` というメッセージ型を使います。これは、ただの文字列を格納するためのメッセージ型です。

### ステップ1: `package.xml` に依存関係を追加する

標準のメッセージ型 `std_msgs` を使うので、私たちのパッケージが `std_msgs` に依存していることを `package.xml` に明記する必要があります。

`~/ros2_ws/src/my_first_package/package.xml` を開き、以下の行を追加してください。

```xml
<!-- <test_depend>ament_copyright</test_depend> の下あたりに追加 -->
<exec_depend>std_msgs</exec_depend>
```

`exec_depend` は、実行時にこのパッケージが必要である、という意味です。

### ステップ2: Publisherノードの作成

`my_node.py` を、文字列をPublishするノードに書き換えます。ファイル名を `publisher_node.py` に変更しましょう。

```bash
# ファイル名を変更
cd ~/ros2_ws/src/my_first_package/my_first_package
mv my_node.py publisher_node.py
```

そして、`publisher_node.py` の中身を以下のように書き換えます。

```python
# publisher_node.py

import rclpy
from rclpy.node import Node
from std_msgs.msg import String  # Stringメッセージ型をインポート

class MinimalPublisher(Node):
    def __init__(self):
        super().__init__('minimal_publisher')
        # create_publisherの引数: <メッセージ型>, <トピック名>, <QoS設定>
        self.publisher_ = self.create_publisher(String, 'topic', 10)
        self.timer = self.create_timer(0.5, self.timer_callback)
        self.i = 0

    def timer_callback(self):
        msg = String()  # Stringメッセージのインスタンスを作成
        msg.data = f'Hello World: {self.i}'  # メッセージのdataフィールドに文字列をセット
        self.publisher_.publish(msg)  # メッセージをPublish
        self.get_logger().info(f'Publishing: "{msg.data}"')
        self.i += 1

def main(args=None):
    rclpy.init(args=args)
    minimal_publisher = MinimalPublisher()
    rclpy.spin(minimal_publisher)
    minimal_publisher.destroy_node()
    rclpy.shutdown()

if __name__ == '__main__':
    main()
```

**変更点の解説:**
*   `from std_msgs.msg import String`: `String` メッセージ型を使えるようにインポートします。
*   `self.create_publisher(String, 'topic', 10)`: Publisherを作成します。
    *   第一引数: メッセージ型 (`String`)
    *   第二引数: トピック名 (`'topic'`)。この名前でメッセージを送受信します。
    *   第三引数: QoS (Quality of Service) の設定。`10` はキューのサイズです。ネットワークが混雑している場合などに、10個までメッセージを保持できるバッファを意味します。
*   `msg = String()`: `String` メッセージ型のインスタンス（実体）を作成します。
*   `msg.data = ...`: `String` メッセージ型は `data` というフィールドを持っており、ここに実際の文字列を格納します。
*   `self.publisher_.publish(msg)`: 作成したメッセージをトピックに `publish` します。

### ステップ3: Subscriberノードの作成

次に、`topic` という名前のトピックを購読して、受け取ったメッセージをログに出力するSubscriberノードを作成します。
`my_first_package/my_first_package` ディレクトリ内に、`subscriber_node.py` という新しいファイルを作成してください。

```python
# subscriber_node.py

import rclpy
from rclpy.node import Node
from std_msgs.msg import String  # Stringメッセージ型をインポート

class MinimalSubscriber(Node):
    def __init__(self):
        super().__init__('minimal_subscriber')
        # create_subscriptionの引数: <メッセージ型>, <トピック名>, <コールバック関数>, <QoS設定>
        self.subscription = self.create_subscription(
            String,
            'topic',
            self.listener_callback,
            10)
        self.subscription  # prevent unused variable warning

    def listener_callback(self, msg):
        # メッセージを受信したときに呼び出される関数
        self.get_logger().info(f'I heard: "{msg.data}"')

def main(args=None):
    rclpy.init(args=args)
    minimal_subscriber = MinimalSubscriber()
    rclpy.spin(minimal_subscriber)
    minimal_subscriber.destroy_node()
    rclpy.shutdown()

if __name__ == '__main__':
    main()
```

**コードの解説:**
*   `self.create_subscription(...)`: Subscriberを作成します。
    *   第一引数: メッセージ型 (`String`)
    *   第二引数: トピック名 (`'topic'`)。Publisherと同じ名前を指定します。
    *   第三引数: **コールバック関数** (`self.listener_callback`)。トピックから新しいメッセージを受信するたびに、ここで指定した関数が自動的に呼び出されます。
    *   第四引数: QoS設定
*   `def listener_callback(self, msg):`: コールバック関数です。引数 `msg` に、受信したメッセージオブジェクトが渡されます。この関数の中で、受信したデータを使った処理を記述します。

### ステップ4: `setup.py` を更新する

新しい実行可能ノード (`subscriber_node.py`) を追加し、ファイル名も変更したので、`setup.py` を更新して `colcon` にこれらの変更を教える必要があります。

`~/ros2_ws/src/my_first_package/setup.py` を開き、`entry_points` の部分を以下のように書き換えてください。

```python
# setup.py の中の entry_points の部分

'console_scripts': [
    'publisher_node = my_first_package.publisher_node:main',
    'subscriber_node = my_first_package.subscriber_node:main',
],
```

`my_node` を `publisher_node` に変更し、新しく `subscriber_node` を追加しました。
この設定は、`'<実行可能ファイル名> = <パッケージ名>.<Pythonファイル名>:main'` という書式になっています。

### ステップ5: ビルドと実行

すべての変更が完了したので、ワークスペースをビルドし、2つのノードを実行してみましょう。

```bash
# ワークスペースのルートに移動
cd ~/ros2_ws

# ビルド
colcon build

# 環境を読み込む
source install/setup.bash
```

ビルドが完了したら、**ターミナルを2つ開いて**、それぞれで以下のコマンドを実行します。

*   **1つ目のターミナル (Publisher)**:
    ```bash
    ros2 run my_first_package publisher_node
    ```
    `Publishing: "Hello World: ..."` というログが表示され始めます。

*   **2つ目のターミナル (Subscriber)**:
    ```bash
    ros2 run my_first_package subscriber_node
    ```
    `I heard: "Hello World: ..."` というログが表示され始めます。

Subscriber側で、Publisherが送信したメッセージを正しく受信できていることが確認できれば成功です！
2つの独立したプログラムが、ROS2のトピックという仕組みを通じて連携して動作しています。

---

この章では、ROS2の根幹をなすトピック通信について学びました。次の章では、もう一つの重要な通信方法である「サービス」について解説します。

[⬅️ 前へ: 5. 簡単なノードを書いてみよう](./04_writing_a_simple_node.md) | [➡️ 次へ: 7. サービス通信：Server と Client](./06_services_client_server.md)
