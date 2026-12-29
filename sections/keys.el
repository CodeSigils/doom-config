;;; $DOOMDIR/sections/keys.el -*- lexical-binding: t; -*-
;; All keybindings, loaded last.

;; Preserve Emacs' ispell-word binding outside Jinx buffers.
(map! :after jinx :map jinx-mode-map
      "M-$" #'jinx-correct
      "C-M-$" #'jinx-languages)

;; Keep Doom's lowercase SPC s search map intact.
(map! :leader
      (:prefix ("S" . "spelling")
       :desc "Correct word" "c" (cmds! (bound-and-true-p jinx-mode) #'jinx-correct)
       :desc "Toggle Greek input" "g" #'user/greek-input-method
       :desc "Next misspelling" "n" (cmds! (bound-and-true-p jinx-mode) #'jinx-next)
       :desc "Previous misspelling" "p" (cmds! (bound-and-true-p jinx-mode) #'jinx-previous)))

;; Keep the launcher binding available immediately; the command is autoloaded.
(map! :leader :desc "Dirvish dwim" "d d" #'dirvish-dwim)

(map! :leader :desc "Fill column indicator (current buffer)"
      "t C" #'display-fill-column-indicator-mode)

(map! :after markdown-mode
      :map markdown-mode-map
      :localleader
      :desc "Jump between link and definition" "l" #'markdown-do
      ;; Doom assigns i i to both images and italics. Keep the effective italic key.
      :desc "Insert image" "i I" #'markdown-insert-image)
