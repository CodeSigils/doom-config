;;; $DOOMDIR/sections/appearance.el -*- lexical-binding: t; -*-
;; Font, theme, and line-number configuration.

(setq! doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 26)
       doom-variable-pitch-font (font-spec :family "JetBrainsMono Nerd Font" :size 24))

(setq! doom-theme 'doom-tokyo-night)
(setq! display-line-numbers-type t)
(when (fboundp 'set-fontset-font)
  (add-hook! 'after-setting-font-hook
    (set-fontset-font t 'greek "DejaVu Sans Mono" nil 'append)))
