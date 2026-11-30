.PHONY: install uninstall doctor lint

install:
	./install.sh

uninstall:
	./uninstall.sh

doctor:
	~/.config/hypr/scripts/doctor.sh

lint:
	for f in install.sh uninstall.sh config/hypr/scripts/*.sh config/waybar/scripts/*.sh; do \
		bash -n "$$f" || exit 1; \
	done
	@command -v luajit >/dev/null && luajit -e 'assert(loadfile("config/hypr/hyprland.lua"))' || true
	@echo "Składnia OK"
