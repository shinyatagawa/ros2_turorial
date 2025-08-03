# 4. 簡単なノードを書いてみよう (Writing a Simple Node)

前の章で `my_first_package` というパッケージを作成し、その中に `my_node.py` というファイルが自動的に生成されました。このファイルは、ROS2の最も基本的な実行単位である「ノード」のシンプルなサンプルです。

この章では、この `my_node.py` の中身を詳しく見て、ROS2ノードの基本的な書き方を学びます。

## ノードとは？（再確認）

ノードは、特定のタスクを実行する一つのプログラムです。ROS2のアプリケーションは、複数のノードが協調して動作することで成り立っています。例えば、「カメラの映像を配信するノード」「その映像を処理して顔認識するノード」「顔を認識したら挨拶するノード」のように、機能ごとにノードを分割して作成します。

## `my_node.py` の中身を見てみよう

それでは、エディタで `~/ros2_ws/src/my_first_package/my_first_package/my_node.py` を開いてみましょう。
（ディレクトリ名が2回繰り返されていることに注意してください。これはPythonのパッケージングの慣習です。）

```python
# my_node.py の中身

def main():
    print('Hi from my_first_package.')


if __name__ == '__main__':
    main()
```

驚くほどシンプルですね。これはまだROS2の機能を使っていない、ただのPythonスクリプトです。
`Hi from my_first_package.` というメッセージを表示するだけのプログラムです。

### このノードを実行してみる

この時点でも、`ros2 run` コマンドを使ってこのノードを実行することができます。`ros2 run` は、指定したパッケージ内にある実行可能ノードを起動するためのコマンドです。

**【重要】** 実行する前に、必ずワークスペースの環境が `source` されていることを確認してください。

```bash
# ワークスペースのルートで環境を読み込む
cd ~/ros2_ws
source install/setup.bash

# ros2 run コマンドでノードを実行
# ros2 run <パッケージ名> <実行可能ファイル名>
ros2 run my_first_package my_node
```

実行すると、ターミナルに `Hi from my_first_package.` と表示されるはずです。

これは、`colcon build` を実行した際に、`setup.py` の設定に基づいて `my_node.py` が実行可能なノードとして `install` ディレクトリに登録されたためです。

## ROS2の機能を持つノードに改造する

それでは、このシンプルなスクリプトを、ROS2の機能を持つ本格的なノードに書き換えていきましょう。
具体的には、以下のような機能を持つノードを作成します。

*   `rclpy` (ROS Client Library for Python) を使ってROS2の機能を利用する。
*   `Node` クラスを継承した、独自のノードクラスを作成する。
*   ノードが起動したときに、ROS2のロギング機能を使ってメッセージを表示する。
*   タイマーを使って、1秒ごとにカウンターの数値をログに出力する。

`my_node.py` を以下のように書き換えてください。

```python
# rclpyライブラリと、Nodeクラスをインポート
import rclpy
from rclpy.node import Node


# Nodeクラスを継承して、MinimalPublisherという新しいクラスを作成
class MinimalPublisher(Node):

    def __init__(self):
        # 親クラスのコンストラクタを呼び出し、ノード名を 'minimal_publisher' に設定
        super().__init__('minimal_publisher')
        
        # タイマーを作成。0.5秒ごとに timer_callback メソッドが呼ばれる
        self.timer = self.create_timer(0.5, self.timer_callback)
        
        # カウンター用の変数を初期化
        self.i = 0

    def timer_callback(self):
        # ROS2のロギング機能を使ってメッセージを表示
        self.get_logger().info(f'Hello World: {self.i}')
        
        # カウンターを1増やす
        self.i += 1


def main(args=None):
    # ROS2 Pythonクライアントライブラリを初期化
    rclpy.init(args=args)

    # 作成したノードクラスのインスタンスを作成
    minimal_publisher = MinimalPublisher()

    # ノードをスピン（実行し続ける）。Ctrl+Cが押されるまで待機する
    rclpy.spin(minimal_publisher)

    # Ctrl+Cが押されたら、ノードを破棄
    minimal_publisher.destroy_node()
    
    # rclpyをシャットダウン
    rclpy.shutdown()


if __name__ == '__main__':
    main()
```

### コードの解説

*   `import rclpy` / `from rclpy.node import Node`: ROS2のPythonライブラリ `rclpy` と、ノードを作成するための基本クラス `Node` をインポートしています。
*   `class MinimalPublisher(Node):`: `Node` クラスを「継承」して、`MinimalPublisher` という自分たちのノードクラスを作成しています。これにより、ROS2ノードとしての基本的な機能（他のノードとの通信など）を受け継ぐことができます。
*   `super().__init__('minimal_publisher')`: 親である `Node` クラスのコンストラクタ（初期化処理）を呼び出しています。引数として渡している `'minimal_publisher'` が、このノードのデフォルト名になります。
*   `self.create_timer(0.5, self.timer_callback)`: ROS2ノードが持つ便利な機能の一つ、タイマーを作成しています。第一引数は周期（秒）、第二引数は呼び出す関数（コールバック関数）です。この場合、「0.5秒ごとに `self.timer_callback` というメソッドを実行せよ」という意味になります。
*   `self.get_logger().info(...)`: ROS2の標準ロギング機能です。`print()` の代わりにこれを使うことで、メッセージにタイムスタンプやノード名、重要度（Info, Warn, Errorなど）が自動的に付与され、管理がしやすくなります。
*   `rclpy.init()`: ROS2のシステムを初期化します。ROS2のプログラムを書くときは、必ず最初に呼び出す必要があります。
*   `rclpy.spin(minimal_publisher)`: ノードを実行状態に保ちます。`spin()` を呼び出すと、プログラムはここで待機し、タイマーや他のノードからのメッセージ受信などのイベントが発生するのを待ち続けます。プログラムは Ctrl+C が押されるまで終了しません。
*   `destroy_node()` / `shutdown()`: Ctrl+C が押されて `spin()` が終了した後に、使用したリソースをきれいに解放するための処理です。

## 変更したノードをビルドして実行する

ソースコードを変更したので、再度ビルドして実行してみましょう。

```bash
# ワークスペースのルートに移動
cd ~/ros2_ws

# 再度ビルド
colcon build

# 環境を読み込む
source install/setup.bash

# ノードを実行
ros2 run my_first_package my_node
```

実行すると、今度はターミナルに0.5秒ごとにメッセージが表示されるはずです。

```
[INFO] [1678886400.123456] [minimal_publisher]: Hello World: 0
[INFO] [1678886400.623456] [minimal_publisher]: Hello World: 1
[INFO] [1678886401.123456] [minimal_publisher]: Hello World: 2
...
```

`[INFO]`、タイムスタンプ、ノード名 `[minimal_publisher]` が自動で付与されているのが分かりますね。
ノードを停止するには、実行したターミナルで `Ctrl+C` を押してください。

---

これで、ROS2のAPIを使った、意味のあるノードを作成することができました。
しかし、このノードはまだ自分自身で完結しており、他のノードと情報をやり取りしていません。

次の章では、ROS2の最も基本的な通信方法である「トピック」を使って、ノード間でデータを送受信する方法を学びます。

[⬅️ 前へ: 4. パッケージの作成](./03_creating_a_package.md) | [➡️ 次へ: 6. トピック通信：Publisher と Subscriber](./05_topics_pub_sub.md)
