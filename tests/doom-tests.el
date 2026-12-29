;;; doom-tests.el --- Run in an initialized Doom session -*- lexical-binding: t; -*-

(require 'ert)
(require 'cl-lib)

(ert-deftest user-test/frame-geometry ()
  (let* ((dir (make-temp-file "doom-frame-" t))
         (user/frame-geometry-file (expand-file-name "state/geometry" dir)))
    (unwind-protect
        (progn
          (should-not (user/load-frame-geometry))
          (cl-letf (((symbol-function 'display-graphic-p) (lambda (&rest _) t)))
            (user/save-frame-geometry))
          (let ((saved (user/load-frame-geometry)))
            (should (equal (alist-get 'width saved) (cons 'text-pixels (frame-text-width))))
            (should (equal (alist-get 'height saved) (cons 'text-pixels (frame-text-height)))))
          (dolist (bad '("(" "((width . 0) (height . 10))" "((width . 42))"))
            (with-temp-file user/frame-geometry-file (insert bad))
            (should-not (user/load-frame-geometry))))
      (delete-directory dir t))))

(ert-deftest user-test/split-priority ()
  (dolist (allowed '(both below neither))
    (cl-letf (((symbol-function 'window-splittable-p)
               (lambda (_window &optional horizontal)
                 (or (eq allowed 'both) (and (eq allowed 'below) (not horizontal)))))
              ((symbol-function 'split-window-right) (lambda () 'right))
              ((symbol-function 'split-window-below) (lambda () 'below)))
      (should (eq (user/split-window-sensibly)
                  (pcase allowed ('both 'right) ('below 'below) (_ nil)))))))
