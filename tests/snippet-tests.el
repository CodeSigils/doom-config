;;; snippet-tests.el --- Private Yasnippet regression tests -*- lexical-binding: t; -*-

(require 'ert)
(require 'yasnippet)

(ert-deftest user-test/typescript-inherits-javascript ()
  ;; Run in isolation too. Doom supplies its own TypeScript parent file.
  (let ((javascript (with-temp-buffer
                      (js-mode)
                      (yas-minor-mode 1)
                      (yas-active-keys))))
    (should (member "clg" javascript))
    (should (member "log" javascript))
    (with-temp-buffer
      (yas-minor-mode 1)
      (yas-activate-extra-mode 'typescript-mode)
      (let ((typescript (yas-active-keys)))
        (dolist (key (append '("int" "type") javascript))
          (should (member key typescript)))))))

(ert-deftest user-test/javascript-log-triggers ()
  (dolist (mode '(js-mode typescript-mode))
    (dolist (key '("clg" "log"))
      (with-temp-buffer
        (if (eq mode 'js-mode)
            (js-mode)
          ;; Exercise inheritance without requiring a TypeScript installation.
          (yas-activate-extra-mode mode))
        (yas-minor-mode 1)
        (insert key)
        ;; Keep Doom's private-template selection, but never block on a chooser.
        (let ((this-command 'yas-expand)
              (yas-prompt-functions
               (when (memq '+snippets-prompt-private yas-prompt-functions)
                 '(+snippets-prompt-private)))
              (yas-fallback-behavior 'return-nil))
          (should (yas-expand)))
        (if (equal key "clg")
            (progn
              (should (equal (buffer-string) "console.log()"))
              (should (looking-at-p ")")))
          (should (equal (buffer-string) "console.log(value)"))
          (should (looking-at-p "value"))
          (yas-next-field)
          (should (eobp)))))))
