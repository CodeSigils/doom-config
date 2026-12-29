;;; $DOOMDIR/sections/formatting.el -*- lexical-binding: t; -*-
;; Ruff (Python) and Prettier (Markdown) formatting configuration.

;; :editor format +onsave uses Apheleia. Automatic LSP formatting needs +lsp.
(after! python
  (set-formatter! 'ruff :modes '(python-mode python-ts-mode)))

;; Prettier handles markdown structure: tables, list indentation, fences.
;; Installed globally via pnpm at ~/.local/share/pnpm/bin/prettier.
;; Apheleia provides a prettier-markdown command but omits a default Markdown
;; mapping. Use the same explicit parser and executable for Markdown and GFM.
(use-package! apheleia
  :defer t
  :config
  (setf (alist-get 'prettier-markdown apheleia-formatters)
        '("prettier" "--parser" "markdown"))
  (setf (alist-get 'markdown-mode apheleia-mode-alist) 'prettier-markdown)
  (setf (alist-get 'gfm-mode apheleia-mode-alist) 'prettier-markdown))

;; Doom tries Markdown compilers in order. Open the rendered HTML through
;; xdg-open instead of Emacs's default browser function.
(after! markdown-mode
  (setq! markdown-open-command
        (lambda ()
          (interactive)
          (let ((browse-url-browser-function 'browse-url-xdg-open))
            (browse-url-of-buffer
             (markdown-standalone (generate-new-buffer-name "*marked*")))))))
