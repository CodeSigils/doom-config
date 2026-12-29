;;; $DOOMDIR/sections/ui.el -*- lexical-binding: t; -*-
;; Markdown wrapping, Dirvish, which-key, smartparens, and rainbow-delimiters.

(add-hook! 'markdown-mode-hook
  (setq-local fill-column 90
              +word-wrap-fill-style nil)
  (auto-fill-mode -1)
  (unless (bound-and-true-p +word-wrap-mode)
    (+word-wrap-mode 1))
  (unless (memq 'line-number (cdr (assq 'fill-column-indicator face-remapping-alist)))
    (face-remap-add-relative 'fill-column-indicator 'line-number))
  (display-fill-column-indicator-mode 1))

(after! smartparens
  (show-smartparens-global-mode 1))

(after! dirvish
  (setq! dirvish-attributes '(vc-state nerd-icons subtree-state collapse git-msg file-size))
  (setq! dirvish-subtree-state-style 'nerd)
  (setq! dirvish-path-separators
        (list (format " %s " (nerd-icons-codicon "nf-cod-home"))
              (format " %s " (nerd-icons-codicon "nf-cod-root_folder"))
              (format " %s " (nerd-icons-faicon "nf-fa-angle_right")))))

(after! which-key
  (setq! which-key-min-display-lines 12
        which-key-idle-delay 0.3))

(use-package! rainbow-delimiters
  :hook ((org-mode prog-mode) . rainbow-delimiters-mode))
