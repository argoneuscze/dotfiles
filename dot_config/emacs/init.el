;; Packages
(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(straight-use-package 'use-package)
(setq straight-use-package-by-default t)

;; Custom functions
(defun my/kill-other-buffers ()
  "Kill all buffers except the protected buffers and the current one."
  (interactive)
  (let ((protected '("*scratch*" "*Messages*"))
        (current (current-buffer))
        (killed-count 0))
    (dolist (buf (buffer-list))
      (let ((name (buffer-name buf)))
        (unless (or (eq buf current)
                    (string-prefix-p " " name)
                    (member name protected))
          (kill-buffer buf)
          (setq killed-count (1+ killed-count))))
      (message "Killed %d buffer(s)." killed-count))))

(defun my/eshell-other-window ()
  "Opens Eshell in another window."
  (interactive)
  (split-window-sensibly)
  (other-window 1)
  (eshell))

(defun my/toggle-frame-decoration ()
  "Toggles the window decoration."
  (interactive)
  (set-frame-parameter nil 'undecorated (not (frame-parameter nil 'undecorated))))

;; Evil mode
(use-package evil
  :demand t
  :custom
  (evil-undo-system 'undo-redo)
  (evil-vsplit-window-right t)
  (evil-split-window-below t)
  :init
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil)
  :config
  (evil-mode 1))

(use-package evil-collection
  :after evil
  :demand t
  :config
  (evil-collection-init))

;; General
(use-package general
  :demand t
  :config
  (general-create-definer my/leader-def
    :states '(normal visual)
    :prefix "SPC"
    :global-prefix "C-SPC")
  (general-unbind :states 'normal "gi")
  (general-def
    "<f5>" 'recompile)
  (general-def :keymaps 'override
    "C-." 'embark-act
    "C-;" 'embark-dwim
    "C-h B" 'embark-bindings)
  (general-def :states 'normal
    "U" 'vundo
    "gr" 'xref-find-references
    "gd" 'xref-find-definitions)
  (general-def :states 'normal :keymaps 'flymake-mode-map
    "]d" 'flymake-goto-next-error
    "[d" 'flymake-goto-prev-error)
  (general-def :states 'normal :keymaps 'lsp-mode-map
    "K" 'lsp-describe-thing-at-point
    "gi" 'lsp-find-implementation
    "gy" 'lsp-find-type-definition)
  (general-def :states 'normal :keymaps 'emacs-lisp-mode-map
    "K" 'describe-symbol)
  (my/leader-def
    ;; Movement
    "w" (cons "Window" (make-sparse-keymap))
    "ww" 'evil-window-next
    "wh" 'evil-window-left
    "wj" 'evil-window-down
    "wk" 'evil-window-up
    "wl" 'evil-window-right
    "wv" 'evil-window-vsplit
    "ws" 'evil-window-split
    "wq" 'evil-window-delete
    "wd" 'evil-window-delete
    "wo" 'delete-other-windows
    ;; Quick access
    ":" 'execute-extended-command
    "." 'find-file
    "SPC" 'project-find-file
    "," 'consult-buffer
    "/" 'consult-ripgrep
    "-" 'dired-jump
    ;; Open
    "o" (cons "Open" (make-sparse-keymap))
    "oe" 'my/eshell-other-window
    "ov" 'vterm-other-window
    ;; Find
    "f" (cons "Find" (make-sparse-keymap))
    "ff" 'find-file
    "fs" 'save-buffer
    "fr" 'consult-recent-file
    ;; Search
    "s" (cons "Search" (make-sparse-keymap))
    "ss" 'consult-line
    "sf" 'consult-fd
    "sF" 'consult-find
    "sg" 'consult-ripgrep
    "sG" 'consult-grep
    ;; Workspace
    "TAB" (cons "Workspace" (make-sparse-keymap))
    "TAB n" 'tab-new
    "TAB c" 'tab-close
    "TAB r" 'tab-rename
    "TAB TAB" 'tab-next
    "TAB ]" 'tab-next
    "TAB [" 'tab-previous
    ;; Project
    "p" (cons "Project" (make-sparse-keymap))
    "pp" 'project-switch-project
    "pf" 'project-find-file
    "pc" 'project-compile
    "pk" 'project-kill-buffers
    "pt" 'project-other-tab-command
    ;; Bookmarks
    "m" (cons "Bookmark" (make-sparse-keymap))
    "ms" 'bookmark-set
    "md" 'bookmark-delete
    "mf" 'consult-bookmark
    ;; Buffer
    "b" (cons "Buffer" (make-sparse-keymap))
    "bb" 'consult-buffer
    "br" 'revert-buffer-quick
    "bi" 'ibuffer
    "bs" 'scratch-buffer
    "bk" 'kill-current-buffer
    "bo" 'my/kill-other-buffers
    ;; Code
    "c" (cons "Code" (make-sparse-keymap))
    "cc" 'compile
    "cx" 'consult-flymake
    "cf" 'my/format-buffer-smart
    ;; Toggle
    "t" (cons "Toggle" (make-sparse-keymap))
    "td" 'my/toggle-frame-decoration
    ;; Dired
    "d" (cons "Dired" (make-sparse-keymap))
    "dd" 'dired
    "dj" 'dired-jump
    ;; Git
    "g"  (cons "Git" (make-sparse-keymap))
    "gg" 'magit-status
    ;; Help
    "h" (cons "Help" (make-sparse-keymap))
    "hm" 'describe-mode
    "hf" 'describe-function
    "hv" 'describe-variable
    "hk" 'describe-key)
  (my/leader-def :keymaps 'lsp-mode-map
    ;; Code
    "ca" 'lsp-execute-code-action
    "cr" 'lsp-rename
    "cd" 'consult-lsp-diagnostics
    "cs" 'consult-lsp-symbols
    "cS" 'consult-lsp-file-symbols
    ;; Toggle
    "th" 'lsp-inlay-hints-mode
    ;; LSP
    "l" (cons "LSP" (make-sparse-keymap))
    "li" 'lsp-describe-session
    "lr" 'lsp-workspace-restart))

;; UI
(use-package dracula-theme
  :config
  (load-theme 'dracula t))

(use-package doom-modeline
  :custom
  (doom-modeline-icon t)
  (doom-modeline-vcs-max-length 40)
  :init
  (doom-modeline-mode 1))

;; Core
(use-package emacs
  :straight nil
  :custom
  ;; System
  (read-process-output-max (* 1024 1024))
  (gc-cons-threshold (* 100 1024 1024))
  (select-enable-clipboard t)
  ;; Backups
  (auto-save-default nil)
  (create-lockfiles nil)
  (make-backup-files nil)
  ;; UI
  (inhibit-startup-screen t)
  (inhibit-x-resources t)
  (ring-bell-function 'ignore)
  (tab-bar-show 1)
  (use-short-answers t)
  (nerd-icons-font-family "Hack Nerd Font Mono")
  ;; Minibuffer
  (read-extended-command-predicate #'command-completion-default-include-p)
  (enable-recursive-minibuffers t)
  (minibuffer-prompt-properties
   '(read-only t cursor-intangible t face minibuffer-prompt))
  ;; Scrolling
  (scroll-margin 10)
  (scroll-step 1)
  (scroll-conservatively 10000)
  (pixel-scroll-precision-use-momentum nil)
  ;; Editor
  (xref-prompt-for-identifier nil)
  (tab-always-indent 'complete)
  (indent-tabs-mode nil)
  (text-mode-ispell-word-completion nil)
  :init
  ;; UI
  (menu-bar-mode -1)
  (tool-bar-mode -1)
  (scroll-bar-mode -1)
  :config
  ;; Appearance
  (add-to-list 'default-frame-alist '(undecorated . t))
  (add-to-list 'default-frame-alist '(fullscreen . maximized))
  (set-face-attribute 'default nil :font "Hack Nerd Font Mono" :height 115)
  ;; Separate custom file
  (setq custom-file (locate-user-emacs-file "custom-vars.el"))
  (load custom-file 'noerror 'nomessage)
  ;; UI
  (pixel-scroll-precision-mode t)
  (column-number-mode t)
  ;; State
  (tab-bar-history-mode t)
  (savehist-mode t)
  (save-place-mode t)
  (recentf-mode t)
  (global-auto-revert-mode t)
  :hook
  (prog-mode . display-line-numbers-mode)
  (text-mode . display-line-numbers-mode))

(use-package eldoc
  :straight nil
  :custom
  (eldoc-idle-delay 0.1)
  (eldoc-documentation-strategy 'eldoc-documentation-compose)
  (eldoc-echo-area-use-multiline-p 3)
  (eldoc-echo-area-prefer-doc-buffer t)
  (eldoc-echo-area-display-truncation-message nil)
  :init
  (global-eldoc-mode))

(straight-use-package
 (if (< emacs-major-version 30)
     'which-key
   '(which-key :type built-in)))
(use-package which-key
  :straight nil
  :config
  (which-key-mode t))

(use-package exec-path-from-shell
  :if (not (eq system-type 'windows-nt))
  :custom
  (exec-path-from-shell-variables '("PATH" "MANPATH"))
  :config
  (when (or (daemonp) (display-graphic-p))
    (exec-path-from-shell-initialize)))

;; Shell
(use-package vterm
  :if (and (functionp 'module-load)
           (executable-find "cmake")
           (executable-find "libtool")
           (executable-find "cc")))

;; Editor
(use-package treesit-auto
  :after emacs
  :custom
  (treesit-auto-install 'prompt)
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode t))

(use-package vundo
  :commands vundo)

(use-package corfu
  :custom
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-auto-delay 0.3)
  (corfu-auto-prefix 2)
  (corfu-preselect 'prompt)
  (corfu-preview-current nil)
  (corfu-quit-at-boundary 'separator)
  (corfu-quit-no-match t)
  (corfu-max-width 120)
  (corfu-popupinfo-delay 0.3)
  (corfu-popupinfo-max-width 120)
  (corfu-popupinfo-max-height 30)
  :bind
  (:map corfu-map
        ("TAB" . corfu-next)
        ([tab] . corfu-next)
        ("S-TAB" . corfu-previous)
        ([backtab] . corfu-previous)
        ("C-f" . corfu-popupinfo-scroll-up)
        ("C-b" . corfu-popupinfo-scroll-down))
  :init
  (global-corfu-mode)
  (corfu-popupinfo-mode))

(use-package nerd-icons-corfu
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block))

(use-package vertico
  :init
  (vertico-mode))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-pcm-leading-wildcard t))

(use-package marginalia
  :init
  (marginalia-mode))

(use-package consult
  :init
  (advice-add #'register-preview :override #'consult-register-window)
  (setq xref-show-xrefs-function #'consult-xref
	xref-show-definitions-function #'consult-xref))

(use-package consult-lsp
  :after lsp-mode)

(use-package embark
  :custom
  (prefix-help-command #'embark-prefix-help-command)
  :commands (embark-act embark-dwim embark-bindings))

(use-package embark-consult
  :after (embark consult))

(use-package wgrep
  :commands wgrep-change-to-wgrep-mode)

(use-package paredit
  :straight (paredit :type git :host github :repo "emacsmirror/paredit")
  :hook
  (emacs-lisp-mode lisp-mode))

;; Dired
(use-package dired
  :straight nil
  :custom
  (dired-dwim-target t)
  (dired-kill-when-opening-new-dired-buffer t)
  :config
  (cond
   ((eq system-type 'gnu/linux)
    (setq dired-listing-switches "-alh --group-directories-first"))
   ((eq system-type 'windows-nt)
    (require 'ls-lisp)
    (setq ls-lisp-use-insert-directory-program nil
          ls-lisp-dirs-first t
          ls-lisp-ignore-case t)))
  :general
  (general-unbind :states 'normal :keymaps 'dired-mode-map "SPC"))

;; Git
(use-package magit
  :custom
  (magit-format-file-function #'magit-format-file-nerd-icons)
  :commands (magit-status magit-blame))

;; LSP
(use-package flymake
  :straight nil
  :hook
  (prog-mode . flymake-mode))

(use-package yasnippet
  :hook
  (prog-mode . yas-minor-mode)
  :config
  (yas-reload-all))

(use-package yasnippet-snippets
  :after yasnippet)

(use-package yasnippet-capf
  :after cape
  :config
  (add-hook 'completion-at-point-functions #'yasnippet-capf))

(use-package lsp-mode
  :custom
  ;; Core
  (lsp-keymap-prefix "C-c l")
  (lsp-enable-suggest-server-download nil)
  (lsp-keep-workspace-alive nil)
  (lsp-log-io nil)
  (lsp-idle-delay 0.5)
  ;; Completion
  (lsp-completion-provider :none)
  (lsp-diagnostics-provider :flymake)
  (lsp-enable-snippet t)
  ;; UI
  (lsp-headerline-breadcrumb-enable t)
  (lsp-enable-folding nil)
  (lsp-lens-enable t)
  ;; Documentation
  (lsp-eldoc-enable-hover t)
  (lsp-eldoc-render-all nil)
  (lsp-signature-render-documentation nil)
  :hook
  ((lsp-mode . lsp-enable-which-key-integration)
   (lsp-mode . evil-normalize-keymaps)
   (lsp-completion-mode . my/lsp-corfu-setup)
   (bash-ts-mode . lsp-deferred)
   (rust-ts-mode . lsp-deferred)
   (go-ts-mode . lsp-deferred)
   (json-ts-mode . lsp-deferred)
   (yaml-ts-mode . lsp-deferred)
   (toml-ts-mode . lsp-deferred))
  :commands (lsp lsp-deferred)
  :config
  (defun my/lsp-corfu-setup ()
    (setq-local completion-at-point-functions
                (list (cape-capf-super
                       #'lsp-completion-at-point
                       #'yasnippet-capf)
                      #'cape-file
                      #'cape-dabbrev))))

(use-package flymake-ruff
  :hook
  (python-mode-hook . flymake-ruff-load))

(use-package lsp-pyright
  :custom
  (lsp-pyright-langserver-command "basedpyright")
  :hook
  (python-base-mode . (lambda ()
			(require 'lsp-pyright)
			(lsp-deferred))))

(use-package terraform-mode
  :hook
  (terraform-mode . lsp-deferred))

;; Formatting
(use-package apheleia
  :custom
  (apheleia-mode-alist '((emacs-lisp-mode . (lisp-indent))
                         (python-base-mode . (ruff-isort ruff))
                         (go-ts-mode . (goimports gofumpt))
                         (json-ts-mode . prettier-json)
                         (yaml-ts-mode . prettier-yaml)))
  :preface
  (defun my/format-buffer-smart ()
    "Format buffer - Apheleia first, fallback to LSP."
    (interactive)
    (let ((apheleia-fmt
           (and (bound-and-true-p apheleia-mode-alist)
                (seq-some (lambda (pair)
                            (when (derived-mode-p (car pair))
                              (cdr pair)))
                          apheleia-mode-alist)))
          (lsp-can-format
           (and (bound-and-true-p lsp-managed-mode)
                (fboundp 'lsp-feature?)
                (lsp-feature? "textDocument/formatting"))))
      (cond
       (apheleia-fmt
        (apheleia-format-buffer
         apheleia-fmt
         (lambda ()
           (message "Formatted via Apheleia."))))
       (lsp-can-format
        (lsp-format-buffer)
        (message "Formatted via LSP."))
       (t
        (message "No formatter available."))))))

;; Load local configuration
(let ((local-file (expand-file-name "local.el" user-emacs-directory)))
  (when (file-exists-p local-file)
    (load local-file)))

