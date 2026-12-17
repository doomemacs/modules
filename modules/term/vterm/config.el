;;; term/vterm/config.el -*- lexical-binding: t; -*-

(use-package! vterm
  :when (bound-and-true-p module-file-suffix)  ; requires dynamic-modules support
  :commands vterm-mode
  :hook ((vterm-mode . mode-line-invisible-mode) ; modeline serves no purpose in vterm
         (vterm-mode . doom-disable-line-numbers-h))
  :preface
  ;; HACK: Because vterm clusmily forces vterm-module.so's compilation on us
  ;;   when the package is loaded, this is necessary to prevent it when
  ;;   byte-compiling this file (`use-package' blocks eagerly loads packages
  ;;   when compiled).
  (when noninteractive
    (advice-add #'vterm-module-compile :override #'ignore)
    (provide 'vterm-module))

  :config
  (set-popup-rule! "^\\*vterm" :size 0.25 :vslot -4 :select t :quit nil :ttl 0)

  (add-to-list 'doom-real-buffer-modes 'vterm-mode)

  (map! :map vterm-mode-map
        "C-q"   #'vterm-send-next-key
        [remap split-window-below] #'+vterm/split-below
        [remap split-window-right] #'+vterm/split-right
        [remap evil-window-split]  #'+vterm/split-below
        [remap evil-window-vsplit] #'+vterm/split-right
        :n "0"  #'+vterm/beginning-of-line
        :n "dd" #'+vterm/delete-line)

  ;; Once vterm is dead, the vterm buffer is useless. Why keep it around? We can
  ;; spawn another if want one.
  (setq vterm-kill-buffer-on-exit t)

  ;; HACK: persp-mode's `kill-buffer-query-functions' entry won't kill a buffer
  ;;   that belongs to more than one workspace; it only removes it from the
  ;;   current one, so a dead vterm shared between workspaces lingers forever.
  ;;   This runs before vterm's own kill-on-exit, which then finds the buffer
  ;;   already gone.
  (add-hook! 'vterm-exit-functions
    (defun +vterm-kill-buffer-on-exit-h (buffer _event)
      (when (and vterm-kill-buffer-on-exit (buffer-live-p buffer))
        (let ((kill-buffer-query-functions
               (remq 'persp-kill-buffer-query-function
                     kill-buffer-query-functions)))
          (kill-buffer buffer)))))

  ;; 5000 lines of scrollback, instead of 1000
  (setq vterm-max-scrollback 5000)

  (setq-hook! 'vterm-mode-hook
    ;; Don't prompt about dying processes when killing vterm
    confirm-kill-processes nil
    ;; Prevent premature horizontal scrolling
    hscroll-margin 0))
