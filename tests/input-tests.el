;;; input-tests.el --- Portable input method check -*- lexical-binding: t; -*-

(require 'ert)

(ert-deftest user-test/greek-input ()
  (with-temp-buffer
    (user/greek-input-method)
    (should (equal current-input-method "greek"))
    (user/greek-input-method)
    (should-not current-input-method)))
