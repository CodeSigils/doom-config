;;; $DOOMDIR/sections/org.el -*- lexical-binding: t; -*-
;; Org, Org-Roam, and Org-Roam-UI configuration.

(setq! org-directory "~/notes/org/")

(after! org
  (require 'org-tempo)
  ;; Doom writes the marker option with setq and toggles entities on each call.
  (add-hook! 'org-mode-hook
    (unless (bound-and-true-p +org-pretty-mode)
      (make-local-variable 'org-hide-emphasis-markers)
      (+org-pretty-mode 1)))

  ;; Inline images
  (setq! org-startup-with-inline-images t
        org-display-remote-inline-images 'cache
        org-image-actual-width 600))

(setq! org-roam-directory "~/notes/org/roam")

;; Doom's +roam hook owns autosync and defers the initial database scan.
(use-package! org-roam-ui
  :after org-roam
  :commands org-roam-ui-mode
  :config
  (setq! org-roam-ui-sync-theme t
        org-roam-ui-follow t
        org-roam-ui-update-on-save t))
