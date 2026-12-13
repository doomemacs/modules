;;; emacs/tramp/config.el -*- lexical-binding: t; -*-

(after! tramp
  (setq remote-file-name-inhibit-cache 60
        remote-file-name-inhibit-locks t
        remote-file-name-inhibit-auto-save-visited t
        tramp-copy-size-limit (* 1024 1024) ; 1mb
        tramp-use-scp-direct-remote-copying t
        tramp-completion-reread-directory-timeout 60)

  (unless (featurep :system 'windows)
    ;; On windows pscp/scp > ssh, everywhere else ssh is better. sshx is even
    ;; better but only with known, pubkey-authed hosts.
    ;; REVIEW: Test this >5 year old assumption again.
    (setq tramp-default-method "ssh")))


;; See https://coredumped.dev/2025/06/18/making-tramp-go-brrrr.
(after! files-x
  (connection-local-set-profile-variables
   'remote-direct-async-process
   '((tramp-direct-async-process . t)))

  (connection-local-set-profiles
   `(:application tramp :protocol "scp")
   'remote-direct-async-process))

(after! tramp-sh
  ;; HACK: Emacs 30.2's TRAMP 2.7.4-pre still calls the old helper for direct
  ;;   processes, silently omitting the main connection's ControlPath.
  (when (and (version< tramp-version "2.8")
             (not (fboundp 'tramp-ssh-controlmaster-options)))
    (defadvice! +tramp--share-direct-async-ssh-a (fn &rest args)
      :around #'tramp-handle-make-process
      (letf! ((#'tramp-ssh-controlmaster-options #'tramp-ssh-or-plink-options)) ; renamed in tramp-sh.el
        (apply fn args))))

  ;; Only TRAMP's regular login can answer interactive password prompts, so fall
  ;; back from direct async when a fresh SSH login would need one.
  (defadvice! +tramp--remember-password-prompt-a (proc _vec)
    :before '(tramp-action-password tramp-action-otp-password)
    (process-put proc '+tramp-password-prompt t)) ; includes cached passwords

  (defun +tramp--ssh-master-p (v proc)
    ;; Check the local socket once per connection, including ~/.ssh/config.
    (with-tramp-connection-property proc
        (if tramp-use-connection-share "doom-ssh-master" "doom-user-ssh-master") ; key per share mode
      (let* ((tmp (tramp-get-connection-property proc "temp-file"))
             (options (format-spec (or (tramp-ssh-or-plink-options v) "")
                                   `((?t . ,tmp))))
             (args (tramp-expand-args v 'tramp-login-args nil
                                      ?h (tramp-file-name-host v)
                                      ?u (or (tramp-file-name-user v) "")
                                      ?p (or (tramp-file-name-port v) "")
                                      ?c options ?w "")))
        (zerop (apply #'tramp-call-process v "ssh" nil nil nil
                      "-O" "check" "-oProxyCommand=false" ; never open a new connection
                      (mapcan #'split-string args))))))

  (defadvice! +tramp--direct-async-ssh-p-a (&rest _)
    :after-while #'tramp-direct-async-process-p ; preserve TRAMP exclusions and user nil overrides
    (let ((v (tramp-dissect-file-name default-directory)))
      (or (not (member (tramp-file-name-method v) '("ssh" "scp" "rsync"))) ; non-SSH methods stay direct
          (let ((proc (tramp-get-process v)))
            (and (tramp-get-connection-property proc "connected") ; don't guess on first login
                 (or (not (process-get proc '+tramp-password-prompt)) ; e.g. pubkey
                     (and (not (eq tramp-use-connection-share 'suppress))
                          (+tramp--ssh-master-p v proc)))))))))


;;;###package lsp-mode
;; HACK: lsp-mode over TRAMP doesn't work with direct async, so force it off for
;;   LSP stdio connections.
(defadvice! +tramp--disable-direct-async-for-lsp-stdio-a (plist)
  :filter-return #'lsp-stdio-connection
  (let ((connect-fn (plist-get plist :connect)))
    (plist-put plist :connect
               (lambda (&rest args)
                 (letf! ((#'tramp-direct-async-process-p #'ignore))
                   (apply connect-fn args))))))


;;;###package eglot
;; HACK: Same deal with eglot.
(defadvice! +tramp--disable-direct-async-for-eglot-a (fn &rest args)
  :around #'eglot--connect
  (letf! ((#'tramp-direct-async-process-p #'ignore))
    (apply fn args)))


;; See magit/magit#5220
(after! magit
  (setq magit-tramp-pipe-stty-settings 'pty))


;; PERF: Newer versions of TRAMP will use SSH connection sharing for much faster
;;   connections. These don’t require you to reenter your password each time you
;;   connect. The compile command disables this feature, so we want to turn it
;;   back on.
(after! (tramp compile)
  (remove-hook 'compilation-mode-hook #'tramp-compile-disable-ssh-controlmaster-options))


;;
;;; Memoization

;; PERF: Calls over TRAMP are expensive, so reduce the number of calls by more
;;   aggressively caching some common data. Inspired by
;;   https://coredumped.dev/2025/06/18/making-tramp-go-brrrr.
(defun +tramp--memoize (key cache fn &rest args)
  "Memoize a value if the key is a remote path."
  (if (and key (file-remote-p key))
      (if-let* ((current (assoc key (symbol-value cache))))
          (cdr current)
        (let ((current (apply fn args)))
          (set cache (cons (cons key current) (symbol-value cache)))
          current))
    (apply fn args)))

;;;###package magit
(defvar +tramp--magit-toplevel-cache nil)
(defadvice! +tramp--memoized-magit-toplevel-a (orig &optional directory)
  :around #'magit-toplevel
  (+tramp--memoize (or directory default-directory)
                   '+tramp--magit-toplevel-cache orig directory))

;;;###package project
(defvar +tramp--project-current-cache nil)
(defadvice! +tramp--memoized-project-current (fn &optional prompt directory)
  :around #'project-current
  (+tramp--memoize (or directory
                       project-current-directory-override
                       default-directory)
                   '+tramp--project-current-cache fn prompt directory))

;;;###package vc-git
(defvar +tramp--vc-git-root-cache nil)
(defadvice! +tramp--memoized-vc-git-root-a (fn file)
  :around #'vc-git-root
  (let ((value
         (+tramp--memoize (file-name-directory file)
                          '+tramp--vc-git-root-cache fn file)))
    ;; sometimes vc-git-root returns nil even when there is a root there
    (unless (cdar +tramp--vc-git-root-cache)
      (setq +tramp--vc-git-root-cache (cdr +tramp--vc-git-root-cache)))
    value))
