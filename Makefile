.SILENT:

MAKEFLAGS += --no-print-directory

# Drawings of the temperance keymaps: temperance_split_4x6_<n>_imper0502.svg for n thumb keys a side.
DRAW_THUMBS := 3 4 5
DRAW_TMP := /tmp/qmk-studio-draw
KEYMAP_DRAWER := keymap-drawer==0.23.0

.PHONY: link test draw

link:
	for dir in $(QMK_USERSPACE)/keyboards/*/; do ln -sfnT "$${dir%/}" "$(QMK_HOME)/keyboards/$$(basename "$$dir")"; done
	for dir in $(QMK_USERSPACE)/layouts/*/; do ln -sfnT "$${dir%/}" "$(QMK_HOME)/layouts/default/$$(basename "$$dir")"; done
	ln -sfnT $(QMK_USERSPACE)/users/imper0502 $(QMK_HOME)/users/imper0502

test: link
	+$(MAKE) -C $(QMK_HOME) test:imper0502

# keymap.c -> QMK keymap JSON -> keymap-drawer YAML (+ combos from combos.h) -> SVG on the keyboard.json layout
draw:
	command -v keymap >/dev/null || pip install -q --break-system-packages $(KEYMAP_DRAWER)
	mkdir -p $(DRAW_TMP)
	for n in $(DRAW_THUMBS); do \
		echo "draw split_4x6_$$n"; \
		sh draw/keymap2json.sh split_4x6_$$n temperance $(DRAW_TMP)/$$n.json \
		&& keymap -c draw/config.yaml parse -q $(DRAW_TMP)/$$n.json -l Base QWERTY NumPad Mouse Fn -o $(DRAW_TMP)/$$n.yaml \
		&& python3 draw/combos.py $(DRAW_TMP)/$$n.json $(DRAW_TMP)/$$n.yaml \
		&& keymap -c draw/config.yaml draw $(DRAW_TMP)/$$n.yaml -j keyboards/temperance/keyboard.json -l LAYOUT_split_4x6_$$n -s Base Fn \
			-o draw/temperance_split_4x6_$${n}_imper0502.svg \
		|| exit 1; \
	done

Makefile: ;

%: link
	+$(MAKE) -C $(QMK_HOME) $(MAKECMDGOALS)
