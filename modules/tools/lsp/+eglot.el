;;; tools/lsp/+eglot.el -*- lexical-binding: t; -*-

(use-package! eglot
  :commands eglot eglot-ensure
  :hook (eglot-managed-mode . +lsp-optimization-mode)
  :init
  (setq eglot-sync-connect 0
        eglot-autoshutdown t
        eglot-max-file-watches 5000  ; default is 10000
        ;; Leave it to our modules and user config to initialize these.
        eglot-stay-out-of
        (append (if (modulep! :checkers syntax -flymake)
                    '(flymake))
                (if (modulep! :completion company)
                    '(company)))
        ;; Margin indicator may increase line height due to glyph display
        ;; failures or emoji font height differences; I also think the eldoc
        ;; hint is enough. (Eglot 1.25+ delegates this to `refactor'; its old
        ;; `eglot-code-action-indications' alias discards values set this early.)
        refactor-indications '(eldoc-hint))

  :config
  (set-popup-rule! "^\\*eglot-help" :size 0.3 :quit t :select t)
  (set-lookup-handlers! 'eglot--managed-mode
    :definition      #'xref-find-definitions
    :references      #'xref-find-references
    :implementations #'eglot-find-implementation
    :type-definition #'eglot-find-type-definition
    :documentation   #'+eglot-lookup-documentation)

  (and (modulep! :checkers syntax -flymake)
       (fboundp 'global-flycheck-eglot-mode)
       (global-flycheck-eglot-mode +1))

  ;; Leave management of flymake to the :checkers syntax module.
  (when (modulep! :checkers syntax -flymake)
    (add-to-list 'eglot-stay-out-of 'flymake))

  ;; PERF: Disable the eglot-events-buffer, so Emacs doesn't churn GC and CPU
  ;;   cycles on pretty-printing the events buffer in the background (once it
  ;;   reaches max size). Enable debug mode to restore the events buffer.
  (cl-callf plist-put eglot-events-buffer-config :size 0)

  (set-debug-var! 'eglot-events-buffer-config '(:size 2000000 :format full))

  (defadvice! +lsp--defer-server-shutdown-a (fn server)
    "Defer server shutdown for a few seconds.
This gives the user a chance to open other project files before the server is
auto-killed (which is a potentially expensive process). It also spares the
server an expensive restart when its buffer is reverted."
    :around #'eglot--maybe-autoshutdown
    (if (or (null +lsp-defer-shutdown)
            (eq +lsp-defer-shutdown 0))
        (funcall fn server)
      (run-at-time
       (if (numberp +lsp-defer-shutdown) +lsp-defer-shutdown 3)
       nil (lambda ()
             (unless (eglot--managed-buffers server)
               (funcall fn server))))))

  ;; HACK: Eglot has no hook for when a server has shut down, but
  ;;   `eglot--on-shutdown' is what jsonrpc calls once its process is dead,
  ;;   however it died (autoshutdown, `eglot-shutdown', or a crash).
  (defadvice! +lsp--disable-optimization-mode-if-no-servers-a (&rest _)
    "Disable `+lsp-optimization-mode' once the last server is gone."
    :after #'eglot--on-shutdown
    (unless (cl-loop for servers being the hash-values of eglot--servers-by-project
                     thereis servers)
      (+lsp-optimization-mode -1))))


;; DEPRECATED: Remove when 29 support is dropped
(use-package! eglot-booster
  :when (< emacs-major-version 30)
  :when (modulep! +booster)
  :after eglot
  :init
  (setq eglot-booster-io-only
        ;; JSON parser on 30+ is faster, so we only exploit eglot-booster's IO
        ;; buffering (benefits more talkative LSP servers).
        (and (> emacs-major-version 29)
             (not (functionp 'json-rpc-connection))))
  :config
  (eglot-booster-mode +1))


(use-package! consult-eglot
  :when (modulep! :completion vertico)
  :defer t
  :init
  (map! :after eglot
        :map eglot-mode-map
        [remap xref-find-apropos] #'consult-eglot-symbols))
