;; title: passive-aggressive-softener
;; version: 1.0.0
;; summary: Transforms harsh code review feedback into constructive encouragement
;; description: Adds emoji and smiley faces to shield fragile developer egos and improve team morale

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-message (err u101))
(define-constant err-message-not-found (err u102))
(define-constant err-already-softened (err u103))
(define-constant err-invalid-severity (err u104))
(define-constant err-unauthorized (err u105))

;; Maximum message length in characters
(define-constant max-message-length u500)

;; Emoji intensity levels
(define-constant emoji-level-low u1)
(define-constant emoji-level-medium u2)
(define-constant emoji-level-high u3)

;; Data Variables
(define-data-var total-messages-softened uint u0)
(define-data-var total-emojis-added uint u0)
(define-data-var contract-paused bool false)

;; Data Maps

;; Stores original harsh messages with metadata
(define-map messages
  { message-id: uint }
  {
    author: principal,
    original-message: (string-ascii 500),
    severity-level: uint,
    timestamp: uint,
    softened: bool
  }
)

;; Stores softened versions of messages
(define-map softened-messages
  { message-id: uint }
  {
    softened-message: (string-ascii 500),
    emoji-count: uint,
    softener: principal,
    softened-at: uint
  }
)

;; User statistics for tracking contributions
(define-map user-stats
  { user: principal }
  {
    messages-submitted: uint,
    messages-softened: uint,
    total-emoji-added: uint,
    reputation-score: uint
  }
)

;; Severity level configurations
(define-map severity-configs
  { level: uint }
  {
    min-emojis: uint,
    max-emojis: uint,
    description: (string-ascii 100)
  }
)

;; Private Functions

;; Initialize user stats if not exists
(define-private (init-user-stats (user principal))
  (if (is-none (map-get? user-stats { user: user }))
    (map-set user-stats
      { user: user }
      {
        messages-submitted: u0,
        messages-softened: u0,
        total-emoji-added: u0,
        reputation-score: u0
      }
    )
    true
  )
)

;; Calculate emoji count based on severity
(define-private (calculate-emoji-count (severity uint))
  (if (<= severity emoji-level-low)
    u2
    (if (<= severity emoji-level-medium)
      u4
      u6
    )
  )
)

;; Update user statistics after softening
(define-private (update-softener-stats (user principal) (emoji-count uint))
  (let
    (
      (current-stats (default-to
        { messages-submitted: u0, messages-softened: u0, total-emoji-added: u0, reputation-score: u0 }
        (map-get? user-stats { user: user })
      ))
    )
    (map-set user-stats
      { user: user }
      {
        messages-submitted: (get messages-submitted current-stats),
        messages-softened: (+ (get messages-softened current-stats) u1),
        total-emoji-added: (+ (get total-emoji-added current-stats) emoji-count),
        reputation-score: (+ (get reputation-score current-stats) (* emoji-count u10))
      }
    )
  )
)

;; Public Functions

;; Submit a harsh message for softening
(define-public (submit-harsh-message (message (string-ascii 500)) (severity uint))
  (let
    (
      (message-id (var-get total-messages-softened))
      (message-length (len message))
    )
    (asserts! (not (var-get contract-paused)) err-owner-only)
    (asserts! (> message-length u0) err-invalid-message)
    (asserts! (<= message-length max-message-length) err-invalid-message)
    (asserts! (and (>= severity emoji-level-low) (<= severity emoji-level-high)) err-invalid-severity)
    
    ;; Initialize user stats
    (init-user-stats tx-sender)
    
    ;; Store the message
    (map-set messages
      { message-id: message-id }
      {
        author: tx-sender,
        original-message: message,
        severity-level: severity,
        timestamp: stacks-block-height,
        softened: false
      }
    )
    
    ;; Update user stats
    (let
      (
        (current-stats (unwrap-panic (map-get? user-stats { user: tx-sender })))
      )
      (map-set user-stats
        { user: tx-sender }
        (merge current-stats { messages-submitted: (+ (get messages-submitted current-stats) u1) })
      )
    )
    
    (ok message-id)
  )
)

;; Soften a harsh message by adding emojis
(define-public (soften-message (message-id uint) (softened-text (string-ascii 500)))
  (let
    (
      (message-data (unwrap! (map-get? messages { message-id: message-id }) err-message-not-found))
      (emoji-count (calculate-emoji-count (get severity-level message-data)))
    )
    (asserts! (not (var-get contract-paused)) err-owner-only)
    (asserts! (not (get softened message-data)) err-already-softened)
    (asserts! (> (len softened-text) u0) err-invalid-message)
    
    ;; Initialize user stats
    (init-user-stats tx-sender)
    
    ;; Store softened message
    (map-set softened-messages
      { message-id: message-id }
      {
        softened-message: softened-text,
        emoji-count: emoji-count,
        softener: tx-sender,
        softened-at: stacks-block-height
      }
    )
    
    ;; Mark original message as softened
    (map-set messages
      { message-id: message-id }
      (merge message-data { softened: true })
    )
    
    ;; Update statistics
    (var-set total-messages-softened (+ (var-get total-messages-softened) u1))
    (var-set total-emojis-added (+ (var-get total-emojis-added) emoji-count))
    (update-softener-stats tx-sender emoji-count)
    
    (ok true)
  )
)

;; Toggle contract pause state (owner only)
(define-public (toggle-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; Read-Only Functions

;; Get original message details
(define-read-only (get-message (message-id uint))
  (map-get? messages { message-id: message-id })
)

;; Get softened message details
(define-read-only (get-softened-message (message-id uint))
  (map-get? softened-messages { message-id: message-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get total messages softened
(define-read-only (get-total-softened)
  (ok (var-get total-messages-softened))
)

;; Get total emojis added
(define-read-only (get-total-emojis)
  (ok (var-get total-emojis-added))
)

;; Check if contract is paused
(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

;; Get contract owner
(define-read-only (get-owner)
  (ok contract-owner)
)

