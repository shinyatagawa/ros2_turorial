# 1. ROS2のインストール (Installation)

この章では、お使いのコンピュータにROS2をインストールする方法を解説します。
ROS2は主にLinux（特にUbuntu）で広く使われていますが、macOSやWindowsでも利用可能です。このチュートリアルでは、最も一般的である**Ubuntu Linux**へのインストールを前提として進めます。

**注意**: ROS2のバージョンは頻繁に更新されます。バージョンごとに推奨されるUbuntuのバージョンが異なります。このチュートリアルでは、長期サポート版（LTS）である **ROS2 Humble Hawksbill** を **Ubuntu 22.04 (Jammy Jellyfish)** にインストールする手順を説明します。

---

### ステップ1: ロケール設定の確認

ROS2はUTF-8エンコーディングをサポートするシステムを要求します。お使いのシステムがUTF-8に設定されているか確認し、必要であれば設定します。

まず、ターミナル（端末）を開いて、以下のコマンドを実行してください。

```bash
locale
```

実行結果に `LANG=en_US.UTF-8` や `LANG=ja_JP.UTF-8` のように、`UTF-8` が含まれていれば問題ありません。もし含まれていない場合は、以下のコマンドで設定します。

```bash
# ロケールをインストールし、UTF-8を生成します
sudo apt update && sudo apt install locales
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8

# 環境変数を設定します
export LANG=en_US.UTF-8
```

### ステップ2: ROS2リポジトリの追加

次に、ROS2のパッケージをダウンロードできるように、コンピュータにROS2の公式リポジトリ情報を追加します。

1.  **Ubuntu Universeリポジトリを有効にする**
    ROS2のパッケージは、Ubuntuの「Universe」リポジトリに依存しています。以下のコマンドで有効になっているか確認し、有効にします。

    ```bash
    sudo apt install software-properties-common
    sudo add-apt-repository universe
    ```

2.  **ROS2 GPGキーを追加する**
    これは、これからダウンロードするパッケージがROS2公式のものであり、改ざんされていないことを保証するための「鍵」を追加する作業です。

    ```bash
    sudo apt update && sudo apt install curl
    sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg
    ```

3.  **リポジトリ情報をソースリストに追加する**
    以下のコマンドで、ROS2のパッケージがどこにあるかをシステムに教えます。

    ```bash
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" | sudo tee /etc/apt/sources.list.d/ros2.list > /dev/null
    ```

### ステップ3: ROS2のインストール

いよいよROS2をインストールします。インストールする前に、パッケージリストを最新の状態に更新します。

```bash
sudo apt update
```

ROS2にはいくつかのインストール形態がありますが、最初は必要なものがすべて揃っている **`ros-humble-desktop`** をインストールするのがおすすめです。これには、ROS2本体、RQt、RViz2（可視化ツール）、デモなどが含まれています。

```bash
# 推奨：デスクトップ版のインストール
sudo apt install ros-humble-desktop
```

もし、GUIツールなどが不要で、最小限の構成で始めたい場合は `ros-humble-ros-base` をインストールします。

```bash
# 最小構成版
sudo apt install ros-humble-ros-base
```

### ステップ4: 環境設定スクリプトの読み込み

インストールが完了したら、ROS2のコマンドを使えるようにするために、ターミナルを開くたびに環境設定スクリプトを読み込む必要があります。

毎回手でコマンドを打つのは大変なので、シェルの設定ファイル（`.bashrc`）に自動で読み込まれるように設定しましょう。

```bash
# .bashrcファイルに設定を追記します
echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc

# 設定をすぐに反映させます
source ~/.bashrc
```

これで、新しいターミナルを開いたときに、`ros2` というコマンドが使えるようになります。

### ステップ5: インストールの確認

正しくインストールできたか、簡単なサンプルを動かして確認してみましょう。

ターミナルを2つ開いてください。

*   **1つ目のターミナル**で、C++のTalker（話し手）を起動します。
    ```bash
    ros2 run demo_nodes_cpp talker
    ```
    `[INFO]` で始まるメッセージが1秒ごとに表示されれば成功です。

*   **2つ目のターミナル**で、PythonのListener（聞き手）を起動します。
    ```bash
    ros2 run demo_nodes_py listener
    ```
    `I heard: [Hello World: ...]` というメッセージが1秒ごとに表示されれば、Talkerからのメッセージを正しく受信できています。

これで、ノード間の通信が成功し、ROS2が正しくインストールされていることが確認できました！

---

[⬅️ 前へ: 1. はじめに](./00_introduction.md) | [➡️ 次へ: 3. ワークスペースの作成](./02_creating_a_workspace.md)
