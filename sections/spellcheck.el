;;; $DOOMDIR/sections/spellcheck.el -*- lexical-binding: t; -*-
;; Jinx spell-checking configuration.

;; Jinx loads compat 31 itself. YAML already inherits text-mode-hook.
(use-package! jinx
  :hook ((text-mode prog-mode conf-mode) . jinx-mode)
  :config
  (setq! jinx-languages "en_US el_GR"))
