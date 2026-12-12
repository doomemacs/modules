;;; ui/unicode/autoload.el -*- lexical-binding: t; -*-

;;;###autoload
(add-hook! 'after-setting-font-hook :depth -90
  (defun +unicode-init-fonts-h ()
    "Set up `unicode-fonts' to eventually run; accommodating the daemon, if
necessary."
    (setq-default bidi-display-reordering t)
    (+unicode-setup-fonts-h (selected-frame))))

;;;###autoload
(defun +unicode-setup-fonts-h (&optional frame)
  "Initialize `unicode-fonts', if in a GUI session.

If doom-symbol-font is set, add it as a preferred font for all Unicode blocks."
  (when (and frame (display-multi-font-p frame))
    (with-selected-frame frame
      (require 'unicode-fonts)
      (when doom-symbol-font
        (let ((doom-symbol-font-family (plist-get (font-face-attributes doom-symbol-font) :family)))
          (dolist (unicode-block unicode-fonts-block-font-mapping)
            (push doom-symbol-font-family (cadr unicode-block)))))
      (dlet ((inhibit-redisplay nil)
             (inhibit-message nil))
        ;; HACK: `unicode-fonts-setup' calls `fontset-info', which segfaults if
        ;;   a fontset was modified (e.g. by `doom-init-fonts-h') after faces
        ;;   were realized in a frame that hasn't been displayed since (e.g. a
        ;;   new daemon frame). Emacs only flushes those stale faces the next
        ;;   time it sets up a display iterator, which calling
        ;;   `line-pixel-height' does.
        ;; REVIEW: PR this upstream to unicode-fonts.
        ;; REVIEW: Report unchecked Fassq in Ffontset_info to Emacs.
        (line-pixel-height)
        ;; font-utils says "`font-family-list' often gives truncated results
        ;; before Emacs is fully initialized". That is irrelevant when
        ;; `unicode-fonts' is testing for the existence of fonts in a loop, all
        ;; calls during the same phase in startup and thus would see the same
        ;; set of available fonts regardless of caching.
        (dlet ((font-utils-use-memory-cache t))
          (unicode-fonts-setup))))))
