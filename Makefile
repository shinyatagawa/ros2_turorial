# docker-compose を使ったROS 2開発環境を管理するためのMakefile

# --- ターゲット ---
.PHONY: all build run down ps shell exec logs create_package build_package remove_package help

# デフォルトターゲット
all: help

# Dockerイメージをビルドします
build:
	@echo "Dockerイメージをビルドします..."
	docker compose build

# コンテナをフォアグラウンドで起動します
run:
	@echo "コンテナをフォアグラウンドで起動します..."
	@echo "http://localhost:6080 にアクセスしてVNCを起動してください"
	mkdir -p ros2_ws/src
	docker compose up

# コンテナを停止し、関連リソース（ネットワークなど）を削除します
down:
	@echo "コンテナを停止・削除します..."
	docker compose down

# 実行中のコンテナの状態を表示します
ps:
	@echo "コンテナの状態を表示します..."
	docker compose ps

# 実行中のコンテナ内でbashを起動し、インタラクティブシェルに入ります
shell:
	@echo "コンテナのシェルに入ります..."
	docker compose exec ros2_dev bash

# コンテナのログを表示します
logs:
	@echo "コンテナのログを表示します..."
	docker compose logs -f

# パッケージを作成します
create_package:
	@echo "パッケージを作成します..."
	cd ./src && ros2 pkg create --build-type ament_python --node-name my_node $(package)

# 特定のパッケージをビルドします
build_package:
	@echo ">>> Building package $(package)..."
	colcon build --packages-select $(package)

# パッケージを削除します
remove_package:
	@if [ -z "$(package)" ]; then \
		echo "Usage: make remove_package package=<your_package_name>"; \
		exit 1; \
	fi
	@echo ">>> Removing package $(package) from src, build, and install directories..."
	rm -rf ./src/$(package)
	rm -rf ./build/$(package)
	rm -rf ./install/$(package)
	@echo ">>> Rebuilding the workspace to clean up..."
	colcon build

# パッケージを実行します
run_package:
	@echo ">>> Running package $(package)..."
	source install/setup.bash && ros2 run $(package) my_node

# ヘルプメッセージを表示します
help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "ターゲット一覧:"
	@echo "  build            Dockerイメージをビルドします"
	@echo "  run              コンテナをフォアグラウンドで起動します"
	@echo "  down             コンテナを停止・削除します"
	@echo "  shell            実行中のコンテナに入ります"
	@echo "  ps               コンテナの状態を表示します"
	@echo "  logs             コンテナのログを表示します"
	@echo "  create_package   パッケージを作成します"
	@echo "  build_package    パッケージをビルドします"
	@echo "  remove_package   パッケージを削除します"
	@echo "  help             このヘルプメッセージを表示します"

