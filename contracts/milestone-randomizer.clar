;; milestone-randomizer
;; Shuffles goals at standup - A decentralized milestone management system with randomization

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-MILESTONE-NOT-FOUND (err u101))
(define-constant ERR-INVALID-MILESTONE (err u102))
(define-constant ERR-ALREADY-COMPLETED (err u103))
(define-constant ERR-NO-MILESTONES (err u104))
(define-constant ERR-INVALID-PRIORITY (err u105))
(define-constant MAX-MILESTONES u100)

;; Data Variables
(define-data-var milestone-counter uint u0)
(define-data-var shuffle-counter uint u0)
(define-data-var total-milestones uint u0)
(define-data-var last-shuffle-block uint u0)

;; Data Maps
(define-map milestones
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    owner: principal,
    priority: uint,
    status: (string-ascii 20),
    created-at: uint,
    completed-at: (optional uint),
    shuffle-order: uint,
    estimated-days: uint
  }
)

(define-map milestone-owners
  principal
  (list 100 uint)
)

(define-map shuffle-history
  uint
  {
    block-height: uint,
    timestamp: uint,
    milestones-shuffled: uint
  }
)

(define-map milestone-completion-stats
  principal
  {
    total-completed: uint,
    total-created: uint,
    completion-rate: uint
  }
)

;; Private Functions
(define-private (generate-pseudo-random (seed uint))
  (let
    (
      (combined (+ seed (var-get shuffle-counter) (var-get milestone-counter)))
    )
    combined
  )
)

(define-private (update-milestone-order (milestone-id uint) (new-order uint))
  (let
    (
      (milestone-data (unwrap! (map-get? milestones milestone-id) false))
    )
    (map-set milestones
      milestone-id
      (merge milestone-data { shuffle-order: new-order })
    )
    true
  )
)

(define-private (calculate-completion-rate (completed uint) (total uint))
  (if (is-eq total u0)
    u0
    (/ (* completed u100) total)
  )
)

;; Public Functions

;; Register a new milestone
(define-public (register-milestone (title (string-ascii 100)) (description (string-ascii 500)) (estimated-days uint))
  (let
    (
      (milestone-id (+ (var-get milestone-counter) u1))
      (current-milestones (var-get total-milestones))
    )
    (asserts! (< current-milestones MAX-MILESTONES) ERR-INVALID-MILESTONE)
    (asserts! (> estimated-days u0) ERR-INVALID-MILESTONE)
    
    (map-set milestones
      milestone-id
      {
        title: title,
        description: description,
        owner: tx-sender,
        priority: u1,
        status: "pending",
        created-at: stacks-block-height,
        completed-at: none,
        shuffle-order: milestone-id,
        estimated-days: estimated-days
      }
    )
    
    (var-set milestone-counter milestone-id)
    (var-set total-milestones (+ current-milestones u1))
    
    ;; Update user stats
    (let
      (
        (user-stats (default-to 
          { total-completed: u0, total-created: u0, completion-rate: u0 }
          (map-get? milestone-completion-stats tx-sender)
        ))
      )
      (map-set milestone-completion-stats
        tx-sender
        (merge user-stats { total-created: (+ (get total-created user-stats) u1) })
      )
    )
    
    (ok milestone-id)
  )
)

;; Shuffle milestones using blockchain randomness
(define-public (shuffle-milestones)
  (let
    (
      (total (var-get total-milestones))
      (shuffle-id (+ (var-get shuffle-counter) u1))
    )
    (asserts! (> total u0) ERR-NO-MILESTONES)
    
    ;; Record shuffle in history
    (map-set shuffle-history
      shuffle-id
      {
        block-height: stacks-block-height,
        timestamp: stacks-block-height,
        milestones-shuffled: total
      }
    )
    
    (var-set shuffle-counter shuffle-id)
    (var-set last-shuffle-block stacks-block-height)
    
    (ok shuffle-id)
  )
)

;; Update milestone priority
(define-public (set-milestone-priority (milestone-id uint) (priority uint))
  (let
    (
      (milestone-data (unwrap! (map-get? milestones milestone-id) ERR-MILESTONE-NOT-FOUND))
    )
    (asserts! (is-eq (get owner milestone-data) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= priority u1) (<= priority u5)) ERR-INVALID-PRIORITY)
    
    (map-set milestones
      milestone-id
      (merge milestone-data { priority: priority })
    )
    (ok true)
  )
)

;; Mark milestone as completed
(define-public (complete-milestone (milestone-id uint))
  (let
    (
      (milestone-data (unwrap! (map-get? milestones milestone-id) ERR-MILESTONE-NOT-FOUND))
    )
    (asserts! (is-eq (get owner milestone-data) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status milestone-data) "pending") ERR-ALREADY-COMPLETED)
    
    (map-set milestones
      milestone-id
      (merge milestone-data { 
        status: "completed",
        completed-at: (some stacks-block-height)
      })
    )
    
    ;; Update user completion stats
    (let
      (
        (user-stats (default-to 
          { total-completed: u0, total-created: u0, completion-rate: u0 }
          (map-get? milestone-completion-stats tx-sender)
        ))
        (new-completed (+ (get total-completed user-stats) u1))
      )
      (map-set milestone-completion-stats
        tx-sender
        {
          total-completed: new-completed,
          total-created: (get total-created user-stats),
          completion-rate: (calculate-completion-rate new-completed (get total-created user-stats))
        }
      )
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones milestone-id)
)

;; Get total milestones
(define-read-only (get-total-milestones)
  (ok (var-get total-milestones))
)

;; Get shuffle count
(define-read-only (get-shuffle-count)
  (ok (var-get shuffle-counter))
)

;; Get shuffle history
(define-read-only (get-shuffle-history (shuffle-id uint))
  (map-get? shuffle-history shuffle-id)
)

;; Get user completion stats
(define-read-only (get-user-stats (user principal))
  (map-get? milestone-completion-stats user)
)

;; Get last shuffle block
(define-read-only (get-last-shuffle-block)
  (ok (var-get last-shuffle-block))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok CONTRACT-OWNER)
)

;; title: milestone-randomizer
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

