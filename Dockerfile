# ベースイメージとして ROS 2 Humble と VNC環境が含まれたものを指定
FROM ghcr.io/tiryoh/ros2-desktop-vnc:humble

# デフォルトのシェルをBASHに設定
SHELL ["/bin/bash", "-c"]

# 開発に必要なツールをインストール
RUN apt-get update && apt-get install -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*

# rosdepを初期化・更新
# rosdep initは既に実行されている場合エラーになるため、|| true をつけて続行させます
RUN rosdep init || true && \
    rosdep update

# .bashrcに環境設定を追記します
# ROS 2の基本設定と、後からマウントするワークスペースの設定を読み込むようにします
# ワークスペースが存在しない場合でもエラーにならないように、if文を追加しています
RUN echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc && \
    echo "if [ -f ~/ros2_ws/install/setup.bash ]; then source ~/ros2_ws/install/setup.bash; fi" >> ~/.bashrc && \
    echo "source /usr/share/colcon_cd/function/colcon_cd.sh" >> ~/.bashrc && \
    echo "export _colcon_cd_root=~/ros2_ws" >> ~/.bashrc

# ワークスペースディレクトリを作成
# ここがホストPCのフォルダをマウントする場所（マウントポイント）になります
WORKDIR /home/ubuntu/ros2_ws

# デフォルトのコマンドとしてbashを起動
CMD ["/bin/bash"]
