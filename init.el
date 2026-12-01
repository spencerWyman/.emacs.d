;; package management setup  -*- lexical-binding: t; -*-
(require 'package)
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
			 ("org" . "https://orgmode.org/elpa/")
			 ("elpa" . "https://elpa.gnu.org/packages/")))
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

;; ;;  Added after magit cache bug encountered
(setq package-install-upgrade-built-in t) ;; package-install considers builtins for upgrade as well. 
(setq load-prefer-newer t) ;; prefer newer .el files over older .elc/.eln files if timestamps are mismatched.

(require 'use-package)
(setq use-package-always-ensure t)

;; general emacs configuration

;; ;; save backup and autosave files elsewhere
(setq backup-directory-alist
      '((".*" . "~/.emacs.d/.saves")))
(setq auto-save-file-name-transforms
      '((".*" "~/.emacs.d/.saves/" t)))

(setq dired-kill-when-opening-new-dired-buffer t) ;; prevents having a million dired buffers lying around
(setq dired-dwim-target t) ;; useful for copying between dired buffers

;; ;; keymaps
(use-package hydra)

(global-set-key (kbd "C-x C-b") 'ibuffer)
(global-set-key (kbd "M-o") 'other-window)


(defalias 'kmac-three-tiling
  (kmacro "C-x 1 C-x 3 C-x o C-x 2 M-o M-o"))




;; window movement
(winner-mode 1) ;; remember window history
(use-package ace-window) ;; window movement convenience functions

 (defhydra hydra-window ()
   "
^Movement^        ^Split^         ^Switch^	     ^Presets^
-----------------------------------------------------------------
_j_ ←       	_v_ertical    	_b_uffer	     _1_ three tiling 
_k_ ↓        	_x_ horizontal	_f_ind files   _2_ init file
_i_ ↑        	_z_ undo      	_a_ce 1	     _3_ journal
_l_ →        	_Z_ reset      	_s_wap		
		_D_lt Other   	_S_ave		
_SPC_ cancel	_o_nly this   	_d_elete	
"
   ("j" windmove-left )
   ("k" windmove-down )
   ("i" windmove-up )
   ("l" windmove-right )
   ("b" switch-to-buffer)
   ("f" find-file)
   ("a" (lambda ()
          (interactive)
          (ace-window 1)
          (add-hook 'ace-window-end-once-hook
                    'hydra-window/body))
       )
   ("v" (lambda ()
          (interactive)
          (split-window-right)
          (windmove-right))
       )
   ("x" (lambda ()
          (interactive)
          (split-window-below)
          (windmove-down))
       )
   ("s" (lambda ()
          (interactive)
          (ace-window 4)
          (add-hook 'ace-window-end-once-hook
                    'hydra-window/body)))
   ("S" save-buffer)
   ("d" delete-window)
   ("D" (lambda ()
          (interactive)
          (ace-window 16)
          (add-hook 'ace-window-end-once-hook
                    'hydra-window/body))
       )
   ("o" delete-other-windows)
   ("z" (progn
          (winner-undo)
          (setq this-command 'winner-undo))
   )
   ("Z" winner-redo)
   ("SPC" nil)
   ("1" kmac-three-tiling)
   ("2" (find-file "~/.emacs.d/init.el"))
   ("3" (find-file "~/Dropbox/notes/journal/2026.org"))
   )

(global-set-key (kbd "M-O") 'hydra-window/body)

;; UI configuration
(setq inhibit-startup-message t)
(setq visible-bell t)
(tool-bar-mode -1)
(tooltip-mode -1)
(scroll-bar-mode -1)
(set-fringe-mode 10)
(menu-bar-mode -1)
(set-face-attribute 'default nil :height 120)
(column-number-mode)
(global-display-line-numbers-mode t)
(which-key-mode 1)

;; ;; auto-resize windows
(use-package golden-ratio
  :init
  (golden-ratio-mode 1))

;; ;; disable line numbers for some modes
(dolist (mode '(org-mode-hook
		term-mode-hook
		shell-mode-hook
		eshell-mode-hook))
  (add-hook mode (lambda () (display-line-numbers-mode 0))))

(use-package nerd-icons)

(use-package doom-modeline
  :init
  (doom-modeline-mode 1))

(use-package doom-themes
  :custom
  (doom-themes-enable-bold t)
  (doom-themes-enable-italics t)
  :config
  (load-theme 'doom-outrun-electric t)
  (doom-themes-org-config))
  
(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

;; org mode (builtin)

;; ;; adding a bullet above the current one. Useful for my reverse chronological journal.
(defun org-insert-heading-above ()
  (interactive)
  (move-beginning-of-line nil)
  (org-insert-heading))

;; ;; unfortunate side-effect, manipulates window state. This is because we need to open the calendar buffer.
;; ;; Luckily, I should only really use this at the beginning of the day, and there should only be the one buffer.
(defun org-insert-date ()
  (interactive)
  (calendar)
  (other-window 1)
  (org-date-from-calendar)
  (other-window 1)
  (delete-window)
  )

(defun org-insert-daily-template ()
  (interactive)
  (let ((org-blank-before-new-entry nil))
    (org-meta-return)
    (org-metaright)
    (org-insert-date)
    (org-meta-return)
    (org-metaright)
    (insert "Intentions")
    (org-meta-return)
    (insert "Tasks")))

  

(use-package org
  :bind (:map org-mode-map ("C-o" . org-insert-heading-above))
  :hook (org-mode . org-indent-mode))

;; rss feed
(use-package elfeed
  :init
  (setq elfeed-feeds
	'(("http://feeds.bbci.co.uk/news/world/rss.xml" news) ;; bbc
	  ("https://feeds.npr.org/1001/rss.xml" news) ;; npr
	  ("https://www.youtube.com/feeds/videos.xml?channel_id=UCYO_jab_esuFRV4b17AJtAwk" youtube math) ;; 3b1b
	  ("https://www.youtube.com/feeds/videos.xml?channel_id=UCiNLr9wX35KksK77mrQgxiw" youtube math) ;; 2swap
	  ("https://www.youtube.com/feeds/videos.xml?channel_id=UCeZLO2VgbZHeDcongKzzfOw" youtube music) ;; 8bit
	  ("https://www.youtube.com/feeds/videos.xml?channel_id=UCtscFf8VayggrDYjOwDke_Q" youtube physics) ;; angela
	  ("https://www.youtube.com/feeds/videos.xml?channel_id=UCaN8DZdc8EHo5y1LsQWMiig" youtube art critique) ;; big joel
	  ("https://www.youtube.com/feeds/videos.xml?channel_id=UCUNtD-UN-fQHHteLHK9HgvQ" youtube STS) ;; Fatima
	  ("https://www.youtube.com/feeds/videos.xml?channel_id=UCyNtlmLB73-7gtlBz00XOQQ" youtube critique) ;; Folding Ideas
	  ("https://www.youtube.com/feeds/videos.xml?channel_id=UCJQEEltSpi8LXqMH8uTrCQQ" youtube dnd) ;; MysticArts
	  ("https://www.youtube.com/feeds/videos.xml?channel_id=UCH_7doiCkWeq0v3ycWE5lDw" youtube games) ;; Any Austin
	  ("https://mcyoung.xyz/feed.xml" compilers) ;; mcyoung
	  ))) 

;; ;; format for youtube rss feed ("https://www.youtube.com/feeds/videos.xml?channel_id=" youtube)

;; magit
(use-package magit)


;; completion framework (choosing vertico for now)
(use-package vertico
  :init
  (vertico-mode))

;; ;; vertico uses command history, so let's preserve it across sessions
(use-package savehist
  :init
  (savehist-mode))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-category-defaults nil) ;; Disable defaults, use orderless' settings
  (completion-pcm-leading-wildcard t)) ;; Emacs 31: partial-completion behaves like substring

;; ;; Enable rich annotations using the Marginalia package
(use-package marginalia
  ;; Bind `marginalia-cycle' locally in the minibuffer.  To make the binding
  ;; available in the *Completions* buffer, add it to the
  ;; `completion-list-mode-map'.
  :bind (:map minibuffer-local-map
         ("M-A" . marginalia-cycle))
  :init
  (marginalia-mode))

(use-package corfu
  :init
  (global-corfu-mode))


;; ;; emacs config for completion and mini-buffer
(use-package emacs
  :init
  (setq org-agenda-files '("~/Dropbox/notes/journal" "~/Dropbox/notes" "~/Dropbox/notes/projects"))
  (setq org-babel-load-languages '((emacs-lisp . t)
				   (shell . t)
				   (python . t)))
  (setq org-babel-python-command "/usr/bin/python3")
  :custom
  ;; Enable context menu. `vertico-multiform-mode' adds a menu in the minibuffer
  ;; to switch display modes.
  (context-menu-mode t)
  ;; Hide commands in M-x which do not work in the current mode.  Vertico
  ;; commands are hidden in normal buffers. This setting is useful beyond
  ;; Vertico.
  (read-extended-command-predicate #'command-completion-default-include-p)
  ;; Do not allow the cursor in the minibuffer prompt
  (minibuffer-prompt-properties
   '(read-only t cursor-intangible t face minibuffer-prompt))
  ;; Enable indentation+completion using the TAB key.
  ;; `completion-at-point' is often bound to M-TAB.
  (tab-always-indent 'complete)
  ;; Emacs 30 and newer: Disable Ispell completion function.
  ;; Try `cape-dict' as an alternative.
  (text-mode-ispell-word-completion nil)
  ;; Auto insert mode -- for automatically inserting text in certain empty files
  (auto-insert-mode t)
  (setq auto-insert-alist '((org-mode . "~/.emacs.d/auto-insert-directory/org_mode_auto.txt")))
  )

;; language server (lsp-mode)
(use-package lsp-mode
  :commands (lsp lsp-deferred)
  :hook ((c-mode . lsp-deferred)
	 (c++-mode . lsp-deferred)
	 (rust-mode . lsp-deferred))
  :init
  (setq lsp-keymap-prefix "C-c l")
  :config
  (lsp-enable-which-key-integration t))

;; ;; debugging tools (dap-mode)
(use-package dap-mode)
(require 'dap-cpptools)
(dap-cpptools-setup) ;; technically only needs to run once, but is idempotenent

;; ;; We only use company for lsp pop-ups, otherwise use vertico
(use-package company
  :after lsp-mode ;; when not in lsp-mode, use vertico
  :hook (lsp-mode . company-mode)
  :custom
  (company-minimum-prefix-length 1)
  (company-idle-delay 0.0))

(use-package lsp-ui
  :hook (lsp-mode . lsp-ui-mode))

;; ;; python 
(use-package lsp-pyright
  :custom (lsp-pyright-langserver-command "pyright")
  :hook (python-mode . (lambda ()
                          (require 'lsp-pyright)
                          (lsp-deferred))))

;; ;; rust
(use-package rust-mode
  :hook (rust-mode . lsp-deferred))

;; ;; ;; set lsp rust mode settings
(with-eval-after-load 'lsp-mode
  (setq lsp-rust-analyzer-server-command '("rust-analyzer"))
  (setq lsp-rust-analyzer-server-display-inlay-hints t)
  (setq lsp-rust-analyzer-display-chaining-hints t)
  (setq lsp-rust-analyzer-display-parameter-hints t)
  (setq lsp-rust-analyzer-cargo-watch-command "clippy"))


;; ;; ;; add rust to path 
(add-to-list 'exec-path (expand-file-name "~/.cargo/bin"))
(setenv "PATH" (concat (expand-file-name "~/.cargo/bin") ":" (getenv "PATH")))

;; ;; ;; cargo (rust package manager)
(use-package cargo
  :hook (rust-mode . cargo-minor-mode))


;; ;; SageMath
(use-package sage-shell-mode
  :custom (sage-shell:sage-executable "/home/spencer/miniforge3/envs/sage/bin/sage"))



;; custom scripts
(defun create-c-or-cpp-project (project-name is-cpp)
  "Call the create_cpp_project.sh script to create a new C++ project."
  (let ((script-path "~/CS_Projects/scripts/cpp_project_gen.sh"))  ; Adjust the path if necessary
    (if (file-exists-p script-path)
        (progn
          (shell-command (concat script-path " " project-name " " is-cpp))
          (message "project '%s' created." project-name))
      (message "Error: Script not found! Please check the path."))))

(defun create-c-project (project-name)
  (interactive "sEnter project path: ")
  (create-c-or-cpp-project project-name ""))

(defun create-cpp-project (project-name)
  (interactive "sEnter project path: ")
  (create-c-or-cpp-project project-name "++"))

;; auto-config

;; ;; copied from .emacs

;;; -*- lexical-binding: t -*-
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(ace-window cargo company corfu dap-cpptools dap-mode doom-modeline
		doom-themes elfeed golden-ratio gptel hydra lsp-mode
		lsp-pyright lsp-ui magit marginalia orderless
		rainbow-delimiters rust-mode sage-shell-mode vertico)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
