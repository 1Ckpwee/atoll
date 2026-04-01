.PHONY: build run install clean hooks

APP_NAME = Atoll
BUILD_DIR = .build/release
INSTALL_DIR = /usr/local/bin
HOOKS_DIR = $(HOME)/.atoll/hooks
SESSIONS_DIR = $(HOME)/.atoll/sessions

build:
	swift build -c release

run:
	swift run Atoll

debug:
	swift build && .build/debug/Atoll

install: build hooks
	@mkdir -p $(INSTALL_DIR)
	cp $(BUILD_DIR)/$(APP_NAME) $(INSTALL_DIR)/$(APP_NAME)
	@echo "✓ Installed $(APP_NAME) to $(INSTALL_DIR)"
	@echo "Run 'Atoll' to start, or add to Login Items for auto-start"

hooks:
	@mkdir -p $(HOOKS_DIR) $(SESSIONS_DIR)
	cp hooks/event.sh $(HOOKS_DIR)/event.sh
	chmod +x $(HOOKS_DIR)/event.sh
	@echo "✓ Hooks installed to $(HOOKS_DIR)"
	@echo "Run 'bash hooks/install.sh' to configure Claude Code hooks"

clean:
	swift package clean
	rm -rf .build

uninstall:
	rm -f $(INSTALL_DIR)/$(APP_NAME)
	rm -rf $(HOME)/.atoll
	@echo "✓ Uninstalled $(APP_NAME)"
