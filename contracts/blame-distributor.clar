;; title: blame-distributor
;; version: 1.0.0
;; summary: Spreads responsibility across the entire commit history
;; description: Fairly distributes accountability and prevents unfair targeting of individual developers

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-commit (err u201))
(define-constant err-commit-not-found (err u202))
(define-constant err-invalid-weight (err u203))
(define-constant err-already-analyzed (err u204))
(define-constant err-no-contributors (err u205))
(define-constant err-unauthorized (err u206))

;; Maximum number of contributors per commit
(define-constant max-contributors u50)

;; Minimum weight value
(define-constant min-weight u1)

;; Maximum weight value
(define-constant max-weight u100)

;; Data Variables
(define-data-var total-commits-analyzed uint u0)
(define-data-var total-blame-distributed uint u0)
(define-data-var contract-active bool true)

;; Data Maps

;; Stores commit information
(define-map commits
  { commit-id: uint }
  {
    commit-hash: (string-ascii 40),
    submitter: principal,
    timestamp: uint,
    total-contributors: uint,
    analyzed: bool,
    blame-distributed: bool
  }
)

;; Stores contributor information for each commit
(define-map commit-contributors
  { commit-id: uint, contributor-index: uint }
  {
    contributor: principal,
    blame-percentage: uint,
    contribution-weight: uint,
    lines-changed: uint
  }
)

;; Stores aggregated blame statistics per user
(define-map user-blame-stats
  { user: principal }
  {
    total-commits: uint,
    total-blame-points: uint,
    average-blame: uint,
    highest-blame: uint,
    lowest-blame: uint
  }
)

;; Stores issue tracking and blame distribution
(define-map issue-blame
  { issue-id: uint }
  {
    commit-id: uint,
    reporter: principal,
    resolved: bool,
    total-responsible: uint,
    timestamp: uint
  }
)

;; Private Functions

;; Initialize user blame stats if not exists
(define-private (init-user-blame-stats (user principal))
  (if (is-none (map-get? user-blame-stats { user: user }))
    (map-set user-blame-stats
      { user: user }
      {
        total-commits: u0,
        total-blame-points: u0,
        average-blame: u0,
        highest-blame: u0,
        lowest-blame: u0
      }
    )
    true
  )
)

;; Calculate blame percentage based on contribution weight
(define-private (calculate-blame-percentage (weight uint) (total-weight uint))
  (if (> total-weight u0)
    (/ (* weight u100) total-weight)
    u0
  )
)

;; Update user blame statistics
(define-private (update-user-blame-stats (user principal) (blame-points uint))
  (let
    (
      (current-stats (default-to
        { total-commits: u0, total-blame-points: u0, average-blame: u0, highest-blame: u0, lowest-blame: u0 }
        (map-get? user-blame-stats { user: user })
      ))
      (new-total-commits (+ (get total-commits current-stats) u1))
      (new-total-blame (+ (get total-blame-points current-stats) blame-points))
      (new-average (/ new-total-blame new-total-commits))
      (new-highest (if (> blame-points (get highest-blame current-stats)) blame-points (get highest-blame current-stats)))
      (new-lowest (if (or (is-eq (get lowest-blame current-stats) u0) (< blame-points (get lowest-blame current-stats))) 
                    blame-points 
                    (get lowest-blame current-stats)))
    )
    (map-set user-blame-stats
      { user: user }
      {
        total-commits: new-total-commits,
        total-blame-points: new-total-blame,
        average-blame: new-average,
        highest-blame: new-highest,
        lowest-blame: new-lowest
      }
    )
  )
)

;; Public Functions

;; Register a new commit for blame distribution
(define-public (register-commit (commit-hash (string-ascii 40)) (contributor-count uint))
  (let
    (
      (commit-id (var-get total-commits-analyzed))
    )
    (asserts! (var-get contract-active) err-owner-only)
    (asserts! (> (len commit-hash) u0) err-invalid-commit)
    (asserts! (and (> contributor-count u0) (<= contributor-count max-contributors)) err-no-contributors)
    
    ;; Store commit information
    (map-set commits
      { commit-id: commit-id }
      {
        commit-hash: commit-hash,
        submitter: tx-sender,
        timestamp: stacks-block-height,
        total-contributors: contributor-count,
        analyzed: false,
        blame-distributed: false
      }
    )
    
    (var-set total-commits-analyzed (+ commit-id u1))
    (ok commit-id)
  )
)

;; Add a contributor to a commit with their contribution weight
(define-public (add-contributor (commit-id uint) (contributor-index uint) (contributor principal) (weight uint) (lines uint))
  (let
    (
      (commit-data (unwrap! (map-get? commits { commit-id: commit-id }) err-commit-not-found))
    )
    (asserts! (var-get contract-active) err-owner-only)
    (asserts! (not (get analyzed commit-data)) err-already-analyzed)
    (asserts! (< contributor-index (get total-contributors commit-data)) err-invalid-commit)
    (asserts! (and (>= weight min-weight) (<= weight max-weight)) err-invalid-weight)
    
    ;; Initialize contributor stats
    (init-user-blame-stats contributor)
    
    ;; Store contributor information
    (map-set commit-contributors
      { commit-id: commit-id, contributor-index: contributor-index }
      {
        contributor: contributor,
        blame-percentage: u0,
        contribution-weight: weight,
        lines-changed: lines
      }
    )
    
    (ok true)
  )
)

;; Analyze commit and distribute blame across contributors
(define-public (distribute-blame (commit-id uint) (total-weight uint))
  (let
    (
      (commit-data (unwrap! (map-get? commits { commit-id: commit-id }) err-commit-not-found))
    )
    (asserts! (var-get contract-active) err-owner-only)
    (asserts! (not (get blame-distributed commit-data)) err-already-analyzed)
    (asserts! (is-eq tx-sender (get submitter commit-data)) err-unauthorized)
    (asserts! (> total-weight u0) err-invalid-weight)
    
    ;; Mark commit as analyzed and blame distributed
    (map-set commits
      { commit-id: commit-id }
      (merge commit-data { analyzed: true, blame-distributed: true })
    )
    
    (var-set total-blame-distributed (+ (var-get total-blame-distributed) u1))
    (ok true)
  )
)

;; Update contributor blame percentage after distribution
(define-public (update-contributor-blame (commit-id uint) (contributor-index uint) (blame-pct uint))
  (let
    (
      (commit-data (unwrap! (map-get? commits { commit-id: commit-id }) err-commit-not-found))
      (contributor-data (unwrap! (map-get? commit-contributors { commit-id: commit-id, contributor-index: contributor-index }) err-no-contributors))
    )
    (asserts! (var-get contract-active) err-owner-only)
    (asserts! (is-eq tx-sender (get submitter commit-data)) err-unauthorized)
    (asserts! (<= blame-pct u100) err-invalid-weight)
    
    ;; Update contributor blame percentage
    (map-set commit-contributors
      { commit-id: commit-id, contributor-index: contributor-index }
      (merge contributor-data { blame-percentage: blame-pct })
    )
    
    ;; Update user statistics
    (update-user-blame-stats (get contributor contributor-data) blame-pct)
    
    (ok true)
  )
)

;; Toggle contract active state (owner only)
(define-public (toggle-active)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active (not (var-get contract-active)))
    (ok (var-get contract-active))
  )
)

;; Read-Only Functions

;; Get commit details
(define-read-only (get-commit (commit-id uint))
  (map-get? commits { commit-id: commit-id })
)

;; Get contributor details for a commit
(define-read-only (get-contributor (commit-id uint) (contributor-index uint))
  (map-get? commit-contributors { commit-id: commit-id, contributor-index: contributor-index })
)

;; Get user blame statistics
(define-read-only (get-user-blame-stats (user principal))
  (map-get? user-blame-stats { user: user })
)

;; Get total commits analyzed
(define-read-only (get-total-commits)
  (ok (var-get total-commits-analyzed))
)

;; Get total blame distributions
(define-read-only (get-total-distributions)
  (ok (var-get total-blame-distributed))
)

;; Check if contract is active
(define-read-only (is-active)
  (ok (var-get contract-active))
)

;; Get contract owner
(define-read-only (get-owner)
  (ok contract-owner)
)

;; Get issue blame information
(define-read-only (get-issue-blame (issue-id uint))
  (map-get? issue-blame { issue-id: issue-id })
)

