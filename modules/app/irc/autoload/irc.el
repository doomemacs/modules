;;; app/irc/autoload/email.el -*- lexical-binding: t; -*-

(defvar +irc--workspace-name "*IRC*")

(defun +irc-setup-wconf (&optional inhibit-workspace)
  (when (and (modulep! :ui workspaces)
             (not inhibit-workspace))
    (+workspace-switch +irc--workspace-name 'auto-create))
  (let ((buffers (doom-buffers-in-mode 'circe-mode nil t)))
    (if (not (member (window-buffer) buffers))
        (if buffers
            (ignore (switch-to-buffer (car buffers)))
          (require 'circe)
          (delete-other-windows)
          (switch-to-buffer (doom-fallback-buffer))
          t))))

;;;###autoload
(defun =irc (&optional inhibit-workspace)
  "Connect to IRC and auto-connect to all registered networks.

If INHIBIT-WORKSPACE (the universal argument) is non-nil, don't spawn a new
workspace for it."
  (interactive "P")
  (+irc-setup-wconf inhibit-workspace)
  (cond ((doom-buffers-in-mode 'circe-mode (doom-buffer-list) t)
         (message "Circe buffers are already open"))
        (circe-network-options
         (mapc #'circe (mapcar #'car circe-network-options)))
        ((call-interactively #'circe))))

;;;###autoload
(defun +irc/connect (&optional inhibit-workspace)
  "Connect to a specific registered server.

If INHIBIT-WORKSPACE (the universal argument) is non-nil, don't spawn a new
workspace for it."
  (interactive "P")
  (and (+irc-setup-wconf inhibit-workspace)
       (call-interactively #'circe)))

;;;###autoload
(defun +irc/send-message (who what)
  "Send WHO a message containing WHAT."
  (interactive "sWho: \nsWhat: ")
  (circe-command-MSG who what))

;;;###autoload
(defun +irc/quit ()
  "Kill current circe session and workgroup."
  (interactive)
  (unless (y-or-n-p "Really kill IRC session?")
    (user-error "Aborted"))
  (dlet (circe-channel-killed-confirmation
         circe-server-killed-confirmation)
    (when +irc--defer-timer
      (cancel-timer +irc--defer-timer))
    (when (fboundp #'disable-circe-notifications)
      (disable-circe-notifications))
    (mapc #'kill-buffer (doom-buffers-in-mode 'circe-mode (buffer-list) t))
    (when (modulep! :ui workspaces)
      (when (equal (+workspace-current-name) +irc--workspace-name)
        (+workspace/kill +irc--workspace-name)))))

;;;###autoload
(defun +irc/jump-to-channel (&optional this-server)
  "Jump to an open channel or server buffer. If THIS-SERVER (universal
argument) is non-nil only show channels in current server."
  (interactive "P")
  (call-interactively
   (cond ((modulep! :completion ivy)       #'+irc/ivy-jump-to-channel)
         ((modulep! :completion vertico)   #'+irc/vertico-jump-to-channel)
         ((user-error "No jump-to-channel backend is enabled. Enable vertico or ivy!")))))

;;;###autoload
(defun +irc--circe-all-buffers ()
  (cl-loop for server in (circe-server-buffers)
           collect server
           nconc
           (with-current-buffer server
             (circe-server-chat-buffers))))

;;;###autoload
(defun +irc/tracking-next-buffer ()
  "Disables switching to an unread buffer unless in the irc workspace."
  (interactive)
  (when (derived-mode-p 'circe-mode)
    (tracking-next-buffer)))


;;
;;; Hooks/fns

;;;###autoload
(defun +circe-buffer-p (buf)
  "Return non-nil if BUF is a `circe-mode' buffer."
  (provided-mode-derived-p (buffer-local-value 'major-mode buf) 'circe-mode))

;;;###autoload
(defun +irc--add-circe-buffer-to-persp-h ()
  (when (and (and (bound-and-true-p persp-mode) (boundp 'persp-nil-persp))
             (+workspace-exists-p +irc--workspace-name))
    (let ((persp (get-current-persp))
          (irc-persp (persp-get-by-name +irc--workspace-name))
          (buf (current-buffer)))
      ;; Add new circe buffers to the irc workspace, even if it is the current
      ;; one (persp-mode won't register buffers that are never selected).
      (persp-add-buffer buf irc-persp nil nil)
      ;; Remove new buffer from accidental workspace
      (unless (eq persp irc-persp)
        (persp-remove-buffer buf persp)))))
