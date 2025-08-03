# 6. サービス通信：Server と Client

トピック通信は、データを一方的に送り続ける非同期通信でした。しかし、時には特定の処理を他のノードにお願いし、その結果を受け取りたい場合があります。このような「要求（リクエスト）」と「応答（レスポンス）」から成る同期的な通信を実現するのが「サービス」です。

## サービスとは？

サービスは、あるノードが**Server（サーバー）**として特定の機能を提供し、別のノードが**Client（クライアント）**としてその機能を呼び出し、結果を受け取る仕組みです。

*   **Server**: 特定の処理（例：2つの数値を足す、ロボットアームを特定の位置に動かす）を行う機能を持ち、Clientからの要求を待ち受けます。要求が来たら処理を実行し、結果を返します。
*   **Client**: 好きなタイミングでServerに処理を要求（リクエスト）します。リクエストを送った後、Serverから応答（レスポンス）が返ってくるまで待機します。

トピックとの主な違いは、**双方向**であり、**同期的**（処理の完了を待つ）である点です。

![Service Client](https://raw.githubusercontent.com/ros2/ros2_documentation/humble/source/Tutorials/Beginner-Client-Libraries/Understanding-ROS2-Services/Images/services.gif)
*(画像: ROS2公式ドキュメントより)*

## ServerとClientを実装する

2つの整数を足し算する簡単なサービスを例に、ServerとClientを実装してみましょう。

### サービス型について

トピックでメッセージ型を使ったように、サービスでは**サービス型**（`.srv`ファイル）を使います。サービス型は、リクエストとレスポンスのデータ構造を定義します。

`---` で区切られた上がリクエスト、下がレスポンスの定義です。

今回は、ROS2に標準で用意されている `example_interfaces/srv/AddTwoInts` というサービス型を使います。このサービス型の定義は以下のようになっています。

```
int64 a
int64 b
---
int64 sum
```

`a` と `b` という2つの64ビット整数をリクエストとして受け取り、`sum` という64ビット整数をレスポンスとして返す、という定義です。

### ステップ1: `package.xml` に依存関係を追加する

`example_interfaces` を使うので、`package.xml` に依存関係を追記します。

`~/ros2_ws/src/my_first_package/package.xml` を開き、以下の行を追加してください。

```xml
<!-- <exec_depend>std_msgs</exec_depend> の下あたりに追加 -->
<exec_depend>example_interfaces</exec_depend>
```

### ステップ2: Serverノードの作成

まず、足し算サービスを提供するServerノードを作成します。
`my_first_package/my_first_package` ディレクトリ内に、`service_server_node.py` という新しいファイルを作成してください。

```python
# service_server_node.py

import rclpy
from rclpy.node import Node
from example_interfaces.srv import AddTwoInts  # AddTwoIntsサービス型をインポート

class MinimalService(Node):
    def __init__(self):
        super().__init__('minimal_service_server')
        # create_serviceの引数: <サービス型>, <サービス名>, <コールバック関数>
        self.srv = self.create_service(AddTwoInts, 'add_two_ints', self.add_two_ints_callback)

    def add_two_ints_callback(self, request, response):
        # リクエストから2つの数値を取得
        response.sum = request.a + request.b
        # ログに情報を表示
        self.get_logger().info(f'Incoming request\na: {request.a} b: {request.b}')
        self.get_logger().info(f'Sending back response: {response.sum}')
        # 計算結果が入ったレスポンスを返す
        return response

def main(args=None):
    rclpy.init(args=args)
    minimal_service = MinimalService()
    rclpy.spin(minimal_service)
    rclpy.shutdown()

if __name__ == '__main__':
    main()
```

**コードの解説:**
*   `from example_interfaces.srv import AddTwoInts`: `AddTwoInts` サービス型をインポートします。
*   `self.create_service(...)`: サービスサーバーを作成します。
    *   第一引数: サービス型 (`AddTwoInts`)
    *   第二引数: サービス名 (`'add_two_ints'`)。Clientはこの名前を指定して接続してきます。
    *   第三引数: コールバック関数 (`self.add_two_ints_callback`)。Clientからリクエストが来たときに呼び出されます。
*   `def add_two_ints_callback(self, request, response):`: コールバック関数です。
    *   `request`: Clientから送られてきたリクエストオブジェクトです。`.srv` ファイルで定義した `a` と `b` を `request.a`, `request.b` のように参照できます。
    *   `response`: Clientに返すレスポンスオブジェクトです。`.srv` ファイルで定義した `sum` に `response.sum = ...` のように値を代入します。
    *   この関数は、最終的に `response` オブジェクトを `return` する必要があります。

### ステップ3: Clientノードの作成

次に、`add_two_ints` サービスを呼び出すClientノードを作成します。
`my_first_package/my_first_package` ディレクトリ内に、`service_client_node.py` という新しいファイルを作成してください。

```python
# service_client_node.py

import sys
import rclpy
from rclpy.node import Node
from example_interfaces.srv import AddTwoInts

class MinimalClientAsync(Node):
    def __init__(self):
        super().__init__('minimal_client_async')
        # create_clientの引数: <サービス型>, <サービス名>
        self.cli = self.create_client(AddTwoInts, 'add_two_ints')
        # サービスサーバーが起動するのを待つ
        while not self.cli.wait_for_service(timeout_sec=1.0):
            self.get_logger().info('service not available, waiting again...')
        # リクエストオブジェクトを作成
        self.req = AddTwoInts.Request()

    def send_request(self, a, b):
        self.req.a = a
        self.req.b = b
        # 非同期でサービスを呼び出す
        self.future = self.cli.call_async(self.req)
        # 応答が来るまで待つ
        rclpy.spin_until_future_complete(self, self.future)
        return self.future.result()

def main(args=None):
    rclpy.init(args=args)

    # コマンドライン引数から足し算する数値を取得
    if len(sys.argv) != 3:
        print('Usage: ros2 run my_first_package service_client_node <int> <int>')
        return

    minimal_client = MinimalClientAsync()
    response = minimal_client.send_request(int(sys.argv[1]), int(sys.argv[2]))
    
    if response:
        minimal_client.get_logger().info(
            f'Result of add_two_ints: for {sys.argv[1]} + {sys.argv[2]} = {response.sum}')
    else:
        minimal_client.get_logger().error('Service call failed')

    minimal_client.destroy_node()
    rclpy.shutdown()

if __name__ == '__main__':
    main()
```

**コードの解説:**
*   `self.create_client(...)`: サービスクライアントを作成します。引数はServer側と同じです。
*   `self.cli.wait_for_service(...)`: 指定したサービスが利用可能になるまで待機します。Serverが起動していない場合に、Clientがエラーで落ちるのを防ぎます。
*   `self.req = AddTwoInts.Request()`: リクエストオブジェクトのインスタンスを作成します。
*   `self.req.a = a`, `self.req.b = b`: リクエストオブジェクトに送信したいデータをセットします。
*   `self.future = self.cli.call_async(self.req)`: **非同期**でサービスを呼び出します。この呼び出しはすぐに関数をブロックせず、`future` という特殊なオブジェクトを返します。
*   `rclpy.spin_until_future_complete(self, self.future)`: `future` オブジェクトが結果を受け取る（つまり、Serverからの応答が返ってくる）まで、プログラムの実行をここで待機させます。
*   `self.future.result()`: `future` から実際の結果（レスポンスオブジェクト）を取り出します。

### ステップ4: `setup.py` を更新する

新しい実行可能ノードを2つ追加したので、`setup.py` を更新します。

`~/ros2_ws/src/my_first_package/setup.py` を開き、`entry_points` の部分を以下のように書き換えてください。

```python
# setup.py の中の entry_points の部分

'console_scripts': [
    'publisher_node = my_first_package.publisher_node:main',
    'subscriber_node = my_first_package.subscriber_node:main',
    'service_server_node = my_first_package.service_server_node:main',
    'service_client_node = my_first_package.service_client_node:main',
],
```

### ステップ5: ビルドと実行

ワークスペースをビルドし、ServerとClientを実行してみましょう。

```bash
# ワークスペースのルートに移動
cd ~/ros2_ws

# ビルド
colcon build

# 環境を読み込む
source install/setup.bash
```

ビルドが完了したら、**ターミナルを2つ開いて**、それぞれで以下のコマンドを実行します。

*   **1つ目のターミナル (Server)**:
    ```bash
    ros2 run my_first_package service_server_node
    ```
    サーバーが起動し、クライアントからのリクエストを待ち受けます。

*   **2つ目のターミナル (Client)**:
    ```bash
    # コマンドライン引数として、足し算したい2つの数値を渡す
    ros2 run my_first_package service_client_node 2 3
    ```
    クライアントが起動し、`a=2, b=3` というリクエストをサーバーに送信します。

**実行結果:**

*   **Server側のターミナル**には、リクエストを受け取ったことを示すログが表示されます。
    ```
    [INFO] [minimal_service_server]: Incoming request
    a: 2 b: 3
    [INFO] [minimal_service_server]: Sending back response: 5
    ```

*   **Client側のターミナル**には、サーバーから受け取った結果が表示され、プログラムは終了します。
    ```
    [INFO] [minimal_client_async]: Result of add_two_ints: for 2 + 3 = 5
    ```

これで、サービスを使った同期的な双方向通信が成功しました。

---

トピックとサービスは、ROS2における通信の基本です。次の章では、これまで作成したノードやトピック、サービスが正しく動作しているかを確認するための、便利なコマンドラインツールについて学びます。

[⬅️ 前へ: 6. トピック通信：Publisher と Subscriber](./05_topics_pub_sub.md) | [➡️ 次へ: 8. システムの調査](./07_examining_the_system.md)
